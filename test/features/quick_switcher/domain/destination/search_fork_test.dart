import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/quick_switcher/domain/destination/channel_candidate.dart';
import 'package:fluxer_app/features/quick_switcher/domain/destination/fork_name_search.dart';
import 'package:fluxer_app/features/quick_switcher/domain/destination/guild_candidate.dart';
import 'package:fluxer_app/features/quick_switcher/domain/destination/search.dart';
import 'package:fluxer_app/features/quick_switcher/domain/destination/search_result.dart';

// Names behind an emoji or a symbol rank as plain names (tyne-chat/tyne#1248).

List<String> _ids(List<DestinationSearchResult> results) => <String>[
  for (final DestinationSearchResult result in results) result.id,
];

double _score(List<DestinationSearchResult> results, String id) => results
    .firstWhere((DestinationSearchResult result) => result.id == id)
    .score;

List<DestinationSearchResult> _searchChannels(
  String query,
  List<DestinationChannelCandidate> channels,
) => searchDestinationChannels(
  query: query,
  channels: channels,
  voiceOnly: false,
  weights: const <String, double>{},
  limit: 100,
);

const List<DestinationChannelCandidate> _lounges =
    <DestinationChannelCandidate>[
      DestinationChannelCandidate(
        id: 'nonverbal',
        name: '😶 Nonverbal Lounge',
        isVoice: false,
        guildName: 'Temple of Seraphim',
      ),
      DestinationChannelCandidate(
        id: 'emoji',
        name: '💬 Lounge',
        isVoice: false,
        guildName: 'Temple of Seraphim',
      ),
      DestinationChannelCandidate(
        id: 'plain',
        name: 'Lounge',
        isVoice: false,
        guildName: 'Other',
      ),
    ];

void main() {
  group('forkNameFromFirstLetter', () {
    test('starts the name at its first letter or digit', () {
      expect(forkNameFromFirstLetter('💬 lounge'), 'lounge');
      expect(forkNameFromFirstLetter('#general'), 'general');
      expect(forkNameFromFirstLetter('・2026 plans'), '2026 plans');
    });

    test('is null for a name that starts with a letter or has none', () {
      expect(forkNameFromFirstLetter('lounge'), isNull);
      expect(forkNameFromFirstLetter('🎉'), isNull);
    });
  });

  group('searchDestinationChannels', () {
    test('scores "💬 Lounge" as "Lounge" for "lounge"', () {
      final List<DestinationSearchResult> results = _searchChannels(
        'lounge',
        _lounges,
      );

      expect(_ids(results), <String>['emoji', 'plain', 'nonverbal']);
      expect(_score(results, 'emoji'), _score(results, 'plain'));
      expect(_score(results, 'emoji'), 10 * kDestinationScoreScale);
    });

    test('counts the start of the name after the emoji as a prefix', () {
      final List<DestinationSearchResult> results = _searchChannels(
        'lou',
        _lounges,
      );

      expect(_score(results, 'emoji'), 7 * kDestinationScoreScale);
      expect(_score(results, 'nonverbal'), 5 * kDestinationScoreScale);
    });

    test('ranks "#general" above "general-chat" for "general"', () {
      final List<DestinationSearchResult> results =
          _searchChannels('general', const <DestinationChannelCandidate>[
            DestinationChannelCandidate(
              id: 'chat',
              name: 'general-chat',
              isVoice: false,
            ),
            DestinationChannelCandidate(
              id: 'hash',
              name: '#general',
              isVoice: false,
            ),
          ]);

      expect(_ids(results), <String>['hash', 'chat']);
    });

    test('still finds a channel by the emoji in its name', () {
      expect(_ids(_searchChannels('💬', _lounges)), <String>['emoji']);
      expect(
        _ids(
          _searchChannels('🎉', const <DestinationChannelCandidate>[
            DestinationChannelCandidate(
              id: 'party',
              name: '🎉',
              isVoice: false,
            ),
          ]),
        ),
        <String>['party'],
      );
    });

    test('narrows by one word of the channel and one of its server', () {
      final List<DestinationSearchResult> results =
          _searchChannels('temple lounge', const <DestinationChannelCandidate>[
            DestinationChannelCandidate(
              id: 'temple',
              name: '💬 Lounge',
              isVoice: false,
              guildName: 'Temple of Seraphim',
            ),
            DestinationChannelCandidate(
              id: 'personal',
              name: '💬 Lounge',
              isVoice: false,
              guildName: 'Seraphim (Personal)',
            ),
          ]);

      expect(_ids(results), <String>['temple']);
    });
  });

  group('searchDestinationGuilds', () {
    test('scores "🌸 Garden" as "Garden" for "garden"', () {
      final List<DestinationSearchResult> results = searchDestinationGuilds(
        query: 'garden',
        guilds: const <DestinationGuildCandidate>[
          DestinationGuildCandidate(id: 'gardeners', name: 'Gardeners'),
          DestinationGuildCandidate(id: 'emoji', name: '🌸 Garden'),
        ],
        weights: const <String, double>{},
        excludedIds: const <String>{},
        limit: 10,
      );

      expect(_ids(results), <String>['emoji', 'gardeners']);
      expect(_score(results, 'emoji'), 10 * kDestinationScoreScale);
    });
  });
}
