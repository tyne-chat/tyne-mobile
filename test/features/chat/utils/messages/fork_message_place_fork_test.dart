// Fork: tyne-chat/tyne#1425. Where a message belongs that comes by itself.
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/utils/messages/fork_message_place.dart';

Message _message(
  int id, {
  MessageDeliveryState deliveryState = MessageDeliveryState.sent,
}) => Message(
  id: '$id',
  channelId: 'channel-1',
  authorId: 'me',
  authorName: 'me',
  content: '$id',
  timestamp: DateTime.utc(2026, 12, 29),
  deliveryState: deliveryState,
);

void main() {
  /// Where [late] goes among [shown]: the ids of the list with it, `above` it, or
  /// `end` when upstream's rules for new messages hold.
  String placed(
    int late,
    List<Message> shown, {
    bool hasMoreOlder = false,
    String? channelLastId,
  }) {
    final ForkLatePlace? place = forkLatePlaceOf(
      '$late',
      shown,
      hasMoreOlder: hasMoreOlder,
      channelLastId: channelLastId,
    );
    if (place == null) {
      return 'end';
    }
    final List<Message>? list = forkInsertedAt(place, _message(late), shown);
    return list == null
        ? 'above'
        : list.map((Message message) => message.id).join(' ');
  }

  final List<Message> shown = <Message>[_message(10), _message(30)];

  test('late news goes between the messages it was sent between', () {
    expect(placed(20, shown, hasMoreOlder: true), '10 20 30');
  });

  test('news that is newer than the list is not late', () {
    expect(placed(40, shown), 'end');
    expect(placed(40, shown, channelLastId: '50'), 'end');
  });

  test('news from before the list goes there only when nothing is missing '
      'between', () {
    expect(placed(5, shown), '5 10 30');
    expect(placed(5, shown, hasMoreOlder: true), 'above');
  });

  test('with nothing shown, the last message of the channel decides', () {
    expect(placed(5, <Message>[], hasMoreOlder: true), 'end');
    expect(
      placed(5, <Message>[], hasMoreOlder: true, channelLastId: '9'),
      'above',
    );
    expect(
      placed(5, <Message>[], hasMoreOlder: true, channelLastId: '4'),
      'end',
    );
    // The start of the channel shows, so there is nothing else.
    expect(placed(5, <Message>[], channelLastId: '9'), 'end');
  });

  test("a message that is being sent has the phone's own id, and says "
      'nothing', () {
    final List<Message> sending = <Message>[
      _message(10),
      _message(30),
      _message(99, deliveryState: MessageDeliveryState.sending),
    ];
    expect(placed(20, sending), '10 20 30 99');
    expect(placed(40, sending), 'end');
  });
}
