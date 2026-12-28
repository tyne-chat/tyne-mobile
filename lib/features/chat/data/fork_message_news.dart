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
import 'package:fluxer_app/features/chat/domain/message.dart';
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

  final Set<String> _gone = <String>{};

  /// The server has said, when asked, that the message is gone. The lists hear of
  /// it over the realtime bus, but only after the answer they are waiting for.
  void hearGone(String messageId) => _gone.add(messageId);

  bool isGone(String messageId) => _gone.contains(messageId);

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

  void _remember(MessageResponseSchema copy, {required bool fromEvent}) {
    _news
      ..remove(copy.id)
      ..[copy.id] = _News(copy, ++_clock, fromEvent: fromEvent);
    if (_news.length > _kRememberedMessages) {
      _news.remove(_news.keys.first);
    }
  }
}

const int _kRememberedMessages = 1000;

class _News {
  const _News(this.copy, this.heardAt, {required this.fromEvent});

  final MessageResponseSchema copy;
  final int heardAt;
  final bool fromEvent;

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
