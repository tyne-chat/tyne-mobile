import 'dart:async';

import 'package:fluxer_app/core/database/daos/message_segment_dao.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' as db;
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/providers/gateway/reconnect_provider.dart';
import 'package:fluxer_app/core/talker.dart';
import 'package:fluxer_app/features/channels/data/read_state_utils.dart';
import 'package:fluxer_app/features/chat/data/message_repository.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/domain/message_window.dart';
import 'package:fluxer_app/features/chat/domain/pagination_pump_policy.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_providers.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/providers/core/view_model_context.dart';
import 'package:fluxer_app/features/chat/providers/core/view_state.dart';
import 'package:fluxer_app/features/chat/utils/messages/message_page_sync.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

// Fork imports.
// ignore: directives_ordering
import 'package:fluxer_app/core/providers/gateway/performance_providers.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/features/chat/data/fork_message_news.dart';
import 'package:fluxer_app/features/chat/data/fork_session_history.dart';

class Pagination {
  Pagination(this._ctx);

  final ViewModelContext _ctx;

  ChatViewState get state => _ctx.state;

  set state(ChatViewState value) => _ctx.state = value;

  Ref get ref => _ctx.ref;

  bool userScrollActive = false;

  ({String channelId, String messageId})? pendingTrimAround;

  bool _jumpToLatestActive = false;

  int? _loadingMoreOwner;

  int? _loadingNewerOwner;

  void _releaseLoadingMore(int ordinal) {
    if (_loadingMoreOwner != ordinal) {
      return;
    }
    _loadingMoreOwner = null;
    if (state.isLoadingMore) {
      state = state.copyWith(isLoadingMore: false);
    }
  }

  void _releaseLoadingNewer(int ordinal) {
    if (_loadingNewerOwner != ordinal) {
      return;
    }
    _loadingNewerOwner = null;
    if (state.isLoadingNewer) {
      state = state.copyWith(isLoadingNewer: false);
    }
  }

  ({String channelId, String tailId, int windowGeneration, bool confirmed})?
  _tailProbeLedger;

  bool _isTailConfirmed(String channelId, String tailId) {
    final probed = _tailProbeLedger;
    return probed != null &&
        probed.confirmed &&
        probed.channelId == channelId &&
        probed.tailId == tailId &&
        probed.windowGeneration == _ctx.windowGeneration;
  }

