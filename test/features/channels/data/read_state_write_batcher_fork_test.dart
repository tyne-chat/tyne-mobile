import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart';
import 'package:fluxer_app/features/channels/data/read_state_write_batcher.dart';

import '../../../helpers/open_test_database.dart';

void main() {
  ReadStateWriteBatcher batcherFor(FluxerDatabase database) =>
      ReadStateWriteBatcher(
        database: database,
        window: const Duration(hours: 1),
        mentionWindow: const Duration(hours: 1),
      );

  void mention(ReadStateWriteBatcher batcher, String channelId) =>
      batcher.enqueueUnread(
        channelId: channelId,
        messageId: '200',
        shouldMention: true,
        isDm: false,
        seedAckCandidate: '100',
      );

  // An account is closed while the app runs: its providers are disposed, then its database is
  // closed, with nothing awaiting the flush the first starts (tyne-chat/tyne#1299).
  test('closing an account with several channels waiting leaves no unhandled '
      'error and no pending write', () async {
    const List<String> channels = <String>['1', '2', '3'];
    final List<Object> unhandled = <Object>[];
    late ReadStateWriteBatcher batcher;
    await runZonedGuarded(() async {
      final FluxerDatabase database = openTestDatabase();
      await database.readStateDao.getReadState('opens the database');
      batcher = batcherFor(database);
      for (final String channelId in channels) {
        mention(batcher, channelId);
      }

      unawaited(batcher.dispose());
      await database.close();
      await pumpEventQueue();
    }, (Object error, StackTrace _) => unhandled.add(error));

    expect(unhandled, isEmpty);
    for (final String channelId in channels) {
      expect(batcher.hasOverlay(channelId), isFalse, reason: channelId);
    }
  });

  test(
    'a read that fails while the account is open is still an error',
    () async {
      final FluxerDatabase database = FluxerDatabase.forTesting(
        NativeDatabase.memory(),
      );
      await database.readStateDao.getReadState('opens the database');
      final ReadStateWriteBatcher batcher = batcherFor(database);
      mention(batcher, '1');
      await database.close();

      await expectLater(batcher.flushAll(), throwsStateError);
    },
  );
}
