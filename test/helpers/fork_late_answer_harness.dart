// Fork: tyne-chat/tyne#1284. A scene for the tests of an answer that reaches
// the app after the gateway's news of the same message: the server dispatches
// a send's MESSAGE_CREATE, or an edit's MESSAGE_UPDATE, before it answers, and
// a link's embed follows by MESSAGE_UPDATE a few milliseconds later, so over
// HTTP the answer can arrive after the update. The fake server holds a send's
// or an edit's answer back until the test lets it go.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' hide Message;
import 'package:fluxer_app/core/gateway/event_handler.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/providers/guild/composer_access_provider.dart';
import 'package:fluxer_app/features/chat/providers/messages/realtime_events.dart';
import 'package:fluxer_app/features/chat/providers/messages/realtime_provider.dart';
import 'package:fluxer_dart/export.dart';
import 'package:fluxer_dart/gateway.dart';

import '../fork_support/wait_until.dart';
import 'chat_view_model_pagination_test_harness.dart';
import 'fork_message_gap_harness.dart';
import 'open_test_database.dart';

const String kLateAnswerLink = 'https://example.com/song';

/// When the fake server says an edit was made. The milliseconds matter: the
/// database keeps edit times to the second.
const String kLateAnswerEditedAt = '2026-12-19T00:00:00.123Z';

/// The gap server, which also takes edits of the channel's messages.
class LateAnswerServer extends GapServer {
  /// While set, edits wait for it before the server answers.
  Completer<void>? editHold;

  static final RegExp _editPath = RegExp(
    '/channels/$kGapChannelId/messages/([0-9]+)\$',
  );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final RegExpMatch? edit = _editPath.firstMatch(options.uri.path);
    if (options.method != 'PATCH' || edit == null) {
      return await super.fetch(options, requestStream, cancelFuture);
    }
    requests.add('edit');
    final String content = await _editedContent(options.data, requestStream);
    await editHold?.future;
    final Map<String, Object?> row =
        history.firstWhere((Map<String, Object?> m) => m['id'] == edit.group(1))
          ..['content'] = content
          ..['edited_timestamp'] = kLateAnswerEditedAt;
    return ResponseBody.fromString(
      jsonEncode(row),
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>['application/json'],
      },
    );
  }
}

/// The content an edit asks for: the SDK sends edits as multipart form data,
/// the persona path as JSON.
Future<String> _editedContent(
  Object? data,
  Stream<Uint8List>? requestStream,
) async {
  if (data is FormData) {
    return data.fields
        .firstWhere((MapEntry<String, String> field) => field.key == 'content')
        .value;
  }
  final Map<String, dynamic> body = data is Map<String, dynamic>
      ? data
      : jsonDecode(
              data is String
                  ? data
                  : utf8.decode(
                      await requestStream!
                          .expand((Uint8List chunk) => chunk)
                          .toList(),
                    ),
            )
            as Map<String, dynamic>;
  return body['content']! as String;
}

typedef LateAnswerScene = ({
  FluxerDatabase db,
  LateAnswerServer server,
  ProviderContainer container,
  ChatViewModel notifier,
});

ChatViewState lateAnswerState(LateAnswerScene scene) =>
    scene.container.read(chatViewModelProvider);

/// Opens the channel on its newest messages.
Future<LateAnswerScene> openLateAnswerChannel() async {
  final FluxerDatabase db = openTestDatabase();
  await seedGapChannels(db);
  final LateAnswerServer server = LateAnswerServer();
  final ProviderContainer container = paginationContainer(db, server);
  addTearDown(container.dispose);
  // The composer on screen listens to its guild access; a send only reads it.
  container.listen(guildComposerAccessProvider(kGapChannelId), (_, _) {});
  final ChatViewModel notifier = container.read(chatViewModelProvider.notifier);
  await notifier.switchChannel(kGapChannelId);
  await paginationFlushAsync();
  return (db: db, server: server, container: container, notifier: notifier);
}

/// A message of mine as the server has it: the link, the send's nonce and,
/// once the worker has unfurled the link, its embed.
Map<String, Object?> lateAnswerRow(
  String id,
  String nonce, {
  bool withEmbed = false,
  String content = kLateAnswerLink,
  String? editedTimestamp,
}) => <String, Object?>{
  ...paginationMessageJson(id: id, channelId: kGapChannelId, authorId: 'me'),
  'content': content,
  'nonce': nonce,
  'edited_timestamp': ?editedTimestamp,
  'embeds': <Object?>[
    if (withEmbed)
      <String, Object?>{
        'type': 'link',
        'url': kLateAnswerLink,
        'title': 'Song',
      },
  ],
};

