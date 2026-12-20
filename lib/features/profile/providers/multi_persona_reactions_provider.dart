// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/features/profile/data/persona_prefs.dart';

/// Fork: the account's "React as several personas at once" setting
/// (tyne-chat/tyne#86), as reaction code reads it: synchronously, and without
/// starting a request.
///
/// It is the device's copy of `PersonaSettings.multiPersonaReactions`.
/// `PersonaSettingsNotifier` pushes every value the server sends here; this
/// provider never watches the settings itself, so reading it (every reacted
/// chip does, and so does every plain reaction toggle) cannot start the
/// settings request. The last value is remembered on the device, so a start
/// without network still follows the account's choice. Until a value is known
/// the setting counts as on, which is the server's default.
class MultiPersonaReactionsNotifier extends Notifier<bool> {
  String? _accountId;

  // Set once the server's value (or the user's change) arrived: a read of the
  // remembered value that finishes later is out of date and must not win.
  bool _known = false;
  Future<void> _writes = Future<void>.value();

  @override
  bool build() {
    _accountId = personaPrefsAccountId(ref);
    _known = false;
    unawaited(_readRemembered());
    return true;
  }

  Future<void> _readRemembered() async {
    try {
      final PersonaPrefs? prefs = await PersonaPrefs.load(_accountId);
      final bool? remembered = prefs?.getBool(PersonaPref.multiReactions);
      if (remembered != null && ref.mounted && !_known) {
        state = remembered;
      }
    } on Object catch (_) {
      // No preferences store (a test, a broken install): the default stands.
    }
  }

  /// Takes the value the account's settings hold and remembers it.
  void syncFromSettings({required bool enabled}) {
    _known = true;
    state = enabled;
    unawaited(_remember(enabled: enabled));
  }

  // One after the other, so the last value is the one kept.
  Future<void> _remember({required bool enabled}) {
    return _writes = _writes.then((_) async {
      try {
        final PersonaPrefs? prefs = await PersonaPrefs.load(_accountId);
        await prefs?.setBool(PersonaPref.multiReactions, value: enabled);
      } on Object catch (_) {
        // Remembering is best effort.
      }
    });
  }
}

final multiPersonaReactionsProvider =
    NotifierProvider<MultiPersonaReactionsNotifier, bool>(
      MultiPersonaReactionsNotifier.new,
    );
