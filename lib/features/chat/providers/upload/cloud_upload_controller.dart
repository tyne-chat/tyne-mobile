import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:dio/dio.dart';
// ignore: unused_import // Fork: shadowed by CloudUploadController.readAccountUserId so upload sessions key off family accountUserId without editing upstream call sites (tyne-chat/tyne#955).
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/core/providers/instance/instance_runtime_config_provider.dart';
import 'package:fluxer_app/core/talker.dart';
import 'package:fluxer_app/features/chat/data/attachment_upload_client.dart';
import 'package:fluxer_app/features/chat/data/prepared_attachments.dart';
import 'package:fluxer_app/features/chat/domain/api_attachment_metadata.dart';
import 'package:fluxer_app/features/chat/domain/cloud_composer_attachments.dart';
import 'package:fluxer_app/features/chat/domain/message_upload_send_cancelled_exception.dart';
import 'package:fluxer_app/features/chat/domain/message_upload_session.dart';
import 'package:fluxer_app/features/chat/domain/pending_attachment.dart';
import 'package:fluxer_app/features/chat/providers/messages/abandoned_message_sends_provider.dart';
import 'package:fluxer_app/features/chat/providers/messages/message_upload_sessions_provider.dart';
import 'package:fluxer_app/features/chat/providers/upload/attachment_upload_client_provider.dart';
import 'package:fluxer_app/features/chat/providers/upload/user_upload_limits_provider.dart';
import 'package:fluxer_app/features/chat/utils/attachments/attachment_filename_utils.dart';
// ignore: unused_import // Fork: upstream's import, unused since the fork's changes.
import 'package:fluxer_app/features/chat/utils/attachments/file_upload_constants.dart';
import 'package:fluxer_app/features/chat/utils/attachments/file_upload_validator.dart'
    show
        FileUploadValidationError,
        FileUploadValidationResult,
        FileUploadValidator;
import 'package:fluxer_app/features/chat/utils/composer/composer_upload_file.dart';
import 'package:fluxer_app/features/settings/providers/preferences/advanced_preferences_provider.dart';
import 'package:path/path.dart' as path_lib;
import 'package:riverpod_annotation/riverpod_annotation.dart';

// Fork imports.
// ignore: directives_ordering // Fork: keep fork imports below upstream imports.
import 'package:fluxer_app/core/api/fork_session_request_guard.dart';
import 'package:fluxer_app/core/limits/instance_limit_provider.dart';
import 'package:fluxer_app/core/limits/limit_key.dart';

part 'cloud_upload_controller.g.dart';

@Riverpod(keepAlive: true)
class CloudUploadController extends _$CloudUploadController {
  int _nextAttachmentId = 1;
  final Map<int, _AttachmentUpload> _uploads = <int, _AttachmentUpload>{};
  final Map<int, int> _progressPatchedAtMs = <int, int>{};
  final Map<String, int> _sendProgressAtMs = <String, int>{};
  final Map<String, CancelToken> _sendTokens = <String, CancelToken>{};
  final Set<String> _sentSendBodies = <String>{};
  final Set<String> _stagedPaths = <String>{};
  final Set<String> _forkOwnedVoicePaths = <String>{};
  final Map<String, String> _forkOwnedVoicePathByNonce = <String, String>{};
  String _channelId = '';

  @override
  CloudComposerAttachments build(String accountUserId, String channelId) {
    _channelId = channelId;
    ref.onDispose(() {
      for (final _AttachmentUpload upload in _uploads.values) {
        upload.token.cancel();
      }
      _uploads.clear();
      for (final CancelToken token in _sendTokens.values) {
        token.cancel();
      }
      _sendTokens.clear();
      for (final String path in _stagedPaths.toList()) {
        _deleteStagedPath(path);
      }
      for (final String path in _forkOwnedVoicePaths.toList()) {
        _forkDeleteOwnedVoicePath(path);
      }
      _forkOwnedVoicePaths.clear();
      _forkOwnedVoicePathByNonce.clear();
    });
    return CloudComposerAttachments.empty;
  }

