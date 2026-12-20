// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:fluxer_app/features/profile/data/persona_edit_drafts.dart';
import 'package:fluxer_app/features/profile/data/persona_prefs.dart';
import 'package:fluxer_app/features/signal_bar/data/signal_bar_snapshot.dart';

/// Fork: drops what the fork keeps on this device, outside the account's
/// database, for an account that signed out or was removed: its persona
/// selection and usage (tyne-chat/tyne#1299), unsaved persona edits
/// (tyne-chat/tyne#1267) and signal bar copy (tyne-chat/tyne#645). Run it once
/// the account's session has closed, so that nothing writes them back.
Future<void> forkForgetAccountOnDevice(String accountId) => Future.wait<void>([
  forgetPersonaPrefs(accountId),
  forgetPersonaEditDrafts(accountId),
  SignalBarSnapshotStore().forget(accountId),
]);
