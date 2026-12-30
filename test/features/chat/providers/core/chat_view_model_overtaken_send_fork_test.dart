// Fork: tyne-chat/tyne#1413. A message of mine is stored and deleted while the
// phone has no connection, and the answer to its send arrives only after the
// next session has begun. No event of the deletion comes any more, so the phone
// asks the server for the message before it believes the answer.
//
// The same for the answer to a question about a message, when that of the send
// was lost (tyne-chat/tyne#1446).
@Tags(['slow'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_dart/export.dart';

import '../../../../fork_support/wait_until.dart';
import '../../../../helpers/chat_view_model_pagination_test_harness.dart';
import '../../../../helpers/fork_held_server.dart';
import '../../../../helpers/fork_late_answer_harness.dart';
import '../../../../helpers/fork_message_gap_harness.dart';

bool _isOpenPage(HeldCall call) => call.kind == 'page' && !call.isAnswered;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late HeldScene held;

  List<HeldCall> looks() => held.server.looks;

  Iterable<Message> pending() => lateAnswerState(
    held.scene,
  ).messages.where((Message m) => m.deliveryState != MessageDeliveryState.sent);

  Future<Message?> stored() =>
      lateAnswerStored(held.scene, HeldScene.messageId);

  /// Opens the channel, and sends the message. The server's answer waits.
  Future<(HeldCall, Future<void>)> send({bool canReadHistory = true}) async {
    held = await HeldScene.create(
      historyLength: 3,
      canReadHistory: canReadHistory,
    );
    final (HeldCall page, Future<void> opened) = await held.asked(
      () => held.scene.notifier.switchChannel(kGapChannelId),
    );
    page.answer(held.page(null));
    await held.settle(opened);
    await held.readNewest();
    return await held.asked(
      () => held.scene.notifier.sendMessage(text: 'hello'),
    );
  }

  /// The connection was lost for long, and a new session begins. What it reads of
  /// the channel does not have the message.
  Future<void> beginSession() async {
    final int before = held.server.calls.length;
    held.beginSession();
    await waitUntil(() => held.server.calls.length > before, 'the page');
    while (held.server.calls.any(_isOpenPage)) {
      final HeldCall page = held.server.calls.firstWhere(_isOpenPage);
      page.answer(
        page.body['after'] == null ? held.page(null) : const <Object?>[],
      );
      await paginationFlushAsync();
    }
  }

  /// The answer to the send arrives. Ends when the app is done with it, or asks
  /// for the message.
  Future<void> answer(HeldCall send, Future<void> done) async {
    final int before = looks().length;
    bool finished = false;
    done.whenComplete(() => finished = true).ignore();
    send.answer(held.copy('hello', version: 1));
    await waitUntil(
      () => finished || looks().length > before,
      'the app to take the answer',
    );
    await paginationFlushAsync();
  }

  test('deleted while the phone was away, it does not come back', () async {
    final (HeldCall sent, Future<void> done) = await send();
    await beginSession();
    await answer(sent, done);
    looks().singleOrNull?.notFound();
    await held.settle(done);

    expect(held.shown, isNull);
    expect(await stored(), isNull);
    expect(pending(), isEmpty);
    expect(looks(), hasLength(1));
  });

  test('nor with its MESSAGE_CREATE, if that comes later still', () async {
    final (HeldCall sent, Future<void> done) = await send();
    await beginSession();
    await answer(sent, done);
    looks().single.notFound();
    await held.settle(done);
    await lateAnswerGatewayCreate(held.scene, held.copy('hello', version: 1));

    expect(held.shown, isNull);
    expect(await stored(), isNull);
  });

  test('nor when something has put it in the database again, as a list of pins '
      'can (tyne-chat/tyne#1412)', () async {
    final (HeldCall sent, Future<void> done) = await send();
    await beginSession();
    await held.scene.db.messageDao.upsertMessage(
      Message.fromSdk(
        MessageResponseSchema.fromJson(held.copy('hello', version: 2)),
      ).toCompanion(),
    );
    expect(await stored(), isNotNull);
    await answer(sent, done);
    looks().singleOrNull?.notFound();
    await held.settle(done);

    expect(held.shown, isNull);
    expect(await stored(), isNull);
  });

  test('a slow send that the page came too early for stays on the screen, and '
      'becomes the message as it is now', () async {
    final (HeldCall sent, Future<void> done) = await send();
    await beginSession();
    expect(pending(), hasLength(1), reason: 'before the answer');
    await answer(sent, done);
    expect(pending(), hasLength(1), reason: 'while the phone asks');
    looks().single.answer(held.copy('hello, all', edited: 5, version: 2));
    await held.settle(done);

    expect(pending(), isEmpty);
    expect(held.shown!.content, 'hello, all');
    expect((await stored())!.content, 'hello, all');
  });

  test('a message that the page has brought meanwhile takes the newer copy, '
      'under my unanswered edit', () async {
    final (HeldCall sent, Future<void> done) = await send();
    await beginSession();
    await lateAnswerGatewayCreate(held.scene, held.copy('hello', version: 1));
    final (HeldCall edit, Future<void> edited) = await held.edit('hello, you');
    await answer(sent, done);
    looks().single.answer(held.copy('hello, all', edited: 5, version: 3));
    await held.settle(done);
    expect(held.shown!.version, 3);
    expect(held.shown!.content, 'hello, you', reason: 'not answered yet');

    edit.refuse();
    await held.settle(edited);
    expect(held.shown!.content, 'hello, all');
  });

  test('when the server does not say, the answer counts', () async {
    final (HeldCall sent, Future<void> done) = await send();
    await beginSession();
    await answer(sent, done);
    looks().single.refuse(status: 500);
    await held.settle(done);

    expect(held.shown!.content, 'hello');
    expect((await stored())!.content, 'hello');
    expect(pending(), isEmpty);
    expect(looks(), hasLength(1), reason: 'not asked again');
  });

  test('one that begins while the phone asks makes it ask again', () async {
    final (HeldCall sent, Future<void> done) = await send();
    await beginSession();
    await answer(sent, done);
    await beginSession();
    looks().single.answer(held.copy('hello', version: 1));
    await waitUntil(() => looks().length > 1, 'the next look');
    looks().last.notFound();
    await held.settle(done);

    expect(looks(), hasLength(2));
    expect(held.shown, isNull);
    expect(pending(), isEmpty);
  });

  test('a send within one session is not asked about', () async {
    final (HeldCall sent, Future<void> done) = await send();
    await answer(sent, done);
    await held.settle(done);

    expect(held.shown!.content, 'hello');
    expect(looks(), isEmpty);
  });

  test('nor one where members may not read the history: the server says "not '
      'found" of every message there', () async {
    final (HeldCall sent, Future<void> done) = await send(
      canReadHistory: false,
    );
    await beginSession();
    await answer(sent, done);
    await held.settle(done);

    expect(looks(), isEmpty);
    expect(held.shown!.content, 'hello');
  });

  // tyne-chat/tyne#1446: the answer never came, so the phone looks the message
  // up in the channel, and asks for it.
  group('a send whose answer is lost', () {
    late Map<String, Object?> copy;
    late Future<void> done;

    setUp(() async {
      final (HeldCall sent, Future<void> ended) = await send();
      done = ended;
      copy = <String, Object?>{
        ...held.copy('hello', version: 1),
        'nonce': sent.body['nonce'],
      };
      final int before = held.server.calls.length;
      sent.refuse(status: 502);
      await waitUntil(() => held.server.calls.length > before, 'the lookup');
      held.server.calls.last.answer(<Object?>[copy]);
      await waitUntil(() => looks().isNotEmpty, 'the look');
    });

    test('is found', () async {
      looks().single.answer(copy);
      await held.settle(done);

      expect(held.shown!.content, 'hello');
      expect((await stored())!.clientNonce, copy['nonce']);
      expect(pending(), isEmpty);
      expect(looks(), hasLength(1));
    });

    test('and which is deleted while the phone was away, does not come '
        'back', () async {
      await beginSession();
      looks().single.answer(copy);
      await waitUntil(() => looks().length > 1, 'the next look');
      looks().last.notFound();
      await held.settle(done);

      expect(held.shown, isNull);
      expect(await stored(), isNull);
      expect(pending(), isEmpty);
      expect(looks(), hasLength(2));
    });

    test('and which is still there, shows as it is now', () async {
      await beginSession();
      looks().single.answer(copy);
      await waitUntil(() => looks().length > 1, 'the next look');
      looks().last.answer(<String, Object?>{
        ...copy,
        'content': 'hello, all',
        'version': 2,
      });
      await held.settle(done);

      expect(held.shown!.content, 'hello, all');
      expect((await stored())!.content, 'hello, all');
      expect(pending(), isEmpty);
      expect(looks(), hasLength(2));
    });

    test('and which is deleted right after it was found, does not count as '
        'failed', () async {
      looks().single.notFound();
      await held.settle(done);

      expect(held.shown, isNull);
      expect(await stored(), isNull);
      expect(pending(), isEmpty);
    });
  });
}
