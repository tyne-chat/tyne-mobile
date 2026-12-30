// Fork (tyne-chat/tyne#1405): the newest copy of each message that the server
// has told of in this session.
//
// Copies of a message come over the gateway, as answers to a send or an edit,
// and in pages, and not in the order the server read them. Whoever wrote last
// used to win, in the database and on screen, so a late answer or page undid
// what an event had brought (tyne-chat/tyne#1402). The server sends a message's
// `version` with every copy and raises it with every change, so two copies can
// be compared; reactions, poll votes and a renamed author do not raise it, so an
// equal version counts as news when it comes as an event.
//
// Servers that send no version (Fluxer's own, older Tyne ones) keep working:
// nothing counts as older there, and a page gives way to the events that came
// while it was on its way.
//
// The register lives with the message table (`MessageDao.forkNews`), so the
// database, every pane and every list compare with the same copy. It holds one
// session: a restored server counts from lower numbers again, so READY forgets
// everything, and versions are never stored.
import 'package:fluxer_app/features/channels/data/read_state_utils.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/utils/messages/message_page_sync.dart';
import 'package:fluxer_dart/export.dart';

/// [version], or null when the server did not send one.
int? forkKnownVersion(int? version) =>
    version == null || version <= 0 ? null : version;

/// Whether a copy with [version] is older than one with [than]. A copy without a
/// version is never known to be.
bool forkIsOlderVersion(int? version, int? than) {
  final int? own = forkKnownVersion(version);
  final int? other = forkKnownVersion(than);
  return own != null && other != null && own < other;
}

class ForkMessageNews {
  final Map<String, _News> _news = <String, _News>{};

  int _clock = 0;
  int _sessionStart = 0;

  /// The moment a request is sent, to give to [catchUp] or [beganSince] when its
  /// answer comes.
  int mark() => _clock;

  /// READY: a new session, whose versions cannot be compared with the last one's.
  void forget() {
    _news.clear();
    _gone.clear();
    _sessionStart = ++_clock;
  }

  /// Whether this session began only after a request was [asked], so that events
  /// can have been missed meanwhile (tyne-chat/tyne#1413).
  bool beganSince(int asked) => asked < _sessionStart;

  /// Whether the gateway has told of a message in the channel, or a session has
  /// begun, since a page was [asked] for (tyne-chat/tyne#1462).
  bool hasNewsSince(String channelId, int asked) =>
      beganSince(asked) ||
      _news.values.any(
        (_News news) => news.heardAt > asked && news.isToldIn(channelId),
      );

  final Set<String> _gone = <String>{};

  /// The server has said that the message is gone, by the gateway or when asked.
  /// The lists hear of it over the realtime bus, but only after the answer that
  /// they are waiting for, and a page on its way may still have the message
  /// (tyne-chat/tyne#1428).
  void hearGone(String messageId) => _gone.add(messageId);

  bool isGone(String messageId) => _gone.contains(messageId);

  /// How many messages the server has said to be gone.
  int get goneCount => _gone.length;

  /// [messages] without those that are gone.
  List<Message> withoutGone(List<Message> messages) =>
      messages.any((Message message) => isGone(message.id))
      ? <Message>[
          for (final Message message in messages)
            if (!isGone(message.id)) message,
        ]
      : messages;

  /// Whether a newer copy of the message than [copy] is known.
  bool isOlder(MessageResponseSchema copy) =>
      forkIsOlderVersion(copy.version, _news[copy.id]?.copy.version);

  /// Whether older copies of the message than [copy] are all that is known.
  bool isNewer(MessageResponseSchema copy) =>
      forkIsOlderVersion(_news[copy.id]?.copy.version, copy.version);

  /// Hears a copy from a gateway event. False when a newer one is known: then the
  /// event has nothing to add anywhere.
  bool hearEvent(MessageResponseSchema copy) {
    if (isOlder(copy)) {
      return false;
    }
    _remember(copy, fromEvent: true);
    return true;
  }

  /// Hears the answer to a request about one message. False when a newer copy is
  /// known.
  bool hearAnswer(MessageResponseSchema copy) {
    if (isOlder(copy)) {
      return false;
    }
    if (forkKnownVersion(copy.version) != null &&
        (_news[copy.id] == null ||
            forkIsOlderVersion(_news[copy.id]!.copy.version, copy.version))) {
      _remember(copy, fromEvent: false);
    }
    return true;
  }

  /// Hears a page, also one asked for before the session began: no request
  /// outlives a restore of the server's database, and unheard, its copies would
  /// give way to older events once the database has them without a version.
  void hearPage(Iterable<MessageResponseSchema> page) =>
      page.forEach(hearAnswer);

  /// [message] with what the newest known copy says, for a caller that knows
  /// [message] to be no newer.
  Message newest(Message message) {
    final _News? news = _news[message.id];
    return news == null
        ? message
        : message.applyGatewayUpdate(
            news.copy,
            isMentioned: message.isMentioned,
          );
  }

