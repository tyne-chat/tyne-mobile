// Fork: tyne-chat/tyne#1425. One channel on the phone, with everything real but
// the server: the gateway's event handler, its batched database writes, the
// repository and the view model. A test decides in which order the news comes,
// when the batch is written, and when the server reads and answers a page.
import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart'
    show ApplyInterceptor, QueryExecutor, QueryInterceptor, Value;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/api/fluxer_client_provider.dart';
import 'package:fluxer_app/core/api/fork_session_request_guard.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' hide Message;
import 'package:fluxer_app/core/gateway/event_handler.dart';
import 'package:fluxer_app/core/providers/app/ui_lifecycle_provider.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/providers/gateway/connection_provider.dart';
import 'package:fluxer_app/core/providers/gateway/gateway_ready_provider.dart';
import 'package:fluxer_app/core/providers/gateway/performance_providers.dart';
import 'package:fluxer_app/core/providers/gateway/session_recovery_provider.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/features/channels/data/ack_batcher.dart';
import 'package:fluxer_app/features/channels/providers/ack_batcher_provider.dart';
import 'package:fluxer_app/features/channels/providers/read_state_repository_provider.dart';
import 'package:fluxer_app/features/chat/data/fork_overtaken_send.dart';
import 'package:fluxer_app/features/chat/data/message_repository.dart';
import 'package:fluxer_app/features/chat/data/message_write_batcher.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_providers.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/providers/core/read_viewport_provider.dart';
import 'package:fluxer_app/features/chat/providers/guild/composer_access_provider.dart';
import 'package:fluxer_app/features/chat/providers/messages/realtime_events.dart';
import 'package:fluxer_app/features/chat/providers/messages/realtime_provider.dart';
import 'package:fluxer_app/features/chat/utils/messages/message_page_sync.dart';
import 'package:fluxer_app/features/friends/providers/friend_providers.dart';
import 'package:fluxer_app/shared/services/guild_member_hydration_service.dart';
import 'package:fluxer_dart/export.dart';
import 'package:fluxer_dart/gateway.dart';

import '../fork_support/wait_until.dart';
import 'chat_view_model_pagination_test_harness.dart';
import 'fork_history_recorder.dart';
import 'fork_message_gap_harness.dart';
import 'noop_guild_member_hydration_service.dart';
import 'open_test_database.dart';

/// A request for messages of the channel, which waits for the test.
class PageCall {
  PageCall(this.query);

  final Map<String, String> query;
  final Completer<void> _read = Completer<void>();
  final Completer<int?> _answer = Completer<int?>();

  bool get isAnswered => _answer.isCompleted;

  /// Ends once the server has the page together.
  final Completer<void> _ready = Completer<void>();

  /// The server puts the page together from what it has now.
  Future<void> read() async {
    if (!_read.isCompleted) {
      _read.complete();
    }
    await _ready.future;
  }

  /// The page arrives, or a refusal with [status].
  Future<void> answer({int? status}) async {
    await read();
    _answer.complete(status);
  }
}

class PageServer extends GapServer {
  PageServer({super.historyLength = kGapHistoryLength})
    : _newest = historyLength - 1;

  int _newest;

  /// Set while a run is written down.
  HistoryRecorder? recorder;

  /// The channel's last message as READY says it: the newest that ever was,
  /// even if it is deleted.
  String? get lastMessageId => _newest < 0 ? null : gapHistoryId(_newest);

  /// While set, requests wait for the test, in [calls].
  bool holding = false;
  final List<PageCall> calls = <PageCall>[];

  /// While set, a list waits for it before it shows a writer that no other list
  /// shows.
  Completer<void>? writerHold;

  /// While set, a request to delete a message waits for it, and gets its status.
  Completer<int>? deleteAnswer;

  /// Messages whose MESSAGE_CREATE, or MESSAGE_DELETE, has not come yet.
  final Set<int> coming = <int>{};
  final Set<int> leaving = <int>{};

