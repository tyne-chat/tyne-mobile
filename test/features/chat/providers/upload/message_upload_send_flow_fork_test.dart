// Fork (tyne-chat/tyne#1260): which delivered message a pending send is taken for, through the whole
// send flow. Kept out of upstream's message_upload_send_flow_test.dart so that file stays as it is.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:dio/dio.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/api/fluxer_client_provider.dart';
import 'package:fluxer_app/core/api/fork_session_request_guard.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' hide Message;
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/core/providers/app/ui_lifecycle_provider.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/features/chat/data/attachment_upload_client.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/providers/core/local_send_codec.dart';
import 'package:fluxer_app/features/chat/providers/messages/upload_sessions_provider.dart';
import 'package:fluxer_app/features/chat/providers/panes/open_chats_provider.dart';
import 'package:fluxer_app/features/chat/providers/upload/attachment_upload_client_provider.dart';
import 'package:fluxer_app/features/chat/providers/upload/cloud_upload_controller.dart';
import 'package:fluxer_app/features/chat/providers/upload/user_upload_limits_provider.dart';
import 'package:fluxer_app/features/chat/utils/composer/upload_file.dart';
import 'package:fluxer_app/shared/services/guild_member_hydration_service.dart';
import 'package:fluxer_app/shared/utils/snowflake_time.dart';
import 'package:fluxer_dart/export.dart';

import '../../../../helpers/noop_guild_member_hydration_service.dart';
import '../../../../helpers/open_test_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final (String how, _Answer answer) in <(String, _Answer)>[
    ('refused', _Answer.refused),
    ('cut off', _Answer.neverArrived),
  ]) {
    test('a picture $how right after another was sent fails, is kept and can '
        'be sent again', () async {
      final _App app = await _App.open();
      await app.sendPictures(<String>['one.png']);
      expect(app.shown, <String>['one.png sent']);

      app.server.answers.add(answer);
      await app.sendPictures(<String>['two.png']);
      expect(app.shown, <String>['one.png sent', 'two.png failed']);

      await app.reload();
      expect(app.shown, <String>['one.png sent', 'two.png failed']);

      await app.vm.retryMessageSend(app.pending.single.id);
      await _flush();
      expect(app.shown, <String>['one.png sent', 'two.png sent']);
      expect(app.server.files, <String>['one.png', 'two.png']);
      expect(app.sessions, isEmpty);
    });
  }

  test(
    'the same words sent twice: the refused one fails and is kept',
    () async {
      final _App app = await _App.open();
      await app.sendText('ok');
      app.server.answers.add(_Answer.refused);
      await app.sendText('ok');
      expect(app.shown, <String>['ok sent', 'ok failed']);

      await app.reload();
      expect(app.shown, <String>['ok sent', 'ok failed']);
    },
  );

  test('a picture that uploaded for a minute and whose answer is lost stands '
      'once when the list brings it', () async {
    final _App app = await _App.open();
    app.server
      ..uploadTook = const Duration(minutes: 1)
      ..answers.add(_Answer.held);
    await app.sendPictures(<String>['my picture (1).png']);
    expect(app.shown, <String>['my picture (1).png sending']);

    await app.reload();
    expect(app.shown, <String>['my_picture_(1).png sent']);

    app.server.dropHeldAnswer();
    await _flush();
    expect(app.shown, <String>['my_picture_(1).png sent']);
    expect(app.sessions, isEmpty);
  });

  test('several pictures already brought by the list are not reported as '
      'failed when their answer is lost', () async {
    final _App app = await _App.open();
    app.server
      ..uploadTook = const Duration(minutes: 1)
      ..answers.add(_Answer.held);
    await app.sendPictures(<String>['one.png', 'two.png']);
    await app.reload();
    app.server.dropHeldAnswer();
    await _flush();

    expect(app.shown, <String>['one.png two.png sent']);
    expect(app.server.posts, 1);
    expect(app.sessions, isEmpty);
  });

  test('of the same picture sent twice with both answers lost, the one that '
      'did not arrive fails', () async {
    final _App app = await _App.open();
    app.server.answers.addAll(<_Answer>[_Answer.held, _Answer.neverAnswered]);
    await app.sendPictures(<String>['one.png']);
    await app.sendPictures(<String>['one.png']);
    app.server.dropHeldAnswer();
    await _flush();

    expect(app.shown.toSet(), <String>{'one.png sent', 'one.png failed'});
    expect(app.server.files, <String>['one.png']);
  });

  // Past the time in which the server knows a nonce again, only the look-up keeps a retry from
  // posting twice, and it needs to know who started the send (tyne-chat/tyne#955).
  test('an old message the server has is found by a retry after signing in '
      'again, not posted twice', () async {
    final _App app = await _App.open(oldSendTheServerHas: 'hello');
    expect(app.shown, <String>['hello failed']);

    app.signInAgain();
    await _flush();
    app.server.listFails = false;
    await app.vm.retryMessageSend(app.pending.single.id);
    await _flush();

    expect(app.server.posts, 0);

    await app.reload();
    expect(app.shown, <String>['hello sent']);
  });

  // The side pane of upstream's split view has a chat view model of its own. The old send was
  // restored by the main pane, which has gone on to another channel (tyne-chat/tyne#1306).
  for (final (String moment, bool signInAgain) in <(String, bool)>[
    ('', false),
    (' after signing in again', true),
  ]) {
    test('an old message the server has is found by a retry in the side '
        'pane$moment, not posted twice', () async {
      final _App app = await _App.open(oldSendTheServerHas: 'hello');
      final String failedId = app.pending.single.id;
      await app.moveToSidePane();
      expect(app.shownInSidePane, <String>['hello failed']);

      if (signInAgain) {
        app.signInAgain();
        await _flush();
      }
      app.server.listFails = false;
      await app.sideVm.retryMessageSend(failedId);
      await _flush();

      expect(app.server.posts, 0);

      await app.sideVm.reloadCurrentChannel();
      await _flush();
      expect(app.shownInSidePane, <String>['hello sent']);
    });
  }
}

