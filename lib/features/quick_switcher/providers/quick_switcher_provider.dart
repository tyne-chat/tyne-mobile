import 'dart:async';

import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/core/router/route_state_providers.dart';
import 'package:fluxer_app/features/auth/providers/account_manager_provider.dart';
import 'package:fluxer_app/features/channels/domain/channel.dart';
import 'package:fluxer_app/features/dm/domain/dm_conversation.dart';
import 'package:fluxer_app/features/guilds/domain/guild.dart';
import 'package:fluxer_app/features/members/domain/member.dart';
import 'package:fluxer_app/features/quick_switcher/data/account_results.dart';
import 'package:fluxer_app/features/quick_switcher/data/channel_resolver.dart';
import 'package:fluxer_app/features/quick_switcher/data/default_input.dart';
import 'package:fluxer_app/features/quick_switcher/data/default_results.dart';
import 'package:fluxer_app/features/quick_switcher/data/general_results.dart';
import 'package:fluxer_app/features/quick_switcher/data/link_results.dart';
import 'package:fluxer_app/features/quick_switcher/data/query_mode_results.dart';
import 'package:fluxer_app/features/quick_switcher/domain/candidate_sets.dart';
import 'package:fluxer_app/features/quick_switcher/domain/destination/search_context.dart';
import 'package:fluxer_app/features/quick_switcher/domain/other_account_index.dart';
import 'package:fluxer_app/features/quick_switcher/domain/query_mode.dart';
import 'package:fluxer_app/features/quick_switcher/domain/quick_switcher_state.dart';
import 'package:fluxer_app/features/quick_switcher/domain/result.dart';
import 'package:fluxer_app/features/quick_switcher/domain/scope.dart';
import 'package:fluxer_app/features/quick_switcher/domain/sheet_tab.dart';
import 'package:fluxer_app/features/quick_switcher/domain/unread_channel.dart';
import 'package:fluxer_app/features/quick_switcher/domain/warm_data.dart';
import 'package:fluxer_app/features/quick_switcher/providers/loader.dart';
import 'package:fluxer_app/features/quick_switcher/providers/recent_channel_visits_provider.dart';
import 'package:fluxer_app/features/quick_switcher/utils/selection.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/shared/utils/unicode_confusables.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

// Fork imports.
// ignore: directives_ordering // Fork: the fork's imports follow upstream's.
import 'package:fluxer_app/features/quick_switcher/providers/fork_recent_channel_cache.dart';

part 'quick_switcher_provider.g.dart';

const Duration _kMemberSearchDebounce = Duration(milliseconds: 300);

@Riverpod(keepAlive: true)
class QuickSwitcher extends _$QuickSwitcher {
  Timer? _memberSearchDebounce;
  List<Member> _memberSearchResults = const <Member>[];
  QuickSwitcherWarmData _warm = const QuickSwitcherWarmData();
  List<QuickSwitcherOtherAccountIndex> _otherAccounts =
      const <QuickSwitcherOtherAccountIndex>[];
  bool _otherAccountsRequested = false;

  QuickSwitcherLoader get _loader => QuickSwitcherLoader(ref);

  // Fork: recents show instantly when the switcher opens.
  late final ForkRecentGuildChannelCache _forkRecentChannels =
      ForkRecentGuildChannelCache(() => ref);

  @override
  QuickSwitcherState build() {
    // Fork: clear stale caches and timers on rebuild so previous workspace/
    // account entries cannot leak into instant results (tyne-chat/tyne#946).
    _forkResetForBuild();
    ref.onDispose(() {
      _memberSearchDebounce?.cancel();
      _memberSearchDebounce = null;
    });
    _forkRecentChannels.listen();
    return const QuickSwitcherState();
  }

  void open(
    FluxerLocalizations l10n, {
    QuickSwitcherScope scope = QuickSwitcherScope.all,
  }) {
    _resetCaches();
    state = QuickSwitcherState(isOpen: true, l10n: l10n, scope: scope);
    unawaited(_loadAccountsAndRecompute());
    if (scope == QuickSwitcherScope.otherAccounts) {
      _recomputeResults();
      return;
    }
    _forkShowInstantResults(l10n);
    unawaited(_warmCandidatesAndRecompute(l10n));
  }

