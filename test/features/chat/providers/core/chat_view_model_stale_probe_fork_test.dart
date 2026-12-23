// Fork: a chat whose newest message was deleted kept showing the loading
// placeholders below its last message, and asked the server for newer messages
// without end, until the app was restarted (tyne-chat/tyne#1313).
//
// The channel's last-message pointer goes on naming a deleted message on the
// server, so READY brings it back after a reconnect. Upstream's
// deletedPointerPastTail asks the server whether anything is left past the
// list's last message, and remembers the answer. "Yes" is true only until that
// message is deleted; reused after that, it told the chat again and again that
// newer messages were missing. confirmProvisionalTail kept its "no, that is not
// the newest message" across a reconnect in the same way (tyne-chat/tyne#1314).
import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' hide Message;
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/providers/core/read_viewport_provider.dart';
import 'package:fluxer_app/features/chat/providers/messages/realtime_events.dart';
import 'package:fluxer_app/features/chat/providers/messages/realtime_provider.dart';
import 'package:fluxer_dart/gateway.dart';

import '../../../../helpers/chat_view_model_pagination_test_harness.dart';
import '../../../../helpers/fork_message_gap_harness.dart';
import '../../../../helpers/open_test_database.dart';

const String _attachmentId = 'image-1';

/// The chat has said this often that newer messages are missing: it loops.
const int _kLoop = 20;

/// [GapServer] that also deletes messages and attachments. As on the server, a
/// message without text goes with its only attachment.
class _DeletingServer extends GapServer {
  /// While set, a delete waits for it before the message goes.
  Completer<void>? deleteHold;

  /// Whether the server refuses to delete.
  bool refusesDeletes = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final RegExpMatch? match = RegExp(
      '/channels/$kGapChannelId/messages/([^/]+)(/attachments/[^/]+)?\$',
    ).firstMatch(options.uri.path);
    if (options.method != 'DELETE' || match == null) {
      return await super.fetch(options, requestStream, cancelFuture);
    }
    requests.add('delete');
    await deleteHold?.future;
    if (refusesDeletes) {
      return ResponseBody.fromString('', 403, statusMessage: 'Forbidden');
    }
    history.removeWhere(
      (Map<String, Object?> row) => row['id'] == match.group(1),
    );
    return ResponseBody.fromString('', 204, statusMessage: 'No Content');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FluxerDatabase db;
  late _DeletingServer server;
  late ProviderContainer container;

  /// How often the chat has said that newer messages are missing.
  late int behindCount;

  /// What the list reports once it has laid out: the reader is at its end.
  void sampleAtTail() {
    final List<Message> shown = container.read(chatViewModelProvider).messages;
    container
        .read(chatReadViewportProvider.notifier)
        .updateViewport(
          channelId: kGapChannelId,
          nearLoadedTail: true,
          distanceFromBottom: 0,
          sampledTailId: shown.lastOrNull?.id,
        );
  }

  /// The gateway handler's work for MESSAGE_DELETE: the row and the pointer
  /// first, then the chat.
  Future<void> deliverDelete(String messageId) async {
    await db.messageDao.deleteMessages(kGapChannelId, <String>[messageId]);
    await db.channelDao.setLastMessageId(kGapChannelId, server.historyIds.last);
    container
        .read(messageRealtimeBusProvider)
        .emit(
          MessageDeleted(
            MessageDeleteEvent(channelId: kGapChannelId, messageId: messageId),
          ),
        );
    await paginationFlushAsync();
  }

  /// The app comes back with a new session: READY's pointer still names the
  /// deleted message, and the chat catches up with the server.
  Future<void> reconnect(String deletedId) async {
    await db.channelDao.setLastMessageId(kGapChannelId, deletedId);
    await container
        .read(chatViewModelProvider.notifier)
        .refreshAfterSessionRecovery();
    await paginationFlushAsync();
  }

  /// The chat stays open with the reader at its end.
  Future<void> stayOpen() async {
    for (int i = 0; i < 5 && behindCount < _kLoop; i++) {
      sampleAtTail();
      await paginationFlushAsync();
    }
  }

  /// The chat rests at its last message: nothing newer promised, and no more
  /// requests however long it stays open.
  Future<void> expectSettled() async {
    await stayOpen();
    expect(behindCount, lessThan(_kLoop), reason: 'the chat asks in a loop');
    server.requests.clear();
    behindCount = 0;
    await stayOpen();
    expect(server.requests, isEmpty, reason: 'the open chat asks for nothing');
    expect(behindCount, 0);
    expect(
      gapListShape(container.read(chatViewModelProvider), server),
      gapCompleteShape(server),
    );
  }

