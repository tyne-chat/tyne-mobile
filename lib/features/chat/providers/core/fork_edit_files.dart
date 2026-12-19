import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/api/dio_error_message.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/core/providers/instance/runtime_config_provider.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/features/channels/domain/announcement_follow.dart';
import 'package:fluxer_app/features/chat/data/prepared_attachments.dart';
import 'package:fluxer_app/features/chat/domain/api_attachment_metadata.dart';
import 'package:fluxer_app/features/chat/domain/cloud_composer_attachments.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/domain/message_upload_send_cancelled_exception.dart';
import 'package:fluxer_app/features/chat/domain/pending_attachment.dart';
import 'package:fluxer_app/features/chat/presentation/sheets/publish_message_sheets.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_providers.dart';
import 'package:fluxer_app/features/chat/providers/core/fork_delivered_edit.dart';
import 'package:fluxer_app/features/chat/providers/core/fork_message_persona.dart';
import 'package:fluxer_app/features/chat/providers/core/view_model_context.dart';
import 'package:fluxer_app/features/chat/providers/core/view_state.dart';
import 'package:fluxer_app/features/chat/providers/upload/cloud_upload_controller.dart';
import 'package:fluxer_app/features/chat/services/upload_keep_alive.dart';
import 'package:fluxer_app/features/profile/domain/persona.dart';
import 'package:fluxer_app/features/profile/domain/persona_matcher.dart';
import 'package:fluxer_app/features/profile/providers/persona_providers.dart';
import 'package:fluxer_app/l10n/app_locale_provider.dart';
import 'package:fluxer_app/shared/utils/api_error_presentation.dart';

/// Adds the composer's files to the message being edited (tyne-chat/tyne#293). Phones edit in the
/// composer, so an edit's files are the composer's. The rules are the web app's
/// (`InlineEditUploads.ts`): the edit stays open until the files land, so a failure loses neither
/// the text nor the files and Send can try again. Send does nothing while a save runs, or a newer
/// text edit could land first and be overwritten. Text typed or files added meanwhile stay for the
/// next Send. Removing or changing a file being saved stops the save, and so does closing the edit.
class ForkEditFileSaves {
  ForkEditFileSaves(this._ctx);

  final ViewModelContext _ctx;

  // Edits whose files are landing, by message id.
  final Map<String, CancelToken> _saves = <String, CancelToken>{};
  final UploadKeepAlive _uploadKeepAlive = UploadKeepAlive();

  ChatViewState get state => _ctx.state;

  set state(ChatViewState value) => _ctx.state = value;

  Ref get ref => _ctx.ref;

  bool isSaving(String messageId) => _saves.containsKey(messageId);

  /// The files an edit takes: the composer's. An inline edit is not made in the composer, so it
  /// takes none of its files.
  List<PendingAttachment> filesFor(Message editing, {required bool inline}) =>
      inline
      ? const <PendingAttachment>[]
      : ref
            .read(
              cloudUploadControllerProvider(
                readAccountUserId(ref),
                editing.channelId,
              ),
            )
            .items;