  bool has(int number) => historyIds.contains(gapHistoryId(number));

  /// Adds message [number], which need not be the newest.
  Map<String, Object?> add(int number) {
    recorder?.post(number);
    coming.add(number);
    _newest = max(_newest, number);
    final Map<String, Object?> row = paginationMessageJson(
      id: gapHistoryId(number),
      channelId: kGapChannelId,
      authorId: 'other',
    );
    history
      ..add(row)
      ..sort(
        (Map<String, Object?> a, Map<String, Object?> b) => BigInt.parse(
          a['id']! as String,
        ).compareTo(BigInt.parse(b['id']! as String)),
      );
    return row;
  }

  void remove(int number) {
    recorder?.delete(number);
    leaving.add(number);
    history.removeWhere(
      (Map<String, Object?> row) => row['id'] == gapHistoryId(number),
    );
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.method == 'DELETE' && deleteAnswer != null) {
      return ResponseBody.fromString('{}', await deleteAnswer!.future);
    }
    // The app asks for one message before it takes an empty page for the truth.
    final List<String> path = options.uri.pathSegments;
    if (options.method == 'GET' &&
        path.length > 2 &&
        path[path.length - 3] == kGapChannelId &&
        path[path.length - 2] == 'messages') {
      final Map<String, Object?>? row = history
          .where((Map<String, Object?> row) => row['id'] == path.last)
          .firstOrNull;
      return ResponseBody.fromString(
        jsonEncode(row ?? const <String, Object?>{'code': 'UNKNOWN_MESSAGE'}),
        row == null ? 404 : 200,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>['application/json'],
        },
      );
    }
    if (options.method != 'GET' ||
        !options.uri.path.endsWith('/channels/$kGapChannelId/messages')) {
      return await super.fetch(options, requestStream, cancelFuture);
    }
    final Map<String, String> query = options.uri.queryParameters;
    final RecordedRequest? recorded = recorder?.sent(_queryText(query));
    Future<ResponseBody> read() async => await _record(
      recorded,
      await super.fetch(options, requestStream, cancelFuture),
    );
    if (!holding) {
      return await read();
    }
    final PageCall call = PageCall(query);
    calls.add(call);
    await call._read.future;
    final ResponseBody page = await read();
    call._ready.complete();
    final int? status = await call._answer.future;
    return status == null ? page : ResponseBody.fromString('{}', status);
  }

  static String _queryText(Map<String, String?> query) => <String?>[
    for (final String name in const <String>[
      'before',
      'after',
      'around',
      'limit',
    ])
      query[name],
  ].join('|');

  Future<ResponseBody> _record(
    RecordedRequest? request,
    ResponseBody page,
  ) async {
    if (recorder == null) {
      return page;
    }
    final String text = await utf8.decodeStream(page.stream);
    recorder!.read(
      request,
      <int>[
        for (final Object? message in jsonDecode(text) as List<Object?>)
          PhoneHistory.numberOf(
            (message! as Map<String, Object?>)['id']! as String,
          ),
      ]..sort(),
    );
    return ResponseBody.fromString(
      text,
      page.statusCode,
      headers: page.headers,
    );
  }
}

/// The app's repository, which writes down who asks for pages, and when they
/// are in the database.
class _RecordedRepository extends MessageRepository {
  _RecordedRepository(
    super._client,
    super._dio,
    super._db,
    super._currentUserId, {
    required this.recorder,
    super.forkExpectedSessionEpoch,
    super.forkOvertakenSends,
    super.mentionContextCache,
    super.gatewaySessionId,
  });

  final HistoryRecorder recorder;

