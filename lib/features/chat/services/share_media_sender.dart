import 'dart:async';

import 'package:cross_file/cross_file.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/talker.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_providers.dart';
import 'package:fluxer_app/features/chat/providers/slowmode/immunity_provider.dart';
import 'package:fluxer_app/features/chat/providers/slowmode/slowmode_tracker.dart';
import 'package:fluxer_app/features/chat/providers/upload/cloud_upload_controller.dart';
import 'package:fluxer_app/features/chat/utils/composer/slowmode_utils.dart';
import 'package:fluxer_app/features/chat/utils/composer/upload_file.dart';
import 'package:fluxer_app/features/chat/utils/messages/client_nonce.dart';

// Fork imports.
// ignore: directives_ordering // Fork: keep fork imports below upstream imports.
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart' show BuildContext;
import 'package:fluxer_app/core/api/fluxer_client_provider.dart';
import 'package:fluxer_app/core/api/fork_session_request_guard.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/features/chat/domain/pending_attachment.dart';
import 'package:fluxer_app/shared/utils/fork_file_not_sent.dart';

class ShareMediaSender {
  // Fork: ShareMediaSheet can unmount mid-send; bind container, user, and session epoch without modifying private signatures (tyne-chat/tyne#955).
  ShareMediaSender({required this.ref})
    : _forkContainer = ref.container,
      _forkInitiatingUserId = accountUserIdOrNull(ref.container),
      _forkInitiatingSessionEpoch = ref.container.read(
        forkAuthSessionEpochProvider,
      ),
      _forkSheet = ref.context;

  final WidgetRef ref;
  final ProviderContainer _forkContainer;
  final String? _forkInitiatingUserId;
  final int _forkInitiatingSessionEpoch;
  CancelToken? _forkActiveSendCancelToken;
  void Function()? _forkCancelActiveUpload;
  final BuildContext _forkSheet;
  bool _forkToldFileNotSent = false;

  Future<int> send({
    required List<String> channelIds,
    required List<XFile> files,
    String? message,
  }) async {
    if (channelIds.isEmpty || !_forkIsSessionValid()) {
      return 0;
    }

    void cancelIfSessionInvalid() {
      if (!_forkIsSessionValid()) {
        _forkActiveSendCancelToken?.cancel(
          'Session changed while sending shared media',
        );
        _forkCancelActiveUpload?.call();
      }
    }

    final ProviderSubscription<String?> userSubscription = _forkContainer
        .listen(
          currentUserIdProvider,
          (String? _, String? _) => cancelIfSessionInvalid(),
        );
    final ProviderSubscription<int> epochSubscription = _forkContainer.listen(
      forkAuthSessionEpochProvider,
      (int? _, int? _) => cancelIfSessionInvalid(),
    );
    final ProviderSubscription<String?> tokenSubscription = _forkContainer
        .listen(
          fluxerAuthTokenProvider,
          (String? _, String? _) => cancelIfSessionInvalid(),
        );
    try {
      final String outgoingText = (message ?? '').trim();
      if (files.isEmpty) {
        return await _sendTextOnly(
          channelIds: channelIds,
          outgoingText: outgoingText,
        );
      }

      final List<ComposerUploadFile> uploadFiles = composerUploadFiles(files);
      int successCount = 0;

      for (final String channelId in channelIds) {
        if (!_forkIsSessionValid()) {
          break;
        }
        if (!await _canSendToChannel(channelId)) {
          continue;
        }
        if (!_forkIsSessionValid()) {
          break;
        }
        if (await _sendToChannel(
          channelId: channelId,
          uploadFiles: uploadFiles,
          outgoingText: outgoingText,
        )) {
          successCount++;
        }
      }

      return successCount;
    } finally {
      _forkActiveSendCancelToken = null;
      _forkCancelActiveUpload = null;
      userSubscription.close();
      epochSubscription.close();
      tokenSubscription.close();
    }
  }

  Future<int> _sendTextOnly({
    required List<String> channelIds,
    required String outgoingText,
  }) async {
    if (outgoingText.isEmpty) {
      return 0;
    }

    int successCount = 0;
    for (final String channelId in channelIds) {
      if (!_forkIsSessionValid()) {
        break;
      }
      if (!await _canSendToChannel(channelId)) {
        continue;
      }
      if (!_forkIsSessionValid()) {
        break;
      }
      final CancelToken cancelToken = CancelToken();
      _forkActiveSendCancelToken = cancelToken;
      if (!_forkIsSessionValid()) {
        cancelToken.cancel('Session changed before message dispatch');
        _forkActiveSendCancelToken = null;
        break;
      }
      final DateTime sendStartedAt = DateTime.now();
      try {
        final Message sent = await _forkContainer
            .read(messageRepositoryProvider)
            .sendMessage(
              channelId: channelId,
              content: outgoingText,
              clientNonce: clientNonceGenerator.next(),
              cancelToken: cancelToken,
            );
        successCount++;
        if (!_forkIsSessionValid()) {
          break;
        }
        await _recordSendIfNeeded(channelId, sent.timestamp, sendStartedAt);
      } on Object catch (error, stackTrace) {
        if (!_forkIsSessionValid()) {
          break;
        }
        _handleSendError(channelId, error, stackTrace);
      } finally {
        if (identical(_forkActiveSendCancelToken, cancelToken)) {
          _forkActiveSendCancelToken = null;
        }
      }
    }
    return successCount;
  }

