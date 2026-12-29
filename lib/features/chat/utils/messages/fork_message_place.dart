// Fork (tyne-chat/tyne#1425): where a message belongs that comes by itself.
//
// The server gives a message its id first and announces it last, after handling
// its files, so news does not come in the order of the ids: a picture is
// announced after a text that was written while it was being handled. Upstream
// puts each at the end of the list, where it stays until the channel is loaded
// again, or drops it when the list does not end with the newest message.
//
// Here late news goes to its place, if the list reaches there. If it does not,
// the message comes with the page that is asked for next. The web app has the
// same rules (`ForkMessagePlace.ts`), and the model in
// `fluxer_app/formal/phone-history/` of tyne says why they are right (`placed`).
import 'package:fluxer_app/features/channels/data/read_state_utils.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/utils/messages/message_page_sync.dart';

/// Where late news belongs: `index` is null when that is above the list, which
/// does not reach there.
typedef ForkLatePlace = ({int? index});

/// The list [shown] with the message [late] at its [place], or null when that is
/// not in the list.
List<Message>? forkInsertedAt(
  ForkLatePlace place,
  Message late,
  List<Message> shown,
) => switch (place.index) {
  final int index => <Message>[
    ...shown.take(index),
    late,
    ...shown.skip(index),
  ],
  null => null,
};

/// The place of the message [id] in [shown], or null when it is not late: it is
/// newer than all that is shown, and upstream's rules for new messages hold.
///
/// With nothing shown there is nothing to compare it with but [channelLastId],
/// the channel's last message before this one.
ForkLatePlace? forkLatePlaceOf(
  String id,
  List<Message> shown, {
  required bool hasMoreOlder,
  required String? channelLastId,
}) {
  int? newer;
  bool hasOlder = false;
  for (int i = shown.length - 1; i >= 0 && !hasOlder; i--) {
    final Message message = shown[i];
    if (isLocalOnlyMessage(message)) {
      // Its id comes from this phone's clock, and says nothing.
      continue;
    }
    if (compareSnowflakeIds(message.id, id) > 0) {
      newer = i;
    } else {
      hasOlder = true;
    }
  }
  if (newer == null) {
    final bool above =
        !hasOlder && hasMoreOlder && compareSnowflakeIds(channelLastId, id) > 0;
    return above ? (index: null) : null;
  }
  return (index: hasOlder || !hasMoreOlder ? newer : null);
}
