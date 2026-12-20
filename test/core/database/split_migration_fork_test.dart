// SPDX-License-Identifier: AGPL-3.0-or-later

// Fork: an update from v1.2.41 or older, whose one database held every
// account, keeps the fork's data as upstream's split gives each account a file
// of its own (tyne-chat/tyne#1299): the personas the device knows, who a
// cached message was sent as, and the pinned emojis of every account.

import 'dart:io';

import 'package:drift/drift.dart'
    show QueryExecutor, QueryRow, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/database/account_files.dart';
import 'package:fluxer_app/core/database/device/device_database.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart';
import 'package:fluxer_app/core/database/split_migration.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';

import 'fluxer_database_migration_test.dart' hide main;

QueryExecutor _open(File file) => NativeDatabase(file);

void main() {
  late Directory root;
  late DatabaseFiles files;

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    root = Directory.systemTemp.createTempSync('fluxer_split_fork_');
    files = DatabaseFiles(root);
  });

  tearDown(() => root.deleteSync(recursive: true));

  Future<FluxerDatabase> openAccount(
    String userId,
    DeviceDatabase device,
  ) async {
    files.account(userId).parent.createSync(recursive: true);
    final FluxerDatabase account = FluxerDatabase.forTesting(
      _open(files.account(userId)),
      ownerUserId: userId,
      takeStagedPreferences: stagedPreferencesTaker(device, userId),
    );
    addTearDown(account.close);
    return account;
  }

  Future<String?> pinsOf(FluxerDatabase account, String userId) async {
    final QueryRow? row = await account
        .customSelect(
          "SELECT emoji_pins_json FROM user_preferences WHERE user_id = '$userId'",
        )
        .getSingleOrNull();
    return row?.read<String>('emoji_pins_json');
  }

  test("the split keeps the fork's data of each account", () async {
    final FluxerDatabase old = FluxerDatabase.beforeSplit(_open(files.legacy));
    await old.customSelect('SELECT 1').get();
    for (final String statement in <String>[
      ...forkSharedDeviceTables,
      "INSERT INTO auth_sessions (user_id, last_active) VALUES ('a', 2), ('b', 1)",
      "INSERT INTO user_settings_table (user_id, data) VALUES ('a', '{}')",
      "INSERT INTO known_personas (id, name, user_id) VALUES ('p1', 'Fox', 'a')",
      """INSERT INTO messages (id, channel_id, author_id, content, timestamp, persona_id, persona_name) VALUES ('1', 'c1', 'a', 'hi', 0, 'p1', 'Fox')""",
      """INSERT INTO user_preferences (user_id, emoji_pins_json) VALUES ('a', 'pins of a'), ('b', 'pins of b')""",
    ]) {
      await old.customStatement(statement);
    }
    await old.close();

    await splitLegacyDatabase(files: files, open: _open);

    final DeviceDatabase device = DeviceDatabase.using(_open(files.device));
    addTearDown(device.close);
    final FluxerDatabase a = await openAccount('a', device);
    final FluxerDatabase b = await openAccount('b', device);
    expect((await a.select(a.knownPersonas).getSingle()).name, 'Fox');
    final Message message = await a.select(a.messages).getSingle();
    expect((message.personaId, message.personaName), ('p1', 'Fox'));
    expect(await pinsOf(a, 'a'), 'pins of a');
    expect(await pinsOf(a, 'b'), isNull);
    expect(await pinsOf(b, 'b'), 'pins of b');
    expect(await b.select(b.knownPersonas).get(), isEmpty);
  });
}