  Future<bool> _canSendToChannel(String channelId) async {
    if (await _forkContainer.read(isSlowmodeImmuneProvider(channelId).future)) {
      return true;
    }
    final row = await _forkContainer
        .read(fluxerDatabaseProvider)
        .channelDao
        .getChannelById(channelId);
    final int rateLimit = row?.rateLimitPerUser ?? 0;
    if (rateLimit <= 0) {
      return true;
    }
    return !isSlowmodeCoolingDown(
      tracker: _forkContainer.read(slowmodeTrackerProvider.notifier),
      channelId: channelId,
      rateLimitPerUser: rateLimit,
    );
  }

  Future<void> _recordSendIfNeeded(
    String channelId,
    DateTime serverSentAt,
    DateTime sendStartedAt,
  ) async {
    if (await _forkContainer.read(isSlowmodeImmuneProvider(channelId).future)) {
      return;
    }
    _forkContainer
        .read(slowmodeTrackerProvider.notifier)
        .updateSendTimestamp(
          channelId,
          serverSentAt.isAfter(sendStartedAt) ? serverSentAt : sendStartedAt,
        );
  }

  void _handleSendError(String channelId, Object error, StackTrace stackTrace) {
    // Fork: says which file was refused, once for all destinations.
    _forkToldFileNotSent =
        _forkToldFileNotSent || forkTellFileNotSent(error, sheet: _forkSheet);
    applySlowmodeRateLimitError(
      tracker: _forkContainer.read(slowmodeTrackerProvider.notifier),
      channelId: channelId,
      error: error,
    );
    talker.error(
      '[ShareMediaSender] Failed to send to channel $channelId',
      error,
      stackTrace,
    );
  }

  Future<bool> _sendToChannel({
    required String channelId,
    required List<ComposerUploadFile> uploadFiles,
    required String outgoingText,
  }) async {
    final String? initiatingUserId = _forkInitiatingUserId;
    if (initiatingUserId == null ||
        initiatingUserId.isEmpty ||
        !_forkIsSessionValid()) {
      return false;
    }
    final CloudUploadController uploadNotifier = _forkContainer.read(
      cloudUploadControllerProvider(initiatingUserId, channelId).notifier,
    );
    String? clientNonce;
    CancelToken? cancelToken;
    bool pendingNonceCancelled = false;
    final List<int> liveAddedIds = <int>[];

    void cancelPendingNonceOnce(String nonce) {
      if (pendingNonceCancelled) {
        return;
      }
      pendingNonceCancelled = true;
      uploadNotifier.cancelMessageUpload(nonce);
    }

    try {
      _forkCancelActiveUpload = () =>
          uploadNotifier.forkCancelAttachmentsByIds(liveAddedIds);
      final (validation, addedIds) = await uploadNotifier
          .forkAddFilesReturningIds(
            uploadFiles,
            forkSessionEpoch: _forkInitiatingSessionEpoch,
            liveCreatedIdsOut: liveAddedIds,
          );
      if (!validation.isValid || addedIds.isEmpty) {
        return false;
      }
      if (!_forkIsSessionValid()) {
        uploadNotifier.forkCancelAttachmentsByIds(addedIds);
        return false;
      }

      final String pendingNonce = clientNonceGenerator.next();
      final List<PendingAttachment> claimed = uploadNotifier
          .forkClaimAttachmentsByIds(pendingNonce, addedIds);
      if (claimed.isEmpty) {
        return false;
      }
      clientNonce = pendingNonce;
      _forkCancelActiveUpload = () => cancelPendingNonceOnce(pendingNonce);
      if (!_forkIsSessionValid()) {
        cancelPendingNonceOnce(pendingNonce);
        return false;
      }

      final prepared = await uploadNotifier.prepareSessionForSend(
        nonce: clientNonce,
        favoritePayload: false,
        forkSessionEpoch: _forkInitiatingSessionEpoch,
      );
      if (!_forkIsSessionValid()) {
        cancelPendingNonceOnce(pendingNonce);
        return false;
      }

      cancelToken = CancelToken();
      _forkActiveSendCancelToken = cancelToken;
      if (!_forkIsSessionValid()) {
        cancelToken.cancel(
          'Session changed before attachment message dispatch',
        );
        cancelPendingNonceOnce(pendingNonce);
        return false;
      }

      final DateTime sendStartedAt = DateTime.now();
      final Message sent = await _forkContainer
          .read(messageRepositoryProvider)
          .sendMessage(
            channelId: channelId,
            content: outgoingText,
            clientNonce: clientNonce,
            attachmentMetadata: prepared.attachmentMetadata,
            attachmentFiles: prepared.attachmentFiles,
            cancelToken: cancelToken,
          );

      uploadNotifier.removeMessageUpload(clientNonce);
      if (_forkIsSessionValid()) {
        await _recordSendIfNeeded(channelId, sent.timestamp, sendStartedAt);
      }
      return true;
    } on Object catch (error, stackTrace) {
      if (clientNonce != null) {
        try {
          cancelPendingNonceOnce(clientNonce);
        } on Object catch (cleanupError) {
          if (cleanupError is! StateError) {
            rethrow;
          }
        }
      }
      if (_forkIsSessionValid()) {
        _handleSendError(channelId, error, stackTrace);
      }
      return false;
    } finally {
      _forkCancelActiveUpload = null;
      if (cancelToken != null &&
          identical(_forkActiveSendCancelToken, cancelToken)) {
        _forkActiveSendCancelToken = null;
      }
    }
  }

  // Fork: fail closed if the active authenticated account/epoch changed or container disposed.
  bool _forkIsSessionValid() {
    try {
      return accountUserIdOrNull(_forkContainer) == _forkInitiatingUserId &&
          _forkContainer.read(forkAuthSessionEpochProvider) ==
              _forkInitiatingSessionEpoch;
    } on Object catch (error) {
      if (error is! StateError) {
        rethrow;
      }
      return false;
    }
  }
}