  void close() {
    _memberSearchDebounce?.cancel();
    _resetCaches();
    state = const QuickSwitcherState();
  }

  void _resetCaches() {
    _memberSearchResults = const <Member>[];
    _warm = const QuickSwitcherWarmData();
    _otherAccounts = const <QuickSwitcherOtherAccountIndex>[];
    _otherAccountsRequested = false;
  }

  // Fork: reset mutable fields when the kept-alive notifier rebuilds
  // (tyne-chat/tyne#946).
  void _forkResetForBuild() {
    _memberSearchDebounce?.cancel();
    _memberSearchDebounce = null;
    _resetCaches();
    _forkRecentChannels.reset();
  }

  Channel? guildChannel(String channelId) => _warm.guildChannelsById[channelId];

  DmConversation? conversation(String channelId) =>
      _warm.conversationsById[channelId];

  void setActiveTab(QuickSwitcherSheetTab tab) {
    state = state.copyWith(activeTab: tab);
  }

  void setSelectedIndex(int index) {
    if (index < 0 ||
        index >= state.results.length ||
        index == state.selectedIndex ||
        !isQuickSwitcherExecutable(state.results[index])) {
      return;
    }
    state = state.copyWith(selectedIndex: index);
  }

  void moveSelection(int delta) {
    final int? index = movedQuickSwitcherSelection(
      state.results,
      state.selectedIndex,
      delta,
    );
    if (index != null) {
      state = state.copyWith(selectedIndex: index);
    }
  }

  void setFriendsSearchQuery(String value) {
    state = state.copyWith(friendsSearchQuery: value);
  }

  void setQuery(String query) {
    final QuickSwitcherQueryMode? queryMode = parseQuickSwitcherQueryMode(
      query,
    );
    state = state.copyWith(
      query: query,
      queryMode: queryMode,
      clearQueryMode: queryMode == null,
    );
    _triggerMemberSearchIfNeeded(query, queryMode);
    if (query.trim().isNotEmpty) {
      unawaited(_indexOtherAccountsOnce());
    }
    _recomputeResults(resetSelection: true);
  }

  Future<void> _loadAccountsAndRecompute() async {
    try {
      await ref.read(accountManagerProvider.notifier).loadAccounts();
    } on Object {
      return;
    }
    if (!state.isOpen) {
      return;
    }
    _recomputeResults();
  }

  Future<void> _indexOtherAccountsOnce() async {
    final FluxerLocalizations? l10n = state.l10n;
    if (_otherAccountsRequested || l10n == null) {
      return;
    }
    _otherAccountsRequested = true;
    final List<QuickSwitcherOtherAccountIndex> indexes = await _loader
        .indexOtherAccounts(l10n);
    if (state.isOpen && indexes.isNotEmpty) {
      _otherAccounts = indexes;
      _recomputeResults();
    }
  }

  Future<void> _warmCandidatesAndRecompute(FluxerLocalizations l10n) async {
    final (QuickSwitcherCandidateSets, QuickSwitcherWarmData)? warmed =
        await _loader.warm(l10n, isOpen: () => state.isOpen);
    if (warmed == null) {
      return;
    }
    final (QuickSwitcherCandidateSets sets, QuickSwitcherWarmData warm) =
        warmed;
    _warm = warm;
    if (!ref.mounted) {
      return;
    }
    _forkRecentChannels.refresh(warm.guildChannelsById);
    state = state.copyWith(
      candidateSets: sets,
      unreadByChannelId: <String, QuickSwitcherUnreadChannel>{
        for (final QuickSwitcherUnreadChannel entry in warm.unreadChannels)
          entry.channelId: entry,
      },
    );
    _recomputeResults();
  }

