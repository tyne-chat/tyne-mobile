import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/providers/core/realtime_sync.dart';
import 'package:fluxer_app/features/chat/providers/core/view_model_context.dart';
import 'package:fluxer_app/features/chat/providers/core/view_state.dart';
import 'package:fluxer_app/features/chat/utils/messages/message_page_sync.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

// Fork imports.
// ignore: directives_ordering
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/features/chat/data/fork_message_news.dart';
import 'package:fluxer_app/features/chat/providers/core/fork_delivered_edit.dart';
import 'package:fluxer_app/features/chat/providers/core/fork_own_edits.dart';
import 'package:fluxer_app/features/chat/providers/core/fork_pending_reaction_mutations.dart';

class LocalMutations {
  LocalMutations(this._ctx);

  final ViewModelContext _ctx;

  ChatViewState get state => _ctx.state;

  set state(ChatViewState value) => _ctx.state = value;

  Ref get ref => _ctx.ref;

  int _pageFetchOrdinal = 0;

  final Set<int> _outstandingFetchOrdinals = <int>{};

  final Map<String, List<LocalMutation>> localMutations =
      <String, List<LocalMutation>>{};

  // Fork: tracks in-flight/unretired reaction mutations alongside localMutations.
  final ForkPendingReactionMutations forkReactionMutations =
      ForkPendingReactionMutations();

  int get pendingLocalMutationCount => localMutations.values.fold<int>(
    0,
    (int sum, List<LocalMutation> ops) => sum + ops.length,
  );

  int beginPageFetch() {
    final int ordinal = ++_pageFetchOrdinal;
    _outstandingFetchOrdinals.add(ordinal);
    return ordinal;
  }

  void endPageFetch(int ordinal) {
    _outstandingFetchOrdinals.remove(ordinal);
    retireLocalMutations();
  }

  int recordLocalMutation(
    String messageId,
    LocalMutationKind kind, {
    String? attachmentId,
    String? description,
    String? content,
    DateTime? editedTimestamp,
  }) {
    // Fork: the server's text is kept while my edit covers it (tyne-chat/tyne#1410).
    if (kind == LocalMutationKind.editContent) {
      forkOwnEdits.begin(
        messageId,
        content: content,
        editedTimestamp: editedTimestamp,
      );
    }
    final int ordinal = ++_pageFetchOrdinal;
    localMutations
        .putIfAbsent(messageId, () => <LocalMutation>[])
        .add(
          LocalMutation(
            kind: kind,
            startOrdinal: ordinal,
            attachmentId: attachmentId,
            description: description,
            content: content,
            editedTimestamp: editedTimestamp,
          ),
        );
    return ordinal;
  }

  LocalMutation? _findLocalMutation(String messageId, int startOrdinal) {
    for (final LocalMutation op in localMutations[messageId] ?? const []) {
      if (op.startOrdinal == startOrdinal) {
        return op;
      }
    }
    return null;
  }

  void acknowledgeLocalMutation(String messageId, int startOrdinal) {
    _findLocalMutation(messageId, startOrdinal)?.ackOrdinal =
        ++_pageFetchOrdinal;
    retireLocalMutations();
  }

  void withdrawLocalMutation(String messageId, int startOrdinal) {
    final List<LocalMutation>? ops = localMutations[messageId];
    if (ops == null) {
      return;
    }
    ops.removeWhere((LocalMutation op) => op.startOrdinal == startOrdinal);
    if (ops.isEmpty) {
      localMutations.remove(messageId);
    }
  }

  void retireLocalMutations() {
    if (localMutations.isEmpty && forkReactionMutations.isEmpty) {
      return;
    }
    int? oldestOutstanding;
    for (final int ordinal in _outstandingFetchOrdinals) {
      if (oldestOutstanding == null || ordinal < oldestOutstanding) {
        oldestOutstanding = ordinal;
      }
    }
    for (final WindowSwapCommit commit in _ctx.realtime.swapCommits) {
      if (oldestOutstanding == null ||
          commit.fetchOrdinal < oldestOutstanding) {
        oldestOutstanding = commit.fetchOrdinal;
      }
    }
    final int? boundary = oldestOutstanding;
    localMutations.removeWhere((_, List<LocalMutation> ops) {
      ops.removeWhere((LocalMutation op) {
        if (op.ackOrdinal == _kUnacknowledgedOrdinal) {
          return false;
        }
        return boundary == null || boundary >= op.ackOrdinal;
      });
      return ops.isEmpty;
    });
    forkReactionMutations.retire(oldestOutstanding: boundary);
  }