  Future<PageLoadResult> loadMore() async {
    final String channelId = state.channelId;
    final int entryEpoch = state.windowEpoch;
    PageLoadResult older({
      required PageLoadStatus status,
      required bool hasMoreAtEdge,
      String? requestCursor,
      String? installedBoundary,
    }) => PageLoadResult(
      channelId: channelId,
      windowEpoch: entryEpoch,
      requestCursor: requestCursor,
      installedBoundary: installedBoundary,
      status: status,
      hasMoreAtEdge: hasMoreAtEdge,
    );
    if (state.isLoadingMore ||
        !state.hasMoreMessages ||
        state.messages.isEmpty) {
      return older(
        status: PageLoadStatus.skipped,
        hasMoreAtEdge: state.hasMoreMessages,
      );
    }
    if (state.messages.length >= kMaxLoadedMessagesHard) {
      return older(
        status: PageLoadStatus.skipped,
        hasMoreAtEdge: state.hasMoreMessages,
      );
    }
    final String requestedBeforeId = state.messages.first.id;
    // Fork: nor does a page from before a new session go with what is checked in it (tyne-chat/tyne#1430).
    final int forkAsked = _forkNews.mark();
    bool isStale() =>
        state.channelId != channelId ||
        state.windowEpoch != entryEpoch ||
        _forkNews.beganSince(forkAsked);
    state = state.copyWith(isLoadingMore: true, messageLoadFailed: false);
    final int fetchOrdinal = _ctx.mutations.beginPageFetch();
    _loadingMoreOwner = fetchOrdinal;
    try {
      final repo = ref.read(messageRepositoryProvider);
      talker.debug('[ChatPagination] older request oldest=$requestedBeforeId');
      final bool cacheIsStale =
          _ctx.sync.messagesNeedResync(channelId) && !isLinkDown(ref);
      final String? segmentOldestId = cacheIsStale
          ? null
          : (await _storedSegmentContaining(
              channelId,
              requestedBeforeId,
            ))?.oldest;
      if (canServeOlderFromCache(
        windowOldestId: requestedBeforeId,
        contigOldestId: segmentOldestId,
      )) {
        final cachedPage = await repo.getCachedMessagesBefore(
          channelId,
          requestedBeforeId,
          limit: kPageSize,
        );
        if (isStale()) {
          return older(
            status: PageLoadStatus.superseded,
            requestCursor: requestedBeforeId,
            hasMoreAtEdge: state.hasMoreMessages,
          );
        }
        final olderInRange = cachedPage
            .where((m) => compareSnowflakeIds(m.id, segmentOldestId) >= 0)
            .toList();
        if (olderInRange.isNotEmpty) {
          final WindowPageResult result = applyOlderPage(
            window: MessageWindowSnapshot(
              messages: state.messages,
              hasMoreOlder: state.hasMoreMessages,
              hasMoreNewer: state.hasMoreNewerMessages,
            ),
            page: _forkWithTold(olderInRange, before: requestedBeforeId),
            requestedBeforeId: requestedBeforeId,
            pageIndicatesMoreOlder: true,
          );
          switch (result) {
            case WindowPageSuperseded():
              talker.debug('[ChatPagination] older page superseded');
              _releaseLoadingMore(fetchOrdinal);
              return older(
                status: PageLoadStatus.superseded,
                requestCursor: requestedBeforeId,
                hasMoreAtEdge: state.hasMoreMessages,
              );
            case WindowPageApplied(:final window):
              if (isStale()) {
                return older(
                  status: PageLoadStatus.superseded,
                  requestCursor: requestedBeforeId,
                  hasMoreAtEdge: state.hasMoreMessages,
                );
              }
              state = state.copyWith(
                write: (
                  messages: _ctx.mutations.finalizeLoadedMessages(
                    channelId,
                    window.messages,
                    fetchOrdinal,
                  ),
                  origin: MessagesOrigin.olderPage,
                ),
                hasMoreMessages: window.hasMoreOlder,
                hasMoreNewerMessages: window.hasMoreNewer,
                messageLoadFailed: false,
              );
              _releaseLoadingMore(fetchOrdinal);
              unawaited(
                _ctx.realtime.onMessageBatchLoaded(
                  channelId: channelId,
                  messages: olderInRange,
                ),
              );
              return older(
                status: PageLoadStatus.applied,
                requestCursor: requestedBeforeId,
                installedBoundary: window.messages.first.id,
                hasMoreAtEdge: window.hasMoreOlder,
              );
          }
        }
      }
      final page = await repo.loadMessagePage(
        channelId: channelId,
        before: requestedBeforeId,
        limit: kPageSize,
      );
      await _ctx.mutations.forkSyncOverlaidReactionsToDatabase(
        channelId,
        page.messages,
        fetchOrdinal,
      );
      if (isStale()) {
        return older(
          status: PageLoadStatus.superseded,
          requestCursor: requestedBeforeId,
          hasMoreAtEdge: state.hasMoreMessages,
        );
      }
      final WindowPageResult result = applyOlderPage(
        window: MessageWindowSnapshot(
          messages: state.messages,
          hasMoreOlder: state.hasMoreMessages,
          hasMoreNewer: state.hasMoreNewerMessages,
        ),
        page: _forkWithTold(
          page.messages,
          before: requestedBeforeId,
          reachesStart: page.messages.length < kPageSize,
        ),
        requestedBeforeId: requestedBeforeId,
        pageIndicatesMoreOlder: page.messages.length >= kPageSize,
      );
      switch (result) {
        case WindowPageSuperseded():
          talker.debug('[ChatPagination] older page superseded');
          _releaseLoadingMore(fetchOrdinal);
          return older(
            status: PageLoadStatus.superseded,
            requestCursor: requestedBeforeId,
            hasMoreAtEdge: state.hasMoreMessages,
          );
        case WindowPageApplied(:final window):
          if (isStale()) {
            return older(
              status: PageLoadStatus.superseded,
              requestCursor: requestedBeforeId,
              hasMoreAtEdge: state.hasMoreMessages,
            );
          }
          if (page.messages.isNotEmpty) {
            _ctx.contiguity.extendOlder(channelId, page.messages.first.id);
          }
          _ctx.contiguityTrusted = true;
          state = state.copyWith(
            write: (
              messages: _ctx.mutations.finalizeLoadedMessages(
                channelId,
                window.messages,
                fetchOrdinal,
              ),
              origin: MessagesOrigin.olderPage,
            ),
            hasMoreMessages: window.hasMoreOlder,
            hasMoreNewerMessages: window.hasMoreNewer,
            messageLoadFailed: false,
          );
          _releaseLoadingMore(fetchOrdinal);
          talker.debug(
            '[ChatPagination] older loaded count=${page.messages.length} '
            'hasMore=${window.hasMoreOlder}',
          );
          unawaited(
            _ctx.realtime.onMessageBatchLoaded(
              channelId: channelId,
              messages: page.messages,
              embeddedReplyParents: page.embeddedReplyParents,
            ),
          );
          return older(
            status: page.messages.isEmpty
                ? PageLoadStatus.empty
                : PageLoadStatus.applied,
            requestCursor: requestedBeforeId,
            installedBoundary: page.messages.isEmpty
                ? null
                : window.messages.first.id,
            hasMoreAtEdge: window.hasMoreOlder,
          );
      }
    } on Exception catch (e) {
      talker.warning('[ChatPagination] older load failed', e);
      _releaseLoadingMore(fetchOrdinal);
      if (!isStale()) {
        state = state.copyWith(messageLoadFailed: true);
      }
      return older(
        status: PageLoadStatus.failed,
        requestCursor: requestedBeforeId,
        hasMoreAtEdge: state.hasMoreMessages,
      );
    } finally {
      _ctx.mutations.endPageFetch(fetchOrdinal);
      _releaseLoadingMore(fetchOrdinal);
    }
  }

