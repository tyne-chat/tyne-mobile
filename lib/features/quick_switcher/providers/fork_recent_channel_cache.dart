import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/router/route_state_providers.dart';
import 'package:fluxer_app/features/channels/domain/channel.dart';
import 'package:fluxer_app/features/dm/domain/dm_conversation.dart';
import 'package:fluxer_app/features/dm/providers/dm_view_model.dart';
import 'package:fluxer_app/features/quick_switcher/data/channel_resolver.dart';
import 'package:fluxer_app/features/quick_switcher/data/default_input.dart';
import 'package:fluxer_app/features/quick_switcher/data/default_results.dart';
import 'package:fluxer_app/features/quick_switcher/domain/recent_channel_visit.dart';
import 'package:fluxer_app/features/quick_switcher/domain/result.dart';
import 'package:fluxer_app/features/quick_switcher/domain/unread_channel.dart';
import 'package:fluxer_app/features/quick_switcher/providers/loader.dart';
import 'package:fluxer_app/features/quick_switcher/providers/quick_switcher_providers.dart';
import 'package:fluxer_app/features/quick_switcher/providers/recent_channel_visits_provider.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';

/// Fork: a pre-warmed cache of the guild [Channel]s in the recent visits list,
/// populated at boot and on each navigation, so the Quick Switcher can show
/// its recents synchronously when it opens, before upstream's warm-up has
/// queried the database.
///
/// It reads the notifier's current [Ref] each time: the notifier outlives a
/// rebuild, and the [Ref] of the build before is disposed.
class ForkRecentGuildChannelCache {
  ForkRecentGuildChannelCache(this._readRef);

  final Ref Function() _readRef;
  final Map<String, Channel> _channelsById = <String, Channel>{};
  int _epoch = 0;

  Ref get _ref => _readRef();

  /// Forgets the cached channels, and the answers of warm-ups still on their
  /// way, when the switcher's notifier rebuilds (tyne-chat/tyne#946).
  void reset() {
    _epoch += 1;
    _channelsById.clear();
  }

  /// Warms the cache now and whenever the recent visits change (their load
  /// from disk and each recorded visit).
  void listen() {
    _ref.listen<List<RecentChannelVisit>>(recentChannelVisitsProvider, (
      List<RecentChannelVisit>? _,
      List<RecentChannelVisit> next,
    ) {
      unawaited(_warm(next));
    });
    unawaited(_warm(_ref.read(recentChannelVisitsProvider)));
  }

  /// Refreshes the cached channels from upstream's warm-up, so the next open
  /// shows the freshest names and icons.
  void refresh(Map<String, Channel> guildChannelsById) {
    for (final RecentChannelVisit visit in _ref.read(
      recentChannelVisitsProvider,
    )) {
      final Channel? channel = guildChannelsById[visit.channelId];
      if (channel != null) {
        _channelsById[visit.channelId] = channel;
      }
    }
  }

  /// The default results built from the cache and the in-memory DM
  /// conversations, without a database query.
  List<QuickSwitcherResult> instantResults(FluxerLocalizations l10n) {
    final List<RecentChannelVisit> recentVisits = _ref.read(
      recentChannelVisitsProvider,
    );
    if (recentVisits.isEmpty) {
      return const <QuickSwitcherResult>[];
    }
    final QuickSwitcherLoader loader = QuickSwitcherLoader(_ref);
    final List<DmConversation> conversations = _ref
        .read(dmViewModelProvider)
        .conversations;
    return generateQuickSwitcherDefaultResults(
      QuickSwitcherDefaultInput(
        resolver: QuickSwitcherChannelResolver(
          l10n: l10n,
          guildChannelsById: _channelsById,
          conversationsById: <String, DmConversation>{
            for (final DmConversation convo in conversations) convo.id: convo,
          },
          guildsById: loader.guildsById(),
        ),
        recentVisits: recentVisits,
        unreadChannels: const <QuickSwitcherUnreadChannel>[],
        currentChannelId: _ref.read(activeChannelIdProvider),
        currentGuildId: loader.activeGuild()?.id,
      ),
    );
  }

  /// Fetches the guild channels of any recent visits not cached yet; only
  /// queries the database when there are new channel IDs to resolve.
  Future<void> _warm(List<RecentChannelVisit> visits) async {
    final int epoch = _epoch;
    final Set<String> neededIds = <String>{
      for (final RecentChannelVisit visit in visits)
        if (visit.guildId != null &&
            !_channelsById.containsKey(visit.channelId))
          visit.channelId,
    };
    if (neededIds.isEmpty) {
      return;
    }
    final List<Channel> channels = await _ref
        .read(quickSwitcherRepositoryProvider)
        .getGuildChannels();
    if (!_ref.mounted || epoch != _epoch) {
      return;
    }
    for (final Channel channel in channels) {
      if (neededIds.contains(channel.id)) {
        _channelsById[channel.id] = channel;
      }
    }
  }
}
