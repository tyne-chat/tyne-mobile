// Fork (tyne-chat/tyne#1412): what an answer with my mentions does to the feed,
// which is a table of message ids. It used to take the feed's place, but it is a
// picture of the past:
//  - A mention that the gateway has told of in this session stays, also when it
//    came before the question: the server files a mention some time after it has
//    announced the message.
//  - What has left the feed since the question does not come back, nor does a
//    message that is gone.
//  - Only the last request for the newest mentions counts, and an answer from
//    before a new session is asked for again.
// The model is fluxer_app/formal/tla/Lists.tla in tyne.
import 'package:drift/drift.dart';
import 'package:fluxer_app/core/database/daos/notification_dao.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart';
import 'package:fluxer_app/features/channels/data/read_state_utils.dart';
import 'package:fluxer_app/features/chat/data/fork_message_news.dart';
import 'package:fluxer_app/features/notifications/providers/mention_filters_provider.dart';
import 'package:fluxer_dart/export.dart';

/// When mentions were asked for: the moment by `forkNews.mark()`, how many
/// requests for the newest there were by then, and which mentions the feed had.
typedef ForkMentionsAsked = ({int moment, int refreshes, Set<String> had});

typedef ForkMentionsLoad = Future<bool> Function(ForkMentionsAsked asked);

/// It lives with the table (`NotificationDao.forkFeed`), as a new repository
/// can take over while a request of the last one is out.
class ForkMentionFeed {
  ForkMentionFeed(this._database);

  final FluxerDatabase _database;
  int _refreshes = 0;
  late Future<bool> _newest;

  NotificationDao get _dao => _database.notificationDao;
  ForkMessageNews get _news => _database.messageDao.forkNews;

  /// Asks for the newest mentions with [load], and tells whether there are more.
  /// When a later request has overtaken this one, it ends with that one.
  Future<bool> refresh(ForkMentionsLoad load) {
    final int refresh = ++_refreshes;
    return _newest = () async {
      while (true) {
        final ForkMentionsAsked asked = await _ask(refresh);
        final bool hasMore = await _answerTo(asked, load);
        if (refresh != _refreshes || !_news.beganSince(asked.moment)) {
          return hasMore;
        }
      }
    }();
  }

  /// Asks for a further page with [load], and tells whether there are more.
  Future<bool> more(ForkMentionsLoad load) async {
    final ForkMentionsAsked asked = await _ask(_refreshes);
    final bool hasMore = await _answerTo(asked, load);
    // A page from before this session is not on the feed: it is still to come,
    // unless the list has been asked for anew.
    return hasMore ||
        (asked.refreshes == _refreshes && _news.beganSince(asked.moment));
  }

  Future<ForkMentionsAsked> _ask(int refreshes) async => (
    moment: _news.mark(),
    refreshes: refreshes,
    had: <String>{
      for (final NotificationMentionFeedData row
          in await _dao.getMentionFeedOrdered())
        row.messageId,
    },
  );

  Future<bool> _answerTo(ForkMentionsAsked asked, ForkMentionsLoad load) async {
    try {
      final bool hasMore = await load(asked);
      return asked.refreshes == _refreshes ? hasMore : await _newest;
    } on Object {
      if (asked.refreshes == _refreshes) {
        rethrow;
      }
      return await _newest;
    }
  }

  /// Takes the answer to [refresh]: [answered], asked for with [filters].
  Future<void> replace(
    List<NotificationMentionFeedCompanion> answered,
    ForkMentionsAsked asked, {
    required MentionFilters filters,
    required bool hasMore,
  }) => _write(asked, (List<NotificationMentionFeedData> now) async {
    final Set<String> ids = _idsOf(answered);
    final String? oldest = hasMore ? answered.last.messageId.value : null;
    final List<NotificationMentionFeedCompanion> rows =
        <NotificationMentionFeedCompanion>[
          for (final NotificationMentionFeedData row in now)
            if (!ids.contains(row.messageId) &&
                _isTold(row.messageId, filters) &&
                compareSnowflakeIds(row.messageId, oldest) > 0)
              row.toCompanion(false),
          ..._stillThere(answered, now, asked),
        ]..sort(
          (a, b) => compareSnowflakeIds(b.messageId.value, a.messageId.value),
        );
    await _dao.replaceMentionFeed(_numbered(rows, from: 0));
  });

  /// Takes the answer to [more].
  Future<void> append(
    List<NotificationMentionFeedCompanion> answered,
    ForkMentionsAsked asked,
  ) => _write(asked, (List<NotificationMentionFeedData> now) async {
    await _dao.appendMentionRows(
      _numbered(
        _stillThere(answered, now, asked),
        from: now.isEmpty ? 0 : now.last.ordinal + 1,
      ),
    );
  });

  Future<void> _write(
    ForkMentionsAsked asked,
    Future<void> Function(List<NotificationMentionFeedData> now) write,
  ) => _database.transaction(() async {
    if (asked.refreshes == _refreshes && !_news.beganSince(asked.moment)) {
      await write(await _dao.getMentionFeedOrdered());
    }
  });

  bool _isTold(String messageId, MentionFilters filters) {
    final MessageResponseSchema? told = _news.toldMention(messageId);
    // Mentions in direct messages are not on the feed.
    return told != null &&
        filters.includes(
          inGuild: true,
          mentionsEveryone: told.mentionEveryone,
          mentionsRoles: told.mentionRoles.isNotEmpty,
        );
  }

  List<NotificationMentionFeedCompanion> _stillThere(
    List<NotificationMentionFeedCompanion> answered,
    List<NotificationMentionFeedData> now,
    ForkMentionsAsked asked,
  ) {
    final Set<String> left = asked.had.difference(<String>{
      for (final NotificationMentionFeedData row in now) row.messageId,
    });
    return <NotificationMentionFeedCompanion>[
      for (final NotificationMentionFeedCompanion row in answered)
        if (!left.contains(row.messageId.value) &&
            !_news.isGone(row.messageId.value))
          row,
    ];
  }
}

Set<String> _idsOf(List<NotificationMentionFeedCompanion> rows) => <String>{
  for (final NotificationMentionFeedCompanion row in rows) row.messageId.value,
};

List<NotificationMentionFeedCompanion> _numbered(
  List<NotificationMentionFeedCompanion> rows, {
  required int from,
}) => <NotificationMentionFeedCompanion>[
  for (int i = 0; i < rows.length; i++)
    rows[i].copyWith(ordinal: Value<int>(from + i)),
];