  Future<PageLoadResult> loadNewer() async {
    final String channelId = state.channelId;
    final int entryEpoch = state.windowEpoch;
    PageLoadResult newer({
      required PageLoadStatus status,
      required bool hasMoreAtEdge,
      String? requestCursor,
      String? installedBoundary,
    }) => PageLoadResult(
      channelId: channelId,
      windowEpoch: entryEpoch,
      requestCursor: requestCursor,
      installedBoundary: installedBoundary,
      status: status,
      hasMoreAtEdge: hasMoreAtEdge,
    );
    if (state.isLoadingNewer ||
        !state.hasMoreNewerMessages ||
        state.messages.isEmpty) {
      return newer(
        status: PageLoadStatus.skipped,
        hasMoreAtEdge: state.hasMoreNewerMessages,
      );
    }
    if (state.messages.length >= kMaxLoadedMessagesHard) {
      return newer(
        status: PageLoadStatus.skipped,
        hasMoreAtEdge: state.hasMoreNewerMessages,
      );
    }
    final String? requestedAfterId = newestServerBackedMessageId(
      state.messages,
    );
    if (requestedAfterId == null) {
      return newer(
        status: PageLoadStatus.skipped,
        hasMoreAtEdge: state.hasMoreNewerMessages,
      );
    }
    // Fork: nor does a page from before a new session go with what is checked in it (tyne-chat/tyne#1430).
    final int forkAsked = _forkNews.mark();
    bool isStale() =>
        state.channelId != channelId ||
        state.windowEpoch != entryEpoch ||
        _forkNews.beganSince(forkAsked);
    state = state.copyWith(isLoadingNewer: true, messageLoadFailed: false);
    final int fetchOrdinal = _ctx.mutations.beginPageFetch();
    _loadingNewerOwner = fetchOrdinal;
    try {
      final repo = ref.read(messageRepositoryProvider);
      talker.debug('[ChatPagination] newer request newest=$requestedAfterId');
      final String? segmentNewestId = _ctx.sync.messagesNeedResync(channelId)
          ? null
          : (await _storedSegmentContaining(
              channelId,
              requestedAfterId,
            ))?.newest;
      if (canServeNewerFromCache(
        windowNewestId: requestedAfterId,
        contigNewestId: segmentNewestId,
      )) {
        final cachedPage = await repo.getCachedMessagesAfter(
          channelId,
          requestedAfterId,
          limit: kPageSize,
        );
        if (isStale()) {
          return newer(
            status: PageLoadStatus.superseded,
            requestCursor: requestedAfterId,
            hasMoreAtEdge: state.hasMoreNewerMessages,
          );
        }
        final newerInRange = cachedPage
            .where((m) => compareSnowflakeIds(m.id, segmentNewestId) <= 0)
            .toList();
        if (newerInRange.isNotEmpty &&
            newerInRange.length == cachedPage.length) {
          final bool pageIndicatesMoreNewer =
              (await hasNewerMessagesThanChannel(
                newerInRange.last.id,
                detachedWindow: true,
              )).hasMoreNewer;
          if (isStale()) {
            return newer(
              status: PageLoadStatus.superseded,
              requestCursor: requestedAfterId,
              hasMoreAtEdge: state.hasMoreNewerMessages,
            );
          }
          final WindowPageResult result = applyNewerPage(
            window: MessageWindowSnapshot(
              messages: state.messages,
              hasMoreOlder: state.hasMoreMessages,
              hasMoreNewer: state.hasMoreNewerMessages,
            ),
            page: _forkWithTold(newerInRange, after: requestedAfterId),
            requestedAfterId: requestedAfterId,
            pageIndicatesMoreNewer:
                pageIndicatesMoreNewer ||
                _forkNews.hasToldAfter(channelId, newerInRange.last.id),
          );
          switch (result) {
            case WindowPageSuperseded():
              talker.debug('[ChatPagination] newer page superseded');
              _releaseLoadingNewer(fetchOrdinal);
              return newer(
                status: PageLoadStatus.superseded,
                requestCursor: requestedAfterId,
                hasMoreAtEdge: state.hasMoreNewerMessages,
              );
            case WindowPageApplied(:final window):
              if (isStale()) {
                return newer(
                  status: PageLoadStatus.superseded,
                  requestCursor: requestedAfterId,
                  hasMoreAtEdge: state.hasMoreNewerMessages,
                );
              }
              state = state.copyWith(
                write: (
                  messages: _ctx.mutations.finalizeLoadedMessages(
                    channelId,
                    window.messages,
                    fetchOrdinal,
                  ),
                  origin: MessagesOrigin.newerPage,
                ),
                hasMoreMessages: window.hasMoreOlder,
                hasMoreNewerMessages: window.hasMoreNewer,
                messageLoadFailed: false,
              );
              _releaseLoadingNewer(fetchOrdinal);
              unawaited(
                _ctx.realtime.onMessageBatchLoaded(
                  channelId: channelId,
                  messages: window.messages,
                ),
              );
              return newer(
                status: PageLoadStatus.applied,
                requestCursor: requestedAfterId,
                installedBoundary: newestServerBackedMessageId(window.messages),
                hasMoreAtEdge: window.hasMoreNewer,
              );
          }
        }
      }
      final page = await repo.loadMessagePage(
        channelId: channelId,
        after: requestedAfterId,
        limit: kPageSize,
      );
      await _ctx.mutations.forkSyncOverlaidReactionsToDatabase(
        channelId,
        page.messages,
        fetchOrdinal,
      );
      if (isStale()) {
        return newer(
          status: PageLoadStatus.superseded,
          requestCursor: requestedAfterId,
          hasMoreAtEdge: state.hasMoreNewerMessages,
        );
      }
      final ({bool hasMoreNewer, bool needsTailProbe}) newerConsult =
          await hasNewerMessagesThanChannel(
            page.messages.isEmpty ? requestedAfterId : page.messages.last.id,
            detachedWindow: page.messages.length >= kPageSize,
          );
      final bool tailConfirmed =
          page.messages.isEmpty &&
          _isTailConfirmed(channelId, requestedAfterId);
      final bool pageIndicatesMoreNewer =
          newerConsult.hasMoreNewer && !tailConfirmed;
      if (isStale()) {
        return newer(
          status: PageLoadStatus.superseded,
          requestCursor: requestedAfterId,
          hasMoreAtEdge: state.hasMoreNewerMessages,
        );
      }
      final WindowPageResult result = applyNewerPage(
        window: MessageWindowSnapshot(
          messages: state.messages,
          hasMoreOlder: state.hasMoreMessages,
          hasMoreNewer: state.hasMoreNewerMessages,
        ),
        page: _forkWithTold(page.messages, after: requestedAfterId),
        requestedAfterId: requestedAfterId,
        pageIndicatesMoreNewer:
            pageIndicatesMoreNewer ||
            _forkNews.hasToldAfter(
              channelId,
              page.messages.lastOrNull?.id ?? requestedAfterId,
            ),
      );
      switch (result) {
        case WindowPageSuperseded():
          talker.debug('[ChatPagination] newer page superseded');
          _releaseLoadingNewer(fetchOrdinal);
          return newer(
            status: PageLoadStatus.superseded,
            requestCursor: requestedAfterId,
            hasMoreAtEdge: state.hasMoreNewerMessages,
          );
        case WindowPageApplied(:final window):
          if (isStale()) {
            return newer(
              status: PageLoadStatus.superseded,
              requestCursor: requestedAfterId,
              hasMoreAtEdge: state.hasMoreNewerMessages,
            );
          }
          if (page.messages.isNotEmpty) {
            _ctx.contiguity.extendNewer(channelId, page.messages.last.id);
          }
          _ctx.contiguityTrusted = true;
          state = state.copyWith(
            write: (
              messages: _ctx.mutations.finalizeLoadedMessages(
                channelId,
                window.messages,
                fetchOrdinal,
              ),
              origin: MessagesOrigin.newerPage,
            ),
            hasMoreMessages: window.hasMoreOlder,
            hasMoreNewerMessages: window.hasMoreNewer,
            messageLoadFailed: false,
          );
          _releaseLoadingNewer(fetchOrdinal);
          if (newerConsult.needsTailProbe && !tailConfirmed) {
            confirmProvisionalTail(channelId);
          }
          talker.debug(
            '[ChatPagination] newer loaded count=${page.messages.length} '
            'hasMore=${window.hasMoreNewer}',
          );
          unawaited(
            _ctx.realtime.onMessageBatchLoaded(
              channelId: channelId,
              messages: window.messages,
              embeddedReplyParents: page.embeddedReplyParents,
            ),
          );
          return newer(
            status: page.messages.isEmpty
                ? PageLoadStatus.empty
                : PageLoadStatus.applied,
            requestCursor: requestedAfterId,
            installedBoundary: page.messages.isEmpty
                ? null
                : newestServerBackedMessageId(window.messages),
            hasMoreAtEdge: window.hasMoreNewer,
          );
      }
    } on Exception catch (e) {
      talker.warning('[ChatPagination] newer load failed', e);
      _releaseLoadingNewer(fetchOrdinal);
      if (!isStale()) {
        state = state.copyWith(messageLoadFailed: true);
      }
      return newer(
        status: PageLoadStatus.failed,
        requestCursor: requestedAfterId,
        hasMoreAtEdge: state.hasMoreNewerMessages,
      );
    } finally {
      _ctx.mutations.endPageFetch(fetchOrdinal);
      _releaseLoadingNewer(fetchOrdinal);
    }
  }

