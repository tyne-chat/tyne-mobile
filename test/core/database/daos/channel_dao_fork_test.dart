// Fork: tests the fork adds, kept out of upstream's channel_dao_test.dart so that file stays as
// upstream has it.
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart';

import '../../../helpers/open_test_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final ChannelsCompanion stale = ChannelsCompanion.insert(
    id: 'c1',
    guildId: 'g1',
    name: 'general',
    lastMessageId: const Value<String?>('100'),
  );
  final Map<String, Future<void> Function(FluxerDatabase db)> stores =
      <String, Future<void> Function(FluxerDatabase db)>{
        'upsertChannel': (FluxerDatabase db) =>
            db.channelDao.upsertChannel(stale),
        'upsertChannelsMerged': (FluxerDatabase db) =>
            db.channelDao.upsertChannelsMerged(<ChannelsCompanion>[stale]),
      };

  // Every start of the message from before the first read to well after the write.
  for (final MapEntry<String, Future<void> Function(FluxerDatabase db)>(
        key: name,
        value: store,
      )
      in stores.entries) {
    test(
      '$name keeps the id of a message stored at the same time, tyne-chat/tyne#1376',
      () async {
        final FluxerDatabase db = openTestDatabase();
        final List<int> lost = <int>[];
        for (int turns = 0; turns <= 40; turns++) {
          await db.channelDao.deleteChannel('c1');
          await db.channelDao.upsertChannel(stale);
          final Future<void> storing = store(db);
          for (int turn = 0; turn < turns; turn++) {
            await Future<void>.value();
          }
          await db.channelDao.advanceLastMessageIdSilently('c1', '200');
          await storing;
          final Channel? channel = await db.channelDao.getChannelById('c1');
          if (channel?.lastMessageId != '200') {
            lost.add(turns);
          }
        }
        expect(lost, isEmpty);
      },
    );
  }
}