/// The app's own handler of gateway events, handing them on to the chat of
/// [scene] as `gatewayEventHandlerProvider` does.
GatewayEventHandler _gatewayOf(LateAnswerScene scene) {
  final MessageRealtimeBus chat = scene.container.read(
    messageRealtimeBusProvider,
  );
  return GatewayEventHandler(
    database: scene.db,
    currentUserId: 'me',
    onMessageCreate: (MessageCreateDispatch dispatch) => chat.emit(
      MessageCreated(event: dispatch.event, snapshot: dispatch.snapshot),
    ),
    onMessageUpdate: (event, {required bool mentionsCurrentUser}) => chat.emit(
      MessageUpdated(event, mentionsCurrentUser: mentionsCurrentUser),
    ),
    onMessageDelete: (event) => chat.emit(MessageDeleted(event)),
    onMessageDeleteBulk: (event) => chat.emit(MessagesDeletedBulk(event)),
  );
}

/// The app hears a MESSAGE_CREATE for [row].
Future<void> lateAnswerGatewayCreate(
  LateAnswerScene scene,
  Map<String, Object?> row,
) async {
  await _gatewayOf(
    scene,
  ).handle(MessageCreateEvent(message: MessageResponseSchema.fromJson(row)));
  await paginationFlushAsync();
}

/// The app hears a MESSAGE_UPDATE for [row]. With [stored] false the database
/// cannot take it.
Future<void> lateAnswerGatewayUpdate(
  LateAnswerScene scene,
  Map<String, Object?> row, {
  bool stored = true,
}) async {
  final MessageUpdateEvent event = MessageUpdateEvent(
    message: MessageResponseSchema.fromJson(row),
  );
  if (stored) {
    await _gatewayOf(scene).handle(event);
  } else if (scene.db.messageDao.forkNews.hearEvent(event.message)) {
    scene.container
        .read(messageRealtimeBusProvider)
        .emit(MessageUpdated(event, mentionsCurrentUser: false));
  }
  await paginationFlushAsync();
}

/// The app hears a MESSAGE_DELETE.
Future<void> lateAnswerGatewayDelete(
  LateAnswerScene scene,
  String id, {
  String channelId = kGapChannelId,
}) async {
  await _gatewayOf(
    scene,
  ).handle(MessageDeleteEvent(channelId: channelId, messageId: id));
  await paginationFlushAsync();
}

/// The app hears a MESSAGE_DELETE_BULK.
Future<void> lateAnswerGatewayDeleteBulk(
  LateAnswerScene scene,
  List<String> ids,
) async {
  await _gatewayOf(
    scene,
  ).handle(MessageDeleteBulkEvent(channelId: kGapChannelId, ids: ids));
  await paginationFlushAsync();
}

List<Message> lateAnswerCopies(LateAnswerScene scene, String id) => <Message>[
  for (final Message message in lateAnswerState(scene).messages)
    if (message.id == id) message,
];

int lateAnswerEmbedsOnScreen(LateAnswerScene scene, String id) =>
    lateAnswerCopies(scene, id).single.embeds.length;

/// The stored copy of message [id], or null when none is stored.
Future<Message?> lateAnswerStored(LateAnswerScene scene, String id) async {
  final row = await scene.db.messageDao.getMessage(kGapChannelId, id);
  return row == null ? null : Message.fromRow(row);
}

/// Starts a send of the link whose answer the server holds back, and waits
/// until the request has reached the server. Returns the send, the id the
/// server gives the message and the send's nonce.
Future<(Future<void>, String, String)> lateAnswerSendHeldBack(
  LateAnswerScene scene,
) async {
  final String id = gapHistoryId(scene.server.history.length);
  final Completer<void> hold = scene.server.sendHold = Completer<void>();
  addTearDown(() {
    if (!hold.isCompleted) {
      hold.complete();
    }
  });
  final Future<void> send = scene.notifier.sendMessage(text: kLateAnswerLink);
  await waitUntil(
    () => scene.server.requests.contains('send'),
    'the send to reach the server',
  );
  final Message pending = lateAnswerState(scene).messages.lastWhere(
    (Message m) => m.deliveryState == MessageDeliveryState.sending,
  );
  return (send, id, pending.clientNonce!);
}

/// Lets the held-back answer go, and waits for [request] to finish.
Future<void> lateAnswerRelease(
  LateAnswerScene scene,
  Completer<void> hold,
  Future<void> request,
) async {
  hold.complete();
  await request;
  await paginationFlushAsync();
}
