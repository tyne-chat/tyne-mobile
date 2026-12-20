// SPDX-License-Identifier: AGPL-3.0-or-later

// tyne-chat/tyne#1299: what the device keeps for an account's personas names
// the account, and what an older version left without a name is carried over.

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/profile/data/persona_prefs.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The entries as v1.2.41 left them, under the names it used.
const Map<String, Object> _unnamed = <String, Object>{
  'persona_active_mode': 'last',
  'persona_active_id': 'p1',
  'persona_is_latched': true,
  'persona_frecency_map': '{"p1":{"count":3,"last_used":17}}',
  'system_display_tag_text': 'SYS',
  'system_display_tag_icon': 'icon-hash',
  'persona_list_had_personas': true,
  'persona_list_tags': '[]',
  'persona_multi_reactions': false,
};

Future<Set<String>> _keys() async =>
    (await SharedPreferences.getInstance()).getKeys();

void main() {
  test('without an account nothing is read or kept', () async {
    expect(await PersonaPrefs.load(null), isNull);
  });

  test('each account has its own entries, and loses only its own', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    for (final String account in <String>['a', 'b']) {
      final PersonaPrefs prefs = (await PersonaPrefs.load(account))!;
      await prefs.setString(PersonaPref.activeId, 'persona-of-$account');
      await prefs.setBool(PersonaPref.isLatched, value: true);
    }

    await forgetPersonaPrefs('a');

    final PersonaPrefs a = (await PersonaPrefs.load('a'))!;
    final PersonaPrefs b = (await PersonaPrefs.load('b'))!;
    expect(a.getString(PersonaPref.activeId), isNull);
    expect(a.getBool(PersonaPref.isLatched), isNull);
    expect(b.getString(PersonaPref.activeId), 'persona-of-b');
    expect(b.getBool(PersonaPref.isLatched), isTrue);
  });

  group('after an update from v1.2.41', () {
    test('the usage counts go to the open account, the rest goes', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        ..._unnamed,
        'something_else': 'kept',
      });

      await adoptUnnamedPersonaPrefs(() async => 'a');

      expect(await _keys(), <String>{
        PersonaPref.usage.keyFor('a'),
        'something_else',
      });
      expect(
        (await PersonaPrefs.load('a'))!.getString(PersonaPref.usage),
        _unnamed['persona_frecency_map'],
      );
    });

    test('with nobody signed in everything goes', () async {
      SharedPreferences.setMockInitialValues(_unnamed);

      await adoptUnnamedPersonaPrefs(() async => null);

      expect(await _keys(), isEmpty);
    });

    test('counts the account already has are kept', () async {
      final String key = PersonaPref.usage.keyFor('a');
      SharedPreferences.setMockInitialValues(<String, Object>{
        ..._unnamed,
        key: '{}',
      });

      await adoptUnnamedPersonaPrefs(() async => 'a');

      expect((await SharedPreferences.getInstance()).getString(key), '{}');
    });

    test('a failure to tell the account leaves the counts for the next '
        'start, and does not stop this one', () async {
      SharedPreferences.setMockInitialValues(_unnamed);

      await adoptUnnamedPersonaPrefs(() => throw StateError('no database'));

      expect(await _keys(), contains('persona_frecency_map'));
    });

    test('later starts never ask for the account', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        PersonaPref.usage.keyFor('a'): '{}',
      });

      await adoptUnnamedPersonaPrefs(() => fail('asked again'));
    });
  });
}
