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
//
// And a send that fails although its message is in the list gives way to that message, but only to
// its own (tyne-chat/tyne#1260, `fork_send_match.dart`).

import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/providers/core/view_model_context.dart';
import 'package:fluxer_app/features/chat/providers/core/view_state.dart';
import 'package:fluxer_app/features/chat/providers/upload/cloud_upload_controller.dart';
import 'package:fluxer_app/features/chat/utils/messages/fork_send_match.dart';
import 'package:fluxer_app/features/chat/utils/messages/message_page_sync.dart';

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

/// Puts the delivered message in place of the failed send [local] when the list holds it. Returns
/// whether it did; otherwise the caller marks the send as failed.
bool forkAdoptSameSend(ViewModelContext ctx, Message local) {
  final List<Message> messages = ctx.state.messages;
  final Message? delivered = deliveredMatchForLocalSend(messages, local);
  if (delivered == null || forkIsSameSend(local, delivered) != true) {
    return false;
  }
  // The other pane of the split view may list the failed send too.
  ctx.outbox.announceDiscarded(local);
  ctx.outbox.retrySendOptions.remove(local.id);
  ctx.outbox.untrackLocalSend(local.clientNonce);
  final String? nonce = local.clientNonce;
  if (nonce != null) {
    ctx.outbox.clearInFlightOptimisticSend(nonce);
    ctx.ref
        .read(
          cloudUploadControllerProvider(
            readAccountUserId(ctx.ref),
            local.channelId,
          ).notifier,
        )
        .removeMessageUpload(nonce);
  }
  ctx.state = ctx.state.copyWith(
    write: (
      messages: ctx.sender.replaceOptimisticWithDelivered(
        messages: messages,
        optimisticId: local.id,
        delivered: delivered,
      ),
      origin: MessagesOrigin.localMutation,
    ),
  );
  return true;
}
