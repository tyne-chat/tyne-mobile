// Fork (tyne-chat/tyne#1286): when an edit's answer arrives after the gateway has delivered the edit,
// the gateway's copy is kept.
//
// The server dispatches an edit's MESSAGE_UPDATE before it answers the edit, and the embed of a link
// the edit added follows by MESSAGE_UPDATE a few milliseconds later. The answer travels over HTTP and
// the events over the gateway, so the answer, the message as edited without the embed, can arrive
// after the embed. The gateway's copy of the same edit is never older than the answer, so it is kept:
// in the list (`MessageEdits`, `ForkEditFiles`) and in the database
// (`MessageRepository._forkPersistEditedMessage`).

import 'package:fluxer_app/features/chat/domain/message.dart';

/// Whether [copy] is the gateway's copy of the edit [answer] answers: the same content, edited at the
/// same moment. The server stamps both from the same row. An optimistic copy carries the device's
/// own clock, so it does not match to the millisecond.
bool forkIsDeliveredCopyOfEdit(Message copy, Message answer) {
  final DateTime? editedAt = answer.editedTimestamp;
  final DateTime? copyEditedAt = copy.editedTimestamp;
  return copy.id == answer.id &&
      copy.content == answer.content &&
      editedAt != null &&
      copyEditedAt != null &&
      copyEditedAt.isAtSameMomentAs(editedAt);
}

/// The copy of an edited message to keep when the edit's [answer] arrives: the gateway's copy of the
/// same edit in [messages], when there is one, else the answer.
Message forkDeliveredEditToKeep(List<Message> messages, Message answer) {
  for (final Message message in messages) {
    if (forkIsDeliveredCopyOfEdit(message, answer)) {
      return message;
    }
  }
  return answer;
}
