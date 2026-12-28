// Fork (tyne-chat/tyne#1410, #1411): my edits that the server has not answered yet, and the text they
// cover.
//
// An edit shows at once. Upstream wrote it over the message in the list and kept what was there
// before, to put back if the server refused. But the server's text can change meanwhile (an edit from
// another device), and what was there before can be another of my own edits. So the server's text is
// kept on its own here, and my newest unanswered edit lies on top of it: news from the server changes
// the text underneath, and once the edit is answered or refused that text shows.
//
// Only the text and its edit time are covered. Everything else in the list (embeds, reactions, files)
// is the server's all along.
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/providers/core/fork_delivered_edit.dart';
import 'package:fluxer_app/features/chat/providers/core/local_mutations.dart';

class ForkOwnEdits {
  ForkOwnEdits(this._mutations);

  final LocalMutations _mutations;

  final Map<String, _CoveredText> _covered = <String, _CoveredText>{};

  /// Called as an edit is recorded, before it shows.
  void begin(String messageId, {String? content, DateTime? editedTimestamp}) {
    if (content == null || editedTimestamp == null) {
      return;
    }
    final Message? listed = _listed(messageId);
    final _CoveredText covered = _covered.putIfAbsent(
      messageId,
      _CoveredText.new,
    );
    if (listed != null) {
      covered.hear(listed);
    }
    covered.mine[editedTimestamp] = content;
  }

  /// [messages] with the server's news heard and my unanswered edits on top.
  List<Message> show(List<Message> messages) {
    if (_covered.isEmpty) {
      return messages;
    }
    List<Message>? next;
    for (int i = 0; i < messages.length; i++) {
      final Message message = messages[i];
      final _CoveredText? covered = _covered[message.id];
      if (covered == null) {
        continue;
      }
      covered.hear(message);
      final LocalMutation? mine = _unanswered(message.id, covered);
      final Message shown = mine == null
          ? covered.uncover(message)
          : _cover(message, mine);
      if (!identical(shown, message)) {
        (next ??= List<Message>.of(messages))[i] = shown;
      } else if (mine == null) {
        _forgetIfSettled(message.id);
      }
    }
    return next ?? messages;
  }

  /// The edit begun at [ordinal] was answered, or refused when [answer] is null. Returns what to show
  /// of the message now; null when it is neither listed nor in an answer. An edit that was not shown
  /// before its answer has no [ordinal].
  Message? settle(String messageId, {int? ordinal, Message? answer}) {
    final Message? listed = _listed(messageId);
    final _CoveredText? covered = _covered[messageId];
    if (covered == null) {
      return _newer(listed, answer);
    }
    if (listed != null) {
      covered.hear(listed);
    }
    if (ordinal != null && answer != null && ordinal > covered.answered) {
      covered.answered = ordinal;
    }
    final Message? server = _newer(
      listed == null ? null : covered.uncover(listed),
      answer,
    );
    if (server != null) {
      covered.hear(server);
    }
    final LocalMutation? mine = _unanswered(messageId, covered);
    if (mine != null) {
      return server == null ? null : _cover(server, mine);
    }
    // A list that is not on screen now can still show my edit: `show` puts the server's text back.
    if (listed != null) {
      _forgetIfSettled(messageId);
    }
    return server;
  }

  /// Whether [op] is an edit from before one that the server has answered. It
  /// does not show again, though it may still wait for its own answer.
  bool isPast(String messageId, LocalMutation op) =>
      op.kind == LocalMutationKind.editContent &&
      op.startOrdinal < (_covered[messageId]?.answered ?? 0);

  void clear() => _covered.clear();

  void _forgetIfSettled(String messageId) {
    final bool waiting =
        _mutations.localMutations[messageId]?.any(
          (LocalMutation op) =>
              op.kind == LocalMutationKind.editContent && op.forkUnanswered,
        ) ??
        false;
    if (!waiting) {
      _covered.remove(messageId);
    }
  }

  Message? _listed(String messageId) {
    for (final Message message in _mutations.state.messages) {
      if (message.id == messageId) {
        return message;
      }
    }
    return null;
  }

  /// The newest of my edits that the server has not answered. One made before an edit it has answered
  /// is not on top of that answer.
  LocalMutation? _unanswered(String messageId, _CoveredText covered) {
    LocalMutation? newest;
    for (final LocalMutation op
        in _mutations.localMutations[messageId] ?? const <LocalMutation>[]) {
      if (op.kind == LocalMutationKind.editContent &&
          op.forkUnanswered &&
          op.startOrdinal > covered.answered) {
        newest = op;
      }
    }
    return newest;
  }
}

Message? _newer(Message? listed, Message? answer) =>
    answer == null || (listed != null && forkHasEditAnswer(listed, answer))
    ? listed
    : answer;

Message _cover(Message message, LocalMutation mine) =>
    message.content == mine.content &&
        message.editedTimestamp == mine.editedTimestamp
    ? message
    : message.copyWith(
        content: mine.content,
        editedTimestamp: mine.editedTimestamp,
      );

/// What the server last said of an edited message's text, and the edits of mine that have covered it.
class _CoveredText {
  /// Null while only my own text has been seen.
  String? content;

  DateTime? editedTimestamp;

  /// My edits by the device's time, which tells them from a copy of the server's.
  final Map<DateTime, String> mine = <DateTime, String>{};

  /// The newest of my edits that has been answered.
  int answered = 0;

  void hear(Message message) {
    final String? own = mine[message.editedTimestamp];
    if (own == message.content) {
      return;
    }
    content = message.content;
    // News of a message that was never edited leaves the list's edit time, which is mine, in place.
    if (own == null) {
      editedTimestamp = message.editedTimestamp;
    }
  }

  /// [message] with the server's text in place of mine.
  Message uncover(Message message) {
    final String? server = content;
    if (server == null || !mine.containsKey(message.editedTimestamp)) {
      return message;
    }
    return message.copyWith(content: server, editedTimestamp: editedTimestamp);
  }
}
