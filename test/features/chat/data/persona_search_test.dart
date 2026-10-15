import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/data/channel_persona_mention_cache.dart';
import 'package:fluxer_app/features/chat/data/persona_search_ids.dart';
import 'package:fluxer_app/features/search/data/request_builder.dart';
import 'package:fluxer_app/features/search/domain/parse_context.dart';
import 'package:fluxer_app/features/search/domain/parse_hints.dart';
import 'package:fluxer_app/features/search/domain/query.dart';
import 'package:fluxer_app/features/search/domain/suggestion_section.dart';
import 'package:fluxer_app/features/search/domain/token.dart';
import 'package:fluxer_app/features/search/domain/token_kind.dart';
import 'package:fluxer_app/features/search/presentation/widgets/header/fork_persona_sources.dart';
import 'package:fluxer_app/features/search/presentation/widgets/header/suggestions/entry.dart';
import 'package:fluxer_app/features/search/presentation/widgets/mobile/suggestions/fork_personas.dart';
import 'package:fluxer_app/features/search/utils/tokens.dart';
import 'package:fluxer_dart/export.dart';

Map<String, dynamic> _persona(String id, String name, {String owner = '700'}) =>
    <String, dynamic>{
      'id': id,
      'name': name,
      'visibility': 'public',
      'use_count': 0,
      'owner_user_id': owner,
      'owner_username': 'owner$owner',
    };

GlobalSearchMessagesRequest _request({
  required String query,
  SearchParseHints hints = const SearchParseHints(),
  SearchParseContext context = const SearchParseContext(),
  List<SearchToken> tokens = const <SearchToken>[],
}) => buildGlobalSearchMessagesRequest(
  MessageSearchQuery.build(
    channelId: 'c1',
    rawQuery: query,
    hints: hints,
    context: context,
    chipFilters: searchChipFiltersForTokens(tokens),
  ),
);

void main() {
  tearDown(ChannelPersonaMentionCache.instance.clear);

  group('persona search ids', () {
    test('are told apart from account ids', () {
      final List<String> ids = <String>['900', 'persona:501', '901'];

      expect(accountSearchIds(ids), <String>['900', '901']);
      expect(personaSearchIds(ids), <String>['501']);
      expect(isPersonaSearchId('persona:501'), isTrue);
      expect(isPersonaSearchId('900'), isFalse);
      expect(isPersonaSearchId(null), isFalse);
    });
  });

  group('resolvePersonaSearchName', () {
    test('finds the one known persona with a name, in any case', () {
      expect(
        resolvePersonaSearchName(
          'ash',
          known: <Map<String, dynamic>>[
            _persona('501', 'Ash'),
            _persona('502', 'Bo'),
          ],
        ),
        'persona:501',
      );
    });

    test('finds nobody for a name two personas share, or none has', () {
      final List<Map<String, dynamic>> known = <Map<String, dynamic>>[
        _persona('501', 'Ash'),
        _persona('601', 'ash', owner: '701'),
      ];

      expect(resolvePersonaSearchName('Ash', known: known), isNull);
      expect(resolvePersonaSearchName('Cy', known: known), isNull);
      expect(resolvePersonaSearchName('  ', known: known), isNull);
    });
  });

  group('PersonaSearchSuggestion.fromItem', () {
    test(
      'shows the owner tag with a discriminator only when it means something',
      () {
        final PersonaSearchSuggestion? plain = PersonaSearchSuggestion.fromItem(
          <String, dynamic>{
            ..._persona('501', 'Ash'),
            'owner_discriminator': '0000',
          },
        );
        final PersonaSearchSuggestion? tagged =
            PersonaSearchSuggestion.fromItem(<String, dynamic>{
              ..._persona('501', 'Ash'),
              'owner_discriminator': '0042',
            });

        expect(plain?.ownerTag, 'owner700');
        expect(tagged?.ownerTag, 'owner700#0042');
        expect(plain?.searchId, 'persona:501');
      },
    );

    test('skips an item without an id, owner or name', () {
      expect(
        PersonaSearchSuggestion.fromItem(<String, dynamic>{'name': 'Ash'}),
        isNull,
      );
    });
  });

  group('the search request', () {
    test('sends a persona the header field remembered under its name', () {
      final GlobalSearchMessagesRequest request = _request(
        query: 'from:Ash -mentions:Bo',
        hints: const SearchParseHints(
          usersByTag: <String, String>{
            'Ash': 'persona:501',
            'Bo': 'persona:502',
          },
        ),
      );

      expect(request.personaId, <String>['501']);
      expect(request.excludePersonaMentions, <String>['502']);
      expect(request.authorId, isNull);
      expect(request.excludeMentions, isNull);
    });

    test('sends accounts and personas named together in their own fields', () {
      final GlobalSearchMessagesRequest request = _request(
        query: 'from:Ash from:alice',
        hints: const SearchParseHints(
          usersByTag: <String, String>{'Ash': 'persona:501', 'alice': '900'},
        ),
      );

      expect(request.authorId, <String>['900']);
      expect(request.personaId, <String>['501']);
    });

    test('sends the personas of picked search tokens', () {
      final PersonaSearchSuggestion ash = PersonaSearchSuggestion.fromItem(
        _persona('501', 'Ash'),
      )!;
      final GlobalSearchMessagesRequest request = _request(
        query: '',
        tokens: <SearchToken>[
          personaSearchToken(SearchTokenKind.from, ash),
          personaSearchToken(SearchTokenKind.mentions, ash),
          const SearchToken(kind: SearchTokenKind.from, value: '900'),
        ],
      );

      expect(request.authorId, <String>['900']);
      expect(request.personaId, <String>['501']);
      expect(request.personaMentions, <String>['501']);
      expect(request.mentions, isNull);
    });

    test('takes a typed name for a persona only when no account has it', () {
      ChannelPersonaMentionCache.instance.setChannelPersonas(
        'c1',
        <Map<String, dynamic>>[_persona('501', 'ash')],
      );

      expect(_request(query: 'from:ash').personaId, <String>['501']);

      final GlobalSearchMessagesRequest account = _request(
        query: 'from:ash',
        context: SearchParseContext(
          resolveUserByTag: (String tag) => tag == 'ash' ? '900' : null,
        ),
      );
      expect(account.authorId, <String>['900']);
      expect(account.personaId, isNull);
    });
  });

  group('personaSuggestionEntries', () {
    test('puts a personas header before the personas, picked as users', () {
      final PersonaSearchSuggestion ash = PersonaSearchSuggestion.fromItem(
        _persona('501', 'Ash'),
      )!;
      final List<HeaderSearchSuggestion> entries = personaSuggestionEntries(
        <PersonaSearchSuggestion>[ash],
        title: 'Personas',
        filterKey: 'mentions',
      );

      expect(entries, hasLength(2));
      expect(entries.first.isSectionHeader, isTrue);
      expect(entries.first.label, 'Personas');
      expect(entries.last.section, SearchSuggestionSection.users);
      expect(entries.last.userId, 'persona:501');
      expect(entries.last.value, 'Ash');
      expect(entries.last.filterKey, 'mentions');
      expect(
        personaSuggestionEntries(
          const <PersonaSearchSuggestion>[],
          title: 'Personas',
          filterKey: 'from',
        ),
        isEmpty,
      );
    });
  });
}
