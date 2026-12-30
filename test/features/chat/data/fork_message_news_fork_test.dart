// Fork: tyne-chat/tyne#1405. The register of the newest copy of each message.
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/data/fork_message_news.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_dart/export.dart';

import '../../../helpers/fork_late_answer_harness.dart';
import '../../../helpers/fork_message_gap_harness.dart';

MessageResponseSchema _copy(String content, {int? version, String id = '7'}) =>
    MessageResponseSchema.fromJson(<String, Object?>{
      ...lateAnswerRow(id, 'nonce', content: content),
      'version': ?version,
    });

Message _message(String content, {int? version}) =>
    Message.fromSdk(_copy(content, version: version), currentUserId: 'me');

void main() {
  late ForkMessageNews news;

  setUp(() {
    news = ForkMessageNews();
  });

  String shown(Message message, {int? asked}) =>
      news.catchUp(<Message>[message], asked: asked).single.content;

  test('a copy without a version is never older', () {
    expect(forkIsOlderVersion(1, 2), isTrue);
    expect(forkIsOlderVersion(2, 2), isFalse);
    expect(forkIsOlderVersion(null, 2), isFalse);
    expect(forkIsOlderVersion(1, null), isFalse);
    expect(forkIsOlderVersion(0, 2), isFalse);
  });

  test('an older event is refused, an equal one is news', () {
    expect(news.hearEvent(_copy('two', version: 2)), isTrue);
    expect(news.hearEvent(_copy('one', version: 1)), isFalse);
    expect(shown(_message('one', version: 1)), 'two');
    // A renamed author does not raise the version.
    expect(news.hearEvent(_copy('two, renamed', version: 2)), isTrue);
    expect(shown(_message('one', version: 1)), 'two, renamed');
  });

  test('an older answer is refused and changes nothing', () {
    news.hearEvent(_copy('two', version: 2));
    expect(news.hearAnswer(_copy('one', version: 1)), isFalse);
    expect(shown(_message('one', version: 1)), 'two');
    expect(news.hearAnswer(_copy('three', version: 3)), isTrue);
    expect(news.hearEvent(_copy('two', version: 2)), isFalse);
  });

  test('a page as new as an event, or newer, is left as it is', () {
    news.hearEvent(_copy('two', version: 2));
    final List<Message> page = <Message>[
      _message('two, with its reactions', version: 2),
    ];
    expect(news.catchUp(page, asked: 0), same(page));
    expect(shown(_message('three', version: 3), asked: 0), 'three');
  });

  test('a stored copy, which has no version, gives way to an event but not to '
      'an answer', () {
    news.hearAnswer(_copy('answer', version: 2));
    expect(shown(_message('stored')), 'stored');
    news.hearEvent(_copy('event', version: 3));
    expect(shown(_message('stored')), 'event');
  });

  test('without versions a page gives way to the events that came after it was '
      'asked for', () {
    news.hearEvent(_copy('before'));
    final int asked = news.mark();
    expect(shown(_message('page'), asked: asked), 'page');
    news.hearEvent(_copy('meanwhile'));
    expect(shown(_message('page'), asked: asked), 'meanwhile');
    // Nothing tells which of the two is newer when no request is known.
    expect(shown(_message('page')), 'page');
    expect(news.hearAnswer(_copy('answer')), isTrue);
    expect(shown(_message('page'), asked: asked), 'meanwhile');
  });

  test('a new session forgets the versions of the last one', () {
    news
      ..hearEvent(_copy('nine', version: 9))
      ..forget();
    // The server was restored from a backup, and counts from a lower number.
    expect(news.hearEvent(_copy('four', version: 4)), isTrue);
    expect(shown(_message('one', version: 1)), 'four');
  });

  test('a page asked for before the session began counts too', () {
    news
      ..forget()
      ..hearEvent(_copy('three', version: 3))
      ..hearPage(<MessageResponseSchema>[_copy('five', version: 5)]);
    // The database gives the page's copy back without its version.
    expect(shown(_message('five')), 'five');
  });

  test('it remembers the messages heard of last', () {
    news.hearEvent(_copy('two', version: 2));
    for (int i = 0; i < 999; i++) {
      news.hearEvent(_copy('other', version: 1, id: '${100 + i}'));
    }
    expect(shown(_message('one', version: 1)), 'two');
    news.hearEvent(_copy('other', version: 1, id: '9999'));
    expect(shown(_message('one', version: 1)), 'one');
  });

  group('news of the channel that a page lacks (tyne-chat/tyne#1429)', () {
    void tell(int id, {bool isMentioned = false}) => news
      ..hearEvent(_copy('$id', id: '$id'))
      ..tellCreated('$id', isMentioned: isMentioned);

    Message page(int id) => Message.fromSdk(_copy('$id', id: '$id'));

    String withTold(
      List<int> ids, {
      String? before,
      String? after,
      bool reachesStart = false,
      bool reachesEnd = false,
      String channelId = kGapChannelId,
    }) => news
        .withTold(
          <Message>[for (final int id in ids) page(id)],
          channelId: channelId,
          before: before,
          after: after,
          reachesStart: reachesStart,
          reachesEnd: reachesEnd,
        )
        .map((Message message) => message.id)
        .join(' ');

    test('comes with it between its first and last message', () {
      tell(15);
      tell(25);
      expect(withTold(<int>[10, 20]), '10 15 20');
      expect(withTold(<int>[10, 20], channelId: 'other'), '10 20');
    });

    test('comes with it up to the message that it was asked from', () {
      tell(5);
      tell(25);
      expect(withTold(<int>[10, 20], before: '30'), '10 20 25');
      expect(withTold(<int>[10, 20], before: '22'), '10 20');
      expect(withTold(<int>[10, 20], after: '2'), '5 10 20');
      expect(withTold(<int>[10, 20], after: '7'), '10 20');
    });

    test("comes with it up to the channel's end that it reaches", () {
      tell(5);
      tell(25);
      expect(withTold(<int>[10, 20], reachesStart: true), '5 10 20');
      expect(withTold(<int>[10, 20], reachesEnd: true), '10 20 25');
      expect(withTold(<int>[], before: '10', reachesStart: true), '5');
      expect(withTold(<int>[], before: '10'), '');
    });

    test('does not come when it is deleted, or only an edit was heard', () {
      tell(15);
      news
        ..hearGone('15')
        ..hearEvent(_copy('16', id: '16'));
      expect(withTold(<int>[10, 20]), '10 20');
    });

    test('keeps its mention, also after an edit', () {
      tell(15, isMentioned: true);
      news.hearEvent(_copy('15, edited', id: '15'));
      final Message told = news
          .withTold(<Message>[page(10), page(20)], channelId: kGapChannelId)
          .elementAt(1);
      expect(told.isMentioned, isTrue);
      expect(told.content, '15, edited');
    });

    test('says whether the channel goes on after a message', () {
      tell(25);
      expect(news.hasToldAfter(kGapChannelId, '20'), isTrue);
      expect(news.hasToldAfter(kGapChannelId, '25'), isFalse);
      expect(news.hasToldAfter('other', '20'), isFalse);
      news.hearGone('25');
      expect(news.hasToldAfter(kGapChannelId, '20'), isFalse);
    });

    test('says which is the last one, unless it is deleted', () {
      expect(news.lastTold(kGapChannelId), isNull);
      tell(25);
      tell(15);
      expect(news.lastTold(kGapChannelId), '25');
      expect(news.lastTold(kGapOtherChannelId), isNull);
      news.hearGone('25');
      expect(news.lastTold(kGapChannelId), '15');
    });

    test('is of this session only', () {
      tell(15);
      news.forget();
      expect(withTold(<int>[10, 20]), '10 20');
    });
  });
}
