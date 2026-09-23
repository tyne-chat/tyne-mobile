import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/channels/domain/channel.dart';
import 'package:fluxer_app/features/guilds/domain/guild.dart';
import 'package:fluxer_app/features/quick_switcher/data/general_results.dart';
import 'package:fluxer_app/features/quick_switcher/domain/candidate_sets.dart';
import 'package:fluxer_app/features/quick_switcher/domain/result.dart';

import '../../../helpers/test_l10n.dart';
import '../quick_switcher_fixtures.dart';

// One list of every category's matches by rank, cut to 100, and names behind
// an emoji ranked as plain names (tyne-chat/tyne#1248).

const List<Channel> _lounges = <Channel>[
  Channel(id: '10', guildId: 'g1', name: '😶 Nonverbal Lounge'),
  Channel(id: '11', guildId: 'g1', name: '💬 Lounge'),
  Channel(id: '12', guildId: 'g1', name: 'Lounge'),
];

void main() {
  group('generateQuickSwitcherGeneralResults', () {
    test('ranks every category in full together and keeps the best 100', () {
      final QuickSwitcherCandidateSets sets = testCandidateSets(
        channels: <Channel>[
          for (int i = 0; i < 120; i++)
            Channel(id: '${1000 + i}', guildId: 'g1', name: 'topic-$i'),
        ],
        guilds: const <Guild>[
          testGuild,
          Guild(id: 'g3', name: 'Topic'),
        ],
      );

      final List<QuickSwitcherResult> results =
          generateQuickSwitcherGeneralResults(
            search: 'topic',
            context: testSearchContext(sets),
            l10n: testL10n,
          );

      expect(results, hasLength(100));
      expect(results.first, isA<QuickSwitcherGuildResult>());
      expect(
        results.skip(1),
        everyElement(isA<QuickSwitcherTextChannelResult>()),
      );
    });

    test('lists "💬 Lounge" with "Lounge", above other lounges', () {
      final QuickSwitcherCandidateSets sets = testCandidateSets(
        channels: _lounges,
        guilds: const <Guild>[testGuild],
      );

      final List<QuickSwitcherResult> results =
          generateQuickSwitcherGeneralResults(
            search: 'lounge',
            context: testSearchContext(sets),
            l10n: testL10n,
          );

      final List<String> titles = resultTitles(results);
      expect(titles.take(2), unorderedEquals(<String>['💬 Lounge', 'Lounge']));
      expect(titles.last, '😶 Nonverbal Lounge');
    });

    test('a channel used much more still comes first, as over "Lounge"', () {
      final QuickSwitcherCandidateSets sets = testCandidateSets(
        channels: _lounges,
        guilds: const <Guild>[testGuild],
      );

      final List<QuickSwitcherResult> results =
          generateQuickSwitcherGeneralResults(
            search: 'lounge',
            context: testSearchContext(
              sets,
              frecency: testFrecency(<String>['10']),
            ),
            l10n: testL10n,
          );

      final List<String> titles = resultTitles(results);
      expect(titles.first, '😶 Nonverbal Lounge');
      expect(titles.skip(1), unorderedEquals(<String>['💬 Lounge', 'Lounge']));
    });
  });
}