  void _recomputeResults({bool resetSelection = false}) {
    final FluxerLocalizations? l10n = state.l10n;
    if (l10n == null) {
      return;
    }
    if (state.scope == QuickSwitcherScope.otherAccounts) {
      _applyResults(
        generateQuickSwitcherAccountResults(
          search: state.query,
          accounts: _loader.otherAccounts(),
          loaded: _otherAccounts,
          l10n: l10n,
        ),
        resetSelection: resetSelection,
      );
      return;
    }
    final QuickSwitcherCandidateSets? sets = state.candidateSets;
    if (sets == null) {
      return;
    }
    final Guild? activeGuild = _loader.activeGuild();
    final DestinationSearchContext context = DestinationSearchContext(
      sets: sets,
      sources: _warm.sources,
      confusables: unicodeConfusables,
      currentUserId: ref.read(currentUserIdProvider),
      currentGuildId: activeGuild?.id,
    );
    final QuickSwitcherQueryMode? queryMode = state.queryMode;
    final String trimmed = state.query.trim();
    final List<QuickSwitcherResult> results;
    if (queryMode != null) {
      results = generateQuickSwitcherQueryModeResults(
        communityName:
            quickSwitcherUserQueryVariant(state.query) ==
                QuickSwitcherUserQueryVariant.allUsers
            ? null
            : activeGuild?.name,
        queryMode: queryMode,
        search: quickSwitcherQueryModeSearch(state.query),
        context: context,
        l10n: l10n,
        memberSearchResults: _memberSearchResults,
        recentAuthors: _warm.recentAuthors,
        friendNicknameById: _loader.friendNicknames(),
      );
    } else if (trimmed.isEmpty) {
      results = generateQuickSwitcherDefaultResults(
        QuickSwitcherDefaultInput(
          resolver: QuickSwitcherChannelResolver(
            l10n: l10n,
            guildChannelsById: _warm.guildChannelsById,
            conversationsById: _warm.conversationsById,
            guildsById: _loader.guildsById(),
          ),
          recentVisits: ref.read(recentChannelVisitsProvider),
          unreadChannels: _warm.unreadChannels,
          currentChannelId: ref.read(activeChannelIdProvider),
          currentGuildId: activeGuild?.id,
        ),
      );
    } else {
      results = <QuickSwitcherResult>[
        ...linkResultsForQuery(trimmed, l10n),
        ...generateQuickSwitcherGeneralResults(
          search: trimmed,
          context: context,
          l10n: l10n,
        ),
        ...generateQuickSwitcherAccountResults(
          search: trimmed,
          accounts: _loader.otherAccounts(),
          loaded: _otherAccounts,
          l10n: l10n,
        ),
      ];
    }
    _applyResults(results, resetSelection: resetSelection);
  }

  void _applyResults(
    List<QuickSwitcherResult> results, {
    required bool resetSelection,
  }) {
    state = state.copyWith(
      results: results,
      selectedIndex: recomputedQuickSwitcherSelection(
        previousResults: state.results,
        previousIndex: state.selectedIndex,
        results: results,
        resetSelection: resetSelection,
      ),
    );
  }

  void _triggerMemberSearchIfNeeded(
    String query,
    QuickSwitcherQueryMode? queryMode,
  ) {
    _memberSearchDebounce?.cancel();
    if (queryMode != QuickSwitcherQueryMode.user) {
      _memberSearchResults = const <Member>[];
      state = state.copyWith(isLoadingMembers: false);
      return;
    }
    final String rawSearch = quickSwitcherQueryModeSearch(query);
    if (rawSearch.isEmpty) {
      _memberSearchResults = const <Member>[];
      state = state.copyWith(isLoadingMembers: false);
      _recomputeResults();
      return;
    }
    state = state.copyWith(isLoadingMembers: true);
    _memberSearchDebounce = Timer(_kMemberSearchDebounce, () {
      unawaited(_fetchMemberSearch(rawSearch));
    });
  }

  Future<void> _fetchMemberSearch(String rawSearch) async {
    final List<Member> members = await _loader.searchMembers(rawSearch);
    if (!ref.mounted ||
        !state.isOpen ||
        state.queryMode != QuickSwitcherQueryMode.user ||
        quickSwitcherQueryModeSearch(state.query) != rawSearch) {
      return;
    }
    _memberSearchResults = members;
    state = state.copyWith(isLoadingMembers: false);
    _recomputeResults();
  }

  // Fork: shows the recents from the fork's pre-warmed cache until upstream's
  // warm-up has the candidate sets.
  void _forkShowInstantResults(FluxerLocalizations l10n) {
    final List<QuickSwitcherResult> results = _forkRecentChannels
        .instantResults(l10n);
    if (results.isNotEmpty) {
      state = state.copyWith(results: results, selectedIndex: -1);
    }
  }
}