  Future<FileUploadValidationResult> addFiles(List<ComposerUploadFile> files) =>
      _forkUpstreamAddFiles(files);

  Future<FileUploadValidationResult> _forkUpstreamAddFiles(
    List<ComposerUploadFile> files, {
    List<int>? forkCreatedIdsOut,
    int? forkSessionEpoch,
  }) async {
    if (files.isEmpty) {
      return const FileUploadValidationResult.failure(
        FileUploadValidationError.noFiles,
      );
    }
    final int maxFileBytes = ref.read(maxAttachmentFileBytesProvider);
    final FileUploadValidator validator = FileUploadValidator(
      maxAttachments: ref.read(
        instanceLimitProvider(LimitKeys.maxAttachmentsPerMessage),
      ),
      maxFileBytes: maxFileBytes,
      maxMultipartRequestBytes: maxFileBytes,
    );
    final bool directUploads = ref
        .read(instanceRuntimeConfigProvider)
        .presignedAttachmentUploads;
    final FileUploadValidationResult validation = await validator
        .validateAddFiles(
          currentCount: state.items.length,
          newFiles: files.map((ComposerUploadFile f) => f.file).toList(),
          multipartPayloadPreview: directUploads
              ? null
              : const <String, dynamic>{'content': ''},
        );
    if (!validation.isValid) {
      return validation;
    }
    final List<PendingAttachment> created = <PendingAttachment>[];
    for (final ComposerUploadFile uploadFile in files) {
      final XFile resolved = await _ensureResolvableFile(
        uploadFile.file,
        uploadFilename: uploadFile.displayFilename,
      );
      final int length = await resolved.length();
      final String contentType =
          FileUploadValidator.resolveContentTypeForUpload(
            filename: resolved.name,
            mimeType: resolved.mimeType,
          );
      created.add(
        PendingAttachment(
          id: _nextAttachmentId++,
          channelId: _channelId,
          file: resolved,
          filename: resolved.name,
          size: length,
          contentType: contentType,
          status: PendingAttachmentStatus.pending,
          uploadProgress: 0,
          galleryAssetId: uploadFile.galleryAssetId,
        ),
      );
    }
    state = CloudComposerAttachments(<PendingAttachment>[
      ...state.items,
      ...created,
    ]);
    forkCreatedIdsOut?.addAll(created.map((PendingAttachment a) => a.id));
    if (directUploads &&
        ref.read(advancedPreferencesProvider).preuploadMessageAttachments) {
      for (final PendingAttachment attachment in created) {
        unawaited(_startUpload(attachment, forkSessionEpoch: forkSessionEpoch));
      }
    }
    return const FileUploadValidationResult.success();
  }

  Future<XFile> _ensureResolvableFile(
    XFile file, {
    String? uploadFilename,
  }) async {
    final String safeName = resolveUploadFilename(
      file: file,
      explicitName: uploadFilename,
    );
    final String path = file.path.trim();
    if (path.isNotEmpty && File(path).existsSync()) {
      final String onDiskBasename = path_lib.basename(path);
      if (onDiskBasename == safeName) {
        return XFile(path, mimeType: file.mimeType, name: safeName);
      }
      return await _stageUploadFile(
        safeName: safeName,
        mimeType: file.mimeType,
        write: (File dest) => File(path).copy(dest.path),
      );
    }
    final Uint8List bytes = await file.readAsBytes();
    return await _stageUploadFile(
      safeName: safeName,
      mimeType: file.mimeType,
      write: (File dest) => dest.writeAsBytes(bytes, flush: true),
    );
  }

  Future<XFile> _stageUploadFile({
    required String safeName,
    required String? mimeType,
    required Future<void> Function(File dest) write,
  }) async {
    final Directory dir = await Directory.systemTemp.createTemp('upload_');
    final String destPath = path_lib.join(dir.path, safeName);
    if (!path_lib.isWithin(dir.path, destPath)) {
      await dir.delete(recursive: true);
      throw FileSystemException('Unsafe upload filename', safeName);
    }
    final File dest = File(destPath);
    await write(dest);
    _stagedPaths.add(dest.path);
    return XFile(dest.path, mimeType: mimeType, name: safeName);
  }

