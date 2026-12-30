// Fork: tests the fork adds, kept out of upstream's event_handler_read_state_test.dart so that
// file stays as upstream has it.
//
// tyne-chat/tyne#466: since upstream's 70fc7129e a read mark stays in memory until it is reported,
// and screens that read the database showed a DM as unread after the user's own message. The fork
// stored marks at once until upstream fixed the same cases (ee49f13210 stores the ack of the user's
// own message, 4964963f42 and 1c5ea31859 make the DM list and the NEW divider apply the marks held
// in memory). These tests stay as the guard, on what the user sees.
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart';
import 'package:fluxer_app/core/gateway/event_handler.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/features/channels/data/read_state_repository.dart';
import 'package:fluxer_app/features/channels/providers/read_state_write_batcher_provider.dart';
import 'package:fluxer_app/features/chat/data/message_write_batcher.dart';
import 'package:fluxer_app/features/chat/providers/core/message_list_read_state_provider.dart';
import 'package:fluxer_app/features/chat/providers/messages/realtime_events.dart';
import 'package:fluxer_app/features/dm/providers/unread_dm_provider.dart';
import 'package:fluxer_dart/export.dart';
import 'package:fluxer_dart/gateway.dart';

import '../../helpers/open_test_database.dart';
import 'event_handler_read_state_test.dart' hide main;

const String _dmId = 'dm-1';
const Duration _kWait = Duration(seconds: 5);

final String _readId = forkUpstream.snowflakeForUtc(
  DateTime.utc(2026, 11, 2, 12),
);
final String _newId = forkUpstream.snowflakeForUtc(
  DateTime.utc(2026, 11, 2, 12, 1),
);
final String _newerId = forkUpstream.snowflakeForUtc(
  DateTime.utc(2026, 11, 2, 12, 2),
);

/// A DM whose last message, [_readId], is read.
Future<void> _seedReadDm(FluxerDatabase db) async {
  await db.dmChannelDao.upsertDmChannels([
    DmChannelsCompanion.insert(
      id: _dmId,
      recipientId: 'other',
      lastMessageId: Value(_readId),
      lastMessageTime: Value(DateTime.utc(2026, 11, 2, 12)),
      unreadCount: const Value(0),
    ),
  ]);
  await db.readStateDao.upsertReadState(
    ReadStatesCompanion(
      channelId: const Value(_dmId),
      lastMessageId: Value(_readId),
      mentionCount: const Value(0),
      lastPinTimestamp: const Value('2026-11-01T10:00:00.000Z'),
      version: const Value('7'),
      flags: const Value(4),
    ),
  );
}

/// The app's wiring: the provider's read-state batcher, and the message write batcher unless
/// [direct], in which case the handler moves the DM's last message itself, right after the ack.
/// Returns every `hasUnread` the unread DM list reports for the DM after the setup.
Future<
  ({
    ProviderContainer container,
    GatewayEventHandler handler,
    List<bool> dmUnread,
  })
>
_openApp(FluxerDatabase db, {bool direct = false, bool dmOpen = false}) async {
  await _seedReadDm(db);
  final ProviderContainer container = ProviderContainer(
    overrides: [fluxerDatabaseProvider.overrideWithValue(db)],
  );
  addTearDown(container.dispose);
  final List<bool> dmUnread = <bool>[];
  final subscription = container.listen(
    unreadDmChannelsProvider,
    (_, UnreadDmState next) => dmUnread.add(next.hasUnread(_dmId)),
    fireImmediately: true,
  );
  addTearDown(subscription.close);
  MessageWriteBatcher? messageWriteBatcher;
  if (!direct) {
    messageWriteBatcher = MessageWriteBatcher(database: db);
    addTearDown(messageWriteBatcher.dispose);
  }
  final GatewayEventHandler handler = GatewayEventHandler(
    database: db,
    currentUserId: 'me',
    readStateWriteBatcher: container.read(readStateWriteBatcherProvider),
    messageWriteBatcher: messageWriteBatcher,
    isAutoAckActive: dmOpen ? (String id) => id == _dmId : null,
    isAtLiveTail: dmOpen ? (String id) => id == _dmId : null,
  );
  await pumpEventQueue();
  expect(dmUnread, isNotEmpty);
  expect(dmUnread, everyElement(isFalse));
  dmUnread.clear();
  return (container: container, handler: handler, dmUnread: dmUnread);
}

MessageCreateEvent _created(String id, {required String authorId}) =>
    MessageCreateEvent(
      message: forkUpstream.message(
        id: id,
        channelId: _dmId,
        authorId: authorId,
      ),
    );

Future<void> _storedAck(FluxerDatabase db, String messageId) => db.readStateDao
    .watchReadState(_dmId)
    .firstWhere((ReadState? row) => row?.lastMessageId == messageId)
    .timeout(_kWait);