  void trimToNewestWindow() {
    if (state.hasMoreNewerMessages ||
        state.messages.length <= kMaxLoadedMessages) {
      return;
    }
    final trim = trimMessageWindow(state.messages, keepNewest: true);
    state = state.copyWith(
      write: (messages: trim.messages, origin: MessagesOrigin.trim),
      hasMoreMessages: trim.droppedOlder || state.hasMoreMessages,
    );
  }

  void trimToSpan({required String firstId, required String lastId}) {
    pendingTrimAround = null;
    if (state.messages.length <= kMaxLoadedMessages) {
      return;
    }
    _writeTrim(
      trimMessageWindowBetween(
        state.messages,
        firstId: firstId,
        lastId: lastId,
      ),
    );
  }

  void _writeTrim(MessageWindowTrim trim) {
    if (identical(trim.messages, state.messages)) {
      return;
    }
    state = state.copyWith(
      write: (messages: trim.messages, origin: MessagesOrigin.trim),
      hasMoreMessages: state.hasMoreMessages || trim.droppedOlder,
      hasMoreNewerMessages: state.hasMoreNewerMessages || trim.droppedNewer,
    );
  }

  void setPendingTrimAround({
    required String channelId,
    required String? messageId,
  }) {
    if (messageId == null) {
      if (pendingTrimAround?.channelId == channelId) {
        pendingTrimAround = null;
      }
      return;
    }
    if (state.channelId != channelId) {
      return;
    }
    pendingTrimAround = (channelId: channelId, messageId: messageId);
  }