  List<Message> _applyPendingLocalMutations(
    List<Message> messages,
    int fetchOrdinal,
  ) {
    if (localMutations.isEmpty) {
      return messages;
    }
    final List<Message> result = <Message>[];
    for (final Message message in messages) {
      final List<LocalMutation>? ops = localMutations[message.id];
      if (ops == null || ops.isEmpty) {
        result.add(message);
        continue;
      }
      Message current = message;
      var deleted = false;
      for (final LocalMutation op in ops) {
        if (fetchOrdinal >= op.ackOrdinal) {
          continue;
        }
        // Fork: a page as new as the edit's answer keeps its own text (tyne-chat/tyne#1411).
        if (op.forkAnswer case final Message answer) {
          if (!forkHasEditAnswer(current, answer)) {
            current = current.copyWith(
              content: answer.content,
              editedTimestamp: answer.editedTimestamp,
            );
          }
          continue;
        }
        if (forkOwnEdits.isPast(message.id, op)) {
          continue;
        }
        switch (op.kind) {
          case LocalMutationKind.deleteMessage:
            deleted = true;
          case LocalMutationKind.removeAttachment:
            current = current.copyWith(
              attachments: current.attachments
                  .where((Attachment a) => a.id != op.attachmentId)
                  .toList(),
            );
          case LocalMutationKind.setAttachmentAlt:
            current = current.copyWith(
              attachments: <Attachment>[
                for (final Attachment a in current.attachments)
                  if (a.id == op.attachmentId)
                    a.copyWithDescription(op.description)
                  else
                    a,
              ],
            );
          case LocalMutationKind.editContent:
            current = current.copyWith(
              content: op.content,
              editedTimestamp: op.editedTimestamp,
            );
        }
      }
      if (!deleted) {
        result.add(current);
      }
    }
    return result;
  }

  List<Message> finalizeLoadedMessages(
    String channelId,
    List<Message> messages,
    int fetchOrdinal,
  ) {
    return collapseDeliveredLocalSends(
      _ctx.outbox.mergeInFlightSends(
        channelId,
        forkReactionMutations.apply(
          _applyPendingLocalMutations(
            forkNewestCopies(_retainMessagesForChannel(channelId, messages)),
            fetchOrdinal,
          ),
          fetchOrdinal: fetchOrdinal,
        ),
      ),
    );
  }

  List<Message> _retainMessagesForChannel(
    String channelId,
    List<Message> messages,
  ) {
    if (!chatMessagesFromOtherChannel(
      channelId: channelId,
      messages: messages,
    )) {
      return messages;
    }
    return <Message>[
      for (final Message message in messages)
        if (message.channelId.isEmpty || message.channelId == channelId)
          message,
    ];
  }

  void reset() {
    localMutations.clear();
    forkReactionMutations.clear();
    forkOwnEdits.clear();
  }

  // Fork: the server's text under my unanswered edits (tyne-chat/tyne#1410).
  late final ForkOwnEdits forkOwnEdits = ForkOwnEdits(this);

  // Fork: loaded messages, each in the newest copy the server has told of, with my unanswered edits on
  // top, and without those that it has said to be gone (tyne-chat/tyne#1405, #1411, #1428).
  List<Message> forkNewestCopies(List<Message> messages) {
    final ForkMessageNews news = ref
        .read(fluxerDatabaseProvider)
        .messageDao
        .forkNews;
    final List<Message> there = news.withoutGone(messages);
    if (there.isEmpty && messages.isNotEmpty) {
      _ctx.sync.forkRefill.lostPage(messages.first.channelId);
    }
    return forkOwnEdits.show(news.catchUp(there));
  }

  // Fork: what to show of a message once the server has answered the edit begun at [startOrdinal], or
  // refused it (tyne-chat/tyne#1402, #1410).
  Message? forkSettleEdit(
    String messageId,
    int startOrdinal, {
    Message? answer,
  }) {
    _findLocalMutation(messageId, startOrdinal)?.forkAnswer = answer;
    return forkOwnEdits.settle(
      messageId,
      ordinal: startOrdinal,
      answer: answer,
    );
  }

  // Fork: the reaction tracker's ordinals come from the same counter as the
  // page fetches' (tyne-chat/tyne#940).
  int forkNextFetchOrdinal() => ++_pageFetchOrdinal;

  // Fork: whether this chat has dropped the message and the server may not have
  // deleted it yet (tyne-chat/tyne#1313).
  bool forkIsDeleting(String messageId) =>
      localMutations[messageId]?.any(
        (LocalMutation op) => op.kind == LocalMutationKind.deleteMessage,
      ) ??
      false;

  // Fork: exposes active/unretired reaction mutation count for unit tests.
  int get forkPendingReactionMutationCount => forkReactionMutations.count;

  Future<void> forkSyncOverlaidReactionsToDatabase(
    String channelId,
    List<Message> pageMessages,
    int fetchOrdinal,
  ) async {
    if (!ref.mounted || forkReactionMutations.isEmpty) {
      return;
    }
    await forkReactionMutations.syncOverlaidToDatabase(
      dao: ref.read(fluxerDatabaseProvider).messageDao,
      channelId: channelId,
      pageMessages: pageMessages,
      fetchOrdinal: fetchOrdinal,
    );
  }
}

const int _kUnacknowledgedOrdinal = 1 << 62;

enum LocalMutationKind {
  deleteMessage,
  removeAttachment,
  setAttachmentAlt,
  editContent,
}

class LocalMutation {
  LocalMutation({
    required this.kind,
    required this.startOrdinal,
    this.attachmentId,
    this.description,
    this.content,
    this.editedTimestamp,
  });

  final LocalMutationKind kind;
  final int startOrdinal;
  final String? attachmentId;
  final String? description;
  final String? content;
  final DateTime? editedTimestamp;

  int ackOrdinal = _kUnacknowledgedOrdinal;

  // Fork: a content edit's answer, which later pages are compared with (tyne-chat/tyne#1411).
  Message? forkAnswer;

  bool get forkUnanswered => ackOrdinal == _kUnacknowledgedOrdinal;
}
