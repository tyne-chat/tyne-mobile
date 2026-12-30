// Fork: tyne-chat/tyne#1405. A server whose answers about one channel's
// messages wait until the test gives them, so a test decides what the app hears
// first: a page, the answer to a send or an edit, or the gateway's news.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' hide Message;
import 'package:fluxer_app/core/providers/gateway/session_recovery_provider.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/providers/core/read_viewport_provider.dart';
import 'package:fluxer_app/features/chat/providers/guild/composer_access_provider.dart';
import 'package:fluxer_dart/constants.dart';

import '../fork_support/wait_until.dart';
import 'chat_view_model_pagination_test_harness.dart';
import 'fork_late_answer_harness.dart';
import 'fork_message_gap_harness.dart';
import 'open_test_database.dart';

/// A request that waits for its answer: a `send`, an `edit`, a `page`, a
/// `look`, which asks for the followed message alone, `pins`, a `search`,
/// `mentions`, the first messages of a forum's `posts`, a `postSearch` or a
/// `newPost`.
class HeldCall {
  HeldCall(this.kind, this.body);

  final String kind;
  final Map<String, Object?> body;
  final Completer<ResponseBody> _answer = Completer<ResponseBody>();

  bool get isAnswered => _answer.isCompleted;

  void answer(Object data, {int status = 200}) => _answer.complete(
    ResponseBody.fromString(
      jsonEncode(data),
      status,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>['application/json'],
      },
    ),
  );

  void refuse({int status = 400}) => answer(<String, Object?>{
    'code': 'REFUSED',
    'message': 'refused',
  }, status: status);

  /// The answer to a `look` when the server does not have the message.
  void notFound() => refuse(status: 404);
}

class HeldServer extends LateAnswerServer {
  /// The sends, edits and pages, in the order they were asked for.
  final List<HeldCall> calls = <HeldCall>[];
  final List<HeldCall> looks = <HeldCall>[];
  final List<HeldCall> pins = <HeldCall>[];
  final List<HeldCall> searches = <HeldCall>[];
  final List<HeldCall> mentions = <HeldCall>[];
  final List<HeldCall> posts = <HeldCall>[];
  final List<HeldCall> postSearches = <HeldCall>[];
  final List<HeldCall> newPosts = <HeldCall>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final String path = options.uri.path;
    final bool list = path.endsWith('/channels/$kGapChannelId/messages');
    final String? kind = switch (options.method) {
      'POST' when list => 'send',
      'PATCH' when path.contains('/channels/$kGapChannelId/messages/') =>
        'edit',
      'GET' when list => 'page',
      'GET'
          when path.endsWith(
            '/channels/$kGapChannelId/messages/${HeldScene.messageId}',
          ) =>
        'look',
      'GET' when path.endsWith('/channels/$kGapChannelId/messages/pins') =>
        'pins',
      'POST' when path.endsWith('/search/messages') => 'search',
      'GET' when path.endsWith('/users/@me/mentions') => 'mentions',
      'POST' when path.endsWith('/post-data') => 'posts',
      'POST' when path.endsWith('/threads') => 'newPost',
      'GET' when path.endsWith('/threads/search') => 'postSearch',
      _ => null,
    };
    if (kind == null) {
      return await super.fetch(options, requestStream, cancelFuture);
    }
    final HeldCall call = HeldCall(
      kind,
      options.method == 'GET'
          ? options.uri.queryParameters
          : await _bodyOf(options, requestStream),
    );
    (switch (kind) {
      'look' => looks,
      'pins' => pins,
      'search' => searches,
      'mentions' => mentions,
      'posts' => posts,
      'postSearch' => postSearches,
      'newPost' => newPosts,
      _ => calls,
    }).add(call);
    return await call._answer.future;
  }
}

Future<Map<String, Object?>> _bodyOf(
  RequestOptions options,
  Stream<Uint8List>? stream,
) async {
  final Object? data = options.data;
  if (data is FormData) {
    return <String, Object?>{
      for (final MapEntry<String, String> field in data.fields)
        field.key: field.value,
    };
  }
  if (data is Map<String, dynamic>) {
    return data;
  }
  final String raw = data is String
      ? data
      : utf8.decode(await stream!.expand((Uint8List chunk) => chunk).toList());
  return raw.isEmpty
      ? <String, Object?>{}
      : jsonDecode(raw) as Map<String, Object?>;
}

