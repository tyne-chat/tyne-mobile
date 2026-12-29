import 'dart:async';
import 'dart:collection';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:fluxer_app/core/api/dio_error_message.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/providers/instance/runtime_config_provider.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/core/talker.dart';
import 'package:fluxer_app/features/channels/domain/announcement_follow.dart';
import 'package:fluxer_app/features/chat/domain/inline_message_edit.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/domain/message_attachment_update.dart';
import 'package:fluxer_app/features/chat/presentation/sheets/publish_message_sheets.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_providers.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/providers/core/local_mutations.dart';
import 'package:fluxer_app/features/chat/providers/core/view_model_context.dart';
import 'package:fluxer_app/features/chat/providers/core/view_state.dart';
import 'package:fluxer_app/features/chat/providers/messages/inline_message_edit_provider.dart';
import 'package:fluxer_app/features/chat/providers/messages/length_limits_provider.dart';
import 'package:fluxer_app/features/chat/providers/pickers/sent_expression_usage_provider.dart';
import 'package:fluxer_app/features/chat/utils/composer/composer_command.dart';
import 'package:fluxer_app/features/chat/utils/messages/message_page_sync.dart';
import 'package:fluxer_app/features/settings/providers/preferences/interface_extras_preferences_provider.dart';
import 'package:fluxer_app/features/ui/ui.dart';
import 'package:fluxer_app/l10n/app_locale_provider.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/shared/utils/api_error_presentation.dart';
import 'package:fluxer_markdown/fluxer_markdown.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

// Fork imports.
// ignore: directives_ordering
import 'package:fluxer_app/features/chat/data/message_repository.dart';
import 'package:fluxer_app/features/chat/data/persona_sent_emoji_usage.dart';
import 'package:fluxer_app/features/chat/domain/pending_attachment.dart';
import 'package:fluxer_app/features/chat/providers/core/fork_edit_files.dart';
import 'package:fluxer_app/features/chat/providers/core/fork_message_persona.dart';
import 'package:fluxer_app/features/chat/providers/core/fork_reaction_persona.dart';
import 'package:fluxer_app/features/chat/utils/composer/fork_edit_sendable.dart';
import 'package:fluxer_app/features/chat/utils/messages/fork_message_place.dart';
import 'package:fluxer_app/features/chat/utils/reactions/own_reactions.dart';
import 'package:fluxer_app/features/profile/domain/persona.dart';
import 'package:fluxer_app/features/profile/domain/persona_matcher.dart';
import 'package:fluxer_app/features/profile/providers/multi_persona_reactions_provider.dart';
import 'package:fluxer_app/features/profile/providers/persona_providers.dart';

class MessageEdits {
  MessageEdits(this._ctx);

  final ViewModelContext _ctx;

  ChatViewState get state => _ctx.state;

  set state(ChatViewState value) => _ctx.state = value;

  Ref get ref => _ctx.ref;

  Message? endingEdit;

  final Map<String, Future<void>> _pendingDeleteFutures =
      <String, Future<void>>{};

  final Map<String, List<_AttachmentOp>> _attachmentOpQueues =
      <String, List<_AttachmentOp>>{};

  final Map<String, Message> _confirmedAttachmentRows = <String, Message>{};

  // Fork: edits whose files are landing (tyne-chat/tyne#293).
  late final ForkEditFileSaves forkEditFiles = ForkEditFileSaves(_ctx);

  void deleteFailedMessage(String messageId) {
    final int messageIndex = state.messages.indexWhere(
      (m) => m.id == messageId,
    );
    if (messageIndex == -1 || !state.messages[messageIndex].hasFailed) {
      return;
    }
    _ctx.outbox.discardLocalSend(state.messages[messageIndex]);
  }

  Future<void> deleteMessage(String messageId) async {
    if (state.channelId.isEmpty) {
      return;
    }
    final pending = _pendingDeleteFutures[messageId];
    if (pending != null) {
      return await pending;
    }
    final String channelId = state.channelId;
    final int messageIndex = state.messages.indexWhere(
      (Message message) => message.id == messageId,
    );
    final Message? deletedSnapshot = messageIndex == -1
        ? null
        : state.messages[messageIndex];
    final bool clearReply = state.replyingTo?.id == messageId;
    final bool clearEdit = state.editingMessage?.id == messageId;
    final List<Message>? optimisticallyRemoved = _ctx.removeIds(
      state.messages,
      {messageId},
    );
    if (optimisticallyRemoved != null) {
      state = state.copyWith(
        write: (
          messages: optimisticallyRemoved,
          origin: MessagesOrigin.localMutation,
        ),
        replyingTo: clearReply ? null : state.replyingTo,
        replyMentioning: !clearReply && state.replyMentioning,
        editingMessage: clearEdit ? null : state.editingMessage,
        messageText: clearEdit ? '' : state.messageText,
      );
      if (clearReply || clearEdit) {
        unawaited(_ctx.drafts.flushComposerDraftSave());
      }
    }
    final int mutationOrdinal = _ctx.mutations.recordLocalMutation(
      messageId,
      LocalMutationKind.deleteMessage,
    );
    // Fork: to tell what the server has said since (tyne-chat/tyne#1440).
    final int forkAsked = ref
        .read(fluxerDatabaseProvider)
        .messageDao
        .forkNews
        .mark();
    final Future<void> deleteFuture = () async {
      try {
        await ref
            .read(messageRepositoryProvider)
            .deleteMessage(channelId: channelId, messageId: messageId);
        _ctx.mutations.acknowledgeLocalMutation(messageId, mutationOrdinal);
      } on Exception catch (e) {
        debugPrint('[ChatViewModel] Failed to delete message: $e');
        if (_ctx.sender.isAlreadyDeleted(e)) {
          _ctx.mutations.acknowledgeLocalMutation(messageId, mutationOrdinal);
          return;
        }
        _ctx.mutations.withdrawLocalMutation(messageId, mutationOrdinal);
        if (state.channelId != channelId) {
          // Fork: the window that was put away lacks the message (tyne-chat/tyne#1440).
          _ctx.parked.dropParkedWindow(channelId);
          return;
        }
        if (deletedSnapshot != null) {
          _forkPutBack(deletedSnapshot, asked: forkAsked);
        }
        unawaited(showApiErrorFromRoot(ApiErrorAction.deleteMessage, e));
      } finally {
        unawaited(_pendingDeleteFutures.remove(messageId));
      }
    }();
    _pendingDeleteFutures[messageId] = deleteFuture;
    return await deleteFuture;
  }

