// SPDX-License-Identifier: AGPL-3.0-or-later

// Fork: the persona editor's unsaved edits, kept on this device until they are
// saved, discarded or the persona is deleted, and offered back when the same
// editor opens again (tyne-chat/tyne#1267), as the web app's
// PersonaEditDrafts does. A backstop for every way the editor can close with
// edits in it: a reconnect or a notification changing the route, the app being
// killed in the background, a crash. Kept per account in one SharedPreferences
// entry and never sent anywhere; signing out drops it.

import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:fluxer_app/core/talker.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// One editor's unsaved form. [form] and [base] hold the same fields as plain
/// JSON values: [form] as the person left it, [base] as the persona was when
/// the editor opened, so that a field someone else changed since then is not
/// put back by a draft that never touched it.
class PersonaEditDraft {
  const PersonaEditDraft({
    required this.form,
    required this.base,
    required this.savedAt,
    this.droppedPictures = false,
  });

  final Map<String, Object?> form;
  final Map<String, Object?> base;
  final DateTime savedAt;

  /// Whether newly picked pictures were left out: they are not uploaded until
  /// Save, and too large to keep here.
  final bool droppedPictures;
}

const String kPersonaEditDraftsPrefKeyPrefix = 'persona_edit_drafts_';

/// Drafts older than this are dropped, as on the web.
const Duration kPersonaEditDraftMaxAge = Duration(days: 30);

const int _draftVersion = 1;

/// The editor a draft belongs to: a persona's, a copy of a persona's, or a
/// new persona's.
String personaEditDraftKey({String? personaId, String? copyOfId}) {
  if (personaId != null) {
    return 'persona:$personaId';
  }
  return copyOfId != null ? 'copy:$copyOfId' : 'new';
}

/// The draft for [draftKey], or null; never throws, as storage may be
/// unavailable.
Future<PersonaEditDraft?> readPersonaEditDraft(
  String accountId,
  String draftKey,
) async {
  final SharedPreferences? prefs = await _prefs();
  if (prefs == null) {
    return null;
  }
  final Object? entry = _loadDrafts(prefs, accountId)[draftKey];
  if (entry is! Map) {
    return null;
  }
  final Object? form = entry['form'];
  final Object? base = entry['base'];
  final Object? savedAtMs = entry['savedAt'];
  if (entry['v'] != _draftVersion ||
      form is! Map ||
      base is! Map ||
      savedAtMs is! int) {
    return null;
  }
  final DateTime savedAt = DateTime.fromMillisecondsSinceEpoch(savedAtMs);
  if (clock.now().difference(savedAt) > kPersonaEditDraftMaxAge) {
    return null;
  }
  return PersonaEditDraft(
    form: Map<String, Object?>.from(form),
    base: Map<String, Object?>.from(base),
    savedAt: savedAt,
    droppedPictures: entry['droppedPictures'] == true,
  );
}

Future<void> savePersonaEditDraft(
  String accountId,
  String draftKey,
  PersonaEditDraft draft,
) async {
  final SharedPreferences? prefs = await _prefs();
  if (prefs == null) {
    return;
  }
  // Read and written with no await between, so overlapping calls cannot
  // drop each other's drafts.
  final Map<String, Object?> drafts = _loadDrafts(prefs, accountId)
    ..[draftKey] = <String, Object?>{
      'v': _draftVersion,
      'form': draft.form,
      'base': draft.base,
      'savedAt': draft.savedAt.millisecondsSinceEpoch,
      if (draft.droppedPictures) 'droppedPictures': true,
    };
  await _storeDrafts(prefs, accountId, drafts);
}

Future<void> removePersonaEditDraft(String accountId, String draftKey) async {
  final SharedPreferences? prefs = await _prefs();
  if (prefs == null) {
    return;
  }
  final Map<String, Object?> drafts = _loadDrafts(prefs, accountId);
  if (drafts.remove(draftKey) != null) {
    await _storeDrafts(prefs, accountId, drafts);
  }
}

/// Drops every draft of the account, when it signs out.
Future<void> forgetPersonaEditDrafts(String accountId) async {
  final SharedPreferences? prefs = await _prefs();
  if (prefs == null) {
    return;
  }
  try {
    await prefs.remove('$kPersonaEditDraftsPrefKeyPrefix$accountId');
  } on Object catch (err) {
    talker.warning('[PersonaEditDrafts] Could not drop the drafts: $err');
  }
}

Future<SharedPreferences?> _prefs() async {
  try {
    return await SharedPreferences.getInstance();
  } on Object catch (err) {
    talker.warning('[PersonaEditDrafts] Storage unavailable: $err');
    return null;
  }
}

/// The account's drafts, without those past [kPersonaEditDraftMaxAge].
Map<String, Object?> _loadDrafts(SharedPreferences prefs, String accountId) {
  final String? saved = prefs.getString(
    '$kPersonaEditDraftsPrefKeyPrefix$accountId',
  );
  if (saved == null) {
    return <String, Object?>{};
  }
  try {
    final Object? decoded = jsonDecode(saved);
    if (decoded is! Map) {
      return <String, Object?>{};
    }
    final DateTime now = clock.now();
    return <String, Object?>{
      for (final MapEntry<Object?, Object?> e in decoded.entries)
        if (e.key is String && !_draftExpired(e.value, now))
          e.key! as String: e.value,
    };
  } on FormatException {
    return <String, Object?>{};
  }
}

bool _draftExpired(Object? entry, DateTime now) {
  final Object? savedAtMs = entry is Map ? entry['savedAt'] : null;
  return savedAtMs is! int ||
      now.difference(DateTime.fromMillisecondsSinceEpoch(savedAtMs)) >
          kPersonaEditDraftMaxAge;
}

Future<void> _storeDrafts(
  SharedPreferences prefs,
  String accountId,
  Map<String, Object?> drafts,
) async {
  final String key = '$kPersonaEditDraftsPrefKeyPrefix$accountId';
  try {
    if (drafts.isEmpty) {
      await prefs.remove(key);
      return;
    }
    await prefs.setString(key, jsonEncode(drafts));
  } on Object catch (err) {
    talker.warning('[PersonaEditDrafts] Could not store the drafts: $err');
  }
}

/// The form to show for [draft] over [current], the fields as they are now:
/// the draft's value where the draft changed a field, the current value
/// otherwise. Fields the draft does not know keep their current value.
Map<String, Object?> mergePersonaEditDraft(
  PersonaEditDraft draft,
  Map<String, Object?> current,
) {
  return <String, Object?>{
    for (final MapEntry<String, Object?> e in current.entries)
      e.key:
          draft.form.containsKey(e.key) &&
              !samePersonaEditValue(draft.form[e.key], draft.base[e.key])
          ? draft.form[e.key]
          : e.value,
  };
}

/// Whether two form values are the same, as the editor compares them: lists
/// and maps by content, text without the spaces at its ends.
bool samePersonaEditValue(Object? a, Object? b) {
  if (a is String && b is String) {
    return a.trim() == b.trim();
  }
  if (a is List && b is List) {
    return a.length == b.length &&
        Iterable<int>.generate(
          a.length,
        ).every((int i) => samePersonaEditValue(a[i], b[i]));
  }
  if (a is Map && b is Map) {
    final Set<Object?> keys = <Object?>{
      for (final MapEntry<Object?, Object?> e in a.entries)
        if (e.value != null) e.key,
      for (final MapEntry<Object?, Object?> e in b.entries)
        if (e.value != null) e.key,
    };
    return keys.every((Object? k) => samePersonaEditValue(a[k], b[k]));
  }
  return a == b;
}