  void setUserScrollActive({required String channelId, required bool active}) {
    if (state.channelId != channelId || userScrollActive == active) {
      return;
    }
    userScrollActive = active;
    if (!active && _ctx.sync.pendingSessionResync) {
      _ctx.sync.pendingSessionResync = false;
      unawaited(_ctx.sync.reconcileCurrentChannelFromNetwork());
    }
    // Fork: one may be owed without the flag (tyne-chat/tyne#1460).
    _ctx.sync.forkOwedCheck.check();
  }

  Future<bool> jumpToLatestMessages() async {
    final String channelId = state.channelId;
    if (channelId.isEmpty) {
      return false;
    }
    if (!state.hasMoreNewerMessages) {
      _ctx.navigation.scrollToBottom();
      return true;
    }
    if (_jumpToLatestActive || state.isLoading) {
      return false;
    }
    final int windowGeneration = ++_ctx.windowGeneration;
    final int switchGeneration = _ctx.channelSwitchGeneration;
    bool stillCurrent() =>
        windowGeneration == _ctx.windowGeneration &&
        switchGeneration == _ctx.channelSwitchGeneration;
    _jumpToLatestActive = true;
    final int swapToken = _ctx.realtime.armWindowSwap(channelId);
    final int fetchOrdinal = _ctx.mutations.beginPageFetch();
    state = state.copyWith(isSyncingMessages: true);
    try {
      final page = await ref
          .read(messageRepositoryProvider)
          .loadMessagePage(
            channelId: channelId,
            limit: _kJumpToPresentPageSize,
          );
      if (state.channelId != channelId) {
        return false;
      }
      await _ctx.realtime.hydrateMembersForLoadedMessages(
        channelId,
        page.messages,
        embeddedReplyParents: page.embeddedReplyParents,
      );
      if (state.channelId != channelId) {
        return false;
      }
      final bool applied = await _ctx.realtime.commitWindowSwap(
        swapToken,
        channelId,
        fetchOrdinal,
        stillCurrent,
        () {
          _ctx.contiguity.setVerified(channelId, page.messages);
          _ctx.contiguityTrusted = true;
          final List<Message> pendingLocal = state.messages
              .where(isLocalOnlyMessage)
              .toList();
          state = state.copyWith(
            write: (
              messages: _ctx.mutations.finalizeLoadedMessages(
                channelId,
                mergeMessagesSorted(pendingLocal, page.messages),
                fetchOrdinal,
              ),
              origin: MessagesOrigin.windowSwap,
            ),
            hasMoreMessages: page.messages.length >= _kJumpToPresentPageSize,
            hasMoreNewerMessages: false,
            windowEpoch: state.windowEpoch + 1,
          );
        },
      );
      if (!applied || !stillCurrent()) {
        return false;
      }
      _ctx.realtime.notifyMessageReferencesLoaded(
        channelId: channelId,
        messages: state.messages,
        embeddedReplyParents: page.embeddedReplyParents,
      );
      _ctx.navigation.scrollToBottom();
      return true;
    } on Exception catch (e) {
      talker.warning('[ChatPagination] jump to latest failed', e);
      return false;
    } finally {
      _jumpToLatestActive = false;
      _ctx.mutations.endPageFetch(fetchOrdinal);
      await _ctx.realtime.disarmWindowSwap(swapToken);
      if (stillCurrent() &&
          state.channelId == channelId &&
          state.isSyncingMessages) {
        state = state.copyWith(isSyncingMessages: false);
      }
    }
  }

