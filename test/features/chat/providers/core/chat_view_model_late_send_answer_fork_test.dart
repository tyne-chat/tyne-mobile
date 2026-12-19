// Fork: tyne-chat/tyne#1284. The server dispatches a message's MESSAGE_CREATE
// before it answers the send, and a link's embed follows by MESSAGE_UPDATE a
// few milliseconds later. The answer travels over HTTP and the events over
// the gateway, so the answer can reach the phone after the update. It is the
// message as created, without the embed: the message must keep its embed, on
// screen and in the database. Before the fix, the link was drawn with its
// player for a moment and then left bare until the channel was fetched again.
@Tags(['slow'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/providers/core/fork_delivered_send.dart';
import 'package:fluxer_dart/export.dart';

import '../../../../helpers/chat_view_model_pagination_test_harness.dart';
import '../../../../helpers/fork_late_answer_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('an answer arriving after the embed update leaves the embed, on '
      'screen and in the database', () async {
    final LateAnswerScene scene = await openLateAnswerChannel();
    final (Future<void> send, String id, String nonce) =
        await lateAnswerSendHeldBack(scene);

    await lateAnswerGatewayCreate(scene, lateAnswerRow(id, nonce));
    await lateAnswerGatewayUpdate(
      scene,
      lateAnswerRow(id, nonce, withEmbed: true),
    );
    expect(
      lateAnswerEmbedsOnScreen(scene, id),
      1,
      reason: 'the update drew it',
    );

    await lateAnswerRelease(scene, scene.server.sendHold!, send);

    expect(scene.server.history.last['id'], id, reason: 'the answer is it');
    expect(lateAnswerCopies(scene, id), hasLength(1));
    expect(
      lateAnswerCopies(scene, id).single.deliveryState,
      MessageDeliveryState.sent,
    );
    expect(lateAnswerEmbedsOnScreen(scene, id), 1);
    expect((await lateAnswerStored(scene, id))!.embeds, hasLength(1));
  });

  test('an answer arriving after an update the list has drawn but the '
      'database has not stored yet leaves the embed on screen', () async {
    final LateAnswerScene scene = await openLateAnswerChannel();
    final (Future<void> send, String id, String nonce) =
        await lateAnswerSendHeldBack(scene);

    await lateAnswerGatewayCreate(scene, lateAnswerRow(id, nonce));
    await lateAnswerGatewayUpdate(
      scene,
      lateAnswerRow(id, nonce, withEmbed: true),
      stored: false,
    );
    expect(
      lateAnswerEmbedsOnScreen(scene, id),
      1,
      reason: 'the update drew it',
    );

    await lateAnswerRelease(scene, scene.server.sendHold!, send);

    expect(lateAnswerCopies(scene, id), hasLength(1));
    expect(lateAnswerEmbedsOnScreen(scene, id), 1);
  });

  test('an answer arriving after the message was deleted leaves it deleted, '
      'on screen and in the database', () async {
    final LateAnswerScene scene = await openLateAnswerChannel();
    final (Future<void> send, String id, String nonce) =
        await lateAnswerSendHeldBack(scene);

    await lateAnswerGatewayCreate(scene, lateAnswerRow(id, nonce));
    await lateAnswerGatewayDelete(scene, id);
    expect(lateAnswerCopies(scene, id), isEmpty, reason: 'the delete took it');

    await lateAnswerRelease(scene, scene.server.sendHold!, send);

    expect(await lateAnswerStored(scene, id), isNull);
    expect(lateAnswerCopies(scene, id), isEmpty);
  });

  test(
    'in the usual order, the answer first, the embed update lands',
    () async {
      final LateAnswerScene scene = await openLateAnswerChannel();

      await scene.notifier.sendMessage(text: kLateAnswerLink);
      await paginationFlushAsync();
      final Map<String, Object?> answer = scene.server.history.last;
      final String id = answer['id']! as String;
      final String nonce = answer['nonce']! as String;
      expect(lateAnswerEmbedsOnScreen(scene, id), 0);

      await lateAnswerGatewayCreate(scene, lateAnswerRow(id, nonce));
      await lateAnswerGatewayUpdate(
        scene,
        lateAnswerRow(id, nonce, withEmbed: true),
      );

      expect(lateAnswerCopies(scene, id), hasLength(1));
      expect(lateAnswerEmbedsOnScreen(scene, id), 1);
      expect((await lateAnswerStored(scene, id))!.embeds, hasLength(1));
    },
  );

  test('keeps the copy the gateway delivered, and only that', () {
    Message message(String id, {bool withEmbed = false}) => Message.fromSdk(
      MessageResponseSchema.fromJson(
        lateAnswerRow(id, 'n', withEmbed: withEmbed),
      ),
      currentUserId: 'me',
    );
    final Message answer = message('2');
    final Message delivered = message(
      '2',
      withEmbed: true,
    ).copyWith(deliveryState: MessageDeliveryState.sent);

    expect(
      forkDeliveredSendToKeep(<Message>[message('1'), delivered], answer),
      same(delivered),
    );
    expect(
      forkDeliveredSendToKeep(<Message>[message('1')], answer),
      same(answer),
    );
    expect(
      forkDeliveredSendToKeep(<Message>[
        delivered.copyWith(deliveryState: MessageDeliveryState.sending),
      ], answer),
      same(answer),
    );
  });
}