/// What becomes of a `POST /messages`.
enum _Answer {
  ok,

  /// 400: the message is not created.
  refused,

  /// The connection breaks before the server has the request.
  neverArrived,

  /// The request times out, and the server never saw it.
  neverAnswered,

  /// The message is created, and the answer comes with [_Server.dropHeldAnswer] as a time-out.
  held,
}

String _snowflake(DateTime at) =>
    ((at.millisecondsSinceEpoch - kSnowflakeEpochMs) << 22).toString();

Future<void> _flush() async {
  for (int i = 0; i < 2; i++) {
    for (int j = 0; j < 20; j++) {
      await pumpEventQueue();
    }
    SchedulerBinding.instance
      ..handleBeginFrame(Duration.zero)
      ..handleDrawFrame();
  }
  await pumpEventQueue();
}

class _App {
  _App._(this.server, this._container, this._dir);

  final _Server server;
  final ProviderContainer _container;
  final Directory _dir;

  ChatViewModel get vm => _container.read(chatViewModelProvider.notifier);

  ProviderContainer get _side =>
      _container.read(chatPanesProvider.notifier).side;

  ChatViewModel get sideVm => _side.read(chatViewModelProvider.notifier);

  List<Message> get _rows => _container.read(chatViewModelProvider).messages;

  List<Message> get pending => _rows
      .where((Message m) => m.deliveryState != MessageDeliveryState.sent)
      .toList();

  Map<String, Object> get sessions => _container.read(
    messageUploadSessionsProvider(readAccountUserId(_container)),
  );

  /// Each message as its files or text, and its state.
  List<String> get shown => _describe(_rows);

  List<String> get shownInSidePane =>
      _describe(_side.read(chatViewModelProvider).messages);

  static List<String> _describe(List<Message> messages) => <String>[
    for (final Message m in messages)
      <String>[
        if (m.attachments.isEmpty) m.content,
        for (final Attachment a in m.attachments) a.filename,
        m.deliveryState.name,
      ].join(' '),
  ];

