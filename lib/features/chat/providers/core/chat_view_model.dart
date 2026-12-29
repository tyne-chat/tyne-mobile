import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:fluxer_app/core/providers/app/ui_lifecycle_provider.dart';
import 'package:fluxer_app/core/providers/gateway/gateway_ready_provider.dart';
import 'package:fluxer_app/core/providers/gateway/reconnect_provider.dart';
import 'package:fluxer_app/core/providers/gateway/session_recovery_provider.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/domain/message_translation.dart';
import 'package:fluxer_app/features/chat/domain/pagination_pump_policy.dart';
import 'package:fluxer_app/features/chat/providers/core/read_viewport_provider.dart';
import 'package:fluxer_app/features/chat/providers/core/view_model_context.dart';
import 'package:fluxer_app/features/chat/providers/core/view_state.dart';
import 'package:fluxer_app/features/chat/providers/messages/realtime_events.dart';
import 'package:fluxer_app/features/chat/providers/messages/realtime_frame_batcher.dart';
import 'package:fluxer_app/features/chat/providers/messages/realtime_provider.dart';
import 'package:fluxer_app/features/chat/providers/pickers/sticker_picker_provider.dart';
import 'package:fluxer_app/features/chat/utils/composer/composer_command.dart';
import 'package:fluxer_app/features/favorites/domain/favorite_item.dart';
import 'package:fluxer_dart/export.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

export 'package:fluxer_app/features/chat/providers/core/view_state.dart';

// Fork imports.
// ignore: directives_ordering
import 'package:fluxer_app/core/api/fork_session_request_guard.dart';
import 'package:fluxer_app/features/chat/domain/forward_as.dart';
import 'package:fluxer_app/features/chat/providers/core/fork_message_persona.dart';
import 'package:fluxer_app/features/chat/providers/core/fork_reaction_persona.dart';
import 'package:fluxer_app/features/profile/domain/persona.dart';

part 'chat_view_model.g.dart';

@Riverpod(keepAlive: true)
class ChatViewModel extends _$ChatViewModel {
  StreamSubscription<MessageRealtimeEvent>? _eventsSub;
  void Function()? _removeReadAckStateListener;
  void Function()? _removeLocalSendPeer;
  MessageRealtimeFrameBatcher? _frameBatcher;

  late final ViewModelContext _ctx = ViewModelContext(
    read: () => state,
    write: (ChatViewState value) => state = value,
    ref: () => ref,
  );

  void _resetAccountLocalState() {
    _ctx.channelSwitchGeneration++;
    _ctx.windowGeneration++;
    _ctx.displayWarmer.releaseAll();
    _ctx.contiguityTrusted = false;
    _ctx.parked.reset();
    _ctx.drafts.reset();
    _ctx.switcher.reset();
    _ctx.pagination.reset();
    _ctx.sync.reset();
    _ctx.mutations.reset();
    _ctx.outbox.reset();
    _ctx.edits.reset();
    _ctx.reads.reset();
    _ctx.realtime.reset();
  }

