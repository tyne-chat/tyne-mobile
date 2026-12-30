// Fork: tyne-chat/tyne#1425. Rules of the model of the phone's history
// (`fluxer_app/formal/phone-history/` of tyne) that no other test fails without.
// Each test is the way in which the model breaks when the rule is taken out.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_providers.dart';

import '../../../../helpers/fork_message_gap_harness.dart';
import '../../../../helpers/fork_phone_history_harness.dart';

Future<void> leave(PhoneHistory phone) async {
  await phone.open(kGapOtherChannelId);
  phone.notifier.releaseParkedWindows();
}

Future<void> scrollToStart(PhoneHistory phone) async {
  while (phone.state.hasMoreMessages) {
    await phone.notifier.loadMore();
    await phone.settle();
  }
}

void main() {
  group(
    'writesFirst: what was just heard is in the database when it is read',
    () {
      test('for a channel that is opened without asking the server', () async {
        final PhoneHistory phone = await PhoneHistory.create();
        phone.server.remove(70);
        await phone.open();
        await leave(phone);
        phone.server.add(70);
        await phone.hear(70, write: false);
        phone.server.requests.clear();
        await phone.open();
        expect(phone.server.requests, isEmpty);
        expect(phone.shown, contains(70));
        expect(phone.wrong, isEmpty);
      });

      test('with older messages from the database', () async {
        final PhoneHistory phone = await PhoneHistory.create(
          historyLength: 150,
        );
        phone.server.remove(20);
        await phone.open();
        await scrollToStart(phone);
        await leave(phone);
        await phone.open();
        phone.server.add(20);
        await phone.hear(20, write: false);
        await scrollToStart(phone);
        expect(phone.shown, contains(20));
        expect(phone.wrong, isEmpty);
      });
    },
  );

  group('lastAtOnce: what waits to be written can be the last message', () {
    test('for late news to a list that failed to load', () async {
      final PhoneHistory phone = await PhoneHistory.create();
      phone.server
        ..add(100)
        ..add(101);
      await phone.hear(101, write: false);
      // The reader opens the channel while the news of 100 is on its way to the
      // lists.
      final Completer<void> hold = phone.listHold = Completer<void>();
      await phone.hear(100, write: false);
      final (PageCall call, Future<void> done) = await phone.asked(phone.open);
      hold.complete();
      await phone.settle();
      await call.answer(status: 500);
      await done;
      await phone.settle();
      expect(phone.wrong, isEmpty);
    });

    test('for a page from before it came', () async {
      final PhoneHistory phone = await PhoneHistory.create();
      await phone.notifier.switchChannel(
        kGapChannelId,
        targetMessageId: gapHistoryId(40),
      );
      await phone.settle();
      expect(phone.state.hasMoreNewerMessages, isTrue);
      final (PageCall call, Future<void> done) = await phone.asked(
        phone.notifier.loadNewer,
      );
      await call.read();
      phone.server.add(100);
      await phone.hear(100, write: false);
      await call.answer();
      await done;
      await phone.settle();
      expect(phone.shown.last, 99);
      expect(phone.wrong, isEmpty);
    });
  });

  // tyne-chat/tyne#1466
  group('a list that lacks messages takes no news after them', () {
    List<int> end(PhoneHistory phone) => <int>[
      for (final int number in phone.shown)
        if (number > 98) number,
    ];

    // The server has 100 to 104. The database has the page with 100 to 102, and
    // the news of those is still to come.
    Future<PhoneHistory> behind() async {
      final PhoneHistory phone = await PhoneHistory.create();
      await phone.open();
      phone.lookAt(newest: true);
      for (int number = 100; number < 103; number++) {
        phone.server.add(number);
      }
      await phone.container
          .read(messageRepositoryProvider)
          .loadMessagePage(channelId: kGapChannelId);
      phone.server
        ..add(103)
        ..add(104);
      return phone;
    }

    test('also when it hears of two at once', () async {
      final PhoneHistory phone = await behind();
      phone.isInBackground = true;
      await phone.hear(104);
      await phone.hear(103);
      await phone.comeToFront();
      expect(end(phone), <int>[99, 100, 101, 102, 103, 104]);
    });

    test('also while it is put away', () async {
      final PhoneHistory phone = await behind();
      await phone.open(kGapOtherChannelId);
      // My own, from another device: with something unread, the app takes the
      // list from the database.
      await phone.hear(103, authorId: 'me');
      await phone.hear(104, authorId: 'me');
      await phone.open();
      if (phone.state.hasMoreNewerMessages) {
        expect(end(phone), <int>[99]);
        await phone.notifier.loadNewer();
        await phone.settle();
      }
      expect(end(phone), <int>[99, 100, 101, 102, 103, 104]);
    });
  });

  group(
    'joinsNews: what is heard while messages are loaded comes with them',
    () {
      // The reader is around message 40, and the list ends before 90.
      Future<PhoneHistory> before90({required bool isStored}) async {
        final PhoneHistory phone = await PhoneHistory.create(
          historyLength: 150,
          canStop: true,
        );
        phone.server.remove(90);
        if (isStored) {
          await phone.open();
          await scrollToStart(phone);
          await leave(phone);
        }
        await phone.notifier.switchChannel(
          kGapChannelId,
          targetMessageId: gapHistoryId(40),
        );
        await phone.settle();
        expect(phone.shown.last, lessThan(90));
        phone.server.requests.clear();
        return phone;
      }

      test('newer ones from the server', () async {
        final PhoneHistory phone = await before90(isStored: false);
        final (PageCall call, Future<void> done) = await phone.asked(
          phone.notifier.loadNewer,
        );
        await call.read();
        phone.server.add(90);
        await phone.hear(90);
        await call.answer();
        await done;
        await phone.settle();
        expect(phone.shown, contains(90));
        expect(phone.wrong, isEmpty);
      });

      test('newer ones from the database', () async {
        final PhoneHistory phone = await before90(isStored: true);
        final (Completer<void> goOn, Future<void> done) = await phone.stoppedAt(
          'AS INTEGER) >',
          phone.notifier.loadNewer,
        );
        phone.server.add(90);
        await phone.hear(90);
        goOn.complete();
        await done;
        await phone.settle();
        expect(phone.server.requests, isEmpty);
        expect(phone.shown, contains(90));
        expect(phone.wrong, isEmpty);
      });

      // The page is whole, and ends before what came last.
      test(
        'newer ones from the database, which are not the last now',
        () async {
          final PhoneHistory phone = await PhoneHistory.create(canStop: true);
          await phone.open();
          await scrollToStart(phone);
          await leave(phone);
          await phone.notifier.switchChannel(
            kGapChannelId,
            targetMessageId: gapHistoryId(40),
          );
          await phone.settle();
          expect(phone.state.hasMoreNewerMessages, isTrue);
          final (Completer<void> goOn, Future<void> done) = await phone
              .stoppedAt('AS INTEGER) >', phone.notifier.loadNewer);
          phone.server.add(100);
          await phone.hear(100, write: false);
          goOn.complete();
          await done;
          await phone.settle();
          expect(phone.shown.last, 99);
          expect(phone.wrong, isEmpty);
        },
      );

      test('older ones from the database', () async {
        final PhoneHistory phone = await PhoneHistory.create(
          historyLength: 150,
          canStop: true,
        );
        phone.server.remove(80);
        await phone.open();
        await scrollToStart(phone);
        await leave(phone);
        await phone.open();
        phone.server.requests.clear();
        final (Completer<void> goOn, Future<void> done) = await phone.stoppedAt(
          'AS INTEGER) <',
          phone.notifier.loadMore,
        );
        phone.server.add(80);
        await phone.hear(80);
        goOn.complete();
        await done;
        await phone.settle();
        expect(phone.server.requests, isEmpty);
        expect(phone.shown, contains(80));
        expect(phone.wrong, isEmpty);
      });
    },
  );

  // The page says that nothing is between it and the message that it was asked from.
  test('sparesNews: an older page leaves what was told of right above the list '
      'in the database', () async {
    final PhoneHistory phone = await PhoneHistory.create();
    phone.server.remove(49);
    await phone.open();
    expect(phone.shown.first, 50);
    final (PageCall call, Future<void> done) = await phone.asked(
      phone.notifier.loadMore,
    );
    await call.read();
    phone.server.add(49);
    await phone.hear(49);
    await call.answer();
    await done;
    await phone.settle();
    expect(phone.shown, contains(49));
    expect(await phone.stored(49), isTrue);
  });

  group(
    'liftsBan: a message that an older answer took out is stored again',
    () {
      // Asks for the newest page, which the server reads before message 70 is
      // there. A jump has it meanwhile, and then the older answer comes.
      Future<PhoneHistory> takenOut() async {
        final PhoneHistory phone = await PhoneHistory.create();
        phone.server.remove(70);
        final (PageCall call, Future<void> done) = await phone.asked(
          phone.open,
        );
        await call.read();
        phone.server
          ..holding = false
          ..add(70);
        await phone.notifier.switchChannel(
          kGapChannelId,
          targetMessageId: gapHistoryId(60),
        );
        await phone.settle();
        expect(await phone.stored(70), isTrue);
        await call.answer();
        await done;
        await phone.settle();
        expect(await phone.stored(70), isFalse);
        return phone;
      }

      test('when the phone is told of it', () async {
        final PhoneHistory phone = await takenOut();
        await phone.hear(70);
        expect(await phone.stored(70), isTrue);
      });

      test('in a new session', () async {
        final PhoneHistory phone = await takenOut();
        await phone.newSession();
        await phone.open();
        expect(await phone.stored(70), isTrue);
      });
    },
  );

  group('dropsGone: a message that the server said to be gone', () {
    test('does not come back with its news, which comes after', () async {
      final PhoneHistory phone = await PhoneHistory.create();
      await phone.open();
      phone.server
        ..add(100)
        ..remove(100);
      await phone.hearGone(100);
      await phone.hear(100);
      expect(phone.wrong, isEmpty);
      expect(await phone.stored(100), isFalse);
      await leave(phone);
      await phone.open();
      expect(phone.wrong, isEmpty);
    });
  });

  group(
    'dropsOld: a page that the server read before the connection was lost',
    () {
      for (final bool isOlder in <bool>[true, false]) {
        test(
          'does not go into the list (${isOlder ? 'older' : 'newer'} ones)',
          () async {
            final PhoneHistory phone = await PhoneHistory.create(
              historyLength: 150,
            );
            await phone.notifier.switchChannel(
              kGapChannelId,
              targetMessageId: gapHistoryId(75),
            );
            await phone.settle();
            final int gone = isOlder ? 20 : 120;
            expect(phone.shown, isNot(contains(gone)));
            final (PageCall call, Future<void> done) = await phone.asked(
              isOlder ? phone.notifier.loadMore : phone.notifier.loadNewer,
            );
            await call.read();
            phone.server.remove(gone);
            // The new session checks the list, and that page is on its way too.
            await phone.newSession();
            await call.answer();
            await done;
            await phone.settle();
            expect(phone.wrong, isEmpty);
            phone.server.holding = false;
            for (final PageCall call in phone.server.calls.toList()) {
              if (!call.isAnswered) {
                await call.answer();
              }
            }
            await phone.settle();
            expect(phone.wrong, isEmpty);
            expect(await phone.stored(gone), isFalse);
          },
        );
      }

      test('is not taken for what this session has seen', () async {
        final PhoneHistory phone = await PhoneHistory.create(canStop: true);
        await phone.open();
        final (PageCall call, Future<void> done) = await phone.asked(
          phone.notifier.loadMore,
        );
        await call.read();
        phone.server
          ..holding = false
          ..remove(20);
        // The session begins while the page is written.
        final (Completer<void> goOn, Future<void> answered) = await phone
            .stoppedAt('message_segments', call.answer);
        final Future<void> session = phone.newSession();
        await phone.settle();
        goOn.complete();
        await (answered, done, session).wait;
        await phone.settle();
        await leave(phone);
        await phone.open();
        await scrollToStart(phone);
        expect(phone.wrong, isEmpty);
      });
    },
  );

  // No frame is drawn while the app is in the background, and the lists hear of news with the next one.
  group('dropsOld: news that the lists hear of in a later session '
      '(tyne#1464)', () {
    test('does not bring back what was deleted meanwhile', () async {
      final PhoneHistory phone = await PhoneHistory.create();
      await phone.open();
      phone.server.add(100);
      phone.isInBackground = true;
      await phone.hear(100);
      phone.server.remove(100);
      await phone.newSession();
      await phone.comeToFront();
      expect(phone.wrong, isEmpty);
    });

    test('nor into a list that is put away', () async {
      final PhoneHistory phone = await PhoneHistory.create();
      phone.server.remove(40);
      await phone.notifier.switchChannel(
        kGapChannelId,
        targetMessageId: gapHistoryId(30),
      );
      await phone.settle();
      expect(phone.state.hasMoreNewerMessages, isTrue);
      await phone.open(kGapOtherChannelId);
      phone.server.add(40);
      phone.isInBackground = true;
      await phone.hear(40);
      phone.server.remove(40);
      await phone.newSession();
      await phone.comeToFront();
      // Before the server has said anything of the channel.
      final (PageCall call, Future<void> done) = await phone.asked(phone.open);
      await phone.settle();
      expect(phone.shown, contains(39));
      expect(phone.wrong, isEmpty);
      phone.server.holding = false;
      await call.answer();
      await done;
      await phone.settle();
      expect(phone.wrong, isEmpty);
    });

    test('is not lost when it is still there', () async {
      final PhoneHistory phone = await PhoneHistory.create();
      await phone.open();
      phone.server.add(100);
      phone.isInBackground = true;
      await phone.hear(100);
      await phone.newSession();
      await phone.comeToFront();
      await phone.notifier.loadNewer();
      await phone.settle();
      expect(phone.shown.last, 100);
      expect(phone.wrong, isEmpty);
    });
  });

  group('refills: a list that runs empty asks for messages', () {
    test('when all of its first page is gone', () async {
      final PhoneHistory phone = await PhoneHistory.create();
      final (PageCall call, Future<void> done) = await phone.asked(phone.open);
      await call.read();
      phone.server.holding = false;
      for (int i = 50; i < 100; i++) {
        phone.server.remove(i);
        await phone.hearGone(i);
      }
      await call.answer();
      await done;
      await phone.settle();
      expect(phone.shown.last, 49);
      expect(phone.wrong, isEmpty);
    });

    // The gateway tells of the deletions before the server's pages lack the messages.
    test(
      'when late news comes, and the last page had only what is gone',
      () async {
        final PhoneHistory phone = await PhoneHistory.create();
        phone.server.remove(30);
        await phone.open();
        phone.server.requests.clear();
        for (int i = 50; i < 100; i++) {
          await phone.hearGone(i);
        }
        expect(phone.shown, isEmpty);
        expect(phone.server.requests, hasLength(1));
        for (int i = 50; i < 100; i++) {
          phone.server.remove(i);
          phone.server.leaving.remove(i);
        }
        // It is not the last one, so the empty list has no place for it.
        phone.server.add(30);
        await phone.hear(30);
        expect(phone.shown.last, 49);
        expect(phone.shown, contains(30));
        expect(phone.wrong, isEmpty);
      },
    );

    for (final bool comesBack in <bool>[false, true]) {
      test('and an earlier visit does not bring back what is gone, '
          '${comesBack ? 'after another channel' : 'at once'}', () async {
        final PhoneHistory phone = await PhoneHistory.create();
        await phone.open();
        await phone.open(kGapOtherChannelId);
        await phone.open();
        phone.server.holding = true;
        for (int i = 50; i < 100; i++) {
          phone.server.remove(i);
          await phone.hearGone(i);
        }
        if (comesBack) {
          await phone.open(kGapOtherChannelId);
        }
        final Future<void> back = phone.open();
        await phone.settle();
        phone.server.holding = false;
        for (final PageCall call in phone.server.calls.toList()) {
          if (!call.isAnswered) {
            await call.answer();
          }
        }
        await back;
        await phone.settle();
        expect(phone.shown.last, 49);
        expect(phone.wrong, isEmpty);
      });
    }
  });

  for (final int length in <int>[4, 60]) {
    test('seesStart: a message that came late before the first one while away, '
        'with $length', () async {
      final PhoneHistory phone = await PhoneHistory.create(
        historyLength: length,
      );
      phone.server.remove(0);
      await phone.open();
      await scrollToStart(phone);
      expect(phone.shown.first, 1);
      phone.server.add(0);
      await phone.newSession();
      expect(phone.wrong, isEmpty);
      await scrollToStart(phone);
      expect(phone.shown.first, 0);
      expect(phone.wrong, isEmpty);
    });
  }
}
