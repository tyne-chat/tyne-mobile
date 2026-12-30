// Fork: tyne-chat/tyne#1446. The answer about a message of mine arrives, and
// before the app is done with it a new session begins. The message was deleted
// while the phone was away, or it was not. Whenever that happens, neither the
// list nor the database may have it afterwards, or both must.
//
// The app runs in a zone that counts its callbacks, and the session begins right
// before one of them. The ordinary run takes every seventh; ANSWER_STEPS_EVERY=1
// takes them all, in two minutes.
@Tags(['slow'])
library;

import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';

import '../../../../fork_support/wait_until.dart';
import '../../../../helpers/chat_view_model_pagination_test_harness.dart';
import '../../../../helpers/fork_held_server.dart';
import '../../../../helpers/fork_late_answer_harness.dart';

final int _every = int.parse(Platform.environment['ANSWER_STEPS_EVERY'] ?? '7');

/// The answer to a send, to the question about a send whose answer was lost, or
/// to an edit.
enum _Answer { send, lookup, edit }

class _Steps {
  _Steps(this._at, this._event);

  final int _at;
  final void Function() _event;
  bool isCounting = false;
  bool happened = false;
  int count = 0;

  void _step(Zone outside) {
    if (isCounting && count++ == _at) {
      happened = true;
      outside.run(_event);
    }
  }

  Future<void> run(Future<void> Function() body) {
    final Zone outside = Zone.current;
    return runZoned(
      body,
      zoneSpecification: ZoneSpecification(
        run: <R>(Zone self, ZoneDelegate parent, Zone zone, R Function() f) {
          _step(outside);
          return parent.run(zone, f);
        },
        runUnary:
            <R, T>(
              Zone self,
              ZoneDelegate parent,
              Zone zone,
              R Function(T) f,
              T a,
            ) {
              _step(outside);
              return parent.runUnary(zone, f, a);
            },
        runBinary:
            <R, T1, T2>(
              Zone self,
              ZoneDelegate parent,
              Zone zone,
              R Function(T1, T2) f,
              T1 a,
              T2 b,
            ) {
              _step(outside);
              return parent.runBinary(zone, f, a, b);
            },
      ),
    );
  }
}

/// Lets a new session begin before step [at], and says what the app has of the
/// message at the end, or null when it was at rest before that step.
Future<String?> _run(_Answer kind, int at, {required bool isDeleted}) async {
  final bool isEdit = kind == _Answer.edit;
  final HeldScene held = await HeldScene.create(historyLength: isEdit ? 4 : 3);
  final HeldServer server = held.server;
  await held.open(isEdit ? held.copy('hello', version: 1) : null);
  await held.readNewest();

  final _Steps steps = _Steps(at, held.beginSession);
  final (HeldCall asked, Future<void> done) = await held.asked(
    () => steps.run(() async {
      if (isEdit) {
        held.scene.notifier.startEdit(held.shown!);
        await held.scene.notifier.saveEditedMessage(text: 'hello, you');
      } else {
        await held.scene.notifier.sendMessage(text: 'hello, you');
      }
    }),
  );
  final Map<String, Object?> copy = isEdit
      ? held.copy('hello, you', edited: 1, version: 2)
      : <String, Object?>{
          ...held.copy('hello, you', version: 1),
          'nonce': asked.body['nonce'],
        };
  HeldCall answered = asked;
  if (kind == _Answer.lookup) {
    final int before = server.calls.length;
    asked.refuse(status: 502);
    await waitUntil(() => server.calls.length > before, 'the lookup');
    server.calls.last.answer(<Object?>[copy]);
    await waitUntil(() => server.looks.isNotEmpty, 'the look');
    answered = server.looks.single;
  }

  bool isDone = false;
  unawaited(done.whenComplete(() => isDone = true));
  steps.isCounting = true;
  answered.answer(copy);
  // At rest: the app is done, and has asked for nothing in five rounds.
  for (int quiet = 0; !isDone || quiet < 5; quiet++) {
    await paginationFlushAsync();
    for (final HeldCall call in <HeldCall>[...server.calls, ...server.looks]) {
      if (call.isAnswered) {
        continue;
      }
      quiet = 0;
      if (call.kind == 'look') {
        isDeleted ? call.notFound() : call.answer(copy);
      } else if (call.body['after'] case final String after) {
        final bool isAfter = after != HeldScene.messageId;
        call.answer(<Object?>[if (!isDeleted && isAfter) copy]);
      } else {
        call.answer(held.page(isDeleted ? null : copy));
      }
    }
  }
  steps.isCounting = false;

  final Message? stored = await lateAnswerStored(
    held.scene,
    HeldScene.messageId,
  );
  final int pending = lateAnswerState(held.scene).messages
      .where((Message m) => m.deliveryState != MessageDeliveryState.sent)
      .length;
  final String has =
      'shown: ${held.shown?.content}, stored: ${stored?.content}, '
      'pending: $pending';
  held.scene.container.dispose();
  await held.scene.db.close();
  return steps.happened ? has : null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final _Answer kind in _Answer.values) {
    for (final bool isDeleted in <bool>[true, false]) {
      test('the answer to ${kind.name}, and the message is '
          '${isDeleted ? 'gone' : 'still there'}', () async {
        driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
        final String? content = isDeleted ? null : 'hello, you';
        int at = 0;
        String? has = await _run(kind, at, isDeleted: isDeleted);
        while (has != null) {
          expect(
            has,
            'shown: $content, stored: $content, pending: 0',
            reason: 'a new session before step $at',
          );
          at += _every;
          has = await _run(kind, at, isDeleted: isDeleted);
        }
        expect(at, greaterThan(100), reason: 'steps until the app was at rest');
      }, timeout: const Timeout(Duration(minutes: 3)));
    }
  }
}