  Future<void> deleteMessageAttachment({
    required String messageId,
    required String attachmentId,
  }) => _enqueueAttachmentOp(
    messageId,
    _AttachmentOp(
      kind: LocalMutationKind.removeAttachment,
      attachmentId: attachmentId,
    ),
  );

  Future<void> editAttachmentAltText({
    required String messageId,
    required String attachmentId,
    required String? description,
  }) => _enqueueAttachmentOp(
    messageId,
    _AttachmentOp(
      kind: LocalMutationKind.setAttachmentAlt,
      attachmentId: attachmentId,
      description: description,
    ),
  );

  Future<void> _enqueueAttachmentOp(String messageId, _AttachmentOp op) {
    if (state.channelId.isEmpty) {
      return Future<void>.value();
    }
    final int messageIndex = state.messages.indexWhere(
      (Message message) => message.id == messageId,
    );
    if (messageIndex == -1) {
      return Future<void>.value();
    }
    final Message message = state.messages[messageIndex];
    if (!message.attachments.any((Attachment a) => a.id == op.attachmentId)) {
      return Future<void>.value();
    }
    final String channelId = state.channelId;
    op.overlayOrdinal = _ctx.mutations.recordLocalMutation(
      messageId,
      op.kind,
      attachmentId: op.attachmentId,
      description: op.description,
    );
    final List<_AttachmentOp> queue = _attachmentOpQueues.putIfAbsent(
      messageId,
      () {
        _confirmedAttachmentRows[messageId] = message;
        return <_AttachmentOp>[];
      },
    )..add(op);
    _rederiveAttachmentRow(messageId);
    if (queue.length == 1) {
      unawaited(_runAttachmentOpQueue(messageId, channelId));
    }
    return op.done.future;
  }

  Future<void> _runAttachmentOpQueue(String messageId, String channelId) async {
    while (true) {
      final List<_AttachmentOp>? queue = _attachmentOpQueues[messageId];
      final Message? confirmed = _confirmedAttachmentRows[messageId];
      if (queue == null || queue.isEmpty || confirmed == null) {
        break;
      }
      final _AttachmentOp op = queue.first;
      try {
        switch (op.kind) {
          case LocalMutationKind.removeAttachment:
            await ref
                .read(messageRepositoryProvider)
                .deleteAttachment(
                  channelId: channelId,
                  messageId: messageId,
                  attachmentId: op.attachmentId,
                );
            // Fork: the account changed meanwhile (tyne-chat/tyne#1119).
            if (!_forkAttachmentQueueLive(messageId, queue)) {
              return;
            }
            _confirmedAttachmentRows[messageId] = _applyAttachmentOp(
              confirmed,
              op,
            );
          case LocalMutationKind.setAttachmentAlt:
            final Message intended = _applyAttachmentOp(confirmed, op);
            final Message acked = await ref
                .read(messageRepositoryProvider)
                .editMessageAttachments(
                  channelId: channelId,
                  messageId: messageId,
                  attachmentUpdates: <MessageAttachmentUpdate>[
                    for (final Attachment a in intended.attachments)
                      if (a.id == op.attachmentId)
                        MessageAttachmentUpdate.withDescription(
                          id: a.id,
                          description: a.description,
                        )
                      else
                        MessageAttachmentUpdate(id: a.id),
                  ],
                );
            // Fork: the account changed meanwhile (tyne-chat/tyne#1119).
            if (!_forkAttachmentQueueLive(messageId, queue)) {
              return;
            }
            _confirmedAttachmentRows[messageId] = acked;
          case LocalMutationKind.deleteMessage:
          case LocalMutationKind.editContent:
            break;
        }
        _ctx.mutations.acknowledgeLocalMutation(messageId, op.overlayOrdinal);
      } on Exception catch (e) {
        // Fork: the account changed meanwhile (tyne-chat/tyne#1119).
        if (!_forkAttachmentQueueLive(messageId, queue)) {
          return;
        }
        debugPrint('[ChatViewModel] Attachment mutation failed: $e');
        _ctx.mutations.withdrawLocalMutation(messageId, op.overlayOrdinal);
        if (state.channelId == channelId) {
          unawaited(
            showApiErrorFromRoot(
              op.kind == LocalMutationKind.removeAttachment
                  ? ApiErrorAction.deleteAttachment
                  : ApiErrorAction.updateAltText,
              e,
            ),
          );
        }
      }
      queue.removeAt(0);
      _rederiveAttachmentRow(messageId);
      if (queue.isEmpty) {
        _attachmentOpQueues.remove(messageId);
        _confirmedAttachmentRows.remove(messageId);
      }
      op.done.complete();
    }
  }

  Message _applyAttachmentOp(Message row, _AttachmentOp op) {
    switch (op.kind) {
      case LocalMutationKind.removeAttachment:
        return row.copyWith(
          attachments: row.attachments
              .where((Attachment a) => a.id != op.attachmentId)
              .toList(),
        );
      case LocalMutationKind.setAttachmentAlt:
        return row.copyWith(
          attachments: <Attachment>[
            for (final Attachment a in row.attachments)
              if (a.id == op.attachmentId)
                a.copyWithDescription(op.description)
              else
                a,
          ],
        );
      case LocalMutationKind.deleteMessage:
      case LocalMutationKind.editContent:
        return row;
    }
  }