  /// With [oldSendTheServerHas], the device still holds a ten minutes old send of that text whose
  /// answer never came, and the server cannot be asked about it yet.
  static Future<_App> open({String? oldSendTheServerHas}) async {
    final FluxerDatabase db = openTestDatabase();
    await db.channelDao.upsertChannel(
      ChannelsCompanion.insert(id: 'channel-1', guildId: '', name: 'dm-1'),
    );
    await db.channelDao.upsertChannel(
      ChannelsCompanion.insert(id: 'channel-2', guildId: '', name: 'dm-2'),
    );
    final _Server server = _Server();
    if (oldSendTheServerHas != null) {
      final DateTime sentAt = DateTime.now().toUtc().subtract(
        const Duration(minutes: 10),
      );
      final String nonce = _snowflake(sentAt);
      await db.localMessageSendsDao.upsert(
        clientNonce: nonce,
        channelId: 'channel-1',
        authorId: 'me',
        payloadJson: encodeLocalSend(
          Message(
            id: nonce,
            channelId: 'channel-1',
            authorId: 'me',
            authorName: 'me',
            content: oldSendTheServerHas,
            timestamp: sentAt,
            clientNonce: nonce,
            deliveryState: MessageDeliveryState.failed,
          ),
          null,
          maybeCreated: true,
        ),
      );
      server
        ..uploadTook = const Duration(minutes: -10)
        .._create(<String, dynamic>{'content': oldSendTheServerHas})
        ..uploadTook = Duration.zero
        ..listFails = true;
    }
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.test/v1'))
      ..httpClientAdapter = server;
    final ProviderContainer container = ProviderContainer(
      overrides: [
        fluxerDatabaseProvider.overrideWithValue(db),
        appUiForegroundProvider.overrideWithValue(true),
        fluxerDioProvider.overrideWithValue(dio),
        fluxerClientProvider.overrideWithValue(
          FluxerClient(dio, baseUrl: 'https://api.test/v1'),
        ),
        currentUserIdProvider.overrideWithValue('me'),
        maxAttachmentFileBytesProvider.overrideWithValue(25 * 1024 * 1024),
        attachmentUploadClientProvider.overrideWithValue(
          _UploadClient(apiDio: dio, uploadDio: Dio()),
        ),
        guildMemberHydrationServiceProvider.overrideWithValue(
          NoopGuildMemberHydrationService(database: db),
        ),
      ],
    );
    final Directory dir = await Directory.systemTemp.createTemp('fork_send');
    addTearDown(() {
      server.dropHeldAnswer();
      container.dispose();
      dir.deleteSync(recursive: true);
    });
    final _App app = _App._(server, container, dir);
    await app.vm.switchChannel('channel-1');
    await _flush();
    return app;
  }

  /// Shows channel-1 in the side pane of the split view and another channel in the main pane, both
  /// watched as the screen watches them.
  Future<void> moveToSidePane() async {
    _container.listen(chatViewModelProvider, (_, _) {});
    await vm.switchChannel('channel-2');
    _container
        .read(chatPanesProvider.notifier)
        .showSide(channelId: 'channel-1', guildId: null);
    _side.listen(chatViewModelProvider, (_, _) {});
    await sideVm.switchChannel('channel-1');
    await _flush();
  }

  void signInAgain() =>
      _container.read(forkAuthSessionEpochProvider.notifier).bump();

  Future<void> sendText(String text) async {
    unawaited(vm.sendMessage(text: text));
    await _flush();
  }

  Future<void> sendPictures(List<String> names) async {
    final result = await _container
        .read(
          cloudUploadControllerProvider(
            readAccountUserId(_container),
            'channel-1',
          ).notifier,
        )
        .addFiles(
          composerUploadFiles(<XFile>[
            for (final String name in names)
              XFile(
                (File(
                  '${_dir.path}/$name',
                )..writeAsBytesSync(<int>[1, 2, 3])).path,
              ),
          ]),
        );
    expect(result.isValid, isTrue);
    await sendText('');
  }

  Future<void> reload() async {
    await vm.reloadCurrentChannel();
    await _flush();
  }
}

class _UploadClient extends AttachmentUploadClient {
  _UploadClient({required super.apiDio, required super.uploadDio});

  @override
  Future<AttachmentUploadPlan> requestAttachmentUploadPlan({
    required String channelId,
    required int attachmentId,
    required String filename,
    required int fileSize,
    required String contentType,
    CancelToken? cancelToken,
  }) async => SingleAttachmentUploadPlan(
    uploadFilename: 'stored-$attachmentId',
    fileSize: fileSize,
    contentType: contentType,
    uploadUrl: 'https://upload.test/$attachmentId',
  );

  @override
  Future<void> uploadAttachmentPlan(UploadAttachmentPlanParams params) async {
    params.onPlanReady?.call(
      uploadFilename: params.plan.uploadFilename,
      fileSize: params.plan.fileSize,
      contentType: params.plan.contentType,
    );
  }
}

/// As Tyne's server: the answer to a send carries its nonce, a listed message does not, and one nonce
/// makes one message.
class _Server implements HttpClientAdapter {
  final List<_Answer> answers = <_Answer>[];
  final List<Map<String, Object?>> _messages = <Map<String, Object?>>[];
  final Map<String, Map<String, Object?>> _byNonce =
      <String, Map<String, Object?>>{};
  Duration uploadTook = Duration.zero;
  int posts = 0;
  bool listFails = false;
  Completer<void> _held = Completer<void>();
  int _lastId = 0;

