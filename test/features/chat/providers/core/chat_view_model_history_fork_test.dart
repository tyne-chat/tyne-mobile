// Fork: tyne-chat/tyne#1425 and what the model of the phone's history found
// after it (`fluxer_app/formal/phone-history/` of tyne). The list must hold all
// that the phone was told of between its first and its last message, in order,
// and beyond them where it says that nothing more comes, in whichever order the
// news, the pages, the database writes and new sessions happen.
//
// `chat_view_model_history_runs_fork_test.dart` tries random orders.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_providers.dart';

import '../../../../helpers/chat_view_model_pagination_test_harness.dart';
import '../../../../helpers/fork_message_gap_harness.dart';
import '../../../../helpers/fork_phone_history_harness.dart';

/// Leaves the channel for another one, and forgets its window: the next visit
/// starts from the database.
Future<void> leave(PhoneHistory phone) async {
  await phone.open(kGapOtherChannelId);
  phone.notifier.releaseParkedWindows();
}

/// Scrolls up to the start of the channel.
Future<void> scrollToStart(PhoneHistory phone) async {
  while (phone.state.hasMoreMessages) {
    await phone.notifier.loadMore();
    await phone.settle();
  }
}

Future<void> scrollToEnd(PhoneHistory phone) async {
  while (phone.state.hasMoreNewerMessages) {
    await phone.notifier.loadNewer();
    await phone.settle();
  }
}

