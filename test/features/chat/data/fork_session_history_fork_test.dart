// Fork: tyne-chat/tyne#1430. Which stretches of a channel this session has seen
// whole, and how far its history goes (tyne-chat/tyne#1432).
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/data/fork_session_history.dart';

const String _channel = 'channel-1';

void main() {
  late ForkSessionHistory history;

  setUp(() => history = ForkSessionHistory());

  test('stretches that touch become one', () {
    history
      ..sawStretch(_channel, 10, 20)
      ..sawStretch(_channel, 40, 50);
    expect(history.containing(_channel, 15), (oldest: 10, newest: 20));
    expect(history.containing(_channel, 30), isNull);
    // Nothing fits between 20 and 21, or between 39 and 40.
    history.sawStretch(_channel, 21, 39);
    expect(history.containing(_channel, 30), (oldest: 10, newest: 50));
    expect(history.containing('channel-2', 30), isNull);
  });

  test('a new session has seen nothing', () {
    history
      ..sawStretch(_channel, 10, 20)
      ..sawEnd(_channel, 20)
      ..forget();
    expect(history.containing(_channel, 15), isNull);
    expect(history.lastId(_channel, '5'), '5');
  });

  test('of what the database has whole, only what this session saw counts', () {
    history.sawStretch(_channel, 10, 20);
    expect(history.seenPart(_channel, 15, (oldest: 5, newest: 18)), (
      oldest: 10,
      newest: 18,
    ));
    expect(history.seenPart(_channel, 5, (oldest: 5, newest: 18)), isNull);
  });

  group('news', () {
    test('goes on from the end of the channel', () {
      history
        ..sawStretch(_channel, 10, 20)
        ..sawNews(_channel, '30', '20');
      expect(history.containing(_channel, 25), (oldest: 10, newest: 30));
    });

    test('does not go on when another message lies between', () {
      history
        ..sawStretch(_channel, 10, 20)
        ..sawNews(_channel, '30', '25');
      expect(history.containing(_channel, 25), isNull);
      expect(history.containing(_channel, 30), isNull);
    });

    test('that comes late changes nothing', () {
      history
        ..sawStretch(_channel, 10, 20)
        ..sawNews(_channel, '15', '20');
      expect(history.containing(_channel, 15), (oldest: 10, newest: 20));
    });

    test('of a channel that nobody opened is not kept', () {
      history.sawNews(_channel, '30', '20');
      expect(history.containing(_channel, 30), isNull);
    });
  });

  group("the channel's last message", () {
    test('goes back over a stretch that this session has seen', () {
      history
        ..sawStretch(_channel, 10, 30)
        ..lostLast(_channel, '30', '20');
      expect(history.lastId(_channel, '20'), '20');
    });

    test('stays when something may have been missed below it', () {
      history.lostLast(_channel, '30', '20');
      expect(history.lastId(_channel, '20'), '30');
      // Until a page has shown where the channel ends.
      history.sawEnd(_channel, 20);
      expect(history.lastId(_channel, '20'), '20');
    });

    test('is a newer one once that comes', () {
      history.lostLast(_channel, '30', '20');
      expect(history.lastId(_channel, '40'), '40');
    });

    test('stays when the phone has no other message', () {
      history.lostLast(_channel, '30', null);
      expect(history.lastId(_channel, null), '30');
    });

    test('is unknown when nobody has said what it is', () {
      expect(history.lastId(_channel, null), isNull);
      history.sawEnd(_channel, 0);
      expect(history.lastId(_channel, null), isNull);
    });
  });
}
