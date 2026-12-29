// Fork (tyne-chat/tyne#1430): which stretches of each channel this session has
// seen whole.
//
// The phone notes in its database for which stretches it has every message
// (`message_segments`), and those notes outlive the session. What happens to a
// message while the phone is away is never told, though: a new session starts
// with READY, which names no deleted, edited or late message. So while the phone
// is online, scrolling must not take a stretch from the database that only an
// earlier session has seen: deleted messages came back that way, and edited ones
// had their old text. Offline, and for the first look at a channel that is then
// checked, the notes in the database still serve.
//
// A stretch must be in both: the database drops its notes along with the messages
// it no longer keeps, and this register does not hear of that.
//
// This is the rule `ownSession` of the model in `fluxer_app/formal/phone-history/`
// of tyne, and `backKnown` for [lastId]. READY forgets everything.
import 'dart:math' as math;

typedef ForkStretch = ({int oldest, int newest});

class ForkSessionHistory {
  final Map<String, List<ForkStretch>> _stretches =
      <String, List<ForkStretch>>{};
  final Map<String, int> _ends = <String, int>{};

  /// READY: a new session, which has seen nothing yet.
  void forget() {
    _stretches.clear();
    _ends.clear();
  }

  /// Something was stored in the channel that nobody compared with the news.
  void forgetChannel(String channelId) => _stretches.remove(channelId);

  /// A page has shown every message from [oldest] to [newest].
  void sawStretch(String channelId, int oldest, int newest) {
    if (newest < oldest) {
      return;
    }
    ForkStretch merged = (oldest: oldest, newest: newest);
    final List<ForkStretch> apart = <ForkStretch>[];
    for (final ForkStretch other
        in _stretches[channelId] ?? const <ForkStretch>[]) {
      // Ids are whole numbers, so nothing fits between two that follow.
      if (other.newest + 1 < merged.oldest ||
          other.oldest > merged.newest + 1) {
        apart.add(other);
      } else {
        merged = (
          oldest: math.min(other.oldest, merged.oldest),
          newest: math.max(other.newest, merged.newest),
        );
      }
    }
    _stretches[channelId] = apart..add(merged);
  }

  /// The gateway tells of the message [messageId]. [pointer] was the channel's
  /// last one: if the newest stretch goes that far, it now goes on to this one.
  void sawNews(String channelId, String messageId, String? pointer) {
    final List<ForkStretch>? stretches = _stretches[channelId];
    final int? id = int.tryParse(messageId);
    final int? previousId = int.tryParse(lastId(channelId, pointer) ?? '');
    if (stretches == null || id == null || previousId == null) {
      return;
    }
    final ForkStretch newest = stretches.reduce(
      (ForkStretch a, ForkStretch b) => a.newest > b.newest ? a : b,
    );
    if (previousId <= newest.newest && id > newest.newest) {
      sawStretch(channelId, newest.oldest, id);
    }
  }

  /// A page has shown that nothing comes after the message [id].
  void sawEnd(String channelId, int id) => _ends[channelId] = id;

  /// The channel's last message [messageId] is deleted, and the phone now takes
  /// [newMessageId] for the last one: the newest that it has. Unless this session has seen the
  /// stretch between them, there may be others.
  void lostLast(String channelId, String messageId, String? newMessageId) {
    final int? id = int.tryParse(messageId);
    if (id == null) {
      return;
    }
    final int? newId = int.tryParse(newMessageId ?? '');
    final ForkStretch? seen = containing(channelId, id);
    if (newId == null || seen == null || seen.oldest > newId) {
      _ends[channelId] = math.max(id, _ends[channelId] ?? 0);
    }
  }

  /// The channel's last message, as far as its history goes: not before
  /// [pointer], which is what the phone takes for it elsewhere, for unread marks
  /// and in lists. That may be null, when the phone has no message of the channel.
  String? lastId(String channelId, String? pointer) {
    final int end = _ends[channelId] ?? 0;
    return end > (int.tryParse(pointer ?? '') ?? 0) ? '$end' : pointer;
  }

  /// The stretch around the message [id] that this session has seen whole.
  ForkStretch? containing(String channelId, int id) {
    for (final ForkStretch stretch
        in _stretches[channelId] ?? const <ForkStretch>[]) {
      if (stretch.oldest <= id && id <= stretch.newest) {
        return stretch;
      }
    }
    return null;
  }

  /// What this session has seen whole of a [stored] stretch, around the message
  /// [id].
  ForkStretch? seenPart(String channelId, int id, ForkStretch stored) {
    final ForkStretch? seen = containing(channelId, id);
    return seen == null
        ? null
        : (
            oldest: math.max(seen.oldest, stored.oldest),
            newest: math.min(seen.newest, stored.newest),
          );
  }
}
