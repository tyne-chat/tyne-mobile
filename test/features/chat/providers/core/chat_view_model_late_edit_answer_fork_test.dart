// Fork: tyne-chat/tyne#1284's sibling for edits. The server dispatches an
// edit's MESSAGE_UPDATE before it answers the edit, and the embed of a link
// the edit added follows by MESSAGE_UPDATE a few milliseconds later, so the
// answer, the message as edited without the embed, can reach the phone after
// the embed. The message must keep its embed, on screen and in the database.
@Tags(['slow'])
library;

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/providers/core/fork_delivered_edit.dart';
import 'package:fluxer_dart/export.dart';

import '../../../../fork_support/wait_until.dart';
import '../../../../helpers/chat_view_model_pagination_test_harness.dart';
import '../../../../helpers/fork_late_answer_harness.dart';

/// Sends a message of mine without a link, delivered as usual, and starts
/// editing it. Returns its id and nonce.
Future<(String, String)> _startEditingMine(LateAnswerScene scene) async {
  await scene.notifier.sendMessage(text: 'hello');
  await paginationFlushAsync();
  final Map<String, Object?> answer = scene.server.history.last;
  final String id = answer['id']! as String;
  final String nonce = answer['nonce']! as String;
  await lateAnswerGatewayCreate(
    scene,
    lateAnswerRow(id, nonce, content: 'hello'),
  );
  scene.notifier.startEdit(lateAnswerCopies(scene, id).single);
  await paginationFlushAsync();
  return (id, nonce);
}

