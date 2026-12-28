// Fork: tyne-chat/tyne#1405. A server whose answers about one channel's
// messages wait until the test gives them, so a test decides what the app hears
// first: a page, the answer to a send or an edit, or the gateway's news.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' hide Message;
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/providers/guild/composer_access_provider.dart';

import '../fork_support/wait_until.dart';
import 'chat_view_model_pagination_test_harness.dart';
import 'fork_late_answer_harness.dart';
import 'fork_message_gap_harness.dart';
import 'open_test_database.dart';

/// A request that waits for its answer: a `send`, an `edit` or a `page`.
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

  void refuse() => answer(<String, Object?>{
    'code': 'REFUSED',
    'message': 'refused',
  }, status: 400);
}

class HeldServer extends LateAnswerServer {
  final List<HeldCall> calls = <HeldCall>[];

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
      _ => null,
    };
    if (kind == null) {
      return await super.fetch(options, requestStream, cancelFuture);
    }
    final HeldCall call = HeldCall(
      kind,
      kind == 'page'
          ? options.uri.queryParameters
          : await _bodyOf(options, requestStream),
    );
    calls.add(call);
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
  static Future<HeldScene> create({int historyLength = 4}) async {
    final FluxerDatabase db = openTestDatabase();
    await seedGapChannels(db, historyLength: historyLength);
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

  Future<void> open(Map<String, Object?> message) async {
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

  /// Waits for what [finish] ends, and for the list to settle.
  Future<void> settle(Future<void> finish) async {
    await finish;
    await paginationFlushAsync();
  }
}