  @override
  ChatViewState build() {
    _forkResetOnBuild();
    ref.listen<String?>(currentUserIdProvider, (
      String? previous,
      String? next,
    ) {
      if (previous == next) {
        return;
      }
      _resetAccountLocalState();
      _forkResetAdditionalState();
      state = ChatViewState.empty;
      if (next != null) {
        unawaited(_ctx.outbox.restoreLocalSends(next));
      }
    });
    final bus = ref.watch(messageRealtimeBusProvider);
    unawaited(_eventsSub?.cancel());
    _frameBatcher?.dispose();
    _frameBatcher = MessageRealtimeFrameBatcher(
      onFlush: _ctx.realtime.onRealtimeEventsBatch,
    );
    _eventsSub = bus.stream.listen((MessageRealtimeEvent event) {
      _frameBatcher?.onEvent(event);
    });
    _removeLocalSendPeer?.call();
    _removeLocalSendPeer = _ctx.outbox.attachPeer();
    _removeReadAckStateListener?.call();
    _removeReadAckStateListener = listenSelf((_, _) {
      _ctx.reads.syncReadAckEligibility(ref.read(chatReadViewportProvider));
      _ctx.edits.forkEditFiles.stopSavesOfClosedEdits();
      _ctx.sync.forkRefill.check();
      _ctx.sync.forkOwedCheck.check();
    });
    ref
      ..listen<ChatReadViewportState>(
        chatReadViewportProvider,
        (_, next) => _ctx.reads.syncReadAckEligibility(next),
      )
      ..listen<bool>(gatewayReadyProvider, (bool? previous, bool next) {
        if ((previous ?? false) && !next) {
          _ctx.sync.connectivityGapGeneration++;
          _ctx.sync.invalidateMessageCacheTrust();
        }
      })
      ..listen<int>(gatewaySessionRecoveryProvider, (int? previous, int next) {
        if (previous != next) {
          _ctx.outbox.flushQueuedSendsNow();
          _ctx.sync.resumePendingSyncRetry();
          if (state.channelId.isNotEmpty &&
              _ctx.sync.messagesNeedResync(state.channelId)) {
            _ctx.sync.onSessionNeedsMessageResync();
          }
        }
      })
      ..listen<bool>(gatewayDeviceOfflineProvider, (_, bool offline) {
        if (!offline) {
          _ctx.outbox.flushQueuedSendsNow();
          _ctx.sync.resumePendingSyncRetry();
        }
      })
      ..listen<int>(gatewayFullRecoveryProvider, (int? previous, int next) {
        if (next <= 0 || previous == next) {
          return;
        }
        _ctx.sync.invalidateMessageCacheTrust();
        _ctx.sync.onSessionNeedsMessageResync();
      })
      ..listen<bool>(appUiForegroundProvider, (bool? previous, bool next) {
        if (previous == false && next) {
          if (!_ctx.sync.shouldResyncAfterForegroundReturn()) {
            _ctx.sync.resumePendingSyncRetry();
            return;
          }
          _ctx.sync.foregroundResyncGeneration++;
          _ctx.sync.invalidateMessageCacheTrust();
          if (_ctx.sync.gatewayAwaitsFreshSession()) {
            return;
          }
          _ctx.sync.onSessionNeedsMessageResync();
        }
      })
      ..listen<int>(forkAuthSessionEpochProvider, (int? previous, int next) {
        if (previous == null || previous == next) {
          return;
        }
        _ctx.outbox.forkOrigins.handleSessionEpochChange(next);
      })
      ..onDispose(() {
        _removeLocalSendPeer?.call();
        _ctx.reads.readAckRetryTimer?.cancel();
        _ctx.sync.syncRetryTimer?.cancel();
        _ctx.drafts.draftSaveTimer?.cancel();
        _ctx.switcher.jumpHighlightTimer?.cancel();
        _frameBatcher?.dispose();
        unawaited(_eventsSub?.cancel());
      });
    final String? userId = ref.read(currentUserIdProvider);
    if (userId != null) {
      unawaited(_ctx.outbox.restoreLocalSends(userId));
    }
    return ChatViewState.empty;
  }

  @visibleForTesting
  int get loadedUnreadBoundaryKeyCount =>
      _ctx.reads.loadedUnreadBoundaryKeyCount;

  @visibleForTesting
  int get pendingLocalMutationCount => _ctx.mutations.pendingLocalMutationCount;

  // Fork: exposes active/unretired reaction mutation count for unit tests.
  @visibleForTesting
  int get forkPendingReactionMutationCount =>
      _ctx.mutations.forkPendingReactionMutationCount;

  bool loadedTailBehindServer({
    required String channelId,
    required String messageId,
    required String? previousChannelLastMessageId,
  }) => _ctx.realtime.loadedTailBehindServer(
    channelId: channelId,
    messageId: messageId,
    previousChannelLastMessageId: previousChannelLastMessageId,
  );

  void applyMessageTranslation({
    required String messageId,
    required MessageTranslation? translation,
  }) => _ctx.applyMessageTranslation(
    messageId: messageId,
    translation: translation,
  );

  void forgetChannel(String channelId) => _ctx.parked.forgetChannel(channelId);

  void releaseParkedDisplayWarmers() =>
      _ctx.parked.releaseParkedDisplayWarmers();

  void releaseParkedWindows() => _ctx.parked.releaseParkedWindows();

  void registerScrollAnchorSource({
    required String channelId,
    required ChannelScrollAnchor? Function() read,
  }) => _ctx.switcher.registerScrollAnchorSource(
    channelId: channelId,
    read: read,
  );