  void _rederiveAttachmentRow(String messageId) {
    final Message? confirmed = _confirmedAttachmentRows[messageId];
    if (confirmed == null) {
      return;
    }
    final int index = state.messages.indexWhere(
      (Message m) => m.id == messageId,
    );
    if (index == -1) {
      return;
    }
    Message derived = confirmed;
    for (final _AttachmentOp op
        in _attachmentOpQueues[messageId] ?? const <_AttachmentOp>[]) {
      derived = _applyAttachmentOp(derived, op);
    }
    final List<Message> next = List<Message>.from(state.messages);
    next[index] = next[index].copyWith(attachments: derived.attachments);
    state = state.copyWith(
      write: (messages: next, origin: MessagesOrigin.localMutation),
    );
  }

  String? get currentEditMessageId =>
      ref.read(inlineMessageEditProvider)[state.channelId]?.messageId ??
      state.editingMessage?.id;

  bool get isInlineEditActive =>
      ref.read(inlineMessageEditProvider)[state.channelId] != null;

  void startEdit(Message message) {
    if (readInlineMessageEditEnabled(ref)) {
      final Message? composerEdit = state.editingMessage;
      if (composerEdit != null) {
        unawaited(_ctx.drafts.endEditRestoringDraft(composerEdit));
      }
      ref.read(inlineMessageEditProvider.notifier).start(message);
      return;
    }
    endingEdit = null;
    unawaited(_ctx.drafts.flushComposerDraftSave());
    _ctx.navigation.userComposerModeMessageId = message.id;
    state = state.copyWith(
      editingMessage: message,
      replyingTo: null,
      replyMentioning: false,
      messageText: message.content,
    );
  }

  void cancelEdit() {
    final Message? editing = state.editingMessage;
    if (editing != null) {
      unawaited(_ctx.drafts.endEditRestoringDraft(editing));
    }
  }

  void cancelInlineEdit() {
    final InlineMessageEdit? active = ref.read(
      inlineMessageEditProvider,
    )[state.channelId];
    if (active == null) {
      return;
    }
    ref
        .read(inlineMessageEditProvider.notifier)
        .end(active.channelId, active.messageId);
  }

  Future<void> saveEditedMessage({String? text}) async {
    final Message? editingMessage = state.editingMessage;
    if (editingMessage == null || identical(editingMessage, endingEdit)) {
      return;
    }
    await _commitMessageEdit(
      editingMessage: editingMessage,
      text: text ?? state.messageText,
      inline: false,
    );
  }

  Future<void> saveInlineEdit({
    required Message message,
    required String text,
  }) async {
    if (!ref
        .read(inlineMessageEditProvider.notifier)
        .isEditing(message.channelId, message.id)) {
      return;
    }
    await _commitMessageEdit(editingMessage: message, text: text, inline: true);
  }

  Future<bool> _endEdit(Message editing, {required bool inline}) {
    if (!inline) {
      return _ctx.drafts.endEditRestoringDraft(editing);
    }
    ref
        .read(inlineMessageEditProvider.notifier)
        .end(editing.channelId, editing.id);
    return Future<bool>.value(true);
  }

