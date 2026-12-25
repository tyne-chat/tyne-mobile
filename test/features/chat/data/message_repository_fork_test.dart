// Fork: tests the fork adds, kept out of upstream's message_repository_test.dart so that file stays as
// upstream has it.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/database/daos/message_dao.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' hide Message;
import 'package:fluxer_app/features/chat/data/message_repository.dart';
import 'package:fluxer_app/features/chat/domain/api_attachment_metadata.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/domain/message_translation.dart';
import 'package:fluxer_dart/export.dart';

import '../../../helpers/open_test_database.dart';

class _ReactionAdapter implements HttpClientAdapter {
  String? requestedPath;
  String? requestedMethod;
  dynamic requestedBody;
  Map<String, dynamic>? requestedQueryParams;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requestedPath = options.uri.path;
    requestedMethod = options.method;
    requestedQueryParams = options.uri.queryParameters;
    requestedBody = options.data;
    return ResponseBody.fromString('', 204);
  }

  @override
  void close({bool force = false}) {}
}

class _EditAdapter implements HttpClientAdapter {
  String? method;
  String? path;
  Object? body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    method = options.method;
    path = options.uri.path;
    body = options.data;
    return ResponseBody.fromString(
      jsonEncode(<String, Object?>{
        'id': '123',
        'channel_id': 'chan-1',
        'author': <String, Object?>{
          'id': 'me',
          'username': 'me',
          'discriminator': '0001',
          'global_name': null,
          'avatar': null,
          'avatar_color': null,
          'flags': 0,
        },
        'type': 0,
        'flags': 0,
        'tts': false,
        'content': 'text',
        'timestamp': DateTime.utc(2026, 11).toIso8601String(),
        'pinned': false,
        'mention_everyone': false,
        'mentions': <Object?>[],
        'mention_roles': <Object?>[],
      }),
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// Answers every request with [answer].
class _AnswerAdapter implements HttpClientAdapter {
  _AnswerAdapter(this.answer);

  final Map<String, Object?> answer;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    jsonEncode(answer),
    200,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>['application/json'],
    },
  );

  @override
  void close({bool force = false}) {}
}

/// Message 123 of mine, as the server sends it.
Map<String, Object?> _mine({
  required String content,
  String? editedAt,
  bool withEmbed = false,
}) => <String, Object?>{
  'id': '123',
  'channel_id': 'chan-1',
  'author': <String, Object?>{
    'id': 'me',
    'username': 'me',
    'discriminator': '0001',
    'global_name': null,
    'avatar': null,
    'avatar_color': null,
    'flags': 0,
  },
  'type': 0,
  'flags': 0,
  'tts': false,
  'content': content,
  'timestamp': DateTime.utc(2026, 11).toIso8601String(),
  'edited_timestamp': ?editedAt,
  'pinned': false,
  'mention_everyone': false,
  'mentions': <Object?>[],
  'mention_roles': <Object?>[],
  'embeds': <Object?>[
    if (withEmbed)
      <String, Object?>{'type': 'link', 'url': content, 'title': 'Song'},
  ],
};

/// Runs [afterRead] when the stored values of the messages have been read once.
class _HookedMessageDao extends MessageDao {
  _HookedMessageDao(super.attachedDatabase);

  void Function()? afterRead;

  @override
  Future<Map<MessageKey, MessageTranslationSnapshot>> getTranslationSnapshots(
    List<MessageKey> keys,
  ) async {
    final Map<MessageKey, MessageTranslationSnapshot> stored = await super
        .getTranslationSnapshots(keys);
    final void Function()? hook = afterRead;
    afterRead = null;
    hook?.call();
    return stored;
  }
}

class _HookedDatabase extends FluxerDatabase {
  _HookedDatabase() : super.forTesting(NativeDatabase.memory());

  late final _HookedMessageDao hooked = _HookedMessageDao(this);

  @override
  MessageDao get messageDao => hooked;
}

/// Answers a request for one message or a list of them with the one of [id], without a send id.
class _PageAdapter implements HttpClientAdapter {
  String id = '';

