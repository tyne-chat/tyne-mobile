// Fork (tyne-chat/tyne#1260): which delivered message is a pending send.
//
// A pending send and its delivered message are the same when they carry the same nonce. A message
// from a list carries none, so upstream then takes any message of the same author with the same text,
// sent within 30 seconds, for the pending one. Two pictures without text look alike to that rule.
// When the second was refused, or lost its connection, the first was taken for its delivery: the
// second stayed "sending" at 100% for good, and vanished when the channel was loaded again. And a
// picture that took over 30 seconds to upload was not recognised, so it stood twice.

import 'package:flutter/foundation.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/utils/attachments/uploading_attachment_utils.dart';

/// Whether [delivered] is the pending [local], as far as nonces and files tell; null leaves it to
/// upstream's rule. The caller has checked that author, channel, text, reply and flags are equal.
bool? forkIsSameSend(Message local, Message delivered) {
  final String? localNonce = local.clientNonce;
  final String? deliveredNonce = delivered.clientNonce;
  if (localNonce != null && deliveredNonce != null) {
    return localNonce == deliveredNonce;
  }
  final Attachment? pending = local.attachments.length == 1
      ? local.attachments.single
      : null;
  if (pending == null || !isUploadingPlaceholderAttachment(pending)) {
    return null;
  }
  final String? filename = pending.title;
  if (filename == null) {
    // One placeholder stands for several files, and does not name them.
    return delivered.attachments.length < 2 ? false : null;
  }
  final Iterable<String> files = delivered.attachments.map(
    (Attachment a) => a.filename,
  );
  if (!forkSameFiles(files, <String>[filename])) {
    return false;
  }
  final Duration took = delivered.timestamp.difference(local.timestamp);
  return took >= -_kClockSkew && took <= _kLongestUpload;
}

/// Whether [delivered] names the files [sent], in any order.
bool forkSameFiles(Iterable<String> delivered, Iterable<String> sent) =>
    listEquals(
      delivered.map(_comparable).toList()..sort(),
      sent.map(_comparable).toList()..sort(),
    );

/// [filename] without what the server changes in it (`normalizeFilename`: spaces, separators, signs).
String _comparable(String filename) =>
    filename.toLowerCase().replaceAll(_kNotLetterOrDigit, '');

final RegExp _kNotLetterOrDigit = RegExp(r'[^\p{L}\p{N}]', unicode: true);

/// How far the phone's clock may be ahead of the server's: upstream's window for a send without files.
const Duration _kClockSkew = Duration(seconds: 30);

/// The app gives up on an upload after this long (`MessageRepository.sendMessage`'s send timeout).
const Duration _kLongestUpload = Duration(minutes: 30);