  Future<String?> _forkStoredPointer(String channelId) async {
    final db.Channel? channel = await ref
        .read(fluxerDatabaseProvider)
        .channelDao
        .getChannelById(channelId);
    if (channel != null) {
      return channel.lastMessageId;
    }
    final db.DmChannel? dmChannel = await ref
        .read(fluxerDatabaseProvider)
        .dmChannelDao
        .getDmChannelById(channelId);
    return dmChannel?.lastMessageId;
  }

  Future<({String oldest, String newest})?> _storedSegmentContaining(
    String channelId,
    String? messageId,
  ) async {
    final int? id = int.tryParse(messageId ?? '');
    if (id == null || !ref.mounted) {
      return null;
    }
    await forkWriteNews();
    final MessageSegmentRange? segment = await ref
        .read(fluxerDatabaseProvider)
        .messageSegmentDao
        .segmentContaining(channelId, id);
    if (segment == null) {
      return null;
    }
    // Fork: a checked channel goes by what this session has seen (tyne-chat/tyne#1430).
    if (ref.mounted && !_ctx.sync.messagesNeedResync(channelId)) {
      final ForkStretch? seen = ref
          .read(fluxerDatabaseProvider)
          .messageDao
          .forkHistory
          .seenPart(channelId, id, (
            oldest: segment.oldest,
            newest: segment.newest,
          ));
      return seen == null
          ? null
          : (oldest: '${seen.oldest}', newest: '${seen.newest}');
    }
    return (
      oldest: segment.oldest.toString(),
      newest: segment.newest.toString(),
    );
  }

  Future<List<Message>> contiguousCachedTail(
    String channelId,
    List<Message> cached,
  ) async {
    final List<Message> serverBacked = <Message>[
      for (final Message message in cached)
        if (!isLocalOnlyMessage(message)) message,
    ];
    if (serverBacked.isEmpty) {
      return cached;
    }
    final ({String oldest, String newest})? segment =
        await _storedSegmentContaining(channelId, serverBacked.last.id);
    if (segment == null) {
      return const <Message>[];
    }
    return <Message>[
      for (final Message message in cached)
        if (isLocalOnlyMessage(message) ||
            compareSnowflakeIds(message.id, segment.oldest) >= 0)
          message,
    ];
  }

  Future<List<Message>> newestStoredRun(
    String channelId, {
    required int limit,
  }) async {
    final MessageSegmentRange? segment = await ref
        .read(fluxerDatabaseProvider)
        .messageSegmentDao
        .newestSegment(channelId);
    if (segment == null || !ref.mounted) {
      return const <Message>[];
    }
    final List<Message> rows = await ref
        .read(messageRepositoryProvider)
        .getCachedMessagesBefore(
          channelId,
          '${segment.newest + 1}',
          limit: limit,
        );
    final String oldest = segment.oldest.toString();
    return <Message>[
      for (final Message message in rows)
        if (compareSnowflakeIds(message.id, oldest) >= 0) message,
    ];
  }

  Future<bool> loadedWindowIsPresent(List<Message> messages) async {
    if (messages.isEmpty) {
      return false;
    }
    final ({bool hasMoreNewer, bool needsTailProbe}) consult =
        await hasNewerMessagesThanChannel(messages.last.id);
    return !consult.hasMoreNewer;
  }

  Future<({bool hasMoreNewer, bool needsTailProbe})>
  hasNewerMessagesThanChannel(
    String messageId, {
    String? channelId,
    bool detachedWindow = false,
    Set<String>? knownLoadedMessageIds,
  }) async {
    final String? lastMessageId = await channelLastMessagePointer(
      channelId ?? state.channelId,
    );
    if (lastMessageId == null || lastMessageId.isEmpty) {
      if (detachedWindow) {
        return const (hasMoreNewer: true, needsTailProbe: false);
      }
      return const (hasMoreNewer: true, needsTailProbe: true);
    }
    final int pointerVsFetchedTail = compareSnowflakeIds(
      lastMessageId,
      messageId,
    );
    if (pointerVsFetchedTail < 0) {
      if (detachedWindow) {
        return const (hasMoreNewer: true, needsTailProbe: false);
      }
      return const (hasMoreNewer: true, needsTailProbe: true);
    }
    if (pointerVsFetchedTail == 0) {
      return const (hasMoreNewer: false, needsTailProbe: false);
    }
    if (detachedWindow) {
      return const (hasMoreNewer: true, needsTailProbe: false);
    }
    if (knownLoadedMessageIds?.contains(lastMessageId) ?? false) {
      return const (hasMoreNewer: true, needsTailProbe: false);
    }
    return const (hasMoreNewer: true, needsTailProbe: true);
  }