  void unregisterScrollAnchorSource(ChannelScrollAnchor? Function() read) =>
      _ctx.switcher.unregisterScrollAnchorSource(read);

  ChannelScrollAnchor? takeRestoredScrollAnchor(String channelId) =>
      _ctx.switcher.takeRestoredScrollAnchor(channelId);

  void setCollapsedGroupRevealed(String? groupKey) =>
      _ctx.switcher.setCollapsedGroupRevealed(groupKey);

  void highlightJumpMessage(String messageId) =>
      _ctx.switcher.highlightJumpMessage(messageId);

  void extendJumpHighlight(String messageId) =>
      _ctx.switcher.extendJumpHighlight(messageId);

  Future<void> preloadChannel(String channelId) =>
      _ctx.switcher.preloadChannel(channelId);

  Future<void> leave() => _ctx.switcher.leave();

  Future<void> saveDraft() => _ctx.drafts.flushComposerDraftSave();

  Future<void> switchChannel(
    String channelId, {
    String? targetMessageId,
    bool loadMessages = true,
  }) => _ctx.switcher.switchChannel(
    channelId,
    targetMessageId: targetMessageId,
    loadMessages: loadMessages,
  );

  Future<void> refreshAfterSessionRecovery() =>
      _ctx.sync.refreshAfterSessionRecovery();

  Future<PageLoadResult> loadMore() => _ctx.pagination.loadMore();

  Future<PageLoadResult> loadNewer() => _ctx.pagination.loadNewer();

  void trimToNewestWindow() => _ctx.pagination.trimToNewestWindow();

  void trimToSpan({required String firstId, required String lastId}) =>
      _ctx.pagination.trimToSpan(firstId: firstId, lastId: lastId);

  void setPendingTrimAround({
    required String channelId,
    required String? messageId,
  }) => _ctx.pagination.setPendingTrimAround(
    channelId: channelId,
    messageId: messageId,
  );

  void setUserScrollActive({required String channelId, required bool active}) =>
      _ctx.pagination.setUserScrollActive(channelId: channelId, active: active);

  Future<bool> jumpToLatestMessages() => _ctx.pagination.jumpToLatestMessages();

  bool get resyncPending => _ctx.sync.resyncPending;

  Future<void> ackCurrentChannel({bool force = false}) =>
      _ctx.reads.ackCurrentChannel(force: force);

  @visibleForTesting
  Future<void> flushScheduledReadAckRetryForTest() =>
      _ctx.reads.flushScheduledReadAckRetryForTest();

  void clearStickyUnread() => _ctx.reads.clearStickyUnread();

  void clearStickyUnreadFor(String channelId) =>
      _ctx.reads.clearStickyUnreadFor(channelId);

  void applyExternalAck(String channelId, {required bool manual}) =>
      _ctx.reads.applyExternalAck(channelId, manual: manual);

  Future<void> recomputeMentionsAfterRelationshipChange() =>
      _ctx.reads.recomputeMentionsAfterRelationshipChange();

  void clearStickyUnreadAfterBuildForCurrentChannel() =>
      _ctx.reads.clearStickyUnreadAfterBuildForCurrentChannel();

  void clearCurrentManualUnread() => _ctx.reads.clearCurrentManualUnread();

  Future<void> markCurrentChannelRead() => _ctx.reads.markCurrentChannelRead();

  Future<void> markMessageUnread(String messageId) =>
      _ctx.reads.markMessageUnread(messageId);

  Future<void> sendMessage({
    Map<String, dynamic>? personaData,
    String? text,
    bool tts = false,
    List<String> stickerIds = const <String>[],
  }) => _ctx.sender.sendMessage(
    personaData: personaData,
    text: text,
    tts: tts,
    stickerIds: stickerIds,
  );

  Future<void> sendStickerMessage(
    StickerEntry sticker, {
    Map<String, dynamic>? personaData,
  }) => _ctx.sender.sendStickerMessage(sticker, personaData: personaData);

  // Fork: a favorite goes out as a persona (tyne-chat/tyne#1239).
  Future<void> sendFavoriteItemMessage(
    FavoriteItem item, {
    Map<String, dynamic>? personaData,
  }) => _ctx.sender.sendFavoriteItemMessage(item, personaData: personaData);

  Future<void> sendStandaloneMessage(
    String content, {
    Map<String, dynamic>? personaData,
  }) => _ctx.sender.sendStandaloneMessage(content, personaData: personaData);