  @override
  Future<MessageListLoadResult> loadMessagePage({
    required String channelId,
    int limit = 30,
    String? before,
    String? after,
    String? around,
    bool fresh = false,
  }) async {
    int? number(String? id) => id == null ? null : PhoneHistory.numberOf(id);
    final RecordedRequest? request = channelId == kGapChannelId
        ? recorder.ask(
            PageServer._queryText(<String, String?>{
              'before': before,
              'after': after,
              'around': around,
              'limit': '$limit',
            }),
            before: number(before),
            after: number(after),
            isAround: around != null,
          )
        : null;
    try {
      final MessageListLoadResult page = await super.loadMessagePage(
        channelId: channelId,
        limit: limit,
        before: before,
        after: after,
        around: around,
        fresh: fresh,
      );
      if (request != null) {
        recorder.stored(request);
      }
      return page;
    } on Object {
      if (request != null) {
        recorder.failed(request);
      }
      rethrow;
    }
  }
}

/// Keeps one answer of the database back. On a phone the database works beside
/// the app, and much can happen before the app has the answer.
class _HeldAnswer extends QueryInterceptor {
  String? about;
  Completer<void> reached = Completer<void>();
  Completer<void> release = Completer<void>();

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) async {
    final List<Map<String, Object?>> rows = await executor.runSelect(
      statement,
      args,
    );
    if (about case final String part when statement.contains(part)) {
      about = null;
      reached.complete();
      await release.future;
    }
    return rows;
  }
}

class PhoneHistory {
  PhoneHistory._(
    this.db,
    this.server,
    this.container,
    this.batcher,
    this._answer,
  ) {
    handler = GatewayEventHandler(
      database: db,
      messageWriteBatcher: batcher,
      readStateRepository: container.read(readStateRepositoryProvider),
      currentUserId: 'me',
      onMessageCreate: (MessageCreateDispatch dispatch) {
        final String? previous = dispatch.snapshot.previousChannelLastMessageId;
        server.recorder?.toldOf(
          numberOf(dispatch.event.message.id),
          previous: previous == null ? null : numberOf(previous),
        );
        void tell() => container
            .read(messageRealtimeBusProvider)
            .emit(
              MessageCreated(
                event: dispatch.event,
                snapshot: dispatch.snapshot,
              ),
            );
        if (listHold case final Completer<void> hold) {
          unawaited(hold.future.then((_) => tell()));
        } else {
          tell();
        }
      },
      onMessageDelete: (MessageDeleteEvent event) => container
          .read(messageRealtimeBusProvider)
          .emit(MessageDeleted(event)),
    );
  }

  final FluxerDatabase db;
  final PageServer server;
  final ProviderContainer container;
  final MessageWriteBatcher batcher;
  final _HeldAnswer? _answer;
  late final GatewayEventHandler handler;

  /// While set, the lists hear of a message only once it completes: the gateway's
  /// handler has more to do in between.
  Completer<void>? listHold;

