// Fork (tyne-chat/tyne#1412): the answer to a list of messages with requests of
// its own (pins, mentions, search) is a picture of the past. The gateway may
// have told of newer copies and of deletions since the list was asked for, and
// a new session may have missed some. The model is
// fluxer_app/formal/tla/Lists.tla in tyne.
import 'dart:convert';

import 'package:fluxer_app/core/database/daos/message_dao.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart'
    show MessagesCompanion;
import 'package:fluxer_app/features/chat/data/fork_message_news.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_dart/export.dart';

/// The rules, for a repository that gets such an answer:
///  1. [ForkMessageNews.mark] before the request;
///  2. [ForkMessageNews.hearPage] with the answer, so that an older event which
///     comes after it does not count as news;
///  3. [forkStoreAnswered], and [forkCaughtUpEntries] for a list with copies of
///     its own.
extension ForkAnsweredList on MessageDao {
  /// The [answered] messages in the newest copies heard of, without those that
  /// are gone. [asked] is the moment of the request, by `forkNews.mark()`.
  List<Message> forkCaughtUp(List<Message> answered, {required int asked}) =>
      forkNews.catchUp(forkNews.withoutGone(answered), asked: asked);

  /// The same for a list whose [entries] say more than their message.
  List<T> forkCaughtUpEntries<T>(
    List<T> entries, {
    required int asked,
    required Message Function(T entry) messageOf,
    required T Function(T entry, Message message) withMessage,
  }) => <T>[
    for (final T entry in entries)
      for (final Message message in forkCaughtUp(<Message>[
        messageOf(entry),
      ], asked: asked))
        withMessage(entry, message),
  ];

  /// Stores the [answered] messages like that. An answer from before this
  /// session stays out: it may have a message that was deleted while the phone
  /// was away, and nothing would take it out again. With [onlyStored] messages
  /// that are stored are brought up to date, and none are added.
  Future<void> forkStoreAnswered(
    List<Message> answered, {
    required int asked,
    MessagesCompanion Function(Message message)? toCompanion,
    bool onlyStored = false,
  }) => transaction(() async {
    // Caught up only once it is this write's turn: news that comes later is
    // written later.
    final List<Message> messages = forkCaughtUp(answered, asked: asked);
    MessageKey keyOf(Message message) =>
        (channelId: message.channelId, id: message.id);
    final Set<MessageKey>? stored = onlyStored
        ? (await getTranslationSnapshots(
            messages.map(keyOf).toList(),
          )).keys.toSet()
        : null;
    await forkUpsertMessagesIfAllowed(<MessagesCompanion>[
      for (final Message message in messages)
        if (stored?.contains(keyOf(message)) ?? true)
          toCompanion?.call(message) ?? message.toCompanion(),
    ], canPersist: () => !forkNews.beganSince(asked));
  });
}

/// A pinned message as [ForkMessageNews] takes it. The type of its own that it
/// has in the SDK lacks the reactions and the message that it replies to, which
/// nobody asks a remembered copy for.
MessageResponseSchema forkPinnedCopy(ChannelPinResponseMessage pinned) =>
    MessageResponseSchema.fromJson(
      jsonDecode(jsonEncode(pinned.toJson())) as Map<String, Object?>,
    );