  void _discardFiles(Iterable<PendingAttachment> attachments) {
    for (final PendingAttachment attachment in attachments) {
      _uploads.remove(attachment.id)?.token.cancel();
      _progressPatchedAtMs.remove(attachment.id);
      if (_stagedPaths.contains(attachment.file.path)) {
        _deleteStagedPath(attachment.file.path);
      } else if (_forkOwnedVoicePaths.contains(attachment.file.path)) {
        _forkDeleteOwnedVoicePath(attachment.file.path);
      }
    }
  }

  void _deleteStagedPath(String path) {
    _stagedPaths.remove(path);
    try {
      File(path).parent.deleteSync(recursive: true);
    } on FileSystemException catch (e) {
      talker.warning('[CloudUpload] staged file cleanup failed: $e');
    }
  }

  void _forkDeleteOwnedVoicePath(String path) {
    _forkOwnedVoicePaths.remove(path);
    try {
      final File file = File(path);
      if (file.existsSync()) {
        file.deleteSync();
      }
    } on FileSystemException catch (e) {
      talker.warning('[CloudUpload] voice temp file cleanup failed: $e');
    }
  }

  List<PendingAttachment> claimForMessage(String nonce) {
    if (state.items.isEmpty) {
      return const <PendingAttachment>[];
    }
    final List<PendingAttachment> claimed = List<PendingAttachment>.from(
      state.items,
    );
    state = CloudComposerAttachments.empty;
    ref
        .read(messageUploadSessionsProvider(readAccountUserId(ref)).notifier)
        .createSession(
          nonce: nonce,
          channelId: _channelId,
          attachments: claimed,
        );
    return claimed;
  }

  void returnClaim(String nonce) {
    final MessageUploadSession? session = ref.read(
      messageUploadSessionsProvider(readAccountUserId(ref)),
    )[nonce];
    if (session == null) {
      return;
    }
    ref
        .read(messageUploadSessionsProvider(readAccountUserId(ref)).notifier)
        .removeSession(nonce);
    state = CloudComposerAttachments(<PendingAttachment>[
      ...session.attachments,
      ...state.items,
    ]);
  }

  CancelToken sendCancelToken(String nonce) =>
      _sendTokens.putIfAbsent(nonce, CancelToken.new);

  void reportSendProgress(
    String nonce,
    int sentBytes,
    int totalBytes, {
    required bool showProgress,
  }) {
    if (totalBytes <= 0) {
      return;
    }
    if (sentBytes >= totalBytes) {
      _sentSendBodies.add(nonce);
    } else {
      _sentSendBodies.remove(nonce);
    }
    if (!showProgress) {
      return;
    }
    final double progress = sentBytes / totalBytes;
    if (!_shouldPatchProgress(_sendProgressAtMs, nonce, progress)) {
      return;
    }
    ref
        .read(messageUploadSessionsProvider(readAccountUserId(ref)).notifier)
        .updateSendingProgress(nonce, progress * 100);
  }

  void cancelMessageUpload(String nonce) =>
      forkCancelMessageUploadForSession(nonce, expectedUserId: accountUserId);

  // Fork: cancel upload session while attributing any abandoned-send tracking
  // to [expectedUserId] / [expectedEpoch] rather than a post-switch active
  // account (tyne-chat/tyne#955).
  void forkCancelMessageUploadForSession(
    String nonce, {
    String? expectedUserId,
    int? expectedEpoch,
  }) {
    final CancelToken? sendToken = _sendTokens.remove(nonce);
    if (sendToken != null) {
      ref
          .read(abandonedMessageSendsProvider.notifier)
          .forkAbandonForUser(
            nonce,
            userId: expectedUserId ?? accountUserId,
            sessionEpoch: expectedEpoch,
          );
      if (!_sentSendBodies.contains(nonce)) {
        sendToken.cancel();
      }
    }
    removeMessageUpload(nonce);
  }

