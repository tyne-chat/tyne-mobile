// Fork (tyne-chat/tyne#1286, #1402): when an edit's answer arrives after the gateway has told of the
// edit, or of something newer, the gateway's copy is kept.
//
// The server dispatches an edit's MESSAGE_UPDATE before it answers the edit, and what happens to the
// message next (the embed of a link the edit added, an edit from another device) follows by
// MESSAGE_UPDATE. The answer travels over HTTP and the events over the gateway, so the answer, the
// message as edited, can arrive last. `ForkOwnEdits.settle` asks this for the list, and
// `MessageRepository._forkPersistEditedMessage` has the same rule for the database.

import 'package:fluxer_app/features/chat/data/fork_message_news.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';

/// Whether [copy], a copy from the server, already has the edit that [answer] answers. The versions
/// say so. A server that sends none stamps the edit's MESSAGE_UPDATE and its answer from the same
/// row, so there the same content edited at the same moment is the same edit, and a later edit time
/// is a later edit.
bool forkHasEditAnswer(Message copy, Message answer) {
  if (forkKnownVersion(copy.version) != null &&
      forkKnownVersion(answer.version) != null) {
    return !forkIsOlderVersion(copy.version, answer.version);
  }
  final DateTime? editedAt = answer.editedTimestamp;
  final DateTime? copyEditedAt = copy.editedTimestamp;
  if (editedAt == null || copyEditedAt == null) {
    return false;
  }
  return copyEditedAt.isAfter(editedAt) ||
      (copyEditedAt.isAtSameMomentAs(editedAt) &&
          copy.content == answer.content);
}
