// Fork: a check with the server after a lost connection is owed until it is
// made, and then it ends (tyne-chat/tyne#1459, tyne-chat/tyne#1460). Found with
// the model of the phone's loading, `fluxer_app/formal/phone-rest/` in tyne.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/providers/gateway/session_recovery_provider.dart';

import '../../../../helpers/fork_message_gap_harness.dart';
import '../../../../helpers/fork_phone_history_harness.dart';

/// Answers what was asked, the oldest question first, as over a connection that
/// always takes as long, until nothing is asked any more. [meanwhile] happens
/// before the answer of that number. Returns how many answers it took.
Future<int> _answerAll(
  PhoneHistory phone, {
  int? status,
  Map<int, void Function()> meanwhile = const <int, void Function()>{},
}) async {
  int answers = 0;
  while (answers < 30) {
    final PageCall? call = phone.server.calls
        .where((PageCall call) => !call.isAnswered)
        .firstOrNull;
    if (call == null) {
      break;
    }
    meanwhile[answers]?.call();
    await call.answer(status: status);
    await phone.settle();
    answers++;
  }
  return answers;
}

/// Leaves the channel away from its newest message, where it is shown at once
/// when it is opened again. Meanwhile the connection is lost, and message 60
/// deleted.
Future<PhoneHistory> _putAway() async {
  final PhoneHistory phone = await PhoneHistory.create();
  await phone.notifier.switchChannel(
    kGapChannelId,
    targetMessageId: gapHistoryId(60),
  );
  await phone.settle();
  await phone.open(kGapOtherChannelId);
  phone.server.remove(60);
  await phone.newSession();
  phone.server.holding = true;
  return phone;
}

void _expectRest(PhoneHistory phone) {
  expect(phone.wrong, isEmpty);
  expect(phone.state.isLoading, isFalse);
  expect(phone.state.isSyncingMessages, isFalse);
}

void main() {
  group('two checks at the same time end (tyne#1459)', () {
    for (int scrolls = 0; scrolls < 4; scrolls++) {
      test('when the reader scrolls before answer $scrolls', () async {
        final PhoneHistory phone = await _putAway();
        // The channel is opened, and the connection comes back meanwhile.
        final Future<void> opened = phone.notifier.switchChannel(kGapChannelId);
        phone.container.read(gatewayFullRecoveryProvider.notifier).bump();
        await phone.settle();
        final int answers = await _answerAll(
          phone,
          meanwhile: <int, void Function()>{
            scrolls: () {
              for (final bool active in <bool>[true, false]) {
                phone.notifier.setUserScrollActive(
                  channelId: kGapChannelId,
                  active: active,
                );
              }
            },
          },
        );
        await opened;
        _expectRest(phone);
        expect(answers, lessThanOrEqualTo(4));
      });
    }
  });

  group('a check that the reader overtakes while the channel opens is made '
      'after all (tyne#1460)', () {
    test('on the way to a message of the list', () async {
      final PhoneHistory phone = await _putAway();
      final Future<void> opened = phone.notifier.switchChannel(kGapChannelId);
      await phone.notifier.switchChannel(
        kGapChannelId,
        targetMessageId: gapHistoryId(50),
      );
      await phone.settle();
      await _answerAll(phone);
      await opened;
      _expectRest(phone);
      expect(phone.shown, contains(50));
    });

    test('with a jump that fails', () async {
      final PhoneHistory phone = await _putAway();
      final Future<void> opened = phone.notifier.switchChannel(kGapChannelId);
      final Future<void> jumped = phone.notifier.goToRepliedMessage(
        channelId: kGapChannelId,
        messageId: gapHistoryId(5),
      );
      await phone.settle();
      await phone.server.calls.first.answer(status: 500);
      await jumped;
      await phone.settle();
      await _answerAll(phone);
      await opened;
      _expectRest(phone);
    });

    test('also when a page with nothing in it came just before', () async {
      final PhoneHistory phone = await PhoneHistory.create(historyLength: 3);
      await phone.open();
      await phone.notifier.ackCurrentChannel(force: true);
      await phone.open(kGapOtherChannelId);
      phone.server
        ..remove(0)
        ..remove(1)
        ..remove(2);
      await phone.newSession();
      await phone.notifier.switchChannel(
        kGapChannelId,
        targetMessageId: gapHistoryId(1),
      );
      await phone.settle();
      expect(phone.shown, isEmpty);
      phone.server.holding = true;
      // It shows what is stored, and asks for the newest messages.
      final Future<void> opened = phone.notifier.switchChannel(kGapChannelId);
      await phone.settle();
      expect(phone.shown, <int>[0, 1, 2]);
      final Future<void> jumped = phone.notifier.goToRepliedMessage(
        channelId: kGapChannelId,
        messageId: gapHistoryId(9),
      );
      await phone.settle();
      await phone.server.calls.last.answer(status: 500);
      await jumped;
      await phone.settle();
      await _answerAll(phone);
      await opened;
      _expectRest(phone);
    });
  });

  group('a check costs no more requests than it needs:', () {
    // Opens the channel, and loses the connection.
    Future<PhoneHistory> lost() async {
      final PhoneHistory phone = await PhoneHistory.create();
      await phone.open();
      phone.server
        ..remove(90)
        ..holding = true;
      await phone.newSession();
      return phone;
    }

    test('one that is answered', () async {
      final PhoneHistory phone = await lost();
      await _answerAll(phone);
      _expectRest(phone);
      expect(phone.server.calls, hasLength(1));
    });

    test('one that is refused', () async {
      final PhoneHistory phone = await lost();
      await _answerAll(phone, status: 403);
      expect(phone.state.isSyncingMessages, isFalse);
      expect(phone.server.calls, hasLength(1));
    });

    test('one that the server is too busy for', () async {
      final PhoneHistory phone = await lost();
      await _answerAll(phone, status: 503);
      expect(phone.state.isSyncingMessages, isFalse);
      expect(phone.server.calls, hasLength(1));
    });

    test('one with an answer that the app cannot read', () async {
      final List<Object> errors = <Object>[];
      late final PhoneHistory phone;
      await runZonedGuarded(() async {
        phone = await lost();
        await _answerAll(phone, status: 200);
      }, (Object error, _) => errors.add(error));
      expect(errors, isNotEmpty);
      expect(phone.state.isSyncingMessages, isFalse);
      expect(phone.server.calls.length, lessThanOrEqualTo(2));
    });

    test('and opening it at a message', () async {
      final PhoneHistory phone = await _putAway();
      final Future<void> opened = phone.notifier.switchChannel(
        kGapChannelId,
        targetMessageId: gapHistoryId(20),
      );
      await phone.settle();
      await _answerAll(phone);
      await opened;
      _expectRest(phone);
      expect(phone.server.calls.length, lessThanOrEqualTo(3));
    });
  });
}