  Future<void> sendPoll({
    required String channelId,
    required PollCreateRequest poll,
  }) => _ctx.sender.sendPoll(channelId: channelId, poll: poll);

  Future<void> forwardMessage({
    ForwardAs? forwardAs,
    required String sourceChannelId,
    required String sourceMessageId,
    required List<String> destinationChannelIds,
    String? sourceGuildId,
    List<String>? attachmentIds,
    List<int>? embedIndices,
    String? comment,
  }) => _ctx.sender.forwardMessage(
    forwardAs: forwardAs,
    sourceChannelId: sourceChannelId,
    sourceMessageId: sourceMessageId,
    destinationChannelIds: destinationChannelIds,
    sourceGuildId: sourceGuildId,
    attachmentIds: attachmentIds,
    embedIndices: embedIndices,
    comment: comment,
  );

  Future<void> sendVoiceMessage({
    Map<String, dynamic>? personaData,
    required String filePath,
    required int duration,
    required String waveform,
    // Fork: bind queued voice sends to their originating channel, user, & epoch (tyne-chat/tyne#955).
    String? forkExpectedChannelId,
    String? forkExpectedUserId,
    int? forkExpectedEpoch,
  }) => _ctx.sender.sendVoiceMessage(
    personaData: personaData,
    filePath: filePath,
    duration: duration,
    waveform: waveform,
    forkExpectedChannelId: forkExpectedChannelId,
    forkExpectedUserId: forkExpectedUserId,
    forkExpectedEpoch: forkExpectedEpoch,
  );

  void insertClientSystemMessage(String content) =>
      _ctx.outbox.insertClientSystemMessage(content);

  bool insertLocalMessage(Message message) =>
      _ctx.outbox.insertLocalMessage(message);

  void removeLocalMessage(String channelId, String messageId) =>
      _ctx.outbox.removeLocalMessage(channelId, messageId);

  void dismissClientSystemMessage(String messageId) =>
      _ctx.outbox.dismissClientSystemMessage(messageId);

  void cancelSendingMessage(String messageId) =>
      _ctx.outbox.cancelSendingMessage(messageId);

  Future<void> retryMessageSend(String messageId) =>
      _ctx.outbox.retryMessageSend(messageId);

  void deleteFailedMessage(String messageId) =>
      _ctx.edits.deleteFailedMessage(messageId);

  Future<void> deleteMessage(String messageId) =>
      _ctx.edits.deleteMessage(messageId);

  Future<void> deleteMessageAttachment({
    required String messageId,
    required String attachmentId,
  }) => _ctx.edits.deleteMessageAttachment(
    messageId: messageId,
    attachmentId: attachmentId,
  );

  Future<void> editAttachmentAltText({
    required String messageId,
    required String attachmentId,
    required String? description,
  }) => _ctx.edits.editAttachmentAltText(
    messageId: messageId,
    attachmentId: attachmentId,
    description: description,
  );

  void startReply(Message message) => _ctx.navigation.startReply(message);

  bool takeUserComposerModeChange(String messageId) =>
      _ctx.navigation.takeUserComposerModeChange(messageId);

  void setReplyMentioning({required bool mentioning}) =>
      _ctx.navigation.setReplyMentioning(mentioning: mentioning);

  void cancelReply() => _ctx.navigation.cancelReply();

  Future<void> prepareReplyInChannel(Message message) =>
      _ctx.navigation.prepareReplyInChannel(message);

  void scrollToMessage(String messageId) =>
      _ctx.navigation.scrollToMessage(messageId);

  void scrollToBottom() => _ctx.navigation.scrollToBottom();

  Future<void> goToRepliedMessage({
    required String channelId,
    required String messageId,
  }) => _ctx.navigation.goToRepliedMessage(
    channelId: channelId,
    messageId: messageId,
  );

  Future<void> jumpToFirstUnread() => _ctx.navigation.jumpToFirstUnread();

  void clearErrorMessage() => _ctx.navigation.clearErrorMessage();

  Future<void> retryLoadMessages() => _ctx.navigation.retryLoadMessages();

  Future<void> retryFailedMessages() => _ctx.navigation.retryFailedMessages();

  Future<void> reloadCurrentChannel() => _ctx.navigation.reloadCurrentChannel();

  void updateMessageText(String text) => _ctx.drafts.updateMessageText(text);

