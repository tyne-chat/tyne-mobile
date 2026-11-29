// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/utils/composer/fork_sticker_staging.dart';
import 'package:fluxer_app/features/profile/domain/persona.dart';

void main() {
  const Persona ash = Persona(
    id: 'ash',
    name: 'Ash',
    personaTags: <PersonaTag>[PersonaTag(prefix: 'a:')],
  );
  const List<Persona> personas = <Persona>[ash];

  bool shouldStage({
    bool slashSessionActive = false,
    bool isEditing = false,
    bool hasAttachments = false,
    String wireText = '',
    List<Persona>? loadedPersonas = personas,
    List<PersonaTag> knownTags = const <PersonaTag>[],
    String? latchedPersonaId,
  }) => forkShouldStageStickerSelection(
    slashSessionActive: slashSessionActive,
    isEditing: isEditing,
    hasAttachments: hasAttachments,
    wireText: wireText,
    loadedPersonas: loadedPersonas,
    knownTags: knownTags,
    latchedPersonaId: latchedPersonaId,
  );

  group('forkShouldStageStickerSelection', () {
    test('stages on slash session, editing, or attachments even if empty', () {
      expect(shouldStage(slashSessionActive: true), isTrue);
      expect(shouldStage(isEditing: true), isTrue);
      expect(shouldStage(hasAttachments: true), isTrue);
    });

    test('sends immediately when empty or whitespace-only', () {
      expect(shouldStage(), isFalse);
      expect(shouldStage(wireText: '   \n\t '), isFalse);
    });

    test('sends immediately when draft contains only a persona tag', () {
      expect(shouldStage(wireText: 'a:'), isFalse);
      expect(shouldStage(wireText: 'a:   '), isFalse);
    });

    test('stages when draft contains text after a persona tag', () {
      expect(shouldStage(wireText: 'a:hello'), isTrue);
    });

    test('sends immediately on escape-only drafts matching latch state', () {
      expect(shouldStage(wireText: r'\', latchedPersonaId: 'ash'), isFalse);
      expect(shouldStage(wireText: r'\\', latchedPersonaId: 'ash'), isFalse);
      expect(shouldStage(wireText: r'\'), isTrue);
      expect(
        shouldStage(wireText: r'\\hello', latchedPersonaId: 'ash'),
        isTrue,
      );
    });

    test('stages on plain text or unrecognized tag prefixes', () {
      expect(shouldStage(wireText: 'hello'), isTrue);
      expect(shouldStage(wireText: 'z:'), isTrue);
    });

    test('falls back to knownTags before loadedPersonas arrive', () {
      expect(
        shouldStage(
          wireText: 'a:',
          loadedPersonas: null,
          knownTags: const <PersonaTag>[PersonaTag(prefix: 'a:')],
        ),
        isFalse,
      );
      expect(
        shouldStage(
          wireText: 'a:hi',
          loadedPersonas: null,
          knownTags: const <PersonaTag>[PersonaTag(prefix: 'a:')],
        ),
        isTrue,
      );
    });
  });
}