  Future<void> _commitMessageEdit({
    required Message editingMessage,
    required String text,
    required bool inline,
  }) async {
    // Fork: files in the composer go with the edit, and Send waits for them (tyne-chat/tyne#293).
    if (forkEditFiles.isSaving(editingMessage.id)) {
      return;
    }
    final List<PendingAttachment> editFiles = forkEditFiles.filesFor(
      editingMessage,
      inline: inline,
    );
    final String rawText = text.trim();
    final List<Persona> personas =
        ref.read(myPersonasProvider).asData?.value ?? const [];

    final EditMatchResult editMatch = matchEditMessage(
      content: rawText,
      personas: personas,
      currentPersonaId: editingMessage.personaId,
      hasAttachments:
          editingMessage.attachments.isNotEmpty ||
          editingMessage.hasStickers ||
          editFiles.isNotEmpty,
      originalContent: editingMessage.content,
    );

    final String sanitized = _ctx.sender.maybeSanitizeOutgoing(
      editMatch.finalContent.trim(),
    );
    final String editedContent = hasVisibleContent(sanitized)
        ? sanitized
        : (editingMessage.attachments.isNotEmpty || editingMessage.hasStickers
              ? ''
              : '');
    final bool keepAttachmentsOnly =
        editedContent.isEmpty &&
        editingMessage.content.isNotEmpty &&
        editingMessage.attachments.isNotEmpty &&
        ref.read(
          interfaceExtrasPreferencesProvider,
        )[InterfaceExtraFlag.keepAttachmentsOnEmptyEdit];

    final bool personaChanged =
        (editMatch.isRootAccount && editingMessage.personaId != null) ||
        (editMatch.persona != null &&
            editMatch.persona!.id != editingMessage.personaId);
    final bool contentChanged = editedContent != editingMessage.content;
    final bool clearsContent =
        editedContent.isEmpty &&
        contentChanged &&
        !keepAttachmentsOnly &&
        !forkStickersKeepEmptyEdit(
          editing: editingMessage,
          editedContent: editedContent,
          keepAttachments: ref.read(
            interfaceExtrasPreferencesProvider,
          )[InterfaceExtraFlag.keepAttachmentsOnEmptyEdit],
        ) &&
        editFiles.isEmpty;

    if ((!contentChanged && !personaChanged && editFiles.isEmpty) ||
        clearsContent) {
      talker.debug(
        '[ChatViewModel] edit save noop messageId=${editingMessage.id}',
      );
      final FluxerLocalizations l10n = ref.read(appLocalizationsProvider);
      ref
          .read(toastProvider.notifier)
          .show(
            FluxerToast(
              message: l10n.chatEditNoChanges,
              variant: FluxerToastVariant.warning,
            ),
          );
      await _endEdit(editingMessage, inline: inline);
      return;
    }

    if (editedContent.isEmpty &&
        !editingMessage.attachments.isNotEmpty &&
        !editingMessage.hasStickers &&
        editFiles.isEmpty) {
      return;
    }

    final int maxMessageLength = ref.read(maxMessageLengthProvider);
    if (editedContent.length > maxMessageLength) {
      return;
    }
    if (editingMessage.isCrossposted) {
      final BuildContext? sheetContext = ref
          .read(shellNavigatorKeysProvider)
          .root
          .currentContext;
      if (sheetContext == null || !sheetContext.mounted) {
        return;
      }
      final bool confirmed = await confirmPublishedMessageEdit(sheetContext);
      if (!confirmed) {
        return;
      }
    }
    if (editFiles.isNotEmpty) {
      await forkEditFiles.save(
        editing: editingMessage,
        files: editFiles,
        editedContent: editedContent,
        editMatch: editMatch,
      );
      return;
    }
    final String channelId = editingMessage.channelId;
    final String messageId = editingMessage.id;
    final Message? original = state.messages
        .where((Message m) => m.id == messageId)
        .firstOrNull;
    final DateTime optimisticEditedAt = DateTime.now().toUtc();
    final int mutationOrdinal = _ctx.mutations.recordLocalMutation(
      messageId,
      LocalMutationKind.editContent,
      content: editedContent,
      editedTimestamp: optimisticEditedAt,
    );
    if (original != null) {
      state = state.copyWith(
        write: (
          messages: _ctx.replaceById(
            state.messages,
            original.copyWith(
              content: editedContent,
              editedTimestamp: optimisticEditedAt,
            ),
          )!,
          origin: MessagesOrigin.localMutation,
        ),
      );
    }
    final Future<bool> editEnded = _endEdit(editingMessage, inline: inline);

    Map<String, dynamic>? personaData;
    if (editMatch.shouldUpdatePersona) {
      if (editMatch.persona != null) {
        personaData = forkPersonaPayload(ref, editMatch.persona!);
        unawaited(
          ref
              .read(activePersonaProvider.notifier)
              .recordUsage(editMatch.persona!.id),
        );
      } else if (editMatch.isRootAccount) {
        personaData = null;
      }
    }
    try {
      final Message updatedMessage = await ref
          .read(messageRepositoryProvider)
          .editMessage(
            channelId: channelId,
            messageId: messageId,
            content: editedContent,
            personaData: personaData,
            updatePersona: editMatch.shouldUpdatePersona,
          );
      _ctx.mutations.acknowledgeLocalMutation(messageId, mutationOrdinal);
      // Fork: a newer copy that the gateway brought first is kept (tyne-chat/tyne#1286, #1402).
      final Message? forkUpdated = _ctx.mutations.forkSettleEdit(
        messageId,
        mutationOrdinal,
        answer: updatedMessage,
      );
      // Fork: an edit begun since lies on top of it, so what the answer brings shows at once.
      if (state.channelId != channelId) {
        return;
      }
      final List<Message>? nextMessages = _ctx.replaceById(
        state.messages,
        forkUpdated ?? updatedMessage,
      );
      state = state.copyWith(
        write: (
          messages: nextMessages ?? state.messages,
          origin: MessagesOrigin.localMutation,
        ),
        errorMessage: null,
      );
    } on DioException catch (error) {
      _revertOptimisticEdit(
        messageId: messageId,
        original: original,
        mutationOrdinal: mutationOrdinal,
        editedContent: editedContent,
      );
      debugPrint('[ChatViewModel] Failed to edit message: $error');
      final String? code = apiErrorCodeFromDioException(error);
      final bool explained =
          code == kPublishedMessageEditRateLimited ||
          _explainedEditErrorCodes.contains(code);
      if (code == kPublishedMessageEditRateLimited) {
        final BuildContext? sheetContext = ref
            .read(shellNavigatorKeysProvider)
            .root
            .currentContext;
        if (sheetContext != null && sheetContext.mounted) {
          unawaited(
            showPublishedEditLimitSheet(
              sheetContext,
              retryAfterMs: retryAfterMsFromDioException(error),
            ),
          );
        }
      } else if (explained) {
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
      await editEnded;
      _recoverFailedEdit(
        channelId: channelId,
        inline: inline,
        messageId: messageId,
        editedContent: editedContent,
        announce: !explained,
      );
    } on Exception catch (e) {
      _revertOptimisticEdit(
        messageId: messageId,
        original: original,
        mutationOrdinal: mutationOrdinal,
        editedContent: editedContent,
      );
      debugPrint('[ChatViewModel] Failed to edit message: $e');
      await editEnded;
      _recoverFailedEdit(
        channelId: channelId,
        inline: inline,
        messageId: messageId,
        editedContent: editedContent,
      );
    }
  }

  static const Set<String> _explainedEditErrorCodes = <String>{
    'RATE_LIMITED',
    'FEATURE_TEMPORARILY_DISABLED',
    'CONTENT_BLOCKED',
    'ACCOUNT_LIMITED',
    'NEW_CONVERSATIONS_LIMITED',
  };

  void _recoverFailedEdit({
    required String channelId,
    required String messageId,
    required String editedContent,
    required bool inline,
    bool announce = true,
  }) {
    final FluxerLocalizations l10n = ref.read(appLocalizationsProvider);
    final bool inChannel =
        state.channelId == channelId &&
        state.messages.any((Message m) => m.id == messageId);
    final bool composerEmpty = inline
        ? ref.read(inlineMessageEditProvider)[channelId] == null
        : state.editingMessage == null &&
              state.replyingTo == null &&
              state.messageText.trim().isEmpty;
    final FluxerToastAction? action;
    if (!inChannel) {
      action = FluxerToastAction(
        label: l10n.chatMessageCopyText,
        onPressed: () => unawaited(_copyFailedEdit(editedContent)),
      );
    } else if (composerEmpty) {
      _resumeFailedEdit(channelId, messageId, editedContent, inline: inline);
      if (!announce) {
        return;
      }
      action = null;
    } else if (!announce) {
      return;
    } else {
      action = FluxerToastAction(
        label: l10n.chatEditFailedEditAgain,
        onPressed: () => _resumeFailedEdit(
          channelId,
          messageId,
          editedContent,
          inline: inline,
        ),
      );
    }
    ref
        .read(toastProvider.notifier)
        .show(
          FluxerToast(
            message: l10n.chatEditFailed,
            variant: FluxerToastVariant.danger,
            action: action,
          ),
        );
  }

  void _resumeFailedEdit(
    String channelId,
    String messageId,
    String editedContent, {
    required bool inline,
  }) {
    if (state.channelId != channelId) {
      return;
    }
    final Message? message = state.messages
        .where((Message m) => m.id == messageId)
        .firstOrNull;
    if (message == null) {
      return;
    }
    if (!inline) {
      startEdit(message);
      if (state.editingMessage?.id == messageId) {
        state = state.copyWith(messageText: editedContent);
        return;
      }
    }
    ref
        .read(inlineMessageEditProvider.notifier)
        .start(message, text: editedContent);
  }

  Future<void> _copyFailedEdit(String editedContent) async {
    await Clipboard.setData(ClipboardData(text: editedContent));
    final FluxerLocalizations l10n = ref.read(appLocalizationsProvider);
    ref
        .read(toastProvider.notifier)
        .show(
          FluxerToast(
            message: l10n.copiedToClipboard,
            variant: FluxerToastVariant.success,
          ),
        );
  }

  bool _hasNewerContentEdit(String messageId, int startOrdinal) =>
      (_ctx.mutations.localMutations[messageId] ?? const <LocalMutation>[]).any(
        (LocalMutation op) =>
            op.kind == LocalMutationKind.editContent &&
            op.startOrdinal > startOrdinal,
      );

  void _revertOptimisticEdit({
    required String messageId,
    required Message? original,
    required int mutationOrdinal,
    required String editedContent,
  }) {
    _ctx.mutations.withdrawLocalMutation(messageId, mutationOrdinal);
    // Fork: what shows again is the server's text, not what the list had (tyne-chat/tyne#1410).
    final Message? forkServer = _ctx.mutations.forkSettleEdit(
      messageId,
      mutationOrdinal,
    );
    if (original == null ||
        state.channelId != original.channelId ||
        _hasNewerContentEdit(messageId, mutationOrdinal)) {
      return;
    }
    final Message? current = state.messages
        .where((Message m) => m.id == messageId)
        .firstOrNull;
    if (current == null || current.content != editedContent) {
      return;
    }
    state = state.copyWith(
      write: (
        messages: _ctx.replaceById(
          state.messages,
          current.copyWith(
            content: (forkServer ?? original).content,
            editedTimestamp: (forkServer ?? original).editedTimestamp,
          ),
        )!,
        origin: MessagesOrigin.localMutation,
      ),
    );
  }

  Future<void> applyComposerReplace({
    required String source,
    required String replacement,
    required bool global,
  }) async {
    final String? currentUserId = ref.read(currentUserIdProvider);
    if (currentUserId == null || currentUserId.isEmpty) {
      return;
    }
    Message? target;
    for (int i = state.messages.length - 1; i >= 0; i--) {
      final Message candidate = state.messages[i];
      if (candidate.authorId != currentUserId) {
        continue;
      }
      if (candidate.deliveryState != MessageDeliveryState.sent) {
        continue;
      }
      if (candidate.type != messageTypeDefault &&
          candidate.type != messageTypeReply) {
        continue;
      }
      target = candidate;
      break;
    }
    if (target == null) {
      return;
    }
    final String newContent = executeReplace(
      target.content,
      ComposerReplaceCommand(
        source: source,
        replacement: replacement,
        global: global,
      ),
    );
    final List<Persona> personas =
        ref.read(myPersonasProvider).asData?.value ?? const [];
    final EditMatchResult editMatch = matchEditMessage(
      content: newContent,
      personas: personas,
      currentPersonaId: target.personaId,
      hasAttachments: target.attachments.isNotEmpty,
      originalContent: target.content,
    );

    final String sanitized = _ctx.sender.maybeSanitizeOutgoing(
      editMatch.finalContent.trim(),
    );
    final String editedContent = hasVisibleContent(sanitized)
        ? sanitized
        : (target.attachments.isNotEmpty ? '' : '');

    final bool personaChanged =
        (editMatch.isRootAccount && target.personaId != null) ||
        (editMatch.persona != null &&
            editMatch.persona!.id != target.personaId);
    final bool contentChanged = editedContent != target.content;

    if (!contentChanged && !personaChanged) {
      return;
    }

    if (editedContent.isEmpty && !target.attachments.isNotEmpty) {
      return;
    }

    Map<String, dynamic>? personaData;
    if (editMatch.shouldUpdatePersona) {
      if (editMatch.persona != null) {
        personaData = forkPersonaPayload(ref, editMatch.persona!);
        unawaited(
          ref
              .read(activePersonaProvider.notifier)
              .recordUsage(editMatch.persona!.id),
        );
      } else if (editMatch.isRootAccount) {
        personaData = null;
      }
    }

    try {
      final Message updatedMessage = await ref
          .read(messageRepositoryProvider)
          .editMessage(
            channelId: target.channelId,
            messageId: target.id,
            content: editedContent,
            personaData: personaData,
            updatePersona: editMatch.shouldUpdatePersona,
          );
      // Fork: a newer copy that the gateway brought first is kept (tyne-chat/tyne#1286, #1402).
      final Message? forkUpdated = _ctx.mutations.forkOwnEdits.settle(
        updatedMessage.id,
        answer: updatedMessage,
      );
      final List<Message>? nextMessages = _ctx.replaceById(
        state.messages,
        forkUpdated ?? updatedMessage,
      );
      state = state.copyWith(
        write: (
          messages: nextMessages ?? state.messages,
          origin: MessagesOrigin.localMutation,
        ),
        errorMessage: null,
      );
    } on Exception catch (e) {
      debugPrint('[ChatViewModel] Failed to apply replace command: $e');
      unawaited(showApiErrorFromRoot(ApiErrorAction.editMessage, e));
    }
  }

  Future<bool> reactWithShorthand(ReactionShorthandEmoji reaction) async {
    Message? target = state.replyingTo;
    if (target == null) {
      for (final Message message in state.messages.reversed) {
        if (message.deliveryState == MessageDeliveryState.sent &&
            !message.isClientSystemMessage &&
            !message.isLocalStageLine) {
          target = message;
          break;
        }
      }
    }
    if (target == null) {
      return false;
    }
    if (state.replyingTo != null) {
      _ctx.navigation.cancelReply();
    }
    final bool alreadyReacted = target.reactions.any(
      (Reaction r) =>
          r.hasReacted &&
          r.emoji == reaction.emoji &&
          r.emojiId == reaction.emojiId,
    );
    if (!alreadyReacted) {
      await toggleReaction(
        target.id,
        reaction.emoji,
        emojiId: reaction.emojiId,
        animated: reaction.animated,
      );
    }
    return true;
  }

  Future<void> toggleReaction(
    String messageId,
    String emoji, {
    String? personaId,
    bool explicitRoot = false,
    String? emojiId,
    bool animated = false,
  }) async {
    final msgIndex = state.messages.indexWhere((m) => m.id == messageId);
    if (msgIndex == -1) {
      return;
    }

    final msg = state.messages[msgIndex];
    // Fork: with "React as several personas at once" off, a plain toggle on an emoji the account
    // already reacted with takes every own reaction off (tyne-chat/tyne#86).
    if (personaId == null &&
        !explicitRoot &&
        _forkSingleReactionApplies(msg, emoji, emojiId)) {
      await _forkRemoveOwnReactions(messageId, emoji, emojiId: emojiId);
      return;
    }
    final previousReactions = msg.reactions;
    final existingIdx = msg.reactions.indexWhere(
      (r) => r.emoji == emoji && r.emojiId == emojiId,
    );

    final String? effectivePersonaId = explicitRoot
        ? null
        : (personaId ??
              forkResolveEffectiveReactionPersona(
                _ctx,
                emoji: emoji,
                emojiId: emojiId,
              ));

    final bool isRootTarget =
        effectivePersonaId == null || effectivePersonaId == '0';
    final bool hasReactedTarget =
        existingIdx != -1 &&
        msg.reactions[existingIdx].hasPersonaReacted(effectivePersonaId);
    // Fork: upstream counts a reaction it adds; with personas, that is one the
    // target (the account or the persona) has not made yet.
    if (!hasReactedTarget) {
      unawaited(
        ref
            .read(sentExpressionUsageProvider)
            .recordReaction(name: emoji, emojiId: emojiId),
      );
    }

    final updatedReactions = List<Reaction>.from(msg.reactions);
    if (hasReactedTarget) {
      final old = updatedReactions[existingIdx];
      if (old.count <= 1) {
        updatedReactions.removeAt(existingIdx);
      } else {
        final updatedPersonas = List<String>.from(old.personaReactions);
        if (!isRootTarget) {
          updatedPersonas.remove(effectivePersonaId);
        }
        final bool newMeRoot = !isRootTarget && old.meRoot;
        updatedReactions[existingIdx] = Reaction(
          emoji: emoji,
          emojiId: emojiId,
          animated: animated,
          count: old.count - 1,
          hasReacted: newMeRoot || updatedPersonas.isNotEmpty,
          meRoot: newMeRoot,
          personaReactions: updatedPersonas,
        );
      }
    } else if (existingIdx != -1) {
      final old = updatedReactions[existingIdx];
      final updatedPersonas = List<String>.from(old.personaReactions);
      if (!isRootTarget && !updatedPersonas.contains(effectivePersonaId)) {
        updatedPersonas.add(effectivePersonaId);
      }
      final bool newMeRoot = isRootTarget || old.meRoot;
      updatedReactions[existingIdx] = Reaction(
        emoji: emoji,
        emojiId: emojiId,
        animated: animated,
        count: old.count + 1,
        hasReacted: true,
        meRoot: newMeRoot,
        personaReactions: updatedPersonas,
      );
    } else {
      updatedReactions.add(
        Reaction(
          emoji: emoji,
          emojiId: emojiId,
          animated: animated,
          count: 1,
          hasReacted: true,
          meRoot: isRootTarget,
          personaReactions: !isRootTarget ? [effectivePersonaId] : const [],
        ),
      );
    }

    final updatedMessages = List<Message>.from(state.messages);
    updatedMessages[msgIndex] = msg.copyWith(reactions: updatedReactions);
    state = state.copyWith(
      write: (messages: updatedMessages, origin: MessagesOrigin.localMutation),
    );
    unawaited(
      ref
          .read(fluxerDatabaseProvider)
          .messageDao
          .updateReactions(
            msg.channelId,
            messageId,
            jsonEncode(updatedReactions.map((r) => r.toJson()).toList()),
          ),
    );

    final String? reactionPersonaId = isRootTarget ? null : effectivePersonaId;
    if (!hasReactedTarget &&
        reactionPersonaId != null &&
        reactionPersonaId != '0') {
      unawaited(
        ref
            .read(forkPersonaSentEmojiUsageProvider)
            .recordReaction(
              name: emoji,
              emojiId: emojiId,
              personaId: reactionPersonaId,
            ),
      );
    }
    final reaction = Reaction(
      emoji: emoji,
      emojiId: emojiId,
      animated: animated,
      count: 0,
    );
    // Fork: retain in-flight/just-acked reactions across concurrent fetches (tyne#940).
    final int reactionMutationOrdinal = _ctx.mutations.forkReactionMutations
        .recordToggle(
          messageId,
          startOrdinal: _ctx.mutations.forkNextFetchOrdinal(),
          emoji: emoji,
          emojiId: emojiId,
          animated: animated,
          isAdd: !hasReactedTarget,
          personaId: reactionPersonaId,
        );

    try {
      final repo = ref.read(messageRepositoryProvider);
      if (hasReactedTarget) {
        await repo.removeReaction(
          channelId: state.channelId,
          messageId: messageId,
          emoji: reaction.apiParam,
          personaId: isRootTarget ? '0' : effectivePersonaId,
        );
      } else {
        await repo.addReaction(
          channelId: state.channelId,
          messageId: messageId,
          emoji: reaction.apiParam,
          personaId: isRootTarget ? null : effectivePersonaId,
        );
      }
      _ctx.mutations.forkReactionMutations.acknowledge(
        messageId,
        reactionMutationOrdinal,
        ackOrdinal: _ctx.mutations.forkNextFetchOrdinal(),
      );
      _ctx.mutations.retireLocalMutations();
    } on Exception catch (e) {
      _ctx.mutations.forkReactionMutations.withdraw(
        messageId,
        reactionMutationOrdinal,
      );
      talker.error('[ChatViewModel] Reaction failed', e);
      _restoreMessageReactions(messageId, previousReactions);
      unawaited(
        showApiErrorFromRoot(
          hasReactedTarget
              ? ApiErrorAction.removeReaction
              : ApiErrorAction.addReaction,
          e,
        ),
      );
    }
  }

  void _restoreMessageReactions(String messageId, List<Reaction> reactions) {
    final int rollbackIndex = state.messages.indexWhere(
      (Message m) => m.id == messageId,
    );
    if (rollbackIndex == -1) {
      return;
    }
    final List<Message> rollback = List<Message>.from(state.messages);
    final String channelId = rollback[rollbackIndex].channelId;
    rollback[rollbackIndex] = rollback[rollbackIndex].copyWith(
      reactions: reactions,
    );
    state = state.copyWith(
      write: (messages: rollback, origin: MessagesOrigin.localMutation),
    );
    unawaited(
      ref
          .read(fluxerDatabaseProvider)
          .messageDao
          .updateReactions(
            channelId,
            messageId,
            jsonEncode(reactions.map((Reaction r) => r.toJson()).toList()),
          ),
    );
  }

  Future<void> removeAllReactionsOnMessage(String messageId) async {
    final msgIndex = state.messages.indexWhere((m) => m.id == messageId);
    if (msgIndex == -1) {
      return;
    }
    final msg = state.messages[msgIndex];
    if (msg.reactions.isEmpty) {
      return;
    }
    final previousReactions = msg.reactions;
    final int mutationOrdinal = _ctx.mutations.forkReactionMutations
        .recordClearAll(
          messageId,
          startOrdinal: _ctx.mutations.forkNextFetchOrdinal(),
        );
    final updatedMessages = List<Message>.from(state.messages);
    updatedMessages[msgIndex] = msg.copyWith(reactions: const <Reaction>[]);
    state = state.copyWith(
      write: (messages: updatedMessages, origin: MessagesOrigin.localMutation),
    );
    try {
      await ref
          .read(messageRepositoryProvider)
          .removeAllReactions(channelId: state.channelId, messageId: messageId);
      _ctx.mutations.forkReactionMutations.acknowledge(
        messageId,
        mutationOrdinal,
        ackOrdinal: _ctx.mutations.forkNextFetchOrdinal(),
      );
      _ctx.mutations.retireLocalMutations();
    } on Exception catch (e, st) {
      _ctx.mutations.forkReactionMutations.withdraw(messageId, mutationOrdinal);
      talker.error('[ChatViewModel] removeAllReactions failed', e, st);
      final rollbackIndex = state.messages.indexWhere((m) => m.id == messageId);
      if (rollbackIndex != -1) {
        final rollback = List<Message>.from(state.messages);
        rollback[rollbackIndex] = rollback[rollbackIndex].copyWith(
          reactions: previousReactions,
        );
        state = state.copyWith(
          write: (messages: rollback, origin: MessagesOrigin.localMutation),
        );
      }
    }
  }

  void reset() {
    _pendingDeleteFutures.clear();
  }

  // Fork: the server has refused to delete the message [deleted], asked at [asked]. It comes back as
  // the server has told of it since, unless it is gone after all, and only where the list reaches:
  // elsewhere it comes with a page. What happened to it before a new session was not told, so then the
  // list is checked again (tyne-chat/tyne#1440).
  void _forkPutBack(Message deleted, {required int asked}) {
    if (ref
        .read(fluxerDatabaseProvider)
        .messageDao
        .forkNews
        .beganSince(asked)) {
      _ctx.sync.onSessionNeedsMessageResync();
      return;
    }
    final Message? back = _ctx.mutations.forkNewestCopies(<Message>[
      deleted,
    ]).firstOrNull;
    if (back == null ||
        state.messages.any((Message shown) => shown.id == back.id)) {
      return;
    }
    final ForkLatePlace? late = forkLatePlaceOf(
      back.id,
      state.messages,
      hasMoreOlder: state.hasMoreMessages,
      channelLastId: null,
    );
    final List<Message>? next = late != null
        ? forkInsertedAt(late, back, state.messages)
        : state.hasMoreNewerMessages
        ? null
        : mergeMessagesSorted(state.messages, <Message>[back]);
    if (next != null) {
      state = state.copyWith(
        write: (messages: next, origin: MessagesOrigin.localMutation),
      );
    }
  }

  // Fork: "React as several personas at once" (tyne-chat/tyne#86). With it off the account has one
  // reaction per emoji, whoever it is from: a plain toggle on an emoji any own identity reacted with
  // takes all of them off, and React as… moves the reaction to the chosen identity. The rules are the
  // web app's (`OwnReactions.ts`). The setting is read last, so an emoji the account has not reacted
  // with never asks for it.
  bool _forkSingleReactionApplies(Message msg, String emoji, String? emojiId) {
    final Reaction? reaction = findReaction(
      msg.reactions,
      emoji: emoji,
      emojiId: emojiId,
    );
    return reaction != null &&
        ownReactedIds(reaction).isNotEmpty &&
        !ref.read(multiPersonaReactionsProvider);
  }

  // Takes every own reaction with this emoji off the message. The list changes at once; the requests
  // go out one after the other (one per identity, never repeated), so even a large system stays far
  // below the server's request limit. The first failure stops the rest and puts back what was not
  // removed. Returns whether everything was removed.
  Future<bool> _forkRemoveOwnReactions(
    String messageId,
    String emoji, {
    String? emojiId,
  }) async {
    final Message? msg = state.messages
        .where((Message m) => m.id == messageId)
        .firstOrNull;
    if (msg == null) {
      return false;
    }
    final Reaction? reaction = findReaction(
      msg.reactions,
      emoji: emoji,
      emojiId: emojiId,
    );
    if (reaction == null) {
      return true;
    }
    final List<String?> ids = ownReactedIds(reaction);
    if (ids.isEmpty) {
      return true;
    }
    final String channelId = state.channelId;
    final List<Reaction> previousReactions = msg.reactions;
    List<Reaction> without(Iterable<String?> removed) => withoutOwnReactions(
      previousReactions,
      emoji: emoji,
      emojiId: emojiId,
      ids: removed,
    );
    _restoreMessageReactions(messageId, without(ids));
    final List<int> mutationOrdinals = <int>[
      for (final String? id in ids)
        _ctx.mutations.forkReactionMutations.recordToggle(
          messageId,
          startOrdinal: _ctx.mutations.forkNextFetchOrdinal(),
          emoji: emoji,
          emojiId: emojiId,
          isAdd: false,
          personaId: id,
        ),
    ];
    final MessageRepository repo = ref.read(messageRepositoryProvider);
    for (int i = 0; i < ids.length; i++) {
      try {
        await repo.removeReaction(
          channelId: channelId,
          messageId: messageId,
          emoji: reaction.apiParam,
          personaId: ids[i] ?? '0',
        );
        _ctx.mutations.forkReactionMutations.acknowledge(
          messageId,
          mutationOrdinals[i],
          ackOrdinal: _ctx.mutations.forkNextFetchOrdinal(),
        );
        _ctx.mutations.retireLocalMutations();
      } on Exception catch (e) {
        for (int j = i; j < mutationOrdinals.length; j++) {
          _ctx.mutations.forkReactionMutations.withdraw(
            messageId,
            mutationOrdinals[j],
          );
        }
        talker.error('[ChatViewModel] Removing own reactions failed', e);
        if (ref.mounted && state.channelId == channelId) {
          _restoreMessageReactions(messageId, without(ids.take(i)));
        }
        unawaited(showApiErrorFromRoot(ApiErrorAction.removeReaction, e));
        return false;
      }
      if (!ref.mounted) {
        return false;
      }
    }
    return true;
  }

  /// Fork: React as… with "React as several personas at once" off. Choosing
  /// the identity that reacted takes its reaction off; choosing another one
  /// moves the account's reaction to it ([personaId] null is the account).
  Future<void> reactAsOnly(
    String messageId,
    String emoji, {
    required String? personaId,
    String? emojiId,
    bool animated = false,
  }) async {
    final Reaction? reaction = findReaction(
      state.messages
              .where((Message m) => m.id == messageId)
              .firstOrNull
              ?.reactions ??
          const <Reaction>[],
      emoji: emoji,
      emojiId: emojiId,
    );
    final bool moves =
        reaction != null &&
        !reaction.hasPersonaReacted(personaId) &&
        ownReactedIds(reaction).isNotEmpty;
    if (moves &&
        !await _forkRemoveOwnReactions(messageId, emoji, emojiId: emojiId)) {
      return;
    }
    await toggleReaction(
      messageId,
      emoji,
      emojiId: emojiId,
      animated: animated,
      personaId: personaId,
      explicitRoot: personaId == null,
    );
  }

  /// Fork: attachment edits queued under the previous account must not go
  /// out under the next one: their callers are released, and the queue's
  /// runner stops at its next check. Run by ChatViewModel's account reset
  /// (tyne-chat/tyne#1119).
  void forkDropAttachmentOps() {
    for (final List<_AttachmentOp> queue in _attachmentOpQueues.values) {
      for (final _AttachmentOp op in queue) {
        if (!op.done.isCompleted) {
          op.done.complete();
        }
      }
    }
    _attachmentOpQueues.clear();
    _confirmedAttachmentRows.clear();
  }

  /// Fork: whether [queue] is still the attachment edit queue of [messageId].
  /// An account reset drops every queue, so the runner of a dropped one stops
  /// after its request instead of sending the next under another account
  /// (tyne-chat/tyne#1119).
  bool _forkAttachmentQueueLive(String messageId, List<_AttachmentOp> queue) =>
      identical(_attachmentOpQueues[messageId], queue);
}

class _AttachmentOp {
  _AttachmentOp({
    required this.kind,
    required this.attachmentId,
    this.description,
  });

  final LocalMutationKind kind;
  final String attachmentId;
  final String? description;
  final Completer<void> done = Completer<void>();

  int overlayOrdinal = 0;
}