/// Saves the edit that puts the link in, and waits until the request has
/// reached the server, which holds the answer back.
Future<(Completer<void>, Future<void>)> _saveLinkHeldBack(
  LateAnswerScene scene,
) async {
  final Completer<void> hold = scene.server.editHold = Completer<void>();
  addTearDown(() {
    if (!hold.isCompleted) {
      hold.complete();
    }
  });
  final Future<void> save = scene.notifier.saveEditedMessage(
    text: kLateAnswerLink,
  );
  await waitUntil(
    () => scene.server.requests.contains('edit'),
    'the edit to reach the server',
  );
  return (hold, save);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('an edit answer arriving after the embed update leaves the embed, on '
      'screen and in the database', () async {
    final LateAnswerScene scene = await openLateAnswerChannel();
    final (String id, String nonce) = await _startEditingMine(scene);
    final (Completer<void> hold, Future<void> save) = await _saveLinkHeldBack(
      scene,
    );

    await lateAnswerGatewayUpdate(
      scene,
      lateAnswerRow(id, nonce, editedTimestamp: kLateAnswerEditedAt),
    );
    await lateAnswerGatewayUpdate(
      scene,
      lateAnswerRow(
        id,
        nonce,
        withEmbed: true,
        editedTimestamp: kLateAnswerEditedAt,
      ),
    );
    expect(
      lateAnswerEmbedsOnScreen(scene, id),
      1,
      reason: 'the update drew it',
    );

    await lateAnswerRelease(scene, hold, save);

    final Message stored = (await lateAnswerStored(scene, id))!;
    expect(stored.content, kLateAnswerLink);
    expect(stored.embeds, hasLength(1));
    final Message onScreen = lateAnswerCopies(scene, id).single;
    expect(onScreen.content, kLateAnswerLink);
    expect(onScreen.embeds, hasLength(1));
  });

  test('an edit answer arriving after an update the list has drawn but the '
      'database has not stored yet leaves the embed on screen', () async {
    final LateAnswerScene scene = await openLateAnswerChannel();
    final (String id, String nonce) = await _startEditingMine(scene);
    final (Completer<void> hold, Future<void> save) = await _saveLinkHeldBack(
      scene,
    );

    await lateAnswerGatewayUpdate(
      scene,
      lateAnswerRow(id, nonce, editedTimestamp: kLateAnswerEditedAt),
    );
    await lateAnswerGatewayUpdate(
      scene,
      lateAnswerRow(
        id,
        nonce,
        withEmbed: true,
        editedTimestamp: kLateAnswerEditedAt,
      ),
      stored: false,
    );
    expect(
      lateAnswerEmbedsOnScreen(scene, id),
      1,
      reason: 'the update drew it',
    );

    await lateAnswerRelease(scene, hold, save);

    expect(lateAnswerCopies(scene, id).single.content, kLateAnswerLink);
    expect(lateAnswerEmbedsOnScreen(scene, id), 1);
  });

  test(
    'in the usual order, the edit answer first, the embed update lands',
    () async {
      final LateAnswerScene scene = await openLateAnswerChannel();
      final (String id, String nonce) = await _startEditingMine(scene);
      final (Completer<void> hold, Future<void> save) = await _saveLinkHeldBack(
        scene,
      );

      await lateAnswerRelease(scene, hold, save);
      final Message answered = lateAnswerCopies(scene, id).single;
      expect(answered.content, kLateAnswerLink);
      expect(
        answered.editedTimestamp,
        DateTime.parse(kLateAnswerEditedAt),
        reason: 'the answer took the place of the optimistic copy',
      );
      await lateAnswerGatewayUpdate(
        scene,
        lateAnswerRow(id, nonce, editedTimestamp: kLateAnswerEditedAt),
      );
      await lateAnswerGatewayUpdate(
        scene,
        lateAnswerRow(
          id,
          nonce,
          withEmbed: true,
          editedTimestamp: kLateAnswerEditedAt,
        ),
      );

      expect(lateAnswerEmbedsOnScreen(scene, id), 1);
      expect((await lateAnswerStored(scene, id))!.embeds, hasLength(1));
    },
  );

  test("the answer to a later edit takes the place of the gateway's copy of "
      'an earlier one', () async {
    final LateAnswerScene scene = await openLateAnswerChannel();
    final (String id, String nonce) = await _startEditingMine(scene);
    final (Completer<void> hold, Future<void> save) = await _saveLinkHeldBack(
      scene,
    );

    // An edit made on another device just before, which the gateway brought.
    await lateAnswerGatewayUpdate(
      scene,
      lateAnswerRow(
        id,
        nonce,
        content: 'hello again',
        editedTimestamp: '2026-12-18T23:59:59.000Z',
      ),
    );

    await lateAnswerRelease(scene, hold, save);

    expect(lateAnswerCopies(scene, id).single.content, kLateAnswerLink);
    expect((await lateAnswerStored(scene, id))!.content, kLateAnswerLink);
  });

  test(
    'without versions, only the same edit or a later one has the answer',
    () {
      Message message({
        String content = kLateAnswerLink,
        String? editedAt = kLateAnswerEditedAt,
        int? version,
      }) => Message.fromSdk(
        MessageResponseSchema.fromJson(<String, Object?>{
          ...lateAnswerRow(
            '2',
            'n',
            content: content,
            editedTimestamp: editedAt,
          ),
          'version': ?version,
        }),
        currentUserId: 'me',
      );
      const String later = '2026-12-19T00:00:00.124Z';
      const String earlier = '2026-12-19T00:00:00.122Z';
      final Message answer = message();

      expect(forkHasEditAnswer(message(), answer), isTrue);
      expect(forkHasEditAnswer(message(editedAt: later), answer), isTrue);
      expect(
        forkHasEditAnswer(message(content: 'hello', editedAt: later), answer),
        isTrue,
      );
      expect(forkHasEditAnswer(message(content: 'hello'), answer), isFalse);
      expect(forkHasEditAnswer(message(editedAt: earlier), answer), isFalse);
      expect(forkHasEditAnswer(message(editedAt: null), answer), isFalse);
      expect(forkHasEditAnswer(message(), message(editedAt: null)), isFalse);

      // Versions decide when both copies have one, whatever the clock said.
      expect(
        forkHasEditAnswer(
          message(content: 'hello', editedAt: earlier, version: 3),
          message(version: 2),
        ),
        isTrue,
      );
      expect(
        forkHasEditAnswer(
          message(editedAt: later, version: 1),
          message(version: 2),
        ),
        isFalse,
      );
      expect(forkHasEditAnswer(message(version: 3), message()), isTrue);
    },
  );
}