/// The chat with a [HeldServer], and one message of mine that a test follows:
/// the newest of a short history.
class HeldScene {
  HeldScene._(this.scene, this.server);

  final LateAnswerScene scene;
  final HeldServer server;
  final List<Future<void>> _started = <Future<void>>[];

  static final String messageId = gapHistoryId(3);

  /// [historyLength] is what the app knows of the channel when it starts: 3 when
  /// nobody has sent the message yet.
  static Future<HeldScene> create({
    int historyLength = 4,
    bool canReadHistory = true,
  }) async {
    final FluxerDatabase db = openTestDatabase();
    await seedGapChannels(db, historyLength: historyLength);
    // The role of everybody in the community has its id.
    await db.roleDao.upsertRoles(<RolesCompanion>[
      RolesCompanion.insert(
        id: 'guild-1',
        guildId: 'guild-1',
        name: '@everyone',
        permissions: Value(
          '${PermissionBits.viewChannel | PermissionBits.sendMessages | (canReadHistory ? PermissionBits.readMessageHistory : 0)}',
        ),
      ),
    ]);
    final HeldServer server = HeldServer();
    final ProviderContainer container = paginationContainer(db, server);
    addTearDown(container.dispose);
    container.listen(guildComposerAccessProvider(kGapChannelId), (_, _) {});
    return HeldScene._((
      db: db,
      server: server,
      container: container,
      notifier: container.read(chatViewModelProvider.notifier),
    ), server);
  }

  /// The message as the server has it. [edited] is the minute of its last edit,
  /// 0 when it has none; a [version] is sent only when given.
  Map<String, Object?> copy(
    String content, {
    int edited = 0,
    int? version,
    bool withEmbed = false,
  }) => <String, Object?>{
    ...lateAnswerRow(
      messageId,
      'nonce',
      content: content,
      withEmbed: withEmbed,
      editedTimestamp: edited == 0
          ? null
          : DateTime.utc(2026, 12, 27, 20, edited, 0, 123).toIso8601String(),
    ),
    'version': ?version,
  };

  /// The channel's newest messages, newest first, with [message] at the end of
  /// the history or without it when null.
  List<Map<String, Object?>> page(Map<String, Object?>? message) =>
      <Map<String, Object?>>[
        ?message,
        ...paginationChannelMessages(kGapChannelId, 3).reversed,
      ];

  Message? get shown => lateAnswerState(
    scene,
  ).messages.where((Message m) => m.id == messageId).firstOrNull;

  /// Starts [action], and waits for the request it makes.
  Future<(HeldCall, Future<void>)> asked(Future<void> Function() action) async {
    final int before = server.calls.length;
    final Future<void> done = action();
    _started.add(done);
    await waitUntil(() => server.calls.length > before, 'the request');
    return (server.calls.last, done);
  }

  Future<void> open(Map<String, Object?>? message) async {
    final (HeldCall call, Future<void> done) = await asked(
      () => scene.notifier.switchChannel(kGapChannelId),
    );
    call.answer(page(message));
    await done;
    await paginationFlushAsync();
  }

  Future<(HeldCall, Future<void>)> edit(String text) => asked(() async {
    scene.notifier.startEdit(shown!);
    await scene.notifier.saveEditedMessage(text: text);
  });

  Future<(HeldCall, Future<void>)> reload() =>
      asked(scene.notifier.reloadCurrentChannel);

  /// The reader looks at the newest message.
  Future<void> readNewest() async {
    scene.container.read(chatReadViewportProvider.notifier)
      ..setViewportActive(channelId: kGapChannelId, isActive: true)
      ..updateViewport(
        channelId: kGapChannelId,
        nearLoadedTail: true,
        distanceFromBottom: 0,
        sampledTailId: null,
      );
    await paginationFlushAsync();
  }

  /// READY after a lost connection: a new session, without the events that the
  /// last one missed, and the chat asks for the channel again.
  void beginSession() {
    scene.db.messageDao.forkBeginSession();
    scene.container.read(gatewayFullRecoveryProvider.notifier).bump();
  }

  /// Waits for what [finish] ends, and for the list to settle.
  Future<void> settle(Future<void> finish) async {
    await finish;
    await paginationFlushAsync();
  }
}
