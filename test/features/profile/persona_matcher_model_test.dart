// SPDX-License-Identifier: AGPL-3.0-or-later

// The matcher against its model in Lean (tyne-chat/tyne#1385): the same answer
// in every case of the table that the model writes. The table is a copy of
// `PersonaMatcher.cases.jsonl` in the server repository, whose own matcher runs
// it too (`fluxer_common/js/fluxer-schema/formal/README.md`): copy it again
// when it changes there. PERSONA_MATCHER_CASES names another file, for a longer
// comparison with random cases.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/profile/domain/persona.dart';
import 'package:fluxer_app/features/profile/domain/persona_matcher.dart';
import 'package:fluxer_app/shared/utils/emoji/emoji_registry.dart';

typedef _Group = ({List<Persona> personas, List<Map<String, Object?>> cases});

List<_Group> _readGroups() {
  final File file = File(
    Platform.environment['PERSONA_MATCHER_CASES'] ??
        'test/features/profile/persona_matcher_cases.jsonl',
  );
  final List<_Group> groups = <_Group>[];
  // The first line describes the table.
  for (final String line in file.readAsLinesSync().skip(1)) {
    final Map<String, Object?> row = jsonDecode(line) as Map<String, Object?>;
    final List<Object?>? personas = row['personas'] as List<Object?>?;
    if (personas == null) {
      groups.last.cases.add(row);
      continue;
    }
    groups.add((
      personas: <Persona>[
        for (final Map<String, Object?> p
            in personas.cast<Map<String, Object?>>())
          Persona(
            id: p['id']! as String,
            name: p['id']! as String,
            autoTagDisabled: p['tagsOff']! as bool,
            personaTags: <PersonaTag>[
              for (final List<Object?> tag
                  in (p['tags']! as List<Object?>).cast<List<Object?>>())
                PersonaTag(
                  prefix: tag[0]! as String,
                  suffix: tag[1]! as String,
                ),
            ],
          ),
      ],
      cases: <Map<String, Object?>>[],
    ));
  }
  return groups;
}

/// The matcher's answer, written as the table writes it.
Map<String, Object?> _answer(MatchResult result) => <String, Object?>{
  'by': result.wasEscaped
      ? 'escape'
      : !result.matched
      ? 'account'
      : result.isFromTag
      ? 'tag'
      : 'selection',
  if (result.matched) 'id': result.persona!.id,
  if (result.clearedLatch) 'endsSelection': true,
  'said': result.strippedContent,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(EmojiRegistry.preload);

  test('answers as its model in Lean, in any order of the personas', () {
    final List<_Group> groups = _readGroups();
    expect(groups, isNotEmpty);
    for (final _Group group in groups) {
      expect(group.cases, isNotEmpty);
      for (final Map<String, Object?> row in group.cases) {
        final Map<String, Object?> expected = <String, Object?>{...row}
          ..remove('text')
          ..remove('selected')
          ..remove('bareOk');
        final String text = row['text']! as String;
        final bool bareOk = row['bareOk']! as bool;
        for (final List<Persona> order in <List<Persona>>[
          group.personas,
          group.personas.reversed.toList(),
        ]) {
          for (final bool attached in <bool>[bareOk, false]) {
            final MatchResult result = matchPersona(
              text,
              order,
              row['selected'] as String?,
              hasAttachments: attached,
              allowEmptyContent: bareOk && !attached,
            );
            expect(_answer(result), expected, reason: '$row');
          }
        }
      }
    }
  });
}