  void removeMessageUpload(String nonce) {
    final String? ownedVoice = _forkOwnedVoicePathByNonce.remove(nonce);
    if (ownedVoice != null) {
      _forkDeleteOwnedVoicePath(ownedVoice);
    }
    _sendTokens.remove(nonce);
    _sentSendBodies.remove(nonce);
    _sendProgressAtMs.remove(nonce);
    final MessageUploadSession? session = ref.read(
      messageUploadSessionsProvider(readAccountUserId(ref)),
    )[nonce];
    if (session == null) {
      return;
    }
    _discardFiles(session.attachments);
    ref
        .read(messageUploadSessionsProvider(readAccountUserId(ref)).notifier)
        .removeSession(nonce);
  }

  Future<PreparedAttachments> prepareSessionForSend({
    required String nonce,
    required bool favoriteMemePayload,
    int? forkSessionEpoch,
  }) async {
    final MessageUploadSession? session = ref.read(
      messageUploadSessionsProvider(readAccountUserId(ref)),
    )[nonce];
    if (session == null) {
      throw const MessageUploadSendCancelledException();
    }
    if (session.attachments.isEmpty) {
      return PreparedAttachments.empty;
    }
    if (favoriteMemePayload) {
      return PreparedAttachments(
        attachmentMetadata: _mapApi(session.attachments),
        attachmentFiles: session.attachments
            .map((PendingAttachment e) => e.file)
            .toList(),
      );
    }
    if (!ref.read(instanceRuntimeConfigProvider).presignedAttachmentUploads) {
      return PreparedAttachments(
        attachmentMetadata: _mapApi(session.attachments),
        attachmentFiles: session.attachments
            .map((PendingAttachment e) => e.file)
            .toList(),
      );
    }
    try {
      ref
          .read(messageUploadSessionsProvider(readAccountUserId(ref)).notifier)
          .updateSessionAttachments(
            nonce,
            session.attachments,
            recomputeSendingProgress: true,
          );
      await Future.wait<void>(
        session.attachments.map(
          (PendingAttachment a) => _ensureSessionAttachmentUploaded(
            nonce,
            a.id,
            forkSessionEpoch: forkSessionEpoch,
          ),
        ),
      );
      final List<PendingAttachment> latest = _requireSessionAttachments(nonce);
      final bool anyFailed = latest.any(
        (PendingAttachment e) => e.status == PendingAttachmentStatus.failed,
      );
      if (anyFailed) {
        _fallbackResetSessionUploadsForMultipartSend(nonce);
        final List<PendingAttachment> reset = _requireSessionAttachments(nonce);
        return PreparedAttachments(
          attachmentMetadata: _mapApi(reset),
          attachmentFiles: reset.map((PendingAttachment e) => e.file).toList(),
        );
      }
      final List<PendingAttachment> ready = _requireSessionAttachments(nonce);
      return PreparedAttachments(attachmentMetadata: _mapApi(ready));
    } on MessageUploadSendCancelledException {
      rethrow;
    } on Object catch (e, st) {
      talker.warning('[CloudUpload] prepareSessionForSend error: $e\n$st');
      _fallbackResetSessionUploadsForMultipartSend(nonce);
      final List<PendingAttachment>? reset = ref
          .read(messageUploadSessionsProvider(readAccountUserId(ref)))[nonce]
          ?.attachments;
      if (reset == null) {
        throw const MessageUploadSendCancelledException();
      }
      return PreparedAttachments(
        attachmentMetadata: _mapApi(reset),
        attachmentFiles: reset.map((PendingAttachment e) => e.file).toList(),
      );
    }
  }

  List<PendingAttachment> _requireSessionAttachments(String nonce) {
    final MessageUploadSession? session = ref.read(
      messageUploadSessionsProvider(readAccountUserId(ref)),
    )[nonce];
    if (session == null) {
      throw const MessageUploadSendCancelledException();
    }
    return session.attachments;
  }

  Future<void> _ensureSessionAttachmentUploaded(
    String nonce,
    int attachmentId, {
    int? forkSessionEpoch,
  }) async {
    final MessageUploadSession? session = ref.read(
      messageUploadSessionsProvider(readAccountUserId(ref)),
    )[nonce];
    if (session == null) {
      return;
    }
    for (final PendingAttachment attachment in session.attachments) {
      if (attachment.id == attachmentId) {
        return await _startUpload(
          attachment,
          forkSessionEpoch: forkSessionEpoch,
        );
      }
    }
  }

