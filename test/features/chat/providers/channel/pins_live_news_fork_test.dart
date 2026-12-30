// Fork: tyne-chat/tyne#1476. What the open list of pins shows when messages
// change while it waits for an answer.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/features/chat/data/channel_pins_repository.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/providers/channel/details_providers.dart';
import 'package:fluxer_app/features/chat/providers/messages/realtime_events.dart';
import 'package:fluxer_app/features/chat/providers/messages/realtime_provider.dart';
import 'package:fluxer_app/features/mature_content/providers/agreements_provider.dart';
import 'package:fluxer_dart/export.dart';
import 'package:fluxer_dart/gateway.dart';

import '../../../../helpers/open_test_database.dart';

const String _channelId = 'channel-1';

PinnedMessageEntry _pin(String id) => PinnedMessageEntry(
  message: Message(
    id: id,
    channelId: _channelId,
    authorId: 'author',
    authorName: 'someone',
    content: 'message $id',
    timestamp: DateTime.utc(2026, 5, 6),
    isPinned: true,
  ),
  pinnedAt: DateTime.utc(2026, 5, 6),
);

/// Pins whose answers wait until the test gives them.
class _HeldPins implements ChannelPinsRepository {
  final List<Completer<PinnedMessagesPage>> pages =
      <Completer<PinnedMessagesPage>>[];
  final Completer<void> unpinned = Completer<void>();

  @override
  Future<PinnedMessagesPage> listPinnedMessages({
    required String channelId,
    DateTime? before,
  }) {
    pages.add(Completer<PinnedMessagesPage>());
    return pages.last.future;
  }

  @override
  Future<void> unpinMessage({
    required String channelId,
    required String messageId,
  }) => unpinned.future;

  void answer(List<String> ids, {bool hasMore = false}) => pages.last.complete(
    PinnedMessagesPage(items: ids.map(_pin).toList(), hasMore: hasMore),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _HeldPins server;
  late ProviderContainer container;

  Iterable<String> shown() => container
      .read(channelPinsProvider(_channelId))
      .requireValue
      .items
      .map((PinnedMessageEntry entry) => entry.message.id);

  Future<void> hearDeleted(String id) async {
    container
        .read(messageRealtimeBusProvider)
        .emit(
          MessageDeleted(
            MessageDeleteEvent(channelId: _channelId, messageId: id),
          ),
        );
    await pumpEventQueue();
  }

  Future<void> hearEdited(String id, String content) async {
    container
        .read(messageRealtimeBusProvider)
        .emit(
          MessageUpdated(
            MessageUpdateEvent(
              message: MessageResponseSchema.fromJson(<String, Object?>{
                'id': id,
                'channel_id': _channelId,
                'author': <String, Object?>{
                  'id': 'author',
                  'username': 'someone',
                  'discriminator': '0001',
                  'global_name': null,
                  'avatar': null,
                  'avatar_color': null,
                  'flags': 0,
                },
                'type': 0,
                'flags': 0,
                'content': content,
                'timestamp': '2026-05-06T00:00:00.000Z',
                'edited_timestamp': '2026-05-07T00:00:00.000Z',
                'pinned': true,
                'mention_everyone': false,
                'tts': false,
                'mentions': <Object?>[],
                'mention_roles': <Object?>[],
              }),
            ),
            mentionsCurrentUser: false,
          ),
        );
    await pumpEventQueue();
  }

  String content(String id) => container
      .read(channelPinsProvider(_channelId))
      .requireValue
      .items
      .firstWhere((PinnedMessageEntry entry) => entry.message.id == id)
      .message
      .content;

  setUp(() async {
    server = _HeldPins();
    container = ProviderContainer(
      overrides: [
        channelPinsRepositoryProvider.overrideWithValue(server),
        fluxerDatabaseProvider.overrideWithValue(openTestDatabase()),
        shouldShowMatureContentGateProvider(
          _channelId,
        ).overrideWith((ref) => Future<bool>.value(false)),
      ],
    );
    addTearDown(container.dispose);
    container.listen(channelPinsProvider(_channelId), (_, _) {});
    await pumpEventQueue();
    server.answer(<String>['3', '2'], hasMore: true);
    await pumpEventQueue();
    expect(shown(), <String>['3', '2']);
  });

  test('a pin deleted while a further page loads stays away', () async {
    final Future<void> more = container
        .read(channelPinsProvider(_channelId).notifier)
        .loadMore();
    await hearDeleted('2');
    expect(shown(), <String>['3'], reason: 'before the page');
    server.answer(<String>['1']);
    await more;

    expect(shown(), <String>['3', '1']);
  });

  test('a pin edited while a further page loads keeps its new text', () async {
    final Future<void> more = container
        .read(channelPinsProvider(_channelId).notifier)
        .loadMore();
    await hearEdited('2', 'edited');
    expect(content('2'), 'edited', reason: 'before the page');
    server.answer(<String>['1']);
    await more;

    expect(content('2'), 'edited');
    expect(shown(), <String>['3', '2', '1']);
  });

  test('a pin deleted while a further page fails to load stays away', () async {
    final Future<void> more = container
        .read(channelPinsProvider(_channelId).notifier)
        .loadMore();
    await hearDeleted('2');
    server.pages.last.completeError(Exception('offline'));
    await more;

    expect(shown(), <String>['3']);
  });

  test('a pin deleted while another is unpinned stays away', () async {
    final Future<void> unpin = container
        .read(channelPinsProvider(_channelId).notifier)
        .unpin(_pin('3'));
    await hearDeleted('2');
    expect(shown(), <String>['3'], reason: 'before the answer');
    server.unpinned.complete();
    await unpin;

    expect(shown(), isEmpty);
  });
}