Future<void> _dmLastMessage(FluxerDatabase db, String messageId) => db
    .dmChannelDao
    .watchDmChannels()
    .firstWhere(
      (List<DmChannel> rows) => rows.any(
        (DmChannel r) => r.id == _dmId && r.lastMessageId == messageId,
      ),
    )
    .timeout(_kWait);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('read marks show at once', () {
    test("the user's own DM message never shows the DM as unread", () async {
      final FluxerDatabase db = openTestDatabase();
      final app = await _openApp(db);

      await app.handler.handle(_created(_newId, authorId: 'me'));
      await _dmLastMessage(db, _newId);
      await _storedAck(db, _newId);
      await pumpEventQueue();

      expect(app.dmUnread, everyElement(isFalse));
      expect(
        app.container.read(unreadDmChannelsProvider).hasUnread(_dmId),
        isFalse,
      );
    });

    test(
      'the DM stays read when the last message moves right after the ack',
      () async {
        final FluxerDatabase db = openTestDatabase();
        final app = await _openApp(db, direct: true);

        await app.handler.handle(_created(_newId, authorId: 'me'));
        await _storedAck(db, _newId);
        await pumpEventQueue();

        expect(
          (await db.dmChannelDao.getDmChannelById(_dmId))?.lastMessageId,
          _newId,
        );
        expect(app.dmUnread, everyElement(isFalse));
      },
    );

    test("the NEW divider reads the user's own message as read", () async {
      final FluxerDatabase db = openTestDatabase();
      final app = await _openApp(db);
      final divider = app.container.listen(
        messageListEffectiveReadStateProvider(_dmId),
        (_, _) {},
        fireImmediately: true,
      );
      addTearDown(divider.close);

      await app.handler.handle(_created(_newId, authorId: 'me'));
      await _storedAck(db, _newId);
      await pumpEventQueue();

      expect(
        app.container
            .read(messageListEffectiveReadStateProvider(_dmId))
            .value
            ?.lastMessageId,
        _newId,
      );
    });

    test('a message read in an open DM never shows the DM as unread', () async {
      final FluxerDatabase db = openTestDatabase();
      final app = await _openApp(db, dmOpen: true);

      await app.handler.handle(_created(_newId, authorId: 'other'));
      await _dmLastMessage(db, _newId);
      await pumpEventQueue();

      expect(app.dmUnread, everyElement(isFalse));
      expect(
        app.container.read(unreadDmChannelsProvider).hasUnread(_dmId),
        isFalse,
      );
    });

    test(
      'the NEW divider reads a message read in an open DM as read',
      () async {
        final FluxerDatabase db = openTestDatabase();
        final app = await _openApp(db, dmOpen: true);
        final divider = app.container.listen(
          messageListEffectiveReadStateProvider(_dmId),
          (_, _) {},
          fireImmediately: true,
        );
        addTearDown(divider.close);

        await app.handler.handle(_created(_newId, authorId: 'other'));
        await _dmLastMessage(db, _newId);
        await pumpEventQueue();

        expect(
          app.container
              .read(messageListEffectiveReadStateProvider(_dmId))
              .value
              ?.lastMessageId,
          _newId,
        );
      },
    );
  });

  // What waits to be written is not in the database, nor in the index that is filled with it
  // (tyne-chat/tyne#1463). The lists tell by the answer whether they lack a message.
  test('the last message is one that still waits to be written', () async {
    final FluxerDatabase db = openTestDatabase();
    await _seedReadDm(db);
    final MessageWriteBatcher batcher = MessageWriteBatcher(
      database: db,
      window: const Duration(hours: 1),
    );
    addTearDown(batcher.dispose);
    final List<(String, String?)> asked = <(String, String?)>[];
    final GatewayEventHandler handler = GatewayEventHandler(
      database: db,
      currentUserId: 'me',
      messageWriteBatcher: batcher,
      loadedTailBehindServer:
          ({
            required String channelId,
            required String messageId,
            required String? previousChannelLastMessageId,
          }) {
            asked.add((messageId, previousChannelLastMessageId));
            return false;
          },
    );

    await handler.handle(_created(_newId, authorId: 'other'));
    await handler.handle(_created(_newerId, authorId: 'other'));

    expect(asked, [(_newId, _readId), (_newerId, _newId)]);
  });

  // As it does for one that was written (tyne-chat/tyne#1432): there may be messages before it that the
  // phone does not have.
  for (final bool hasAll in <bool>[false, true]) {
    test(
      'a last message that is deleted before it was written '
      '${hasAll ? 'gives way to the one before it, if the phone has all in between' : 'stays the last one'}',
      () async {
        final FluxerDatabase db = openTestDatabase();
        await _seedReadDm(db);
        final MessageWriteBatcher batcher = MessageWriteBatcher(
          database: db,
          window: const Duration(hours: 1),
        );
        addTearDown(batcher.dispose);
        final List<String?> previous = <String?>[];
        final GatewayEventHandler handler = GatewayEventHandler(
          database: db,
          currentUserId: 'me',
          messageWriteBatcher: batcher,
          readStateRepository: ReadStateRepository(FluxerClient(Dio()), db),
          onMessageCreate: (MessageCreateDispatch dispatch) =>
              previous.add(dispatch.snapshot.previousChannelLastMessageId),
        );
        await handler.handle(_created(_readId, authorId: 'other'));
        await batcher.flush();
        if (hasAll) {
          final int read = int.parse(_readId);
          db.messageDao.forkHistory.sawStretch(_dmId, read, read);
        }
        previous.clear();

        await handler.handle(_created(_newId, authorId: 'other'));
        await handler.handle(
          MessageDeleteEvent(channelId: _dmId, messageId: _newId),
        );
        await handler.handle(_created(_newerId, authorId: 'other'));

        expect(previous, [_readId, if (hasAll) _readId else _newId]);
      },
    );
  }
}