  static bool _isUploaded(PendingAttachment attachment) =>
      attachment.status == PendingAttachmentStatus.sending &&
      attachment.uploadFilename != null &&
      attachment.multipartUploadId == null;

  Future<void> _startUpload(
    PendingAttachment attachment, {
    int? forkSessionEpoch,
  }) {
    final _AttachmentUpload? running = _uploads[attachment.id];
    if (running != null) {
      return running.done;
    }
    if (_isUploaded(attachment)) {
      return Future<void>.value();
    }
    final int expectedEpoch =
        forkSessionEpoch ?? ref.read(forkAuthSessionEpochProvider);
    final CancelToken token = CancelToken();
    late final _AttachmentUpload upload;
    upload = _AttachmentUpload(
      token,
      forkRunWithExpectedSession(
        userId: accountUserId,
        sessionEpoch: expectedEpoch,
        action: () => _runUpload(attachment, token),
      ).whenComplete(() {
        if (identical(_uploads[attachment.id], upload)) {
          _uploads.remove(attachment.id);
        }
      }),
    );
    _uploads[attachment.id] = upload;
    return upload.done;
  }

  Future<void> _runUpload(
    PendingAttachment attachment,
    CancelToken token,
  ) async {
    final int attachmentId = attachment.id;
    bool live() => !token.isCancelled && _isHeld(attachmentId);
    _patchUpload(
      attachmentId,
      (PendingAttachment a) => a.copyWith(
        status: PendingAttachmentStatus.uploading,
        uploadProgress: 0,
      ),
    );
    try {
      final AttachmentUploadClient client = ref.read(
        attachmentUploadClientProvider,
      );
      final AttachmentUploadPlan plan = await client
          .requestAttachmentUploadPlan(
            channelId: _channelId,
            attachmentId: attachment.id,
            filename: attachment.filename,
            fileSize: attachment.size,
            contentType: attachment.contentType,
            cancelToken: token,
          );
      if (!live()) {
        return;
      }
      await client.uploadAttachmentPlan(
        UploadAttachmentPlanParams(
          channelId: _channelId,
          file: attachment.file,
          plan: plan,
          cancelToken: token,
          onPlanReady:
              ({
                required String uploadFilename,
                required int fileSize,
                required String contentType,
                String? uploadId,
              }) {
                _patchUpload(
                  attachmentId,
                  (PendingAttachment a) => a.copyWith(
                    uploadFilename: uploadFilename,
                    fileSizePlan: fileSize,
                    contentTypePlan: contentType,
                    multipartUploadId: uploadId,
                  ),
                );
              },
          onProgress: (int uploadedBytes, int totalBytes) {
            final int effectiveTotal = totalBytes > 0
                ? totalBytes
                : attachment.size;
            final double p = effectiveTotal > 0
                ? (uploadedBytes / effectiveTotal).clamp(0.0, 1.0)
                : 0;
            if (!_shouldPatchProgress(_progressPatchedAtMs, attachmentId, p)) {
              return;
            }
            _patchUpload(
              attachmentId,
              (PendingAttachment a) => a.copyWith(
                status: PendingAttachmentStatus.uploading,
                uploadProgress: p,
              ),
            );
          },
        ),
      );
      if (!live()) {
        return;
      }
      _patchUpload(
        attachmentId,
        (PendingAttachment a) => a.copyWith(
          status: PendingAttachmentStatus.sending,
          uploadProgress: 1,
          multipartUploadId: null,
        ),
      );
    } on Object catch (e, st) {
      if (!live()) {
        return;
      }
      talker.warning('[CloudUpload] upload failed: $e\n$st');
      _patchUpload(
        attachmentId,
        (PendingAttachment a) => a.copyWith(
          status: PendingAttachmentStatus.failed,
          uploadProgress: 0,
        ),
      );
    } finally {
      _progressPatchedAtMs.remove(attachmentId);
    }
  }