  setUp(() async {
    db = openTestDatabase();
    addTearDown(db.close);
    server = _DeletingServer();
    await seedGapChannels(db);
    await setGapReadMark(db, gapHistoryId(kGapHistoryLength - 1));
    container = paginationContainer(db, server);
    addTearDown(container.dispose);
    behindCount = 0;
    container.listen<bool>(
      chatViewModelProvider.select((ChatViewState s) => s.hasMoreNewerMessages),
      (bool? previous, bool next) {
        // The loop leaves the test no turn to fail in, so it is cut off here.
        if (next && ++behindCount == _kLoop) {
          scheduleMicrotask(container.dispose);
        }
      },
    );
    await container
        .read(chatViewModelProvider.notifier)
        .switchChannel(kGapChannelId);
    container
        .read(chatReadViewportProvider.notifier)
        .setViewportActive(channelId: kGapChannelId, isActive: true);
    await paginationFlushAsync();
    sampleAtTail();
    await paginationFlushAsync();
  });

  /// The user's own message at the end of the chat, read.
  Future<String> ownNewestMessage() async {
    final Map<String, Object?> row = server.post(authorId: 'me');
    final String messageId = row['id']! as String;
    await storeGapCreate(db, row);
    emitGapCreate(container, row);
    await paginationFlushAsync();
    await setGapReadMark(db, messageId);
    sampleAtTail();
    await paginationFlushAsync();
    expect(container.read(chatViewModelProvider).messages.last.id, messageId);
    return messageId;
  }

  test('the newest message, while the server is deleting it', () async {
    final String messageId = await ownNewestMessage();

    // The list drops the message at once; the server still has it.
    server.deleteHold = Completer<void>();
    final Future<void> deleted = container
        .read(chatViewModelProvider.notifier)
        .deleteMessage(messageId);
    server.requests.clear();
    behindCount = 0;
    await stayOpen();
    expect(behindCount, 0, reason: 'nothing newer is missing');
    expect(server.requests.length, lessThanOrEqualTo(2));

    server.deleteHold!.complete();
    await deleted;
    await deliverDelete(messageId);
    await reconnect(messageId);

    await expectSettled();
  });

  test('the newest message, when the server refuses to delete it', () async {
    final String messageId = await ownNewestMessage();
    server
      ..deleteHold = Completer<void>()
      ..refusesDeletes = true;
    final Future<void> deleted = container
        .read(chatViewModelProvider.notifier)
        .deleteMessage(messageId);
    await stayOpen();

    server.deleteHold!.complete();
    await deleted;
    await paginationFlushAsync();

    // The message is back, and the chat rests at it.
    await expectSettled();
    expect(container.read(chatViewModelProvider).messages.last.id, messageId);
  });

  test('the newest message, deleted with its only image', () async {
    // The message is stored, and its pointer with it, just before the list
    // shows it; the reader comes back to the app at that moment.
    final Map<String, Object?> row = server.post(authorId: 'me', content: '');
    row['attachments'] = <Map<String, Object?>>[
      <String, Object?>{
        'id': _attachmentId,
        'filename': 'image.png',
        'size': 1024,
        'flags': 0,
        'url': 'https://cdn.fluxer.app/image.png',
        'proxy_url': 'https://cdn.fluxer.app/image.png',
        'content_type': 'image/png',
        'description': null,
      },
    ];
    final String messageId = row['id']! as String;
    container
        .read(chatReadViewportProvider.notifier)
        .setViewportActive(channelId: kGapChannelId, isActive: false);
    await paginationFlushAsync();
    await storeGapCreate(db, row);
    container
        .read(chatReadViewportProvider.notifier)
        .setViewportActive(channelId: kGapChannelId, isActive: true);
    await paginationFlushAsync();
    emitGapCreate(container, row);
    await paginationFlushAsync();
    sampleAtTail();
    await paginationFlushAsync();
    expect(container.read(chatViewModelProvider).messages.last.id, messageId);

    await container
        .read(chatViewModelProvider.notifier)
        .deleteMessageAttachment(
          messageId: messageId,
          attachmentId: _attachmentId,
        );
    await deliverDelete(messageId);
    await reconnect(messageId);

    await expectSettled();
  });

  test('a newer message, deleted between two reconnects', () async {
    // The reader is further up, so the reconnects leave the list as it is.
    container
        .read(chatReadViewportProvider.notifier)
        .updateViewport(
          channelId: kGapChannelId,
          nearLoadedTail: false,
          distanceFromBottom: 2000,
          sampledTailId: server.historyIds.last,
        );
    await paginationFlushAsync();
    final String messageId = server.post(authorId: 'other')['id']! as String;
    await reconnect(messageId);
    expect(container.read(chatViewModelProvider).hasMoreNewerMessages, isTrue);

    server.history.removeLast();
    await deliverDelete(messageId);
    await reconnect(messageId);

    // The reader scrolls down to the last message.
    await container.read(chatViewModelProvider.notifier).loadNewer();
    await paginationFlushAsync();
    await expectSettled();
  });
}
