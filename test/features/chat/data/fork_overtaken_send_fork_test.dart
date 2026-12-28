// Fork: tyne-chat/tyne#1413. Every way to send a message asks the server for it
// when a new session has overtaken the answer, also in a channel that is not
// open. What the chat shows is in chat_view_model_overtaken_send_fork_test.dart.
import 'dart:io';

import 'package:cross_file/cross_file.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' hide Message;
import 'package:fluxer_app/features/chat/data/fork_overtaken_send.dart';
import 'package:fluxer_app/features/chat/data/message_repository.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_providers.dart';
import 'package:fluxer_app/features/chat/providers/messages/realtime_events.dart';
import 'package:fluxer_app/features/chat/providers/messages/realtime_provider.dart';

import '../../../fork_support/wait_until.dart';
import '../../../helpers/fork_held_server.dart';
import '../../../helpers/fork_late_answer_harness.dart';
import '../../../helpers/fork_message_gap_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late HeldScene held;
  late MessageRepository repo;

  setUp(() async {
    held = await HeldScene.create(historyLength: 3);
    repo = held.scene.container.read(messageRepositoryProvider);
  });

  /// A new session begins while a send is out, and then its answer comes. Ends
  /// when the server is asked for the message.
  Future<void> overtake() async {
    await waitUntil(() => held.server.calls.isNotEmpty, 'the send');
    held.scene.db.messageDao.forkNews.forget();
    held.server.calls.single.answer(held.copy('hello', version: 1));
    await waitUntil(() => held.server.looks.isNotEmpty, 'the look');
  }

  final Map<String, Future<Message> Function()> sends =
      <String, Future<Message> Function()>{
        'a message': () => repo.sendMessage(
          channelId: kGapChannelId,
          content: 'hello',
          clientNonce: 'nonce',
        ),
        'a message with a file': () {
          final Directory folder = Directory.systemTemp.createTempSync('1413');
          addTearDown(() => folder.deleteSync(recursive: true));
          final File file = File('${folder.path}/note.txt')
            ..writeAsStringSync('hello');
          return repo.sendMessage(
            channelId: kGapChannelId,
            content: 'hello',
            clientNonce: 'nonce',
            attachmentFiles: <XFile>[XFile(file.path)],
          );
        },
        'a forward': () => repo.sendForward(
          channelId: kGapChannelId,
          sourceChannelId: kGapOtherChannelId,
          sourceMessageId: '1',
          clientNonce: 'nonce',
        ),
      };

  for (final MapEntry<String, Future<Message> Function()>(
        key: name,
        value: send,
      )
      in sends.entries) {
    test('$name that is gone is not stored, and the app hears that it was '
        'deleted', () async {
      final List<String> deleted = <String>[];
      final sub = held.scene.container
          .read(messageRealtimeBusProvider)
          .stream
          .listen((MessageRealtimeEvent event) {
            if (event is MessageDeleted) {
              deleted.add(event.event.messageId);
            }
          });
      addTearDown(sub.cancel);
      final Future<Message> sent = send();
      await overtake();
      held.server.looks.single.notFound();
      expect((await sent).id, HeldScene.messageId);
      await waitUntil(() => deleted.isNotEmpty, 'the news');
      expect(deleted, <String>[HeldScene.messageId]);
      expect(await lateAnswerStored(held.scene, HeldScene.messageId), isNull);
    });

    test('$name that is there is stored as it is now, still known as this '
        'send', () async {
      final Future<Message> sent = send();
      await overtake();
      held.server.looks.single.answer(<String, Object?>{
        ...held.copy('hello, all', version: 2),
        'nonce': null,
      });
      expect((await sent).content, 'hello, all');
      final Message? stored = await lateAnswerStored(
        held.scene,
        HeldScene.messageId,
      );
      expect(stored!.content, 'hello, all');
      expect(stored.clientNonce, 'nonce');
    });
  }

  test('a copy that the last session stored gives way to the one asked '
      'for', () async {
    final Future<Message> sent = repo.sendMessage(
      channelId: kGapChannelId,
      content: 'hello',
      clientNonce: 'nonce',
    );
    await waitUntil(() => held.server.calls.isNotEmpty, 'the send');
    await lateAnswerGatewayCreate(held.scene, held.copy('hello', version: 1));
    held.scene.db.messageDao.forkNews.forget();
    held.server.calls.single.answer(held.copy('hello', version: 1));
    await waitUntil(() => held.server.looks.isNotEmpty, 'the look');
    held.server.looks.single.answer(
      held.copy('hello, all', edited: 3, version: 2),
    );
    expect((await sent).content, 'hello, all');
    expect(
      (await lateAnswerStored(held.scene, HeldScene.messageId))!.content,
      'hello, all',
    );
  });

  test('"not found" says something in a conversation and where the history can '
      'be read', () async {
    final Provider<ForkOvertakenSends> provider = Provider<ForkOvertakenSends>(
      ForkOvertakenSends.new,
    );
    final ForkOvertakenSends sends = held.scene.container.read(provider);
    await held.scene.db.dmChannelDao.upsertDmChannels(<DmChannelsCompanion>[
      DmChannelsCompanion.insert(id: 'dm-1', recipientId: 'user-1'),
    ]);
    expect(await sends.canReadHistory('dm-1'), isTrue);
    expect(await sends.canReadHistory(kGapChannelId), isTrue);
    expect(await sends.canReadHistory('unknown'), isFalse);
  });
}