  bool _shouldPatchProgress<K>(Map<K, int> marks, K key, double progress) {
    final int now = DateTime.now().millisecondsSinceEpoch;
    final int? last = marks[key];
    if (progress < 1 &&
        last != null &&
        now - last < _kProgressPatchIntervalMs) {
      return false;
    }
    marks[key] = now;
    return true;
  }

  bool _inComposer(int attachmentId) =>
      state.items.any((PendingAttachment e) => e.id == attachmentId);

  MessageUploadSession? _sessionHolding(int attachmentId) {
    for (final MessageUploadSession session
        in ref
            .read(messageUploadSessionsProvider(readAccountUserId(ref)))
            .values) {
      if (session.channelId == _channelId &&
          session.attachments.any(
            (PendingAttachment e) => e.id == attachmentId,
          )) {
        return session;
      }
    }
    return null;
  }

  bool _isHeld(int attachmentId) =>
      ref.mounted &&
      (_inComposer(attachmentId) || _sessionHolding(attachmentId) != null);

  void _patchUpload(
    int attachmentId,
    PendingAttachment Function(PendingAttachment) updater,
  ) {
    if (!ref.mounted) {
      return;
    }
    if (_inComposer(attachmentId)) {
      _patchAttachment(attachmentId, updater);
      return;
    }
    final MessageUploadSession? session = _sessionHolding(attachmentId);
    if (session == null) {
      return;
    }
    ref
        .read(messageUploadSessionsProvider(readAccountUserId(ref)).notifier)
        .updateSessionAttachments(
          session.nonce,
          session.attachments
              .map(
                (PendingAttachment e) => e.id == attachmentId ? updater(e) : e,
              )
              .toList(),
          recomputeSendingProgress: true,
        );
  }

  void _fallbackResetSessionUploadsForMultipartSend(String nonce) {
    final MessageUploadSession? session = ref.read(
      messageUploadSessionsProvider(readAccountUserId(ref)),
    )[nonce];
    if (session == null) {
      return;
    }
    ref
        .read(messageUploadSessionsProvider(readAccountUserId(ref)).notifier)
        .updateSessionAttachments(
          nonce,
          session.attachments
              .map(
                (PendingAttachment a) => a.copyWith(
                  status: PendingAttachmentStatus.pending,
                  uploadProgress: 0,
                  uploadFilename: null,
                  multipartUploadId: null,
                  fileSizePlan: null,
                  contentTypePlan: null,
                ),
              )
              .toList(),
          recomputeSendingProgress: true,
        );
  }

  void _patchAttachment(
    int attachmentId,
    PendingAttachment Function(PendingAttachment) updater,
  ) {
    if (!ref.mounted) {
      return;
    }
    state = CloudComposerAttachments(
      state.items
          .map((PendingAttachment e) => e.id == attachmentId ? updater(e) : e)
          .toList(),
    );
  }

  Future<FileUploadValidationResult> applyGallerySelection(
    GallerySelectionChange change,
  ) async {
    final List<PendingAttachment> removed = state.items
        .where(
          (PendingAttachment a) =>
              change.removedAssetIds.contains(a.galleryAssetId),
        )
        .toList();
    for (final PendingAttachment attachment in removed) {
      await removeAttachment(attachment.id);
    }
    return await addFiles(change.added);
  }

  Future<void> removeAttachment(int attachmentId) async {
    PendingAttachment? att;
    for (final PendingAttachment e in state.items) {
      if (e.id == attachmentId) {
        att = e;
        break;
      }
    }
    if (att == null) {
      return;
    }
    state = CloudComposerAttachments(
      state.items.where((PendingAttachment e) => e.id != attachmentId).toList(),
    );
    _discardFiles(<PendingAttachment>[att]);
  }

  void clearAttachments() {
    final List<PendingAttachment> removed = state.items;
    if (removed.isEmpty) {
      return;
    }
    state = CloudComposerAttachments.empty;
    _discardFiles(removed);
  }

  void updateAttachment(
    int attachmentId, {
    required String filename,
    required String? description,
    required int flags,
  }) {
    _patchAttachment(attachmentId, (PendingAttachment a) {
      return a.copyWith(
        filename: filename,
        description: description == null || description.isEmpty
            ? null
            : description,
        flags: flags,
      );
    });
  }

