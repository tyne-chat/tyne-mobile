// Fork: tyne-chat/tyne#1405. READY starts a new session, whose message versions
// are not compared with the last one's: a server restored from a backup counts
// from lower numbers again, and its messages must not be refused.
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' hide Message;
import 'package:fluxer_app/core/gateway/event_handler.dart';
import 'package:fluxer_dart/export.dart';
import 'package:fluxer_dart/gateway.dart';

import '../../helpers/fork_late_answer_harness.dart';
import '../../helpers/fork_message_gap_harness.dart';
import '../../helpers/open_test_database.dart';
import '../../helpers/ready_guilds.dart';
import 'event_handler_ready_snapshot_test.dart' hide main;

final String _id = gapHistoryId(3);

MessageUpdateEvent _update(String content, int version) => MessageUpdateEvent(
  message: MessageResponseSchema.fromJson(<String, Object?>{
    ...lateAnswerRow(_id, 'nonce', content: content),
    'version': version,
  }),
);

MessageCreateEvent _create(String content, int version) => MessageCreateEvent(
  message: MessageResponseSchema.fromJson(<String, Object?>{
    ...lateAnswerRow(_id, 'nonce', content: content),
    'version': version,
  }),
);

void main() {
  test('a message that a page has brought already is stored as the page had '
      'it', () async {
    final FluxerDatabase database = openTestDatabase();
    await seedGapChannels(database);
    final GatewayEventHandler handler = GatewayEventHandler(database: database);
    database.messageDao.forkNews.hearPage(<MessageResponseSchema>[
      _update('edited', 2).message,
    ]);
    await handler.handle(_create('as sent', 1));
    expect(
      (await database.messageDao.getMessage(kGapChannelId, _id))?.content,
      'edited',
    );
  });

  test('an update older than one already here is dropped, until the next '
      'session', () async {
    final FluxerDatabase database = openTestDatabase();
    final List<String> shown = <String>[];
    final GatewayEventHandler handler = GatewayEventHandler(
      database: database,
      onMessageUpdate: (event, {required bool mentionsCurrentUser}) =>
          shown.add(event.message.content),
    );
    Future<String?> stored() async =>
        (await database.messageDao.getMessage(kGapChannelId, _id))?.content;

    await handler.handle(_create('as sent', 1));
    await handler.handle(_update('nine', 9));
    await handler.handle(_update('eight', 8));
    expect(await stored(), 'nine');
    expect(shown, <String>['nine']);

    await handler.handle(
      ReadyEvent(
        sessionId: 'session-2',
        user: forkUpstream.user(),
        guilds: readyGuilds(const <Map<String, dynamic>>[]),
        privateChannels: const [],
        relationships: const [],
        readStates: const [],
        presences: const [],
        users: const <Map<String, dynamic>>[],
      ),
    );
    // The community is not in this READY, so its messages have gone with it.
    await handler.handle(_create('three, after a restore', 3));
    expect(await stored(), 'three, after a restore');
    await handler.handle(_update('four, after a restore', 4));
    expect(await stored(), 'four, after a restore');
    expect(shown.last, 'four, after a restore');
  });
}