  /// The message of an event that says it was sent, in the newest copy known: a
  /// page can have brought a later one before.
  Message created(MessageResponseSchema copy, {String? currentUserId}) =>
      catchUp(<Message>[
        Message.fromSdk(copy, currentUserId: currentUserId),
      ]).single;

  /// [messages] with every copy that has been overtaken brought up to date. For a
  /// page, [asked] is the [mark] of its request.
  List<Message> catchUp(
    List<Message> messages, {
    int? asked,
    bool Function(MessageResponseSchema copy)? isMentioned,
  }) {
    if (_news.isEmpty) {
      return messages;
    }
    List<Message>? next;
    for (int i = 0; i < messages.length; i++) {
      final Message message = messages[i];
      final _News? news = _news[message.id];
      if (news == null || !news.overtakes(message, asked: asked)) {
        continue;
      }
      (next ??= List<Message>.of(messages))[i] = message.applyGatewayUpdate(
        news.copy,
        isMentioned: isMentioned?.call(news.copy) ?? message.isMentioned,
      );
    }
    return next ?? messages;
  }

  /// The gateway has told that the message was sent, and everybody hears of it now.
  void tellCreated(String messageId, {required bool isMentioned}) =>
      _news[messageId]?.toldMentioned = isMentioned;

  /// The message in its newest copy, when the gateway has told in this session
  /// that it was sent and mentions the user.
  MessageResponseSchema? toldMention(String messageId) {
    final _News? news = _news[messageId];
    return news?.toldMentioned ?? false ? news!.copy : null;
  }

  /// [page] with every message of the channel that the gateway has told of and
  /// that belongs there. The server can have put the page together before they
  /// came, and the list that waits for it has no place for them until then
  /// (tyne-chat/tyne#1429).
  ///
  /// The page goes on to the message that it was asked from, [before] or
  /// [after], or to the channel's end on a side that it [reachesStart] or
  /// [reachesEnd] of.
  List<Message> withTold(
    List<Message> page, {
    required String channelId,
    String? currentUserId,
    String? before,
    String? after,
    bool reachesStart = false,
    bool reachesEnd = false,
  }) {
    if (page.isEmpty && !reachesStart && !reachesEnd) {
      return page;
    }
    final String? from = after ?? (reachesStart ? null : page.first.id);
    final String? to = before ?? (reachesEnd ? null : page.last.id);
    final Set<String> ids = <String>{for (final Message m in page) m.id};
    final List<Message> told = <Message>[
      for (final _News news in _news.values)
        if (news.isToldIn(channelId) &&
            !isGone(news.copy.id) &&
            !ids.contains(news.copy.id) &&
            (from == null || compareSnowflakeIds(news.copy.id, from) > 0) &&
            (to == null || compareSnowflakeIds(news.copy.id, to) < 0))
          Message.fromSdk(
            news.copy,
            currentUserId: currentUserId,
          ).copyWith(isMentioned: news.toldMentioned),
    ];
    return told.isEmpty ? page : mergeMessagesSorted(page, told);
  }

  /// Whether the gateway has told of a message in the channel that is newer than
  /// [messageId].
  bool hasToldAfter(String channelId, String messageId) => _news.values.any(
    (_News news) =>
        news.isToldIn(channelId) &&
        !isGone(news.copy.id) &&
        compareSnowflakeIds(news.copy.id, messageId) > 0,
  );

  /// The newest message of the channel that the gateway has told of and that is
  /// still there, or the newest [among] these. It may wait to be written to the
  /// database.
  String? lastTold(String channelId, {List<String>? among}) {
    String? last;
    for (final _News news in _news.values) {
      final String id = news.copy.id;
      if (news.isToldIn(channelId) &&
          (among?.contains(id) ?? !isGone(id)) &&
          (last == null || compareSnowflakeIds(id, last) > 0)) {
        last = id;
      }
    }
    return last;
  }

  void _remember(MessageResponseSchema copy, {required bool fromEvent}) {
    final bool? toldMentioned = _news.remove(copy.id)?.toldMentioned;
    _news[copy.id] = _News(copy, ++_clock, fromEvent: fromEvent)
      ..toldMentioned = toldMentioned;
    if (_news.length > _kRememberedMessages) {
      _news.remove(_news.keys.first);
    }
  }
}

const int _kRememberedMessages = 1000;

class _News {
  _News(this.copy, this.heardAt, {required this.fromEvent});

  final MessageResponseSchema copy;
  final int heardAt;
  final bool fromEvent;

  /// Whether its MESSAGE_CREATE mentions the user, once that has come.
  bool? toldMentioned;

  bool isToldIn(String channelId) =>
      toldMentioned != null && copy.channelId == channelId;

  bool overtakes(Message message, {required int? asked}) {
    final int? version = forkKnownVersion(copy.version);
    if (version == null) {
      return asked != null && heardAt > asked;
    }
    // A copy without a version was read from the database. An event of this
    // session is at least as new, as the database hears of it later; an answer
    // from before the session began need not be.
    final int? other = forkKnownVersion(message.version);
    return other == null ? fromEvent : other < version;
  }
}