  void reorderAttachments(int oldIndex, int newIndex) {
    if (oldIndex < 0 ||
        oldIndex >= state.items.length ||
        newIndex < 0 ||
        newIndex >= state.items.length) {
      return;
    }
    final List<PendingAttachment> next = List<PendingAttachment>.from(
      state.items,
    );
    final PendingAttachment item = next.removeAt(oldIndex);
    next.insert(newIndex, item);
    state = CloudComposerAttachments(next);
  }

  Future<FileUploadValidationResult> claimVoiceMessage({
    required String nonce,
    required XFile file,
    required int duration,
    required String waveform,
  }) async {
    final int maxFileBytes = ref.read(maxAttachmentFileBytesProvider);
    final FileUploadValidator validator = FileUploadValidator(
      maxAttachments: 1,
      maxFileBytes: maxFileBytes,
      maxMultipartRequestBytes: maxFileBytes,
    );
    final XFile resolved = await _ensureResolvableFile(file);
    final int length = await resolved.length();
    final FileUploadValidationResult validation = await validator
        .validateAddFiles(
          currentCount: 0,
          newFiles: <XFile>[resolved],
          multipartPayloadPreview: const <String, dynamic>{'content': ''},
        );
    if (!validation.isValid) {
      if (_stagedPaths.contains(resolved.path)) {
        _deleteStagedPath(resolved.path);
      }
      return validation;
    }
    if (resolved.path == file.path && file.path.isNotEmpty) {
      _forkOwnedVoicePaths.add(resolved.path);
      _forkOwnedVoicePathByNonce[nonce] = resolved.path;
    }
    ref
        .read(messageUploadSessionsProvider(readAccountUserId(ref)).notifier)
        .createSession(
          nonce: nonce,
          channelId: _channelId,
          attachments: <PendingAttachment>[
            PendingAttachment(
              id: _nextAttachmentId++,
              channelId: _channelId,
              file: resolved,
              filename: resolved.name,
              size: length,
              contentType: 'audio/wav',
              status: PendingAttachmentStatus.pending,
              uploadProgress: 0,
              duration: duration,
              waveform: waveform,
            ),
          ],
        );
    return const FileUploadValidationResult.success();
  }

  // Fork: an edit's files stay in the composer until the edit lands, so they upload from here and a
  // failure leaves them in place (tyne-chat/tyne#293). Throws if one was removed meanwhile.
  Future<PreparedAttachments> prepareComposerFiles(
    List<int> attachmentIds,
  ) async {
    List<PendingAttachment> held() {
      final List<PendingAttachment> files = state.items
          .where((PendingAttachment a) => attachmentIds.contains(a.id))
          .toList();
      if (files.length != attachmentIds.length) {
        throw const MessageUploadSendCancelledException();
      }
      return files;
    }

    if (ref.read(instanceRuntimeConfigProvider).presignedAttachmentUploads) {
      await Future.wait<void>(held().map(_startUpload));
      final bool anyFailed = held().any(
        (PendingAttachment a) => a.status == PendingAttachmentStatus.failed,
      );
      if (!anyFailed) {
        return PreparedAttachments(attachmentMetadata: _mapApi(held()));
      }
      for (final PendingAttachment attachment in held()) {
        _patchAttachment(
          attachment.id,
          (PendingAttachment a) => a.copyWith(
            status: PendingAttachmentStatus.pending,
            uploadProgress: 0,
            uploadFilename: null,
            multipartUploadId: null,
            fileSizePlan: null,
            contentTypePlan: null,
          ),
        );
      }
    }
    final List<PendingAttachment> files = held();
    return PreparedAttachments(
      attachmentMetadata: _mapApi(files),
      attachmentFiles: files.map((PendingAttachment a) => a.file).toList(),
    );
  }