  static Future<PhoneHistory> create({
    int historyLength = kGapHistoryLength,
    bool isRecorded = false,
    bool canStop = false,
  }) async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final _HeldAnswer? answer = canStop ? _HeldAnswer() : null;
    final FluxerDatabase db = answer == null
        ? openTestDatabase()
        : _openWith(answer);
    await seedGapChannels(db, historyLength: historyLength);
    final PageServer server = PageServer(historyLength: historyLength);
    final MessageWriteBatcher batcher = MessageWriteBatcher(
      database: db,
      // Written when the test says so, or when the app needs it.
      window: const Duration(days: 1),
      onFlush: (Map<String, String> ids) {
        if (ids.containsKey(kGapChannelId)) {
          server.recorder?.add('write');
        }
      },
    );
    addTearDown(batcher.dispose);
    late final PhoneHistory phone;
    if (isRecorded) {
      server.recorder = HistoryRecorder(
        historyLength: historyLength,
        shown: () => phone.state.channelId == kGapChannelId
            ? phone.shown
            : const <int>[],
      );
    }
    final ProviderContainer container = _container(db, server, batcher);
    addTearDown(container.dispose);
    container.read(gatewayReadyProvider.notifier).setReady();
    container.listen(guildComposerAccessProvider(kGapChannelId), (_, _) {});
    return phone = PhoneHistory._(db, server, container, batcher, answer);
  }

  static FluxerDatabase _openWith(_HeldAnswer answer) {
    final FluxerDatabase db = FluxerDatabase.forTesting(
      NativeDatabase.memory().interceptWith(answer),
    );
    addTearDown(() async {
      await flushTestWidgetBinding();
      await db.close();
    });
    return db;
  }

  /// As `paginationContainer`, with the batcher that the gateway writes to.
  static ProviderContainer _container(
    FluxerDatabase db,
    PageServer server,
    MessageWriteBatcher batcher,
  ) {
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.app/v1'))
      ..httpClientAdapter = server;
    final FluxerClient client = FluxerClient(
      dio,
      baseUrl: 'https://api.fluxer.app/v1',
    );
    return ProviderContainer(
      overrides: [
        messageWriteBatcherProvider.overrideWithValue(batcher),
        fluxerDatabaseProvider.overrideWithValue(db),
        appUiForegroundProvider.overrideWithValue(true),
        friendNicknameProvider.overrideWith((Ref ref, String userId) async* {
          await server.writerHold?.future;
          yield null;
        }),
        fluxerDioProvider.overrideWithValue(dio),
        fluxerClientProvider.overrideWithValue(client),
        currentUserIdProvider.overrideWithValue('me'),
        if (server.recorder case final HistoryRecorder recorder)
          messageRepositoryProvider.overrideWith(
            (Ref ref) => _RecordedRepository(
              client,
              dio,
              db,
              'me',
              recorder: recorder,
              forkExpectedSessionEpoch: ref.watch(forkAuthSessionEpochProvider),
              forkOvertakenSends: ForkOvertakenSends(ref),
              mentionContextCache: ref.watch(
                messageMentionContextCacheProvider('me'),
              ),
              gatewaySessionId: () => readGatewaySessionId(ref),
            ),
          ),
        ackBatcherProvider.overrideWith((Ref ref) {
          final AckBatcher acks = AckBatcher(
            client: client,
            batchDelay: Duration.zero,
          );
          ref.onDispose(() => unawaited(acks.dispose()));
          return acks;
        }),
        guildMemberHydrationServiceProvider.overrideWithValue(
          NoopGuildMemberHydrationService(database: db),
        ),
      ],
    );
  }

  ChatViewModel get notifier => container.read(chatViewModelProvider.notifier);

  ChatViewState get state => container.read(chatViewModelProvider);

  /// The numbers of the messages in the list, in its order.
  List<int> get shown => <int>[
    for (final Message message in state.messages)
      if (!isLocalOnlyMessage(message)) numberOf(message.id),
  ];

  /// What is wrong with the list, which must hold all that the phone was told of
  /// between its first and its last message, in order, and beyond them where it
  /// says that nothing more comes. Empty when nothing is wrong.
  String get wrong {
    final List<int> list = shown;
    final List<int> sorted = List<int>.of(list)..sort();
    final List<int> server = <int>[
      for (final String id in this.server.historyIds)
        if (!this.server.coming.contains(numberOf(id))) numberOf(id),
    ];
    final List<int> missing = <int>[
      for (final int number in server)
        if (!list.contains(number) &&
            (list.isEmpty
                ? !state.hasMoreMessages && !state.hasMoreNewerMessages
                : (number > sorted.first || !state.hasMoreMessages) &&
                      (number < sorted.last || !state.hasMoreNewerMessages)))
          number,
    ];
    final List<int> gone = <int>[
      for (final int number in list)
        if (!this.server.has(number) && !this.server.leaving.contains(number))
          number,
    ];
    return <String>[
      if (list.isEmpty &&
          server.isNotEmpty &&
          !state.isLoading &&
          !state.messageLoadFailed)
        'blank',
      if (!listEquals(list, sorted))
        'out of order: ${list.skip(list.length - 5).toList()}',
      if (missing.isNotEmpty) 'missing: $missing',
      if (gone.isNotEmpty) 'deleted: $gone',
    ].join('; ');
  }

  static final Map<String, int> _numbers = <String, int>{};

  static int numberOf(String id) => _numbers.putIfAbsent(id, () {
    for (int i = 0; i < 200000; i++) {
      if (gapHistoryId(i) == id) {
        return i;
      }
    }
    throw StateError('message $id is not one of the channel');
  });

  /// While set, no frame is drawn. The lists hear of news with the next one.
  bool isInBackground = false;

  Future<void> settle() async {
    for (int i = 0; i < 6; i++) {
      if (isInBackground) {
        for (int turn = 0; turn < 16; turn++) {
          await pumpEventQueue();
        }
      } else {
        await paginationFlushAsync();
      }
    }
  }

  Future<void> comeToFront() async {
    isInBackground = false;
    await settle();
  }

  Future<void> open([String channelId = kGapChannelId]) async {
    await notifier.switchChannel(channelId);
    await settle();
  }

  /// The reader looks at the end of the list, or scrolls away from it.
  void lookAt({required bool newest}) {
    container.read(chatReadViewportProvider.notifier)
      ..setViewportActive(channelId: kGapChannelId, isActive: true)
      ..updateViewport(
        channelId: kGapChannelId,
        nearLoadedTail: newest,
        distanceFromBottom: newest ? 0 : 5000,
        sampledTailId: null,
      );
  }

  /// The MESSAGE_CREATE of [number] comes.
  Future<void> hear(
    int number, {
    bool write = true,
    String authorId = 'other',
  }) async {
    server.recorder?.hearCreate(number);
    server.coming.remove(number);
    await handler.handle(
      MessageCreateEvent(
        message: MessageResponseSchema.fromJson(
          paginationMessageJson(
            id: gapHistoryId(number),
            channelId: kGapChannelId,
            authorId: authorId,
          ),
        ),
      ),
    );
    if (write) {
      await batcher.flush();
    }
    await settle();
  }

  /// The MESSAGE_DELETE of [number] comes.
  Future<void> hearGone(int number) async {
    server.recorder?.add('hearDelete', number);
    server.leaving.remove(number);
    await handler.handle(
      MessageDeleteEvent(
        channelId: kGapChannelId,
        messageId: gapHistoryId(number),
      ),
    );
    await settle();
  }

  /// Starts [action], and waits for the page it asks for.
  Future<(PageCall, Future<void>)> asked(Future<void> Function() action) async {
    server.holding = true;
    final int before = server.calls.length;
    final Future<void> done = action();
    await waitUntil(() => server.calls.length > before, 'the request');
    return (server.calls.last, done);
  }

  /// Starts [action], and stops it when the database has answered a query with
  /// [sql] in it. It goes on once the completer completes. For a phone that
  /// [create] made with `canStop`.
  Future<(Completer<void>, Future<void>)> stoppedAt(
    String sql,
    Future<void> Function() action,
  ) async {
    final _HeldAnswer answer = _answer!
      ..about = sql
      ..reached = Completer<void>()
      ..release = Completer<void>();
    final Future<void> done = action();
    await waitUntil(() => answer.reached.isCompleted, 'the answer about $sql');
    return (answer.release, done);
  }

  /// READY after a lost connection.
  Future<void> newSession() async {
    server
      ..coming.clear()
      ..leaving.clear();
    await batcher.flush();
    server.recorder?.newSession(server._newest < 0 ? null : server._newest);
    db.messageDao.forkBeginSession();
    await db.channelDao.upsertChannel(
      ChannelsCompanion.insert(
        id: kGapChannelId,
        guildId: 'guild-1',
        name: 'lounge',
        lastMessageId: Value<String?>(server.lastMessageId),
      ),
    );
    container.read(gatewayFullRecoveryProvider.notifier).bump();
    await settle();
  }

  Future<bool> stored(int number) async =>
      await db.messageDao.getMessage(kGapChannelId, gapHistoryId(number)) !=
      null;
}
