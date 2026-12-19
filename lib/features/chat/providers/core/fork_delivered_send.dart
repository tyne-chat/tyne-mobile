// Fork (tyne-chat/tyne#1284): when a send's answer arrives after the gateway has delivered the
// message, the gateway's copy is kept.
//
// The server dispatches MESSAGE_CREATE before it answers the send, and every later change to the
// message (a link's embed, an edit) comes by MESSAGE_UPDATE. The answer travels over HTTP and the
// events over the gateway, so the answer can arrive after an update. It is the message as created,
// so putting it in place of the gateway's copy loses what the updates added (a link drawn with its
// player for a moment, then bare) until the channel is fetched again. The gateway's copy is never
// older than the answer, so it is kept: in the list (`Outbox.commitDeliveredOptimisticSend`) and in
// the database (`MessageRepository._forkPersistCreatedMessage`).
//
// Likewise a message deleted before the answer came (by a moderator, a bot or another device) stays
// deleted (tyne-chat/tyne#1287): with no copy left to keep, upstream inserted the answer as if new.
// The database already refuses a recently deleted message (`MessageDao.upsertMessages`).

import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/providers/core/view_model_context.dart';
import 'package:fluxer_app/features/chat/providers/core/view_state.dart';

/// The copy of a sent message to keep when its send's [answer] arrives: the copy the gateway already
/// delivered to [messages], when there is one, else the answer.
Message forkDeliveredSendToKeep(List<Message> messages, Message answer) {
  for (final Message message in messages) {
    if (message.id == answer.id &&
        message.deliveryState == MessageDeliveryState.sent) {
      return message;
    }
  }
  return answer;
}

/// Drops a send's [answer] for a message the gateway delivered and then deleted, with the pending copy
/// [optimisticMessageId] if it is still listed. Returns whether it did, so the caller stops.
bool forkDropDeletedSendAnswer(
  ViewModelContext ctx, {
  required String channelId,
  required String optimisticMessageId,
  required Message answer,
}) {
  final List<Message> messages = ctx.state.messages;
  if (messages.any((Message m) => m.id == answer.id) ||
      !ctx.realtime.forkWasRecentlyDeleted(channelId, answer.id)) {
    return false;
  }
  final List<Message>? next = ctx.removeIds(messages, <String>{
    optimisticMessageId,
  });
  if (next != null) {
    ctx.state = ctx.state.copyWith(
      write: (messages: next, origin: MessagesOrigin.localMutation),
    );
  }
  return true;
}