  List<ApiAttachmentMetadata> _mapApi(List<PendingAttachment> list) {
    return List<ApiAttachmentMetadata>.generate(list.length, (int i) {
      final PendingAttachment a = list[i];
      final int flagsOut = a.flags;
      return ApiAttachmentMetadata(
        id: '$i',
        filename: a.filename,
        title: a.filename,
        uploadFilename: a.uploadFilename,
        fileSize: a.fileSizePlan ?? a.size,
        contentType: a.contentTypePlan ?? a.contentType,
        description: a.description,
        flags: flagsOut != 0 ? flagsOut : null,
        duration: a.duration,
        waveform: a.waveform,
      );
    });
  }

  // Fork: shadows imported readAccountUserId(ref) inside instance methods so upload
  // sessions stay scoped to this provider's family accountUserId without touching upstream
  // call sites (tyne-chat/tyne#955).
  String readAccountUserId(Object _) => accountUserId;

  // Fork: exposes notifier mount status so callers can safely skip or fall back
  // if the family upload controller auto-disposed across awaits (tyne-chat/tyne#955).
  bool get forkMounted => ref.mounted;

  // Fork: add files and return only the newly assigned attachment IDs so background
  // share sends can claim or roll back their own uploads without clearing the composer
  // (tyne-chat/tyne#955).
  Future<(FileUploadValidationResult, List<int>)> forkAddFilesReturningIds(
    List<ComposerUploadFile> files, {
    int? forkSessionEpoch,
    List<int>? liveCreatedIdsOut,
  }) async {
    final List<int> createdIds = liveCreatedIdsOut ?? <int>[];
    final FileUploadValidationResult validation = await _forkUpstreamAddFiles(
      files,
      forkCreatedIdsOut: createdIds,
      forkSessionEpoch: forkSessionEpoch,
    );
    return (validation, createdIds);
  }

  // Fork: cancel and discard in-flight pre-uploads matching [attachmentIds] if
  // the owning share session switches before forkClaimAttachmentsByIds runs.
  void forkCancelAttachmentsByIds(Iterable<int> attachmentIds) {
    final Set<int> idSet = attachmentIds.toSet();
    if (idSet.isEmpty) {
      return;
    }
    for (final int id in idSet) {
      _uploads.remove(id)?.token.cancel('Session changed during pre-upload');
    }
    if (!ref.mounted || state.items.isEmpty) {
      return;
    }
    final List<PendingAttachment> toDiscard = <PendingAttachment>[];
    final List<PendingAttachment> remaining = <PendingAttachment>[];
    for (final PendingAttachment item in state.items) {
      if (idSet.contains(item.id)) {
        toDiscard.add(item);
      } else {
        remaining.add(item);
      }
    }
    if (toDiscard.isEmpty) {
      return;
    }
    _discardFiles(toDiscard);
    state = remaining.isEmpty
        ? CloudComposerAttachments.empty
        : CloudComposerAttachments(remaining);
  }

  // Fork: claim only [attachmentIds] into a send session, preserving any other composer
  // attachments currently staged for the same channel (tyne-chat/tyne#955).
  List<PendingAttachment> forkClaimAttachmentsByIds(
    String nonce,
    List<int> attachmentIds,
  ) {
    if (state.items.isEmpty || attachmentIds.isEmpty) {
      return const <PendingAttachment>[];
    }
    final Set<int> idSet = attachmentIds.toSet();
    final List<PendingAttachment> claimed = <PendingAttachment>[];
    final List<PendingAttachment> remaining = <PendingAttachment>[];
    for (final PendingAttachment item in state.items) {
      if (idSet.contains(item.id)) {
        claimed.add(item);
      } else {
        remaining.add(item);
      }
    }
    if (claimed.isEmpty) {
      return const <PendingAttachment>[];
    }
    state = remaining.isEmpty
        ? CloudComposerAttachments.empty
        : CloudComposerAttachments(remaining);
    ref
        .read(messageUploadSessionsProvider(accountUserId).notifier)
        .createSession(
          nonce: nonce,
          channelId: _channelId,
          attachments: claimed,
        );
    return claimed;
  }
}

const int _kProgressPatchIntervalMs = 100;

class _AttachmentUpload {
  _AttachmentUpload(this.token, this.done);

  final CancelToken token;
  final Future<void> done;
}
