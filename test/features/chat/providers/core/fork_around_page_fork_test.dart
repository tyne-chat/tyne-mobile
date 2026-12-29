// Fork: tyne-chat/tyne#1409. What pages around the messages on screen say of
// the messages past the channel's newest.
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/data/message_repository.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/providers/core/fork_around_page.dart';
import 'package:fluxer_app/features/chat/utils/messages/message_page_sync.dart';

import '../../../../helpers/fork_message_gap_harness.dart';

Message _message(
  int index, {
  MessageDeliveryState deliveryState = MessageDeliveryState.sent,
}) => Message(
  id: gapHistoryId(index),
  channelId: kGapChannelId,
  authorId: 'me',
  authorName: 'me',
  content: '$index',
  timestamp: DateTime.utc(2026, 12, 27),
  deliveryState: deliveryState,
);

List<Message> _messages(int from, int to) => <Message>[
  for (int index = from; index <= to; index++) _message(index),
];

VisibleWindowReconcileParams _around(int index, {int limit = 6}) =>
    VisibleWindowReconcileParams(aroundId: gapHistoryId(index), limit: limit);

void main() {
  test('a page with fewer newer messages than asked for ends with the '
      'newest', () {
    expect(
      forkNewestIfReached(
        <VisibleWindowReconcileParams>[_around(7)],
        <List<Message>>[_messages(5, 8)],
      ),
      gapHistoryId(8),
    );
  });

  test('a page whose newer side is full says nothing about what comes '
      'after', () {
    expect(
      forkNewestIfReached(
        <VisibleWindowReconcileParams>[_around(5)],
        <List<Message>>[_messages(3, 8)],
      ),
      isNull,
    );
  });

  test('of several pages, the one that reaches the newest counts', () {
    expect(
      forkNewestIfReached(
        <VisibleWindowReconcileParams>[_around(5), _around(9)],
        <List<Message>>[_messages(3, 8), _messages(7, 10)],
      ),
      gapHistoryId(10),
    );
    expect(
      forkNewestIfReached(
        <VisibleWindowReconcileParams>[_around(5)],
        <List<Message>>[<Message>[]],
      ),
      isNull,
    );
  });

  test('a page with fewer older messages than asked for starts with the '
      'oldest (tyne-chat/tyne#1435)', () {
    // Of a page of six, two are older than the one in its middle.
    expect(
      forkOldestIfReached(
        <VisibleWindowReconcileParams>[_around(1), _around(5)],
        <List<Message>>[_messages(0, 4), _messages(3, 8)],
      ),
      gapHistoryId(0),
    );
    expect(
      forkOldestIfReached(
        <VisibleWindowReconcileParams>[_around(5)],
        <List<Message>>[_messages(3, 8)],
      ),
      isNull,
    );
    expect(
      forkOldestIfReached(
        <VisibleWindowReconcileParams>[_around(5)],
        <List<Message>>[<Message>[]],
      ),
      isNull,
    );
  });

  group('the messages past the newest', () {
    Future<(List<String>, List<String?>)> gone({
      required List<Message> window,
      required List<Message> page,
      List<Message> after = const <Message>[],
      Exception? failure,
      bool retryable = false,
    }) async {
      final _Server server = _Server(after, failure: failure);
      final Set<String> ids = await forkFindGoneEnds(
        server,
        kGapChannelId,
        window: window,
        asked: <VisibleWindowReconcileParams>[_around(7)],
        pages: <List<Message>>[page],
        retryable: (_) => retryable,
        limit: 3,
      );
      return (
        <String>[
          for (final Message message in window)
            if (ids.contains(message.id)) message.content,
        ],
        server.asked,
      );
    }

    test('are gone when the server names nothing after it', () async {
      final (List<String> ids, List<String?> asked) = await gone(
        window: _messages(5, 9),
        page: _messages(5, 7),
      );
      expect(ids, <String>['8', '9']);
      expect(asked, <String?>[gapHistoryId(7)]);
    });

    test('stay when the question fails', () async {
      final (List<String> ids, List<String?> asked) = await gone(
        window: _messages(5, 9),
        page: _messages(5, 7),
        failure: const FormatException('refused'),
      );
      expect(ids, isEmpty);
      expect(asked, hasLength(1));
    });

    test('leave an error that a retry can mend to the reload', () async {
      await expectLater(
        gone(
          window: _messages(5, 9),
          page: _messages(5, 7),
          failure: const FormatException('offline'),
          retryable: true,
        ),
        throwsFormatException,
      );
    });

    test('stay when the server names them after all', () async {
      final (List<String> ids, _) = await gone(
        window: _messages(5, 9),
        page: _messages(5, 7),
        after: <Message>[_message(9), _message(10)],
      );
      expect(ids, <String>['8']);
    });

    test('stay past the end of a full page', () async {
      final (List<String> ids, _) = await gone(
        window: _messages(5, 14),
        page: _messages(5, 7),
        after: <Message>[_message(9), _message(10), _message(12)],
      );
      expect(ids, <String>['8', '11']);
    });

    test('do not include a send that is still on its way', () async {
      final (List<String> ids, List<String?> asked) = await gone(
        window: <Message>[
          ..._messages(5, 7),
          _message(8, deliveryState: MessageDeliveryState.sending),
        ],
        page: _messages(5, 7),
      );
      expect(ids, isEmpty);
      expect(asked, isEmpty);
    });

    test('cost no request when there are none, or when the page does not reach '
        'the newest', () async {
      final (List<String> none, List<String?> asked) = await gone(
        window: _messages(5, 9),
        page: _messages(5, 9),
      );
      expect(none, isEmpty);
      expect(asked, isEmpty);
      final (List<String> unknown, List<String?> askedAgain) = await gone(
        window: _messages(5, 14),
        page: _messages(5, 10),
      );
      expect(unknown, isEmpty);
      expect(askedAgain, isEmpty);
    });
  });
}

/// Answers a question about what comes after a message.
class _Server extends Fake implements MessageRepository {
  _Server(this.after, {this.failure});

  final List<Message> after;
  final Exception? failure;
  final List<String?> asked = <String?>[];

  @override
  Future<MessageListLoadResult> loadMessagePage({
    required String channelId,
    int limit = 30,
    String? before,
    String? after,
    String? around,
    bool fresh = false,
  }) async {
    asked.add(after);
    if (failure case final Exception error) {
      throw error;
    }
    return MessageListLoadResult(messages: this.after);
  }
}