  /// The files of the messages the server has, in order.
  List<String> get files => <String>[
    for (final Map<String, Object?> m in _messages)
      for (final Object? a in m['attachments']! as List<Object?>)
        (a! as Map<String, Object?>)['filename']! as String,
  ];

  void dropHeldAnswer() {
    if (!_held.isCompleted) {
      _held.complete();
    }
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final String path = options.uri.path;
    if (options.method == 'POST' && path.endsWith('/messages')) {
      return await _post(options);
    }
    if (options.method == 'GET' && path.endsWith('/messages')) {
      if (listFails) {
        return _json(<String, Object?>{'code': 'GENERAL_ERROR'}, 503);
      }
      final String? after = options.uri.queryParameters['after'];
      return _json(<Object?>[
        for (final Map<String, Object?> m in _messages.reversed)
          if (after == null ||
              BigInt.parse(m['id']! as String) > BigInt.parse(after))
            m,
      ]);
    }
    if (options.method == 'GET' && path.contains('/messages/')) {
      return _json(
        _messages.firstWhere(
          (Map<String, Object?> m) => m['id'] == options.uri.pathSegments.last,
        ),
      );
    }
    return ResponseBody.fromString(
      '{}',
      404,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  Future<ResponseBody> _post(RequestOptions options) async {
    posts++;
    final _Answer answer = answers.isEmpty ? _Answer.ok : answers.removeAt(0);
    switch (answer) {
      case _Answer.refused:
        return _json(<String, Object?>{'code': 'INVALID_FORM_BODY'}, 400);
      case _Answer.neverArrived:
        throw DioException.connectionError(
          requestOptions: options,
          reason: 'connection lost',
        );
      case _Answer.neverAnswered:
        throw DioException.receiveTimeout(
          timeout: const Duration(minutes: 2),
          requestOptions: options,
        );
      case _Answer.ok || _Answer.held:
        final Map<String, dynamic> body = options.data as Map<String, dynamic>;
        final String nonce = body['nonce'] as String;
        final Map<String, Object?> message = _byNonce.putIfAbsent(
          nonce,
          () => _create(body),
        );
        if (answer == _Answer.held) {
          _held = Completer<void>();
          await _held.future;
          throw DioException.receiveTimeout(
            timeout: const Duration(minutes: 2),
            requestOptions: options,
          );
        }
        return _json(<String, Object?>{...message, 'nonce': nonce});
    }
  }

  Map<String, Object?> _create(Map<String, dynamic> body) {
    // Unique also for two messages of one millisecond.
    final String id =
        (BigInt.parse(_snowflake(DateTime.now().toUtc().add(uploadTook))) +
                BigInt.from(++_lastId))
            .toString();
    final Map<String, Object?> message = <String, Object?>{
      'id': id,
      'channel_id': 'channel-1',
      'author': <String, Object?>{
        'id': 'me',
        'username': 'user-me',
        'discriminator': '0001',
        'global_name': null,
        'avatar': null,
        'avatar_color': null,
        'flags': 0,
      },
      'type': 0,
      'flags': 0,
      'tts': false,
      'content': body['content'] as String? ?? '',
      'timestamp': dateTimeFromUserSnowflakeOrNull(id)!.toIso8601String(),
      'pinned': false,
      'mention_everyone': false,
      'mentions': <Object?>[],
      'mention_roles': <Object?>[],
      'attachments': <Object?>[
        for (final (int i, Object? a)
            in (body['attachments'] as List<dynamic>? ?? <dynamic>[]).indexed)
          <String, Object?>{
            'id': '$id$i',
            // The server takes spaces out of a file's name (`normalizeFilename`).
            'filename': ((a! as Map<String, dynamic>)['filename'] as String)
                .replaceAll(' ', '_'),
            'size': 3,
            'url': 'https://x.test/$i',
            'proxy_url': 'https://x.test/$i',
            'content_type': 'image/png',
            'flags': 0,
          },
      ],
    };
    _messages.add(message);
    return message;
  }

  ResponseBody _json(Object? data, [int status = 200]) =>
      ResponseBody.fromString(
        jsonEncode(data),
        status,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );

  @override
  void close({bool force = false}) {}
}
