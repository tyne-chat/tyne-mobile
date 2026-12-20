// SPDX-License-Identifier: AGPL-3.0-or-later

// Fork: what the app keeps on this device for an account's personas, in
// SharedPreferences: the selected persona, how often each is used, the display
// tag, whether the account has personas and their tags, and "React as several
// personas at once". Several accounts can be loaded at once, each in a provider
// container of its own (`core/account_sessions/`), so every entry names its
// account (tyne-chat/tyne#1299). The server holds all of it but the usage
// counts; the rest is here for the moments before it answers.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/talker.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum PersonaPref {
  mode('persona_active_mode'),
  activeId('persona_active_id'),
  isLatched('persona_is_latched'),
  usage('persona_frecency_map'),
  displayTagText('system_display_tag_text'),
  displayTagIcon('system_display_tag_icon'),
  hadPersonas('persona_list_had_personas'),
  tags('persona_list_tags'),
  multiReactions('persona_multi_reactions');

  const PersonaPref(this._name);

  /// The entry's name up to v1.2.41, for the one account that was open.
  final String _name;

  String keyFor(String accountId) => '${_name}_$accountId';
}

/// The account [ref]'s container belongs to: the same for as long as the
/// container lives, also while the account signs out. Null on the sign-in
/// screens, which keep nothing.
String? personaPrefsAccountId(Ref ref) =>
    ref.read(sessionAccountIdProvider) ?? accountUserIdTestFallback;

/// One account's entries.
class PersonaPrefs {
  const PersonaPrefs._(this._prefs, this._accountId);

  final SharedPreferences _prefs;
  final String _accountId;

  /// The entries of [accountId]; null without an account.
  static Future<PersonaPrefs?> load(String? accountId) async =>
      accountId == null
      ? null
      : PersonaPrefs._(await SharedPreferences.getInstance(), accountId);

  String? getString(PersonaPref pref) =>
      _prefs.getString(pref.keyFor(_accountId));

  bool? getBool(PersonaPref pref) => _prefs.getBool(pref.keyFor(_accountId));

  /// Keeps [value], or removes the entry when it is null.
  Future<void> setString(PersonaPref pref, String? value) => value == null
      ? _prefs.remove(pref.keyFor(_accountId))
      : _prefs.setString(pref.keyFor(_accountId), value);

  Future<void> setBool(PersonaPref pref, {required bool value}) =>
      _prefs.setBool(pref.keyFor(_accountId), value);
}

/// Drops every entry of [accountId], when it signs out or is removed.
Future<void> forgetPersonaPrefs(String accountId) async {
  try {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    for (final PersonaPref pref in PersonaPref.values) {
      await prefs.remove(pref.keyFor(accountId));
    }
  } on Object catch (err) {
    talker.warning('[PersonaPrefs] Could not drop the entries: $err');
  }
}

/// Once after an update from v1.2.41 or older, whose entries did not name their
/// account: the usage counts, which only this device has, go to the account
/// that was open ([readOpenAccountId]); the others come from the server again.
Future<void> adoptUnnamedPersonaPrefs(
  Future<String?> Function() readOpenAccountId,
) async {
  try {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? usage = prefs.getString(PersonaPref.usage._name);
    if (usage != null) {
      final String? accountId = await readOpenAccountId();
      if (accountId != null) {
        final String key = PersonaPref.usage.keyFor(accountId);
        if (!prefs.containsKey(key)) {
          await prefs.setString(key, usage);
        }
      }
    }
    for (final PersonaPref pref in PersonaPref.values) {
      if (prefs.containsKey(pref._name)) {
        await prefs.remove(pref._name);
      }
    }
  } on Object catch (err) {
    talker.warning('[PersonaPrefs] Could not carry over the usage: $err');
  }
}
