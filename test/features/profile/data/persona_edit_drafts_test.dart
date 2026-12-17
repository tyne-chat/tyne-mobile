// SPDX-License-Identifier: AGPL-3.0-or-later

// tyne-chat/tyne#1267: the persona editor's drafts on the device.

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/profile/data/persona_edit_drafts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final DateTime now = DateTime.utc(2026, 12, 17, 12);

  PersonaEditDraft draft(
    Map<String, Object?> form, {
    Map<String, Object?> base = const <String, Object?>{},
    DateTime? savedAt,
    bool droppedPictures = false,
  }) => PersonaEditDraft(
    form: form,
    base: base,
    savedAt: savedAt ?? now,
    droppedPictures: droppedPictures,
  );

  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  test('keys name the editor', () {
    expect(personaEditDraftKey(personaId: 'p1'), 'persona:p1');
    expect(personaEditDraftKey(copyOfId: 'p1'), 'copy:p1');
    expect(personaEditDraftKey(), 'new');
  });

  test('a saved draft reads back, per account and editor', () async {
    await withClock(Clock.fixed(now), () async {
      await savePersonaEditDraft(
        'a1',
        'persona:p1',
        draft(
          <String, Object?>{
            'bio': 'typed',
            'tags': <Object?>[
              <String, String>{'prefix': 'x:', 'suffix': ''},
            ],
          },
          base: <String, Object?>{'bio': ''},
          droppedPictures: true,
        ),
      );
      final PersonaEditDraft? read = await readPersonaEditDraft(
        'a1',
        'persona:p1',
      );
      expect(read?.form['bio'], 'typed');
      expect(read?.form['tags'], <Object?>[
        <String, Object?>{'prefix': 'x:', 'suffix': ''},
      ]);
      expect(read?.base, <String, Object?>{'bio': ''});
      expect(read?.savedAt.isAtSameMomentAs(now), isTrue);
      expect(read?.droppedPictures, isTrue);
      expect(await readPersonaEditDraft('a2', 'persona:p1'), isNull);
      expect(await readPersonaEditDraft('a1', 'persona:p2'), isNull);
    });
  });

  test('remove drops one draft, forget every draft of the account', () async {
    await withClock(Clock.fixed(now), () async {
      final PersonaEditDraft d = draft(<String, Object?>{'bio': 'x'});
      await savePersonaEditDraft('a1', 'persona:p1', d);
      await savePersonaEditDraft('a1', 'new', d);
      await savePersonaEditDraft('a2', 'new', d);

      await removePersonaEditDraft('a1', 'persona:p1');
      expect(await readPersonaEditDraft('a1', 'persona:p1'), isNull);
      expect(await readPersonaEditDraft('a1', 'new'), isNotNull);

      await forgetPersonaEditDrafts('a1');
      expect(await readPersonaEditDraft('a1', 'new'), isNull);
      expect(await readPersonaEditDraft('a2', 'new'), isNotNull);
    });
  });

  test('a draft older than 30 days is gone', () async {
    final DateTime old = now.subtract(
      kPersonaEditDraftMaxAge + const Duration(minutes: 1),
    );
    await withClock(Clock.fixed(now), () async {
      await savePersonaEditDraft(
        'a1',
        'persona:p1',
        draft(<String, Object?>{'bio': 'x'}, savedAt: old),
      );
      expect(await readPersonaEditDraft('a1', 'persona:p1'), isNull);
    });
  });

  test(
    'a stored value that is not JSON reads as none and is replaced',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'persona_edit_drafts_a1': '{not json',
      });
      await withClock(Clock.fixed(now), () async {
        expect(await readPersonaEditDraft('a1', 'persona:p1'), isNull);
        await savePersonaEditDraft(
          'a1',
          'persona:p1',
          draft(<String, Object?>{'bio': 'x'}),
        );
        expect(await readPersonaEditDraft('a1', 'persona:p1'), isNotNull);
      });
    },
  );

  group('mergePersonaEditDraft', () {
    test('takes the fields the draft changed, the rest as they are now', () {
      final PersonaEditDraft d = draft(
        <String, Object?>{'name': 'Lyra', 'bio': 'new bio', 'color': 1},
        base: <String, Object?>{'name': 'Lyra', 'bio': 'old bio', 'color': 1},
      );
      expect(
        mergePersonaEditDraft(d, <String, Object?>{
          'name': 'Renamed elsewhere',
          'bio': 'old bio',
          'color': 2,
          'pronouns': 'they/them',
        }),
        <String, Object?>{
          'name': 'Renamed elsewhere',
          'bio': 'new bio',
          'color': 2,
          'pronouns': 'they/them',
        },
      );
    });

    test('a draft that changed a list takes it whole', () {
      final PersonaEditDraft d = draft(
        <String, Object?>{
          'aliases': <Object?>['a', 'b'],
        },
        base: <String, Object?>{
          'aliases': <Object?>['a'],
        },
      );
      expect(
        mergePersonaEditDraft(d, <String, Object?>{
          'aliases': <Object?>['c'],
        })['aliases'],
        <Object?>['a', 'b'],
      );
    });
  });

  group('samePersonaEditValue', () {
    test('compares text without the spaces at its ends', () {
      expect(samePersonaEditValue('bio ', 'bio'), isTrue);
      expect(samePersonaEditValue('bio', 'Bio'), isFalse);
    });

    test('compares lists and maps by content, ignoring null entries', () {
      expect(
        samePersonaEditValue(
          <Object?>[
            <String, Object?>{'name': 'x', 'id': null},
          ],
          <Object?>[
            <String, Object?>{'name': 'x'},
          ],
        ),
        isTrue,
      );
      expect(
        samePersonaEditValue(<Object?>['a', 'b'], <Object?>['b', 'a']),
        isFalse,
      );
      expect(samePersonaEditValue(null, ''), isFalse);
    });
  });
}
