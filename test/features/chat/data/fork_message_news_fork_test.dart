// Fork: tyne-chat/tyne#1405. The register of the newest copy of each message.
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/data/fork_message_news.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_dart/export.dart';

import '../../../helpers/fork_late_answer_harness.dart';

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
}
