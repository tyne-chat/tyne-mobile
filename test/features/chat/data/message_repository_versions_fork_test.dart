// Fork: tyne-chat/tyne#1402, #1405. A page or an answer that the
// gateway's news has overtaken does not undo that news, in what the repository
// returns or in the database.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' hide Message;
import 'package:fluxer_app/core/gateway/event_handler.dart';
import 'package:fluxer_app/features/chat/data/message_repository.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/domain/message_attachment_update.dart';
import 'package:fluxer_dart/export.dart';
import 'package:fluxer_dart/gateway.dart';

import '../../../fork_support/wait_until.dart';
import '../../../helpers/fork_late_answer_harness.dart';
import '../../../helpers/fork_message_gap_harness.dart';
import '../../../helpers/open_test_database.dart';

final String _id = gapHistoryId(5);

Map<String, Object?> _copy(
  String content, {
  int? version,
  bool withEmbed = false,
  int edited = 0,
}) => <String, Object?>{
  ...lateAnswerRow(
    _id,
    'nonce',
    content: content,
    withEmbed: withEmbed,
    editedTimestamp: edited == 0
        ? null
        : DateTime.utc(2026, 12, 27, 20, edited).toIso8601String(),
  ),
  'version': ?version,
};

/// Answers with [answer] once [hold] lets it go.
class _HeldAdapter implements HttpClientAdapter {
  Object? answer;
  Completer<void> hold = Completer<void>();
  int asked = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    asked++;
    await hold.future;
    return ResponseBody.fromString(
      jsonEncode(answer),
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late FluxerDatabase db;
  late GatewayEventHandler gateway;
  late _HeldAdapter server;
  late MessageRepository repo;

  setUp(() {
    db = openTestDatabase();
    gateway = GatewayEventHandler(database: db, currentUserId: 'me');
    server = _HeldAdapter();
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.app/v1'))
      ..httpClientAdapter = server;
    repo = MessageRepository(
      FluxerClient(dio, baseUrl: 'https://api.fluxer.app/v1'),
      dio,
      db,
      'me',
    );
  });

  Future<void> create(Map<String, Object?> copy) => gateway.handle(
    MessageCreateEvent(message: MessageResponseSchema.fromJson(copy)),
  );

  Future<void> update(Map<String, Object?> copy) => gateway.handle(
    MessageUpdateEvent(message: MessageResponseSchema.fromJson(copy)),
  );

  Future<Message?> stored() async {
    final row = await db.messageDao.getMessage(kGapChannelId, _id);
    return row == null ? null : Message.fromRow(row);
  }

  /// Runs [request] while [meanwhile] happens, and answers it with [answer].
  Future<T> overtaken<T>(
    Future<T> Function() request, {
    required Object answer,
    required Future<void> Function() meanwhile,
  }) async {
    server.answer = answer;
    final Future<T> result = request();
    await waitUntil(() => server.asked > 0, 'the request');
    await meanwhile();
    server.hold.complete();
    return await result;
  }

  for (final (String name, Future<Message> Function() request)
      in <(String, Future<Message> Function())>[
        (
          'an edit',
          () => repo.editMessage(
            channelId: kGapChannelId,
            messageId: _id,
            content: 'edited',
          ),
        ),
        (
          'a change of files',
          () => repo.editMessageAttachments(
            channelId: kGapChannelId,
            messageId: _id,
            attachmentUpdates: const <MessageAttachmentUpdate>[],
          ),
        ),
        (
          'a change of persona',
          () => repo.editMessagePersona(
            channelId: kGapChannelId,
            messageId: _id,
            personaData: null,
          ),
        ),
        (
          'a change of flags',
          () => repo.setMessageFlags(
            channelId: kGapChannelId,
            messageId: _id,
            flags: 4,
          ),
        ),
        (
          'a question about one message',
          () => repo.fetchMessage(channelId: kGapChannelId, messageId: _id),
        ),
      ]) {
    test('the answer to $name does not undo a later event', () async {
      await create(_copy('sent', version: 1));
      final Message result = await overtaken(
        request,
        answer: _copy('edited', version: 2, edited: 1),
        meanwhile: () async {
          await update(_copy('edited', version: 2, edited: 1));
          await update(_copy('later', version: 3, edited: 2, withEmbed: true));
        },
      );
      expect(result.content, 'later');
      expect(result.version, 3);
      expect(result.embeds, hasLength(1));
      final Message row = (await stored())!;
      expect(row.content, 'later');
      expect(row.embeds, hasLength(1));
    });
  }

  test('an answer as new as the stored copy hands it back with its '
      'version', () async {
    await create(_copy('as sent', version: 1));
    final Map<String, Object?> edited = _copy('edited', version: 2, edited: 2);
    final Message answered = await overtaken(
      () => repo.editMessage(
        channelId: kGapChannelId,
        messageId: _id,
        content: 'edited',
      ),
      answer: edited,
      meanwhile: () => update(edited),
    );
    expect(answered.content, 'edited');
    expect(answered.version, 2);
  });

  test(
    'an answer newer than the stored copy of the same edit is taken',
    () async {
      await create(_copy('as sent', version: 1));
      final Message answered = await overtaken(
        () => repo.editMessage(
          channelId: kGapChannelId,
          messageId: _id,
          content: 'edited',
        ),
        answer: _copy('edited', version: 3, edited: 2, withEmbed: true),
        meanwhile: () => update(_copy('edited', version: 2, edited: 2)),
      );
      expect(answered.embeds, hasLength(1));
      expect((await stored())!.embeds, hasLength(1));
    },
  );

  test('an answer newer than every event is stored, and an event it has '
      'overtaken changes nothing', () async {
    await create(_copy('sent', version: 1));
    final Message result = await overtaken(
      () => repo.setMessageFlags(
        channelId: kGapChannelId,
        messageId: _id,
        flags: 4,
      ),
      answer: _copy('answer', version: 3, withEmbed: true),
      meanwhile: () async {},
    );
    expect(result.version, 3);
    await update(_copy('older', version: 2));
    final Message row = (await stored())!;
    expect(row.content, 'answer');
    expect(row.embeds, hasLength(1));
  });

  for (final bool versions in <bool>[true, false]) {
    final String name = versions ? 'with versions' : 'without versions';
    int? version(int number) => versions ? number : null;

    test('$name, a page keeps what an event brought while it was on its '
        'way', () async {
      await create(_copy('sent', version: version(1)));
      final MessageListLoadResult page = await overtaken(
        () => repo.loadMessagePage(channelId: kGapChannelId),
        answer: <Object?>[_copy('sent', version: version(1))],
        meanwhile: () =>
            update(_copy('sent', version: version(2), withEmbed: true)),
      );
      expect(page.messages.single.embeds, hasLength(1));
      expect((await stored())!.embeds, hasLength(1));
    });

    test('$name, a page newer than the last event is taken', () async {
      await create(_copy('sent', version: version(1)));
      final MessageListLoadResult page = await overtaken(
        () => repo.loadMessagePage(channelId: kGapChannelId),
        answer: <Object?>[_copy('edited', version: version(2), edited: 1)],
        meanwhile: () async {},
      );
      expect(page.messages.single.content, 'edited');
      expect((await stored())!.content, 'edited');
    });
  }

  test('a page keeps a mention that an event brought meanwhile', () async {
    await create(_copy('sent', version: 1));
    final MessageListLoadResult page = await overtaken(
      () => repo.loadMessagePage(channelId: kGapChannelId),
      answer: <Object?>[
        <String, Object?>{..._copy('sent', version: 1), 'author': _other},
      ],
      meanwhile: () => update(<String, Object?>{
        ..._copy('hello @me', version: 2, edited: 1),
        'author': _other,
        'mentions': <Object?>[
          <String, Object?>{..._other, 'id': 'me', 'username': 'me'},
        ],
      }),
    );
    expect(page.messages.single.isMentioned, isTrue);
    expect((await stored())!.isMentioned, isTrue);
  });
}

const Map<String, Object?> _other = <String, Object?>{
  'id': 'other',
  'username': 'other',
  'discriminator': '0001',
  'global_name': null,
  'avatar': null,
  'avatar_color': null,
  'flags': 0,
};