  void confirmProvisionalTail(String channelId) {
    final String? windowTailId = newestServerBackedMessageId(state.messages);
    if (windowTailId == null) {
      return;
    }
    final probed = _tailProbeLedger;
    if (probed != null &&
        probed.channelId == channelId &&
        probed.tailId == windowTailId &&
        probed.windowGeneration == _ctx.windowGeneration) {
      talker.debug('[ChatPagination] tail probe deduped tail=$windowTailId');
      return;
    }
    _tailProbeLedger = (
      channelId: channelId,
      tailId: windowTailId,
      windowGeneration: _ctx.windowGeneration,
      confirmed: false,
    );
    final int windowGeneration = _ctx.windowGeneration;
    final int switchGeneration = _ctx.channelSwitchGeneration;
    final int swapToken = _ctx.realtime.armWindowSwap(channelId);
    final int fetchOrdinal = _ctx.mutations.beginPageFetch();
    unawaited(
      _runTailConfirmation(
        channelId: channelId,
        windowTailId: windowTailId,
        swapToken: swapToken,
        fetchOrdinal: fetchOrdinal,
        windowGeneration: windowGeneration,
        switchGeneration: switchGeneration,
      ),
    );
  }

  Future<void> _runTailConfirmation({
    required String channelId,
    required String windowTailId,
    required int swapToken,
    required int fetchOrdinal,
    required int windowGeneration,
    required int switchGeneration,
  }) async {
    bool stillValid() =>
        windowGeneration == _ctx.windowGeneration &&
        switchGeneration == _ctx.channelSwitchGeneration &&
        state.channelId == channelId &&
        newestServerBackedMessageId(state.messages) == windowTailId;
    try {
      final MessageListLoadResult page = await ref
          .read(messageRepositoryProvider)
          .loadMessagePage(channelId: channelId, limit: kPageSize);
      if (!stillValid()) {
        return;
      }
      final String? channelNewestId = newestServerBackedMessageId(
        page.messages,
      );
      if (channelNewestId == null || channelNewestId != windowTailId) {
        talker.debug(
          '[ChatPagination] tail unconfirmed window=$windowTailId '
          'channel=${channelNewestId ?? '<none>'}',
        );
        return;
      }
      final bool applied = await _ctx.realtime.commitWindowSwap(
        swapToken,
        channelId,
        fetchOrdinal,
        stillValid,
        () {
          state = state.copyWith(hasMoreNewerMessages: false);
          _tailProbeLedger = (
            channelId: channelId,
            tailId: windowTailId,
            windowGeneration: windowGeneration,
            confirmed: true,
          );
        },
      );
      if (!applied || !stillValid()) {
        talker.debug('[ChatPagination] tail confirmation superseded');
        return;
      }
      talker.debug('[ChatPagination] tail confirmed at $windowTailId');
    } on Exception catch (e) {
      talker.warning('[ChatPagination] tail confirmation failed', e);
      final probed = _tailProbeLedger;
      if (probed != null &&
          probed.channelId == channelId &&
          probed.tailId == windowTailId) {
        _tailProbeLedger = null;
      }
    } finally {
      _ctx.mutations.endPageFetch(fetchOrdinal);
      await _ctx.realtime.disarmWindowSwap(swapToken);
    }
  }

  ({String channelId, String pointer, String? tailId, Future<bool?> deleted})?
  _pointerDeletionProbe;

  Future<String?> deletedPointerPastTail(
    String channelId,
    String? tailId,
  ) async {
    final String? pointer = await channelLastMessagePointer(channelId);
    if (pointer == null ||
        pointer.isEmpty ||
        compareSnowflakeIds(pointer, tailId) <= 0) {
      return null;
    }
    final probe = _pointerDeletionProbe;
    final Future<bool?> deleted;
    if (probe != null &&
        probe.channelId == channelId &&
        probe.pointer == pointer &&
        probe.tailId == tailId) {
      deleted = probe.deleted;
    } else {
      deleted = _serverHasNothingPastTail(channelId, tailId);
      _pointerDeletionProbe = (
        channelId: channelId,
        pointer: pointer,
        tailId: tailId,
        deleted: deleted,
      );
    }
    final bool? nothingPastTail = await deleted;
    // Fork: "something is left" holds only until that is deleted (tyne-chat/tyne#1313).
    _forkForgetPointerStillThere(deleted, nothingPastTail);
    if (nothingPastTail == null) {
      if (identical(_pointerDeletionProbe?.deleted, deleted)) {
        _pointerDeletionProbe = null;
      }
      return null;
    }
    if (!nothingPastTail) {
      if (ref.mounted &&
          state.channelId == channelId &&
          newestServerBackedMessageId(state.messages) == tailId) {
        _ctx.realtime.markLoadedTailBehind();
      }
      return null;
    }
    if (!ref.mounted) {
      return null;
    }
    final String? current = await channelLastMessagePointer(channelId);
    return current == pointer ? pointer : null;
  }