  Map<String, Object?> get _answer => <String, Object?>{
    ..._mine(content: 'hello'),
    'id': id,
  };

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    jsonEncode(
      options.uri.path.endsWith('/messages') ? <Object?>[_answer] : _answer,
    ),
    200,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>['application/json'],
    },
  );

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // The gateway's copy of a send can be stored while the same message is being fetched.
  group(
    'a fetched message keeps the send id stored at the same time, tyne-chat/tyne#1377',
    () {
      for (final (
            String name,
            Future<void> Function(MessageRepository, String) fetch,
          )
          in <(String, Future<void> Function(MessageRepository, String))>[
            (
              'one message',
              (MessageRepository repo, String id) =>
                  repo.fetchMessage(channelId: 'chan-1', messageId: id),
            ),
            (
              'a page',
              (MessageRepository repo, String id) =>
                  repo.getMessages(channelId: 'chan-1'),
            ),
          ]) {
        test(name, () async {
          final _HookedDatabase db = _HookedDatabase();
          addTearDown(db.close);
          final _PageAdapter adapter = _PageAdapter();
          final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.app/v1'))
            ..httpClientAdapter = adapter;
          final MessageRepository repo = MessageRepository(
            FluxerClient(dio, baseUrl: 'https://api.fluxer.app/v1'),
            dio,
            db,
            'me',
          );
          // The other write is not part of a transaction the fetch may have open.
          final Zone outside = Zone.current;

          // Every start from right after the first read to well after the write.
          final List<int> lost = <int>[];
          for (int turns = 0; turns <= 40; turns++) {
            final String id = '${1000 + turns}';
            adapter.id = id;
            final Completer<void> sent = Completer<void>();
            Future<void> store() async {
              for (int turn = 0; turn < turns; turn++) {
                await Future<void>.value();
              }
              await db.messageDao.upsertMessage(
                Message.fromSdk(
                  MessageResponseSchema.fromJson(<String, Object?>{
                    ..._mine(content: 'hello'),
                    'id': id,
                  }),
                  currentUserId: 'me',
                ).copyWith(clientNonce: 'send-$id').toCompanion(),
              );
              sent.complete();
            }

            db.hooked.afterRead = () => outside.run(() => unawaited(store()));
            await fetch(repo, id);
            await sent.future;

            final row = await db.messageDao.getMessage('chan-1', id);
            if (row?.clientNonce != 'send-$id') {
              lost.add(turns);
            }
          }
          expect(lost, isEmpty);
        });
      }
    },
  );

  group('editMessageWithFiles (tyne-chat/tyne#293)', () {
    Future<_EditAdapter> edit({List<XFile>? files}) async {
      final db = openTestDatabase();
      final adapter = _EditAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.app/v1'))
        ..httpClientAdapter = adapter;
      final client = FluxerClient(dio, baseUrl: 'https://api.fluxer.app/v1');
      await MessageRepository(client, dio, db, 'me').editMessageWithFiles(
        channelId: 'chan-1',
        messageId: '123',
        content: 'text',
        keptAttachmentIds: const <String>['800'],
        attachmentMetadata: const <ApiAttachmentMetadata>[
          ApiAttachmentMetadata(
            id: '0',
            filename: 'a.png',
            title: 'a.png',
            uploadFilename: 'stored-a.png',
          ),
        ],
        attachmentFiles: files,
        updatePersona: true,
        personaData: const <String, dynamic>{'id': 'p_bob'},
      );
      return adapter;
    }

    test('stored files are named in a JSON request', () async {
      final _EditAdapter adapter = await edit();

      expect(adapter.method, 'PATCH');
      expect(adapter.path, endsWith('/channels/chan-1/messages/123'));
      expect(adapter.body, <String, dynamic>{
        'content': 'text',
        'persona_id': 'p_bob',
        'attachments': <Map<String, dynamic>>[
          <String, dynamic>{'id': '800'},
          <String, dynamic>{
            'id': '0',
            'filename': 'a.png',
            'title': 'a.png',
            'upload_filename': 'stored-a.png',
          },
        ],
      });
    });

    test('other files go with the request as form parts', () async {
      final Directory dir = await Directory.systemTemp.createTemp('edit_files');
      addTearDown(() => dir.delete(recursive: true));
      final File file = File('${dir.path}/a.png')..writeAsBytesSync(<int>[1]);

      final _EditAdapter adapter = await edit(files: <XFile>[XFile(file.path)]);

      final FormData form = adapter.body! as FormData;
      expect(form.files.single.key, 'files[0]');
      final Map<String, dynamic> payload =
          jsonDecode(form.fields.single.value) as Map<String, dynamic>;
      expect(form.fields.single.key, 'payload_json');
      expect(payload['attachments'], hasLength(2));
    });
  });

  test('addReaction sends persona_id in request body when provided', () async {
    final db = openTestDatabase();
    final adapter = _ReactionAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.app/v1'))
      ..httpClientAdapter = adapter;
    final client = FluxerClient(dio, baseUrl: 'https://api.fluxer.app/v1');
    final repo = MessageRepository(client, dio, db, 'me');

    await repo.addReaction(
      channelId: 'chan-1',
      messageId: 'msg-1',
      emoji: '👍',
      personaId: 'p_bob',
    );

    expect(adapter.requestedMethod, 'PUT');
    expect(adapter.requestedPath, contains('/reactions/'));
    expect(adapter.requestedBody, {'persona_id': 'p_bob'});
  });

  test(
    'addReaction sends an empty body when personaId is null (root user)',
    () async {
      final db = openTestDatabase();
      final adapter = _ReactionAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.app/v1'))
        ..httpClientAdapter = adapter;
      final client = FluxerClient(dio, baseUrl: 'https://api.fluxer.app/v1');
      final repo = MessageRepository(client, dio, db, 'me');

      await repo.addReaction(
        channelId: 'chan-1',
        messageId: 'msg-1',
        emoji: '👍',
      );

      expect(adapter.requestedMethod, 'PUT');
      expect(adapter.requestedBody, <String, dynamic>{});
    },
  );

  test(
    'removeReaction passes persona_id query parameter when provided',
    () async {
      final db = openTestDatabase();
      final adapter = _ReactionAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.app/v1'))
        ..httpClientAdapter = adapter;
      final client = FluxerClient(dio, baseUrl: 'https://api.fluxer.app/v1');
      final repo = MessageRepository(client, dio, db, 'me');

      await repo.removeReaction(
        channelId: 'chan-1',
        messageId: 'msg-1',
        emoji: '👍',
        personaId: 'p_bob',
      );

      expect(adapter.requestedMethod, 'DELETE');
      expect(adapter.requestedQueryParams, {'persona_id': 'p_bob'});
    },
  );

  test(
    'removeReaction defaults to persona_id "0" when personaId is null (root user)',
    () async {
      final db = openTestDatabase();
      final adapter = _ReactionAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.app/v1'))
        ..httpClientAdapter = adapter;
      final client = FluxerClient(dio, baseUrl: 'https://api.fluxer.app/v1');
      final repo = MessageRepository(client, dio, db, 'me');

      await repo.removeReaction(
        channelId: 'chan-1',
        messageId: 'msg-1',
        emoji: '👍',
      );

      expect(adapter.requestedMethod, 'DELETE');
      expect(adapter.requestedQueryParams, {'persona_id': '0'});
    },
  );

  // tyne-chat/tyne#1286: the server dispatches an edit's MESSAGE_UPDATE before
  // it answers, and the embed of a link the edit added follows by update, so
  // the gateway can store its copy of the edit, embed included, before the
  // answer arrives. The answer must not overwrite it.
  group('a late edit answer keeps the copy the gateway stored', () {
    const String link = 'https://example.com/song';
    // The milliseconds matter: the database keeps edit times to the second.
    const String editedAt = '2026-12-19T00:00:00.123Z';

    Future<(MessageRepository, Future<Message?> Function())> repository({
      required Map<String, Object?> stored,
    }) async {
      final db = openTestDatabase();
      await db.messageDao.upsertMessage(
        Message.fromSdk(
          MessageResponseSchema.fromJson(stored),
          currentUserId: 'me',
        ).toCompanion(),
      );
      final dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.app/v1'))
        ..httpClientAdapter = _AnswerAdapter(
          _mine(content: link, editedAt: editedAt),
        );
      final client = FluxerClient(dio, baseUrl: 'https://api.fluxer.app/v1');
      Future<Message?> read() async {
        final row = await db.messageDao.getMessage('chan-1', '123');
        return row == null ? null : Message.fromRow(row);
      }

      return (MessageRepository(client, dio, db, 'me'), read);
    }

    Future<Message> editWithFiles(MessageRepository repo) =>
        repo.editMessageWithFiles(
          channelId: 'chan-1',
          messageId: '123',
          content: link,
          keptAttachmentIds: const <String>[],
          attachmentMetadata: const <ApiAttachmentMetadata>[],
        );

    Future<Message> edit(MessageRepository repo) =>
        repo.editMessage(channelId: 'chan-1', messageId: '123', content: link);

    for (final (String name, Future<Message> Function(MessageRepository) save)
        in <(String, Future<Message> Function(MessageRepository))>[
          ('editMessage', edit),
          ('editMessageWithFiles', editWithFiles),
        ]) {
      test('$name keeps the stored copy of the same edit, with the '
          "answer's exact time", () async {
        final (
          MessageRepository repo,
          Future<Message?> Function() read,
        ) = await repository(
          stored: _mine(content: link, editedAt: editedAt, withEmbed: true),
        );

        final Message saved = await save(repo);

        expect(saved.embeds, hasLength(1));
        expect(saved.editedTimestamp, DateTime.parse(editedAt));
        expect((await read())!.embeds, hasLength(1));
      });

      test('$name stores the answer over a copy of an earlier edit', () async {
        final (
          MessageRepository repo,
          Future<Message?> Function() read,
        ) = await repository(
          stored: _mine(content: 'hello', editedAt: '2026-12-18T23:59:59.000Z'),
        );

        final Message saved = await save(repo);

        expect(saved.content, link);
        expect((await read())!.content, link);
        // Read back to the second, in local time, as the database keeps it.
        expect(
          (await read())!.editedTimestamp!.isAtSameMomentAs(
            DateTime.utc(2026, 12, 19),
          ),
          isTrue,
        );
      });
    }
  });
}