  String? get currentEditMessageId => _ctx.edits.currentEditMessageId;

  bool get isInlineEditActive => _ctx.edits.isInlineEditActive;

  void startEdit(Message message) => _ctx.edits.startEdit(message);

  void cancelEdit() => _ctx.edits.cancelEdit();

  void cancelInlineEdit() => _ctx.edits.cancelInlineEdit();

  Future<void> saveEditedMessage({String? text}) =>
      _ctx.edits.saveEditedMessage(text: text);

  Future<void> saveInlineEdit({
    required Message message,
    required String text,
  }) => _ctx.edits.saveInlineEdit(message: message, text: text);

  Future<void> changeMessagePersona({
    required Message message,
    required Persona? persona,
  }) => forkChangeMessagePersona(_ctx, message: message, persona: persona);

  void onPersonaUpdated({
    required String personaId,
    required String? name,
    required String? avatar,
    required String? tag,
    required String? tagIcon,
  }) => forkOnPersonaUpdated(
    _ctx,
    personaId: personaId,
    name: name,
    avatar: avatar,
    tag: tag,
    tagIcon: tagIcon,
  );

  void onAuthorDisplayTagUpdated({
    required String authorId,
    required String? tag,
    required String? tagIcon,
  }) => forkOnAuthorDisplayTagUpdated(
    _ctx,
    authorId: authorId,
    tag: tag,
    tagIcon: tagIcon,
  );

  Future<void> applyComposerReplace({
    required String source,
    required String replacement,
    required bool global,
  }) => _ctx.edits.applyComposerReplace(
    source: source,
    replacement: replacement,
    global: global,
  );

  Future<bool> reactWithShorthand(ReactionShorthandEmoji reaction) =>
      _ctx.edits.reactWithShorthand(reaction);

  String? resolveEffectiveReactionPersona({
    required String emoji,
    String? emojiId,
  }) =>
      forkResolveEffectiveReactionPersona(_ctx, emoji: emoji, emojiId: emojiId);

  Future<void> toggleReaction(
    String messageId,
    String emoji, {
    String? personaId,
    bool explicitRoot = false,
    String? emojiId,
    bool animated = false,
  }) => _ctx.edits.toggleReaction(
    messageId,
    emoji,
    personaId: personaId,
    explicitRoot: explicitRoot,
    emojiId: emojiId,
    animated: animated,
  );

  Future<void> removeAllReactionsOnMessage(String messageId) =>
      _ctx.edits.removeAllReactionsOnMessage(messageId);

  /// Fork: React as… with "React as several personas at once" off
  /// (tyne-chat/tyne#86).
  Future<void> reactAsOnly(
    String messageId,
    String emoji, {
    required String? personaId,
    String? emojiId,
    bool animated = false,
  }) => _ctx.edits.reactAsOnly(
    messageId,
    emoji,
    personaId: personaId,
    emojiId: emojiId,
    animated: animated,
  );

  // Fork: reset per-session fields and advance monotonic ordinals on build()
  // and account switches so pre-rebuild timers, flags, and in-flight fetches
  // cannot leak into the new session (tyne-chat/tyne#946).
  void _forkResetOnBuild() {
    _resetAccountLocalState();
    _forkResetAdditionalState();
  }

  void _forkResetAdditionalState() {
    _ctx.reads.forkResetOnBuild();
    _ctx.sync.forkRefill.reset();
    _ctx.sync.forkOwedCheck.reset();
    _ctx.drafts.draftSaveTimer?.cancel();
    _ctx.drafts.draftSaveTimer = null;
    _ctx.switcher.jumpHighlightTimer?.cancel();
    _ctx.switcher.jumpHighlightTimer = null;
    _ctx.navigation.userComposerModeMessageId = null;
    ++_ctx.sync.foregroundResyncGeneration;
    ++_ctx.sync.connectivityGapGeneration;
    _ctx.pagination.forkResetOnBuild();
    _ctx.realtime.forkResetOnBuild();
    ++_ctx.windowWrites;
    _ctx.mutations.forkNextFetchOrdinal();
    _ctx.edits.endingEdit = null;
    _ctx.edits.forkEditFiles.stopAll();
    _ctx.outbox.forkOrigins.channelDraftRevisions.clear();
    _ctx.edits.forkDropAttachmentOps();
  }
}
