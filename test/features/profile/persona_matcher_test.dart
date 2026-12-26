import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/profile/domain/persona.dart';
import 'package:fluxer_app/features/profile/domain/persona_matcher.dart';
import 'package:fluxer_app/shared/utils/emoji/emoji_registry.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await EmojiRegistry.preload();
  });

  const alice = Persona(
    id: 'persona_alice',
    name: 'Alice',
    personaTags: [PersonaTag(prefix: 'A:')],
  );

  const bob = Persona(
    id: 'persona_bob',
    name: 'Bob',
    personaTags: [
      PersonaTag(prefix: 'B:'),
      PersonaTag(suffix: '-B'),
    ],
  );

  const bracketMan = Persona(
    id: 'persona_bracket',
    name: 'BracketMan',
    personaTags: [PersonaTag(prefix: '[', suffix: ']')],
  );

  const doubleBracketMan = Persona(
    id: 'persona_double_bracket',
    name: 'DoubleBracketMan',
    personaTags: [PersonaTag(prefix: '[[', suffix: ']]')],
  );

  const longAlice = Persona(
    id: 'persona_alice_long',
    name: 'AliceLong',
    personaTags: [PersonaTag(prefix: 'ALICE:')],
  );

  const dragon = Persona(
    id: 'persona_dragon',
    name: 'Knightmoon',
    personaTags: [PersonaTag(prefix: '🐉')],
  );

  const fox = Persona(
    id: 'persona_fox',
    name: 'FoxBoy',
    personaTags: [PersonaTag(prefix: ':fox:')],
  );

  final List<Persona> personas = [
    alice,
    bob,
    bracketMan,
    doubleBracketMan,
    longAlice,
    dragon,
    fox,
  ];

  group('PersonaMatcher', () {
    test('matches prefix persona tag and strips prefix', () {
      final res = matchPersona(
        'A: hello world',
        personas,
        null,
        hasAttachments: false,
      );
      expect(res.matched, isTrue);
      expect(res.persona?.id, alice.id);
      expect(res.strippedContent, 'hello world');
      expect(res.isFromTag, isTrue);
    });

    test('matches suffix persona tag and strips suffix', () {
      final res = matchPersona(
        'hello there -B',
        personas,
        null,
        hasAttachments: false,
      );
      expect(res.matched, isTrue);
      expect(res.persona?.id, bob.id);
      expect(res.strippedContent, 'hello there');
      expect(res.isFromTag, isTrue);
    });

    test('matches prefix and suffix tag and strips both', () {
      final res = matchPersona(
        '[in brackets]',
        personas,
        null,
        hasAttachments: false,
      );
      expect(res.matched, isTrue);
      expect(res.persona?.id, bracketMan.id);
      expect(res.strippedContent, 'in brackets');
      expect(res.isFromTag, isTrue);
    });

    test('prefers longest matching tag when prefixes overlap', () {
      final res = matchPersona(
        'ALICE: test message',
        personas,
        null,
        hasAttachments: false,
      );
      expect(res.matched, isTrue);
      expect(res.persona?.id, longAlice.id);
      expect(res.strippedContent, 'test message');
    });

    test('falls back to latched persona when no tag is present', () {
      final res = matchPersona(
        'just normal message',
        personas,
        bob.id,
        hasAttachments: false,
      );
      expect(res.matched, isTrue);
      expect(res.persona?.id, bob.id);
      expect(res.strippedContent, 'just normal message');
      expect(res.isFromTag, isFalse);
    });

    test('tag overrides latched persona', () {
      final res = matchPersona(
        'A: hello',
        personas,
        bob.id,
        hasAttachments: false,
      );
      expect(res.matched, isTrue);
      expect(res.persona?.id, alice.id);
      expect(res.strippedContent, 'hello');
      expect(res.isFromTag, isTrue);
    });

    test('double backslash clears latch', () {
      final res = matchPersona(r'\\', personas, bob.id, hasAttachments: false);
      expect(res.clearedLatch, isTrue);
      expect(res.matched, isFalse);
      expect(res.strippedContent, isEmpty);
    });

    test(
      'double backslash with message clears latch and preserves message',
      () {
        final res = matchPersona(
          r'\\ hello unlatched',
          personas,
          bob.id,
          hasAttachments: false,
        );
        expect(res.clearedLatch, isTrue);
        expect(res.wasEscaped, isTrue);
        expect(res.matched, isFalse);
        expect(res.strippedContent, 'hello unlatched');
      },
    );

    test(
      'double backslash without space clears latch and preserves message',
      () {
        final res = matchPersona(
          r'\\test',
          personas,
          bob.id,
          hasAttachments: false,
        );
        expect(res.clearedLatch, isTrue);
        expect(res.wasEscaped, isTrue);
        expect(res.matched, isFalse);
        expect(res.strippedContent, 'test');
      },
    );

    // Escapes only mean something while a persona is latched, as on the web
    // and in PluralKit (tyne-chat/tyne#158, audit F2-1).
    test('double backslash when unlatched is sent as typed', () {
      final res = matchPersona(
        r'\\test',
        personas,
        null,
        hasAttachments: false,
      );
      expect(res.clearedLatch, isFalse);
      expect(res.wasEscaped, isFalse);
      expect(res.matched, isFalse);
      expect(res.strippedContent, r'\\test');
    });

    test('backslash when unlatched keeps the backslash and matches no tag', () {
      final res = matchPersona(
        r'\ A: this is escaped',
        personas,
        null,
        hasAttachments: false,
      );
      expect(res.wasEscaped, isFalse);
      expect(res.matched, isFalse);
      expect(res.strippedContent, r'\ A: this is escaped');
    });

    test(r'markdown escapes and \o/ are sent as typed when unlatched', () {
      for (final String text in <String>[r'\o/ hi', r'\*not italic*']) {
        final res = matchPersona(text, personas, null, hasAttachments: false);
        expect(res.wasEscaped, isFalse, reason: text);
        expect(res.strippedContent, text, reason: text);
      }
    });

    test(
      'single backslash without space escapes latched persona without clearing latch',
      () {
        final res = matchPersona(
          r'\test',
          personas,
          bob.id,
          hasAttachments: false,
        );
        expect(res.wasEscaped, isTrue);
        expect(res.clearedLatch, isFalse);
        expect(res.matched, isFalse);
        expect(res.strippedContent, 'test');
      },
    );

    test('returns unmatched for regular message with no latch and no tag', () {
      final res = matchPersona(
        'plain message',
        personas,
        null,
        hasAttachments: false,
      );
      expect(res.matched, isFalse);
      expect(res.strippedContent, 'plain message');
    });

    test(
      'matches latched persona for pending attachments even with empty text',
      () {
        final res = matchPersona('', personas, alice.id, hasAttachments: true);
        expect(res.matched, isTrue);
        expect(res.persona?.id, alice.id);
      },
    );

    // As on the web (tyne-chat/tyne#358): a selection never turns into the
    // account by itself.
    test('keeps the latched persona for blank text without attachments', () {
      for (final String text in <String>['', '  ']) {
        final res = matchPersona(
          text,
          personas,
          alice.id,
          hasAttachments: false,
        );
        expect(res.matched, isTrue);
        expect(res.persona?.id, alice.id);
        expect(res.isFromTag, isFalse);
        expect(res.strippedContent, text);
      }
    });

    test('matches tag with attachment when text is only prefix or suffix', () {
      final prefixOnly = matchPersona(
        'A:',
        personas,
        null,
        hasAttachments: true,
      );
      expect(prefixOnly.matched, isTrue);
      expect(prefixOnly.persona?.id, alice.id);
      expect(prefixOnly.strippedContent, isEmpty);

      final suffixOnly = matchPersona(
        '-B',
        personas,
        null,
        hasAttachments: true,
      );
      expect(suffixOnly.matched, isTrue);
      expect(suffixOnly.persona?.id, bob.id);
      expect(suffixOnly.strippedContent, isEmpty);

      final bracketEmpty = matchPersona(
        '[]',
        personas,
        null,
        hasAttachments: true,
      );
      expect(bracketEmpty.matched, isTrue);
      expect(bracketEmpty.persona?.id, bracketMan.id);
      expect(bracketEmpty.strippedContent, isEmpty);

      final bracketSpace = matchPersona(
        '[ ]',
        personas,
        null,
        hasAttachments: true,
      );
      expect(bracketSpace.matched, isTrue);
      expect(bracketSpace.persona?.id, bracketMan.id);
      expect(bracketSpace.strippedContent, isEmpty);

      final openBracketOnly = matchPersona(
        '[',
        personas,
        null,
        hasAttachments: true,
      );
      expect(openBracketOnly.matched, isFalse);

      final closeBracketOnly = matchPersona(
        ']',
        personas,
        null,
        hasAttachments: true,
      );
      expect(closeBracketOnly.matched, isFalse);

      const spacedPrefixPersona = Persona(
        id: 'p_spaced_prefix',
        name: 'SpacedPrefix',
        personaTags: [PersonaTag(prefix: 'D: ')],
      );
      final spacedPrefixMatch = matchPersona(
        'D:',
        [spacedPrefixPersona],
        null,
        hasAttachments: true,
      );
      expect(spacedPrefixMatch.matched, isTrue);
      expect(spacedPrefixMatch.persona?.id, spacedPrefixPersona.id);
      expect(spacedPrefixMatch.strippedContent, isEmpty);

      const spacedSuffixPersona = Persona(
        id: 'p_spaced_suffix',
        name: 'SpacedSuffix',
        personaTags: [PersonaTag(suffix: ' -S')],
      );
      final spacedSuffixMatch = matchPersona(
        '-S',
        [spacedSuffixPersona],
        null,
        hasAttachments: true,
      );
      expect(spacedSuffixMatch.matched, isTrue);
      expect(spacedSuffixMatch.persona?.id, spacedSuffixPersona.id);
      expect(spacedSuffixMatch.strippedContent, isEmpty);
    });

    test('ignores persona tags when autoTagDisabled is true', () {
      const disabledPersona = Persona(
        id: 'persona_disabled',
        name: 'Disabled',
        autoTagDisabled: true,
        personaTags: [PersonaTag(prefix: 'D:')],
      );
      final res = matchPersona(
        'D: test',
        [disabledPersona],
        null,
        hasAttachments: false,
      );
      expect(res.matched, isFalse);
    });

    test('sends under a latched persona whose tags are disabled', () {
      const disabledPersona = Persona(
        id: 'persona_disabled',
        name: 'Disabled',
        autoTagDisabled: true,
        personaTags: [PersonaTag(prefix: 'D:')],
      );
      final plain = matchPersona(
        'plain message',
        [alice, disabledPersona],
        disabledPersona.id,
        hasAttachments: false,
      );
      expect(plain.matched, isTrue);
      expect(plain.persona?.id, disabledPersona.id);
      expect(plain.strippedContent, 'plain message');

      final ownTag = matchPersona(
        'D: not a tag',
        [alice, disabledPersona],
        disabledPersona.id,
        hasAttachments: false,
      );
      expect(ownTag.matched, isTrue);
      expect(ownTag.persona?.id, disabledPersona.id);
      expect(ownTag.strippedContent, 'D: not a tag');

      final otherTag = matchPersona(
        'A: as Alice',
        [alice, disabledPersona],
        disabledPersona.id,
        hasAttachments: false,
      );
      expect(otherTag.persona?.id, alice.id);
    });

    test('matches raw unicode emoji tag prefix and strips emoji', () {
      final res = matchPersona(
        '🐉 hello world',
        personas,
        null,
        hasAttachments: false,
      );
      expect(res.matched, isTrue);
      expect(res.persona?.id, dragon.id);
      expect(res.strippedContent, 'hello world');
      expect(res.isFromTag, isTrue);
    });

    test('matches shortcode representation of unicode emoji tag prefix', () {
      final res = matchPersona(
        ':dragon: hello world',
        personas,
        null,
        hasAttachments: false,
      );
      expect(res.matched, isTrue);
      expect(res.persona?.id, dragon.id);
      expect(res.strippedContent, 'hello world');
      expect(res.isFromTag, isTrue);
    });

    test('matches raw unicode representation of shortcode tag prefix', () {
      final res = matchPersona(
        '🦊 hello world',
        personas,
        null,
        hasAttachments: false,
      );
      expect(res.matched, isTrue);
      expect(res.persona?.id, fox.id);
      expect(res.strippedContent, 'hello world');
      expect(res.isFromTag, isTrue);
    });
  });

  group('PreviewPersona', () {
    test('previews emoji persona tag for raw unicode and shortcode', () {
      final previewRaw = previewPersona(
        '🐉',
        personas,
        null,
        hasAttachments: false,
      );
      expect(previewRaw.persona?.id, dragon.id);
      expect(previewRaw.isFromTag, isTrue);

      final previewShortcode = previewPersona(
        ':dragon:',
        personas,
        null,
        hasAttachments: false,
      );
      expect(previewShortcode.persona?.id, dragon.id);
      expect(previewShortcode.isFromTag, isTrue);

      final previewFoxRaw = previewPersona(
        '🦊',
        personas,
        null,
        hasAttachments: false,
      );
      expect(previewFoxRaw.persona?.id, fox.id);
      expect(previewFoxRaw.isFromTag, isTrue);
    });
    test('previews persona from tag in real-time', () {
      final preview = previewPersona(
        'A: typing...',
        personas,
        null,
        hasAttachments: false,
      );
      expect(preview.persona?.id, alice.id);
      expect(preview.isFromTag, isTrue);
    });

    test('previews latched persona when no tag', () {
      final preview = previewPersona(
        'typing...',
        personas,
        bob.id,
        hasAttachments: false,
      );
      expect(preview.persona?.id, bob.id);
      expect(preview.isFromTag, isFalse);
    });

    test('previews nothing when escaped', () {
      final preview = previewPersona(
        r'\ A: typing...',
        personas,
        null,
        hasAttachments: false,
      );
      expect(preview.persona, isNull);
    });

    test(
      'previews nothing when escaped without space with latched persona',
      () {
        final preview = previewPersona(
          r'\test',
          personas,
          bob.id,
          hasAttachments: false,
        );
        expect(preview.persona, isNull);
      },
    );

    test('previews nothing when latch cleared with double backslash', () {
      final preview = previewPersona(
        r'\\ typing...',
        personas,
        bob.id,
        hasAttachments: false,
      );
      expect(preview.persona, isNull);
    });

    test(
      'previews nothing when latch cleared with double backslash without space',
      () {
        final preview = previewPersona(
          r'\\test',
          personas,
          bob.id,
          hasAttachments: false,
        );
        expect(preview.persona, isNull);
      },
    );

    test('previews nothing for regular message with no latch and no tag', () {
      final preview = previewPersona(
        'just typing',
        personas,
        null,
        hasAttachments: false,
      );
      expect(preview.persona, isNull);
      expect(preview.isFromTag, isFalse);
    });

    test('prefers DoubleBracketMan over BracketMan in preview and match', () {
      // previewPersona with message
      final previewMsg = previewPersona(
        '[[Hello]]',
        personas,
        null,
        hasAttachments: false,
      );
      expect(previewMsg.persona?.id, doubleBracketMan.id);
      expect(previewMsg.isFromTag, isTrue);

      // matchPersona with message
      final matchMsg = matchPersona(
        '[[Hello]]',
        personas,
        null,
        hasAttachments: false,
      );
      expect(matchMsg.matched, isTrue);
      expect(matchMsg.persona?.id, doubleBracketMan.id);
      expect(matchMsg.strippedContent, 'Hello');

      // previewPersona with empty tag
      final previewEmpty = previewPersona(
        '[[]]',
        personas,
        null,
        hasAttachments: false,
      );
      expect(previewEmpty.persona?.id, doubleBracketMan.id);
      expect(previewEmpty.isFromTag, isTrue);

      // previewPersona with space
      final previewSpace = previewPersona(
        '[[  ]]',
        personas,
        null,
        hasAttachments: false,
      );
      expect(previewSpace.persona?.id, doubleBracketMan.id);
      expect(previewSpace.isFromTag, isTrue);

      // matchPersona with attachments and empty tags
      final matchAttach = matchPersona(
        '[[]]',
        personas,
        null,
        hasAttachments: true,
      );
      expect(matchAttach.matched, isTrue);
      expect(matchAttach.persona?.id, doubleBracketMan.id);
      expect(matchAttach.strippedContent, isEmpty);

      // matchPersona with allowEmptyContent and prefix-only tag (e.g. B: for stickers/GIFs)
      final matchPrefixOnly = matchPersona(
        'B:',
        personas,
        null,
        hasAttachments: false,
        allowEmptyContent: true,
      );
      expect(matchPrefixOnly.matched, isTrue);
      expect(matchPrefixOnly.persona?.id, bob.id);
      expect(matchPrefixOnly.strippedContent, isEmpty);

      final matchPrefixSpace = matchPersona(
        'B: ',
        personas,
        null,
        hasAttachments: false,
        allowEmptyContent: true,
      );
      expect(matchPrefixSpace.matched, isTrue);
      expect(matchPrefixSpace.persona?.id, bob.id);
      expect(matchPrefixSpace.strippedContent, isEmpty);
    });

    test('breaks ties by longer prefix when total length is equal', () {
      const p1 = Persona(
        id: 'p_prefix2',
        name: 'PrefixTwo',
        personaTags: [PersonaTag(prefix: '##')], // totalLen = 2, prefixLen = 2
      );
      const p2 = Persona(
        id: 'p_wrap1',
        name: 'WrapOne',
        personaTags: [
          PersonaTag(prefix: '#', suffix: '#'),
        ], // totalLen = 2, prefixLen = 1
      );
      final tiePersonas = [p2, p1];

      // Input '##hello#' could match p1 (prefix '##') with remainder 'hello#'
      // or p2 (prefix '#', suffix '#') with remainder '#hello'
      // Both have totalLen = 2, but p1 has prefixLen = 2 vs p2's prefixLen = 1
      final res = matchPersona(
        '##hello#',
        tiePersonas,
        null,
        hasAttachments: false,
      );
      expect(res.matched, isTrue);
      expect(res.persona?.id, p1.id);
      expect(res.strippedContent, 'hello#');
    });
  });

  group('matchEditMessage', () {
    test(
      'root message edited with persona tag prepended switches to persona',
      () {
        final res = matchEditMessage(
          content: '[Hello Alice!]',
          personas: personas,
          currentPersonaId: null,
        );
        expect(res.finalContent, 'Hello Alice!');
        expect(res.shouldUpdatePersona, isTrue);
        expect(res.isRootAccount, isFalse);
        expect(res.persona?.id, bracketMan.id);
      },
    );

    test(
      'persona message edited with another persona tag prepended switches persona',
      () {
        final res = matchEditMessage(
          content: 'B: Hello Bob!',
          personas: personas,
          currentPersonaId: alice.id,
        );
        expect(res.finalContent, 'Hello Bob!');
        expect(res.shouldUpdatePersona, isTrue);
        expect(res.isRootAccount, isFalse);
        expect(res.persona?.id, bob.id);
      },
    );

    test('persona message edited without tags preserves persona', () {
      final res = matchEditMessage(
        content: 'Plain edit with no tags',
        personas: personas,
        currentPersonaId: alice.id,
      );
      expect(res.finalContent, 'Plain edit with no tags');
      expect(res.shouldUpdatePersona, isFalse);
    });

    test('persona message edited with leading backslash unproxies to root', () {
      final res1 = matchEditMessage(
        content: r'\Plain edit meant for root',
        personas: personas,
        currentPersonaId: alice.id,
      );
      expect(res1.finalContent, 'Plain edit meant for root');
      expect(res1.shouldUpdatePersona, isTrue);
      expect(res1.isRootAccount, isTrue);
      expect(res1.persona, isNull);

      final res2 = matchEditMessage(
        content: r'\\ Plain edit meant for root',
        personas: personas,
        currentPersonaId: alice.id,
      );
      expect(res2.finalContent, 'Plain edit meant for root');
      expect(res2.shouldUpdatePersona, isTrue);
      expect(res2.isRootAccount, isTrue);
      expect(res2.persona, isNull);
    });

    test(
      'persona message whose text starts with a backslash keeps its persona',
      () {
        final res = matchEditMessage(
          content: r'\o/ hi',
          personas: personas,
          currentPersonaId: alice.id,
          originalContent: r'\o/ hii',
        );
        expect(res.finalContent, r'\o/ hi');
        expect(res.shouldUpdatePersona, isFalse);
      },
    );

    test('a space in front of the backslash changes nothing, as the edit is '
        'trimmed before it is saved (tyne-chat/tyne#1395)', () {
      final res = matchEditMessage(
        content: r' \hello',
        personas: personas,
        currentPersonaId: alice.id,
        originalContent: 'hello',
      );
      expect(res.finalContent, 'hello');
      expect(res.isRootAccount, isTrue);
    });

    test('root message edited without tags remains root', () {
      final res = matchEditMessage(
        content: 'Plain root edit',
        personas: personas,
        currentPersonaId: null,
      );
      expect(res.finalContent, 'Plain root edit');
      expect(res.shouldUpdatePersona, isFalse);
    });

    test(
      'attachment message edited with tag only sets persona with empty content',
      () {
        final res = matchEditMessage(
          content: 'B:',
          personas: personas,
          currentPersonaId: null,
          hasAttachments: true,
        );
        expect(res.finalContent, '');
        expect(res.shouldUpdatePersona, isTrue);
        expect(res.persona?.id, bob.id);
      },
    );

    test(
      'attachment message edited with backslash only unproxies to root with empty content',
      () {
        final res = matchEditMessage(
          content: r'\\',
          personas: personas,
          currentPersonaId: alice.id,
          hasAttachments: true,
        );
        expect(res.finalContent, '');
        expect(res.shouldUpdatePersona, isTrue);
        expect(res.isRootAccount, isTrue);
      },
    );

    test(
      'text message edited with tag only sets persona and empty content',
      () {
        final res = matchEditMessage(
          content: 'B:',
          personas: personas,
          currentPersonaId: alice.id,
        );
        expect(res.finalContent, '');
        expect(res.shouldUpdatePersona, isTrue);
        expect(res.persona?.id, bob.id);
      },
    );

    test(
      'text message edited with backslash only unproxies to root and empty content',
      () {
        final res = matchEditMessage(
          content: r'\',
          personas: personas,
          currentPersonaId: alice.id,
        );
        expect(res.finalContent, '');
        expect(res.shouldUpdatePersona, isTrue);
        expect(res.isRootAccount, isTrue);
      },
    );

    test(
      'captioned attachment message edited with prepended tag sets persona and preserves caption',
      () {
        final res = matchEditMessage(
          content: 'B: Look at my dog',
          personas: personas,
          currentPersonaId: alice.id,
          hasAttachments: true,
        );
        expect(res.finalContent, 'Look at my dog');
        expect(res.shouldUpdatePersona, isTrue);
        expect(res.persona?.id, bob.id);
      },
    );
  });
}
