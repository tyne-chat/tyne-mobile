// SPDX-License-Identifier: AGPL-3.0-or-later

// Who speaks never depends on the order of the persona list or on how an emoji
// is written, and a match never takes more out of the text than the tag. All of
// it is proved for every text in the Lean model next to the web's matcher
// (tyne-chat/tyne, `fluxer_common/js/fluxer-schema/formal/`); these are the
// cases that failed.

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/profile/domain/persona.dart';
import 'package:fluxer_app/features/profile/domain/persona_matcher.dart';
import 'package:fluxer_app/features/ui/input/emoji_inline_token.dart';
import 'package:fluxer_app/shared/utils/emoji/emoji_registry.dart';
import 'package:fluxer_app/shared/utils/emoji/emoji_utils.dart';

Persona _persona(String id, {String? prefix, String? suffix}) => Persona(
  id: id,
  name: id,
  personaTags: <PersonaTag>[PersonaTag(prefix: prefix, suffix: suffix)],
);

/// Who says [text], with the personas in the order given and in reverse.
List<String?> _speakers(
  String text,
  List<Persona> personas, {
  bool hasAttachments = false,
}) => <String?>[
  for (final List<Persona> order in <List<Persona>>[
    personas,
    personas.reversed.toList(),
  ])
    matchPersona(text, order, null, hasAttachments: hasAttachments).persona?.id,
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(EmojiRegistry.preload);

  group('two personas whose tags are one emoji written in two ways', () {
    final List<Persona> personas = <Persona>[
      _persona('1', prefix: ':dragon:'),
      _persona('2', prefix: '🐉'),
    ];

    // The picker writes `:dragon:` and a keyboard 🐉, and both show 🐉.
    test('the one saved with the emoji speaks, however it is written', () {
      expect(_speakers('🐉 hello', personas), <String>['2', '2']);
      expect(_speakers(':dragon: hello', personas), <String>['2', '2']);
    });

    test('the older persona speaks when both tags are names', () {
      final List<Persona> thumbs = <Persona>[
        _persona('20', prefix: ':thumbsup:'),
        _persona('9', prefix: ':+1:'),
      ];
      expect(_speakers('👍 hello', thumbs), <String>['9', '9']);
      expect(_speakers(':thumbsup: hello', thumbs), <String>['9', '9']);
    });
  });

  test('every emoji of the table is one character, however it is written', () {
    final List<String> wrong = <String>[];
    int seen = 0;
    for (final EmojiEntry entry in EmojiRegistry.allEmojis) {
      for (final (int index, String emoji) in <String>[
        entry.surrogates,
        ...entry.skinSurrogates,
      ].indexed) {
        seen++;
        final List<Persona> personas = <Persona>[_persona('1', prefix: emoji)];
        for (final String written in <String>[
          emoji,
          emoji.replaceAll('\uFE0F', ''),
          // What the picker writes.
          buildEmojiWireToken(entry.primaryName, emoji),
          if (index <= kSkinToneSurrogates.length)
            for (final String name in entry.names)
              ':$name${index == 0 ? '' : '::skin-tone-$index'}:',
        ]) {
          final MatchResult result = matchPersona(
            '${written}hi',
            personas,
            null,
            hasAttachments: false,
          );
          if (result.persona?.id != '1' || result.strippedContent != 'hi') {
            wrong.add('$written for $emoji');
          }
        }
      }
    }
    expect(seen, greaterThan(3000));
    expect(wrong, isEmpty);
  });

  test('spaces at the ends of a saved tag do not count', () {
    final List<Persona> personas = <Persona>[
      _persona('1', suffix: 'aa'),
      _persona('2', suffix: 'a '),
    ];
    expect(_speakers('aa ', personas, hasAttachments: true), <String>[
      '1',
      '1',
    ]);
    expect(
      _speakers(' hello', <Persona>[
        _persona('1', prefix: ' '),
        _persona('2', prefix: ' '),
      ]),
      <String?>[null, null],
    );
  });

  test('one character is never both halves of a tag', () {
    final List<Persona> personas = <Persona>[
      _persona('1', prefix: '-', suffix: '-'),
    ];
    for (final String text in <String>['-', ' -', '- ', ' - ']) {
      final MatchResult result = matchPersona(
        text,
        personas,
        null,
        hasAttachments: true,
      );
      expect(result.matched, isFalse, reason: '"$text"');
      expect(result.strippedContent, text);
    }
    expect(
      matchPersona(' -- ', personas, null, hasAttachments: true).persona?.id,
      '1',
    );
  });

  test('a tag is unfinished while any name of its emoji is typed', () {
    final List<Persona> personas = <Persona>[
      _persona('1', prefix: ':fox:'),
      _persona('2', prefix: '🐉'),
      _persona('3', prefix: '🐉!'),
    ];
    for (final (String text, bool unfinished) in <(String, bool)>[
      (':', true),
      (':drag', true),
      (':fox_f', true),
      ('🐉', true),
      (':dragon:', true),
      ('🐉!', false),
      (':fox:', false),
      ('🦊', false),
      (':cat', false),
      (':drag hi', false),
    ]) {
      expect(
        isUnfinishedPersonaTag(text, personas, null),
        unfinished,
        reason: text,
      );
    }
  });
}