void main() {
  group('a message whose news comes late goes to its place (tyne#1425)', () {
    test('in the open window', () async {
      final PhoneHistory phone = await PhoneHistory.create();
      await phone.open();
      phone.server
        ..add(100)
        ..add(101);
      await phone.hear(101);
      await phone.hear(100);
      expect(phone.shown.last, 101);
      expect(phone.wrong, isEmpty);
    });

    test('in a window that is put away', () async {
      final PhoneHistory phone = await PhoneHistory.create();
      await phone.open();
      await phone.open(kGapOtherChannelId);
      phone.server
        ..add(100)
        ..add(101);
      await phone.hear(101);
      await phone.hear(100);
      await setGapReadMark(phone.db, gapHistoryId(101));
      await phone.open();
      expect(phone.shown.last, 101);
      expect(phone.wrong, isEmpty);
    });

    test('in a window that ends before the newest message', () async {
      final PhoneHistory phone = await PhoneHistory.create();
      phone.server.remove(70);
      await phone.open();
      await leave(phone);
      await phone.notifier.switchChannel(
        kGapChannelId,
        targetMessageId: gapHistoryId(60),
      );
      await phone.settle();
      expect(phone.state.hasMoreNewerMessages, isTrue);
      phone.server.add(70);
      await phone.hear(70);
      expect(phone.wrong, isEmpty);
      await scrollToEnd(phone);
      expect(phone.wrong, isEmpty);
    });
  });

  group('what is deleted while its page is on its way (tyne#1428)', () {
    test('does not come with an older page', () async {
      final PhoneHistory phone = await PhoneHistory.create();
      await phone.open();
      final (PageCall call, Future<void> done) = await phone.asked(
        phone.notifier.loadMore,
      );
      await call.read();
      phone.server.remove(20);
      await phone.hearGone(20);
      await call.answer();
      await done;
      await phone.settle();
      expect(phone.shown.first, 0);
      expect(phone.wrong, isEmpty);
      expect(await phone.stored(20), isFalse);
    });

    test('does not come with the first page', () async {
      final PhoneHistory phone = await PhoneHistory.create();
      final (PageCall call, Future<void> done) = await phone.asked(phone.open);
      await call.read();
      phone.server.remove(90);
      await phone.hearGone(90);
      await call.answer();
      await done;
      await phone.settle();
      expect(phone.shown.last, 99);
      expect(phone.wrong, isEmpty);
      expect(await phone.stored(90), isFalse);
    });
  });

  group('what is heard while a page is on its way (tyne#1429)', () {
    test('stays in the database when the newest page lacks it', () async {
      final PhoneHistory phone = await PhoneHistory.create();
      phone.server.add(101);
      final (PageCall call, Future<void> done) = await phone.asked(phone.open);
      await call.read();
      phone.server.add(100);
      await phone.hear(101);
      await phone.hear(100);
      expect(await phone.stored(100), isTrue);
      await call.answer();
      await done;
      await phone.settle();
      expect(phone.wrong, isEmpty);
      expect(await phone.stored(100), isTrue);
    });

    test('stays when an older page lacks it, and shows', () async {
      final PhoneHistory phone = await PhoneHistory.create();
      phone.server.remove(20);
      await phone.open();
      final (PageCall call, Future<void> done) = await phone.asked(
        phone.notifier.loadMore,
      );
      await call.read();
      phone.server.add(20);
      await phone.hear(20);
      await call.answer();
      await done;
      await phone.settle();
      expect(phone.shown, contains(20));
      expect(phone.wrong, isEmpty);
      expect(await phone.stored(20), isTrue);
    });
  });

  group('older messages after a lost connection (tyne#1430)', () {
    test('do not bring back what was deleted meanwhile', () async {
      final PhoneHistory phone = await PhoneHistory.create();
      await phone.open();
      await scrollToStart(phone);
      expect(phone.shown.first, 0);
      await leave(phone);
      phone.server.remove(20);
      await phone.newSession();
      await phone.open();
      phone.server.requests.clear();
      await scrollToStart(phone);
      expect(phone.wrong, isEmpty);
      expect(phone.server.requests, hasLength(1));
    });

    test('have what came late meanwhile', () async {
      final PhoneHistory phone = await PhoneHistory.create();
      phone.server.remove(20);
      await phone.open();
      await scrollToStart(phone);
      await leave(phone);
      phone.server.add(20);
      await phone.newSession();
      await phone.open();
      await scrollToStart(phone);
      expect(phone.shown, contains(20));
      expect(phone.wrong, isEmpty);
    });

    test('have the text that was edited meanwhile', () async {
      final PhoneHistory phone = await PhoneHistory.create();
      await phone.open();
      await scrollToStart(phone);
      await leave(phone);
      phone.server.history[20] = <String, Object?>{
        ...phone.server.history[20],
        'content': 'edited',
      };
      await phone.newSession();
      await phone.open();
      await scrollToStart(phone);
      expect(phone.state.messages[20].content, 'edited');
    });

    test('have the many that were missed', () async {
      final PhoneHistory phone = await PhoneHistory.create();
      await phone.open();
      await leave(phone);
      for (int i = 100; i < 220; i++) {
        phone.server.add(i);
      }
      await phone.newSession();
      await phone.open();
      await scrollToStart(phone);
      expect(phone.shown.length, 220);
      expect(phone.wrong, isEmpty);
    });

    test('come from the database once this session has seen them', () async {
      final PhoneHistory phone = await PhoneHistory.create();
      await phone.newSession();
      await phone.open();
      await scrollToStart(phone);
      await leave(phone);
      await phone.open();
      phone.server.requests.clear();
      await scrollToStart(phone);
      expect(phone.shown.length, 100);
      // Only whether this is the start of the channel.
      expect(phone.server.requests, <String>['before #0']);
    });

    test('lack what was deleted right above the list', () async {
      final PhoneHistory phone = await PhoneHistory.create(historyLength: 150);
      await phone.open();
      await phone.notifier.loadMore();
      await phone.settle();
      expect(phone.shown.first, 50);
      await leave(phone);
      phone.server
        ..remove(98)
        ..remove(99);
      await phone.newSession();
      for (int visit = 0; visit < 2; visit++) {
        await phone.open();
        expect(phone.wrong, isEmpty, reason: 'visit $visit');
        await phone.notifier.loadMore();
        await phone.settle();
        expect(phone.wrong, isEmpty, reason: 'scrolled up, visit $visit');
        await leave(phone);
      }
    });
  });

  test('a channel opened right after its news shows it (tyne#1431)', () async {
    final PhoneHistory phone = await PhoneHistory.create();
    await phone.open();
    await leave(phone);
    phone.server.add(100);
    await phone.hear(100, write: false);
    await phone.open();
    await phone.batcher.flush();
    await phone.settle();
    expect(phone.shown.last, 100);
    expect(phone.wrong, isEmpty);
  });

  group('the newest message is deleted, and the one before it never came '
      '(tyne#1432)', () {
    for (final bool isOpen in <bool>[true, false]) {
      test(isOpen ? 'in the open channel' : 'in another channel', () async {
        final PhoneHistory phone = await PhoneHistory.create();
        await phone.open();
        if (!isOpen) {
          await phone.open(kGapOtherChannelId);
        }
        phone.server
          ..add(100)
          ..add(101);
        await phone.newSession();
        phone.server.remove(101);
        await phone.hearGone(101);
        if (!isOpen) {
          await phone.open();
        }
        expect(phone.wrong, isEmpty);
        await scrollToEnd(phone);
        expect(phone.shown.last, 100);
        expect(phone.wrong, isEmpty);
      });
    }

    test('and late news does not end a list that failed to load', () async {
      final PhoneHistory phone = await PhoneHistory.create();
      await phone.open();
      await leave(phone);
      phone.server
        ..add(101)
        ..add(102);
      await phone.newSession();
      await phone.notifier.switchChannel(
        kGapChannelId,
        targetMessageId: gapHistoryId(20),
      );
      await phone.settle();
      await leave(phone);
      phone.server.remove(102);
      await phone.hearGone(102);
      final (PageCall call, Future<void> done) = await phone.asked(phone.open);
      await call.answer(status: 500);
      await done;
      await phone.settle();
      phone.server.add(100);
      await phone.hear(100);
      expect(phone.wrong, isEmpty);
    });

    test('also when the phone has nothing of the channel', () async {
      final PhoneHistory phone = await PhoneHistory.create();
      phone.server
        ..add(101)
        ..add(102);
      await phone.newSession();
      phone.server.remove(102);
      await phone.hearGone(102);
      final (PageCall call, Future<void> done) = await phone.asked(phone.open);
      await call.answer(status: 500);
      await done;
      await phone.settle();
      expect(phone.shown, isEmpty);
      phone.server.add(100);
      await phone.hear(100);
      expect(phone.wrong, isEmpty);
    });
  });

  group('a list that runs empty asks for messages (tyne#1433)', () {
    for (final int added in <int>[0, 1]) {
      test('when all of it was deleted while away, and $added new', () async {
        final PhoneHistory phone = await PhoneHistory.create();
        await phone.open();
        for (int i = 50; i < 100; i++) {
          phone.server.remove(i);
        }
        if (added > 0) {
          phone.server.add(100);
        }
        phone.server.requests.clear();
        await phone.newSession();
        expect(phone.shown, isNotEmpty);
        expect(phone.wrong, isEmpty);
        expect(phone.server.requests.length, lessThanOrEqualTo(3));
      });
    }

    test('when its messages are deleted one by one', () async {
      final PhoneHistory phone = await PhoneHistory.create();
      await phone.open();
      phone.server.requests.clear();
      for (int i = 50; i < 100; i++) {
        phone.server.remove(i);
        await phone.hearGone(i);
      }
      expect(phone.shown, isNotEmpty);
      expect(phone.wrong, isEmpty);
      expect(phone.server.requests, <String>['latest']);
    });

    test('and once only while the server refuses', () async {
      final PhoneHistory phone = await PhoneHistory.create();
      await phone.open();
      phone.server.holding = true;
      final int before = phone.server.calls.length;
      for (int i = 50; i < 100; i++) {
        phone.server.remove(i);
        await phone.hearGone(i);
      }
      expect(phone.server.calls.length, before + 1);
      await phone.server.calls.last.answer(status: 500);
      await phone.settle();
      expect(phone.state.messageLoadFailed, isTrue);
      expect(phone.server.calls.length, before + 1);
    });

    test('but not when the channel is empty', () async {
      final PhoneHistory phone = await PhoneHistory.create(historyLength: 3);
      await phone.open();
      phone.server.requests.clear();
      for (int i = 0; i < 3; i++) {
        phone.server.remove(i);
        await phone.hearGone(i);
      }
      expect(phone.shown, isEmpty);
      expect(phone.wrong, isEmpty);
      expect(phone.server.requests, isEmpty);
    });
  });

  test('a short channel, all of it replaced while away (tyne#1434)', () async {
    final PhoneHistory phone = await PhoneHistory.create(historyLength: 3);
    await phone.open();
    expect(phone.shown, <int>[0, 1, 2]);
    phone.server
      ..remove(0)
      ..remove(1)
      ..remove(2)
      ..add(3);
    phone.server.requests.clear();
    await phone.newSession();
    expect(phone.shown, <int>[3]);
    expect(phone.wrong, isEmpty);
    expect(phone.server.requests.length, lessThanOrEqualTo(3));
  });

  for (final bool leaves in <bool>[true, false]) {
    test('a list that ran empty is not filled from an earlier visit, '
        '${leaves ? 'after another channel' : 'opened twice'} '
        '(tyne#1438)', () async {
      final PhoneHistory phone = await PhoneHistory.create(historyLength: 3);
      await phone.open();
      await phone.open(kGapOtherChannelId);
      await phone.open();
      expect(phone.shown, <int>[0, 1, 2]);
      phone.server
        ..remove(0)
        ..remove(1)
        ..remove(2);
      await phone.newSession();
      expect(phone.shown, isEmpty);
      if (leaves) {
        await phone.open(kGapOtherChannelId);
      }
      await phone.open();
      expect(phone.shown, isEmpty);
      expect(phone.wrong, isEmpty);
    });
  }

  group('the first message of the channel deleted while away (tyne#1435)', () {
    for (final int length in <int>[3, 100, 150]) {
      test('with $length messages shown', () async {
        final PhoneHistory phone = await PhoneHistory.create(
          historyLength: length,
        );
        await phone.open();
        await scrollToStart(phone);
        expect(phone.shown.length, length);
        phone.server.remove(0);
        phone.server.requests.clear();
        await phone.newSession();
        expect(phone.wrong, isEmpty);
        expect(phone.server.requests.length, lessThanOrEqualTo(4));
      });
    }
  });

  test('a page from before a lost connection is not shared after it '
      '(tyne#1436)', () async {
    final PhoneHistory phone = await PhoneHistory.create();
    final (PageCall call, Future<void> first) = await phone.asked(phone.open);
    await call.read();
    phone.server.holding = false;
    await phone.open(kGapOtherChannelId);
    phone.server
      ..remove(70)
      ..add(100);
    await phone.newSession();
    final Future<void> second = phone.open();
    await phone.settle();
    await call.answer();
    await first;
    await second;
    await phone.settle();
    expect(phone.shown.last, 100);
    expect(phone.wrong, isEmpty);
  });

  test('a reload ends, though the end of the list was checked meanwhile '
      '(tyne#1437)', () async {
    final PhoneHistory phone = await PhoneHistory.create();
    await phone.notifier.switchChannel(
      kGapChannelId,
      targetMessageId: gapHistoryId(60),
    );
    await phone.settle();
    expect(phone.state.hasMoreNewerMessages, isTrue);
    final (PageCall newer, Future<void> read) = await phone.asked(
      phone.notifier.loadNewer,
    );
    final (PageCall _, Future<void> done) = await phone.asked(
      phone.notifier.reloadCurrentChannel,
    );
    expect(phone.state.isLoading, isTrue);
    // The page ends the list, so the app makes sure that nothing comes after.
    phone.server.remove(99);
    await newer.answer();
    await read;
    await phone.settle();
    for (final PageCall call in List<PageCall>.of(phone.server.calls)) {
      if (!call.isAnswered) {
        await call.answer();
      }
    }
    await done;
    await phone.settle();
    expect(phone.state.isLoading, isFalse);
    expect(phone.wrong, isEmpty);
  });

  group('a lost connection during a jump (tyne#1437)', () {
    // Opens the channel away from its end, where a jump has to ask for a page.
    Future<PhoneHistory> detached() async {
      final PhoneHistory phone = await PhoneHistory.create();
      await phone.notifier.switchChannel(
        kGapChannelId,
        targetMessageId: gapHistoryId(60),
      );
      await phone.settle();
      expect(phone.state.hasMoreNewerMessages, isTrue);
      return phone;
    }

    Future<void> finish(PhoneHistory phone, PageCall jump, int? status) async {
      phone.server.holding = false;
      await jump.answer(status: status);
      await phone.settle();
      for (final PageCall call in List<PageCall>.of(phone.server.calls)) {
        if (!call.isAnswered) {
          await call.answer();
        }
      }
      await phone.settle();
      expect(phone.wrong, isEmpty);
      expect(phone.state.isSyncingMessages, isFalse);
    }

    final Map<String, Future<void> Function(PhoneHistory)> jumps =
        <String, Future<void> Function(PhoneHistory)>{
          'to the newest message': (PhoneHistory phone) =>
              phone.notifier.jumpToLatestMessages(),
          'to a message': (PhoneHistory phone) =>
              phone.notifier.goToRepliedMessage(
                channelId: kGapChannelId,
                messageId: gapHistoryId(5),
              ),
        };
    for (final MapEntry<String, Future<void> Function(PhoneHistory)> jump
        in jumps.entries) {
      test('${jump.key} that overtakes the check, and fails', () async {
        final PhoneHistory phone = await detached();
        phone.server.remove(60);
        await phone.asked(phone.newSession);
        final (PageCall call, Future<void> done) = await phone.asked(
          () => jump.value(phone),
        );
        await finish(phone, call, 500);
        await done;
      });

      test('${jump.key} that is on its way, and fails', () async {
        final PhoneHistory phone = await detached();
        final (PageCall call, Future<void> done) = await phone.asked(
          () => jump.value(phone),
        );
        phone.server.remove(60);
        await phone.newSession();
        await finish(phone, call, 500);
        await done;
      });

      test('${jump.key} whose page is from before it', () async {
        final PhoneHistory phone = await detached();
        final (PageCall call, Future<void> done) = await phone.asked(
          () => jump.value(phone),
        );
        await call.read();
        phone.server
          ..remove(7)
          ..remove(95);
        await phone.newSession();
        await finish(phone, call, null);
        await done;
      });
    }
  });

  group('news while a stored window is put together (tyne#1438)', () {
    // The channel, last seen with a message from somebody who writes nowhere
    // else, so a list with it can be held up.
    Future<PhoneHistory> seen() async {
      final PhoneHistory phone = await PhoneHistory.create();
      phone.server.history.last['author'] = paginationMessageJson(
        id: gapHistoryId(99),
        channelId: kGapChannelId,
        authorId: 'someone',
      )['author'];
      await phone.open();
      await leave(phone);
      phone.server.writerHold = Completer<void>();
      return phone;
    }

    test('before the visit', () async {
      final PhoneHistory phone = await seen();
      final Future<void> preload = phone.notifier.preloadChannel(kGapChannelId);
      await phone.settle();
      phone.server.add(100);
      await phone.hear(100, authorId: 'me');
      phone.server.writerHold!.complete();
      await preload;
      // What shows until the server has answered.
      phone.server.holding = true;
      final Future<void> visit = phone.notifier.switchChannel(kGapChannelId);
      expect(phone.wrong, isEmpty);
      await phone.settle();
      expect(phone.wrong, isEmpty);
      phone.server.holding = false;
      for (final PageCall call in phone.server.calls) {
        await call.answer();
      }
      await visit;
      await phone.settle();
      expect(phone.shown.last, 100);
      expect(phone.wrong, isEmpty);
    });

    test('after the first page failed', () async {
      final PhoneHistory phone = await seen();
      phone.server.add(100);
      await phone.hear(100);
      final (PageCall call, Future<void> done) = await phone.asked(phone.open);
      await call.answer(status: 503);
      await phone.settle();
      phone.server.add(101);
      await phone.hear(101);
      phone.server.writerHold!.complete();
      await done;
      await phone.settle();
      expect(phone.shown, isNotEmpty);
      expect(phone.wrong, isEmpty);
    });
  });

  test('a channel that turned out to be empty stays empty when it is opened '
      'again (tyne#1461)', () async {
    final PhoneHistory phone = await PhoneHistory.create(historyLength: 2);
    await phone.open();
    phone.lookAt(newest: true);
    await phone.settle();
    // The connection is lost, and all is deleted, also something newer. The
    // finger is on the list, so it is not checked before the reader leaves.
    phone.notifier.setUserScrollActive(channelId: kGapChannelId, active: true);
    phone.server
      ..add(2)
      ..remove(2)
      ..remove(1)
      ..remove(0);
    await phone.newSession();
    await phone.open(kGapOtherChannelId);
    // Something is unread, so it asks for a page around the last message that
    // was read, and there is nothing.
    await phone.open();
    expect(phone.shown, isEmpty);
    await phone.open();
    expect(phone.shown, isEmpty);
  });

  group('a page that is on its way already (tyne#1462)', () {
    // Someone has asked for the newest page, and the server has read it.
    Future<(PhoneHistory, Future<void>)> onItsWay() async {
      final PhoneHistory phone = await PhoneHistory.create();
      await phone.open();
      final (PageCall call, Future<void> done) = await phone.asked(
        () => phone.container
            .read(messageRepositoryProvider)
            .loadMessagePage(channelId: kGapChannelId, limit: 50),
      );
      await call.read();
      return (phone, done);
    }

    Future<void> answerAll(PhoneHistory phone) async {
      for (final PageCall call in phone.server.calls.toList()) {
        await call.answer();
      }
      await phone.settle();
    }

    test('does not take a message away that came since', () async {
      final (PhoneHistory phone, Future<void> done) = await onItsWay();
      const int newest = kGapHistoryLength;
      phone.server.add(newest);
      await phone.hear(newest);
      expect(phone.shown.last, newest);
      final Future<void> reload = phone.notifier.reloadCurrentChannel();
      await phone.settle();
      await answerAll(phone);
      await (done, reload).wait;
      expect(phone.shown.last, newest);
      expect(phone.server.calls, hasLength(2));
    });

    test('is shared when nothing came', () async {
      final (PhoneHistory phone, Future<void> done) = await onItsWay();
      final Future<void> reload = phone.notifier.reloadCurrentChannel();
      await phone.settle();
      await answerAll(phone);
      await (done, reload).wait;
      expect(phone.wrong, isEmpty);
      expect(phone.server.calls, hasLength(1));
    });
  });

  group('a deletion that the server refuses (tyne#1440)', () {
    // Deletes message 190, lets something happen, and refuses.
    Future<PhoneHistory> refused(
      Future<void> Function(PhoneHistory) meanwhile,
    ) async {
      final PhoneHistory phone = await PhoneHistory.create(historyLength: 200);
      await phone.open();
      phone.server.deleteAnswer = Completer<int>();
      final Future<void> done = phone.notifier.deleteMessage(gapHistoryId(190));
      await phone.settle();
      expect(phone.shown, isNot(contains(190)));
      await meanwhile(phone);
      phone.server.deleteAnswer!.complete(403);
      await done;
      await phone.settle();
      return phone;
    }

    test('brings the message back', () async {
      final PhoneHistory phone = await refused((_) async {});
      expect(phone.shown, contains(190));
      expect(phone.wrong, isEmpty);
    });

    test('but not when it is gone after all', () async {
      final PhoneHistory phone = await refused((PhoneHistory phone) async {
        phone.server.remove(190);
        await phone.hearGone(190);
      });
      expect(phone.shown, isNot(contains(190)));
      expect(phone.wrong, isEmpty);
    });

    test('nor when a new session did not find it', () async {
      final PhoneHistory phone = await refused((PhoneHistory phone) async {
        phone.server.remove(190);
        await phone.newSession();
      });
      expect(phone.wrong, isEmpty);
    });

    test('also after a new session', () async {
      final PhoneHistory phone = await refused(
        (PhoneHistory phone) => phone.newSession(),
      );
      expect(phone.shown, contains(190));
      expect(phone.wrong, isEmpty);
    });

    test('not into a list that does not reach it', () async {
      final PhoneHistory phone = await refused(
        (PhoneHistory phone) => phone.notifier.goToRepliedMessage(
          channelId: kGapChannelId,
          messageId: gapHistoryId(20),
        ),
      );
      expect(phone.shown, isNot(contains(190)));
      expect(phone.wrong, isEmpty);
      await scrollToEnd(phone);
      expect(phone.shown, contains(190));
      expect(phone.wrong, isEmpty);
    });

    test('also for the next visit', () async {
      final PhoneHistory phone = await refused(
        (PhoneHistory phone) => phone.open(kGapOtherChannelId),
      );
      await phone.open();
      expect(phone.shown, contains(190));
      expect(phone.wrong, isEmpty);
    });
  });

  // Right before the changes too.
  group('still right', () {
    test('news waits for a page, and is deleted while disconnected', () async {
      final PhoneHistory phone = await PhoneHistory.create();
      await phone.open();
      final (PageCall call, Future<void> done) = await phone.asked(
        phone.notifier.reloadCurrentChannel,
      );
      phone.server.add(100);
      await phone.hear(100);
      phone.server
        ..remove(100)
        ..holding = false;
      await phone.newSession();
      await call.answer();
      await done;
      await phone.settle();
      expect(phone.wrong, isEmpty);
    });

    test('news comes to a list that failed to load', () async {
      final PhoneHistory phone = await PhoneHistory.create();
      final (PageCall call, Future<void> done) = await phone.asked(phone.open);
      await call.answer(status: 500);
      await done;
      await phone.settle();
      phone.server.add(100);
      await phone.hear(100);
      expect(phone.wrong, isEmpty);
    });
  });
}