  Future<bool?> _serverHasNothingPastTail(
    String channelId,
    String? tailId,
  ) async {
    try {
      final MessageListLoadResult page = await ref
          .read(messageRepositoryProvider)
          .loadMessagePage(channelId: channelId, limit: kPageSize);
      final String? newestId = newestServerBackedMessageId(
        _forkWithoutDeleted(channelId, page.messages),
      );
      return newestId == null ||
          (tailId != null && compareSnowflakeIds(newestId, tailId) <= 0);
    } on Exception catch (e) {
      talker.warning('[ChatViewModel] pointer deletion probe failed', e);
      return null;
    }
  }

  void reset() {
    pendingTrimAround = null;
  }

  ForkMessageNews get _forkNews =>
      ref.read(fluxerDatabaseProvider).messageDao.forkNews;

  // Fork: news that came while a page was read has no place in the list before it, and goes there with
  // the page (tyne-chat/tyne#1429).
  List<Message> _forkWithTold(
    List<Message> page, {
    String? before,
    String? after,
    bool reachesStart = false,
  }) => _forkNews.withTold(
    page,
    channelId: state.channelId,
    currentUserId: ref.read(currentUserIdProvider),
    before: before,
    after: after,
    reachesStart: reachesStart,
  );

  // Fork: the gateway's news waits a moment to be written to the database in one go. Whoever reads
  // the history there, or how far it goes, has it written first, or misses what the phone has just
  // been told (tyne-chat/tyne#1431).
  Future<void> forkWriteNews() => ref.read(messageWriteBatcherProvider).flush();

  // Fork: the channel's last message, as far as its history goes. What the database has for it goes
  // back when that message is deleted, maybe past one that never came (tyne-chat/tyne#1432).
  Future<String?> channelLastMessagePointer(String channelId) async {
    await forkWriteNews();
    if (!ref.mounted) {
      return null;
    }
    final ForkSessionHistory history = ref
        .read(fluxerDatabaseProvider)
        .messageDao
        .forkHistory;
    // Without one, whoever asked here asks the server, and has no use for a guess.
    final String? stored = await _forkStoredPointer(channelId);
    return stored == null ? null : history.lastId(channelId, stored);
  }

  // Fork: read by the fork's detached sends (fork_detached_send.dart, tyne-chat/tyne#212).
  bool get forkJumpToLatestActive => _jumpToLatestActive;

  // Fork: per-session fields reset when ChatViewModel rebuilds (tyne-chat/tyne#946).
  void forkResetOnBuild() {
    userScrollActive = false;
    _jumpToLatestActive = false;
    _loadingMoreOwner = null;
    _loadingNewerOwner = null;
    _tailProbeLedger = null;
    _pointerDeletionProbe = null;
  }

  // Fork: deletedPointerPastTail remembers the server's answer for as long as
  // the pointer and the list's last message stay the same. That holds for
  // "nothing is left past the tail", but "something is left" ends when that
  // message is deleted, and READY brings a deleted message's pointer back.
  // Reused, it marked the list as behind each time the list had caught up, so
  // the chat flickered and asked for newer messages without end
  // (tyne-chat/tyne#1313). Such an answer is forgotten, so the next check asks.
  void _forkForgetPointerStillThere(
    Future<bool?> asked,
    bool? nothingPastTail,
  ) {
    if (nothingPastTail == false &&
        identical(_pointerDeletionProbe?.deleted, asked)) {
      _pointerDeletionProbe = null;
    }
  }

  // Fork: confirmProvisionalTail keeps "the list's last message is not the
  // newest", so that empty pages do not each cost another request. That ends
  // when the newer messages are deleted, which the app does not hear of while
  // disconnected, so a resync forgets it. Kept, the placeholders below the last
  // message stayed (tyne-chat/tyne#1314).
  void forkForgetUnconfirmedTail() {
    if (_tailProbeLedger?.confirmed == false) {
      _tailProbeLedger = null;
    }
  }

  // Fork: a page without the messages this chat has already dropped as deleted.
  // The server still sends one until it has handled the delete, and the list
  // will not take it back, so it does not count as something left to load
  // (tyne-chat/tyne#1313).
  List<Message> _forkWithoutDeleted(String channelId, List<Message> page) =>
      <Message>[
        for (final Message message in page)
          if (!_ctx.mutations.forkIsDeleting(message.id) &&
              !_ctx.realtime.forkWasRecentlyDeleted(channelId, message.id))
            message,
      ];
}

const kPageSize = 50;

const _kJumpToPresentPageSize = 50;