  Future<void> save({
    required Message editing,
    required List<PendingAttachment> files,
    required String editedContent,
    required EditMatchResult editMatch,
  }) async {
    final String channelId = editing.channelId;
    final String messageId = editing.id;
    final String textAtSave = state.messageText;
    final Persona? persona = editMatch.persona;
    if (editMatch.shouldUpdatePersona && persona != null) {
      unawaited(
        ref.read(activePersonaProvider.notifier).recordUsage(persona.id),
      );
    }
    final CancelToken stop = CancelToken();
    _saves[messageId] = stop;
    final CloudUploadController uploads = ref.read(
      cloudUploadControllerProvider(readAccountUserId(ref), channelId).notifier,
    );
    final ProviderSubscription<CloudComposerAttachments> composerFiles = ref
        .listen(
          cloudUploadControllerProvider(readAccountUserId(ref), channelId),
          (CloudComposerAttachments? _, CloudComposerAttachments next) {
            if (files.any(
              (PendingAttachment f) => _fileChangedOrGone(f, next),
            )) {
              stop.cancel();
            }
          },
        );
    _uploadKeepAlive.begin(
      notificationTitle: ref
          .read(appLocalizationsProvider)
          .chatUploadingAttachmentsSummary(files.length),
    );
    try {
      final PreparedAttachments prepared = await uploads.prepareComposerFiles(
        files.map((PendingAttachment f) => f.id).toList(),
      );
      if (stop.isCancelled) {
        return;
      }
      // Files already in storage make this a quick request that cannot be recalled, and stopping it
      // halfway would leave them in the composer to be added twice. Files sent with it can still stop.
      if (prepared.attachmentFiles == null) {
        composerFiles.close();
      }
      // Read now because an upload can be slow, and another device can change them meanwhile.
      final Message latest =
          state.messages.where((Message m) => m.id == messageId).firstOrNull ??
          editing;
      final Message saved = await ref
          .read(messageRepositoryProvider)
          .editMessageWithFiles(
            channelId: channelId,
            messageId: messageId,
            content: editedContent,
            keptAttachmentIds: latest.attachments
                .map((Attachment a) => a.id)
                .toList(),
            attachmentMetadata:
                prepared.attachmentMetadata ?? const <ApiAttachmentMetadata>[],
            attachmentFiles: prepared.attachmentFiles,
            personaData: persona == null
                ? null
                : forkPersonaPayload(ref, persona),
            updatePersona: editMatch.shouldUpdatePersona,
            cancelToken: stop,
          );
      for (final PendingAttachment file in files) {
        await uploads.removeAttachment(file.id);
      }
      if (state.channelId == channelId) {
        // The gateway's copy of this edit keeps its updates (tyne-chat/tyne#1286).
        final Message kept = forkDeliveredEditToKeep(state.messages, saved);
        state = state.copyWith(
          write: (
            messages: _ctx.replaceById(state.messages, kept) ?? state.messages,
            origin: MessagesOrigin.localMutation,
          ),
          errorMessage: null,
        );
      }
      final Message? open = state.editingMessage;
      if (open == null || open.id != messageId) {
        return;
      }
      final bool composerUnchanged =
          state.messageText == textAtSave &&
          ref
              .read(
                cloudUploadControllerProvider(
                  readAccountUserId(ref),
                  channelId,
                ),
              )
              .items
              .isEmpty;
      if (composerUnchanged) {
        await _ctx.drafts.endEditRestoringDraft(open);
      } else {
        state = state.copyWith(editingMessage: saved);
      }
    } on MessageUploadSendCancelledException {
      debugPrint('[ChatViewModel] Edit stopped: a file was removed');
    } on Exception catch (error) {
      if (!stop.isCancelled) {
        debugPrint('[ChatViewModel] Failed to add files to a message: $error');
        _showEditFailure(error);
      }
    } finally {
      composerFiles.close();
      _saves.remove(messageId);
      _uploadKeepAlive.end();
    }
  }

  bool _fileChangedOrGone(
    PendingAttachment saving,
    CloudComposerAttachments composer,
  ) {
    final PendingAttachment? now = composer.items
        .where((PendingAttachment a) => a.id == saving.id)
        .firstOrNull;
    return now == null ||
        now.filename != saving.filename ||
        now.description != saving.description ||
        now.flags != saving.flags;
  }

  /// Closing an edit stops its save, whichever way it closed. Opening another edit does not: that
  /// person still expects this one to land.
  void stopSavesOfClosedEdits() {
    if (_saves.isEmpty || state.editingMessage != null) {
      return;
    }
    for (final CancelToken stop in _saves.values) {
      stop.cancel();
    }
  }

  /// ChatViewModel rebuilt: every save stops (tyne-chat/tyne#946).
  void stopAll() {
    for (final CancelToken stop in _saves.values) {
      stop.cancel();
    }
    _saves.clear();
  }

  void _showEditFailure(Exception error) {
    if (error is DioException &&
        apiErrorCodeFromDioException(error) ==
            kPublishedMessageEditRateLimited) {
      final BuildContext? sheetContext = rootNavigatorKey.currentContext;
      if (sheetContext != null && sheetContext.mounted) {
        unawaited(
          showPublishedEditLimitSheet(
            sheetContext,
            retryAfterMs: retryAfterMsFromDioException(error),
          ),
        );
      }
      return;
    }
    unawaited(
      showApiErrorFromRoot(
        ApiErrorAction.editMessage,
        error,
        details: ApiErrorDetails(
          selfHosted: ref.read(instanceRuntimeConfigProvider).selfHosted,
        ),
      ),
    );
  }
}
