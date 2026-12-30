import 'dart:convert';
import 'dart:math';

import 'package:cross_file/cross_file.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:fluxer_app/core/api/dio_error_message.dart';
import 'package:fluxer_app/core/api/retry_interceptor.dart';
import 'package:fluxer_app/core/database/daos/message_dao.dart' show MessageKey;
import 'package:fluxer_app/core/database/fluxer_database.dart' as db;
import 'package:fluxer_app/core/gateway/message_mention_context_cache.dart';
import 'package:fluxer_app/core/talker.dart';
import 'package:fluxer_app/core/utils/message_mention_resolver.dart';
import 'package:fluxer_app/features/channels/data/read_state_repository.dart';
import 'package:fluxer_app/features/channels/data/read_state_utils.dart';
import 'package:fluxer_app/features/chat/domain/api_attachment_metadata.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/domain/message_attachment_update.dart';
import 'package:fluxer_app/features/chat/domain/message_poll.dart';
import 'package:fluxer_app/features/chat/domain/message_translation.dart';
import 'package:fluxer_app/features/chat/utils/messages/message_page_sync.dart';
import 'package:fluxer_app/features/dm/domain/channel_types.dart';
import 'package:fluxer_app/shared/utils/guild_user_display.dart';
import 'package:fluxer_app/shared/utils/sdk_converters.dart';
import 'package:fluxer_app/shared/utils/snowflake_time.dart';
import 'package:fluxer_dart/export.dart';
import 'package:fluxer_dart/rest.dart';

// Fork imports.
// ignore: directives_ordering // Fork: keep fork imports below upstream imports.
import 'package:fluxer_app/core/api/fork_session_request_guard.dart';
import 'package:fluxer_app/features/chat/data/fork_overtaken_send.dart';
import 'package:fluxer_app/features/chat/utils/messages/fork_send_match.dart';
import 'package:fluxer_app/features/profile/data/known_personas.dart';

const int kDmPreviewPreloadBatchSize = 100;

const Duration _kSendLookupClockSkew = Duration(minutes: 2);

bool sendMaybeCreated(Object error) =>
    error is DioException &&
    ((error.response?.statusCode ?? 0) >= 500 || requestMayHaveLanded(error));

class MessageListLoadResult {
  const MessageListLoadResult({
    required this.messages,
    this.embeddedReplyParents = const [],
  });

  final List<Message> messages;
  final List<Message> embeddedReplyParents;
}

Map<String, dynamic> buildMessageCreateBody({
  required String content,
  String? replyToId,
  bool replyMention = true,
  String? clientNonce,
  List<String> stickerIds = const [],
  String? favoriteItemId,
  List<ApiAttachmentMetadata>? attachments,
  int? messageFlags,
  bool tts = false,
  PollCreateRequest? poll,
  Map<String, dynamic>? personaData,
}) {
  final body = <String, dynamic>{};
  if (content.isNotEmpty) {
    body['content'] = content;
  }
  // Fork: the request names the persona by id. The rest of personaData is
  // what the pending message is drawn with, and stays on the device.
  final Object? personaId = personaData?['id'];
  if (personaId != null) {
    body['persona_id'] = personaId;
  }
  if (replyToId != null) {
    body['message_reference'] = <String, dynamic>{'message_id': replyToId};
    body['allowed_mentions'] = <String, dynamic>{'replied_user': replyMention};
  }
  if (stickerIds.isNotEmpty) {
    body['sticker_ids'] = stickerIds;
  }
  if (favoriteItemId != null) {
    body['favorite_item_id'] = favoriteItemId;
  }
  if (messageFlags != null && messageFlags != 0) {
    body['flags'] = messageFlags;
  }
  if (tts) {
    body['tts'] = true;
  }
  if (poll != null) {
    body['poll'] = jsonDecode(jsonEncode(poll));
  }
  if (attachments != null && attachments.isNotEmpty) {
    body['attachments'] = attachments
        .map((ApiAttachmentMetadata e) => e.toJson())
        .toList();
  }
  if (clientNonce != null && clientNonce.isNotEmpty) {
    body['nonce'] = clientNonce;
  }
  return body;
}

Map<String, dynamic> buildForwardMessageBody({
  required String sourceChannelId,
  required String sourceMessageId,
  String? sourceGuildId,
  List<String>? attachmentIds,
  List<int>? embedIndices,
  String? clientNonce,
  int? messageFlags,
  String? personaId,
}) {
  final reference = <String, dynamic>{
    'type': 1,
    'channel_id': sourceChannelId,
    'message_id': sourceMessageId,
  };
  if (sourceGuildId != null && sourceGuildId.isNotEmpty) {
    reference['guild_id'] = sourceGuildId;
  }
  if (attachmentIds != null && attachmentIds.isNotEmpty) {
    reference['attachment_ids'] = attachmentIds;
  }
  if (embedIndices != null && embedIndices.isNotEmpty) {
    reference['embed_indices'] = embedIndices;
  }
  final body = <String, dynamic>{'message_reference': reference};
  // Fork: a forward goes out as a persona like any other message.
  if (personaId != null) {
    body['persona_id'] = personaId;
  }
  if (messageFlags != null && messageFlags != 0) {
    body['flags'] = messageFlags;
  }
  if (clientNonce != null && clientNonce.isNotEmpty) {
    body['nonce'] = clientNonce;
  }
  return body;
}

class MessageRepository {
  final FluxerClient _client;
  final Dio _dio;
  final db.FluxerDatabase _db;
  final int? _forkExpectedSessionEpoch;
  final String? _currentUserId;
  final MessageMentionContextCache? _mentionContextCache;
  final String? Function()? _gatewaySessionId;
  // Fork: asks about sends that a new session has overtaken (tyne-chat/tyne#1413).
  final ForkOvertakenSends? _forkOvertakenSends;
  late final FluxerWorkerApi _workerApi = FluxerWorkerApi(_dio);
  final Map<String, Future<MessageListLoadResult>> _inFlightPages =
      <String, Future<MessageListLoadResult>>{};

  MessageRepository(
    this._client,
    this._dio,
    this._db,
    this._currentUserId, {
    int? forkExpectedSessionEpoch,
    this._forkOvertakenSends,
    this._mentionContextCache,
    this._gatewaySessionId,
    // Fork: keeps public named constructor parameter while storing a private field (tyne-chat/tyne#955).
    // ignore: prefer_initializing_formals
  }) : _forkExpectedSessionEpoch = forkExpectedSessionEpoch;

  Future<List<Message>> getCachedMessages(
    String channelId, {
    int limit = 30,
  }) async {
    final rows = await _db.messageDao.getMessages(channelId, limit: limit);
    return await Message.fromRowsAsync(rows);
  }

  Future<List<Message>> getCachedMessagesBefore(
    String channelId,
    String beforeId, {
    int limit = 30,
  }) async {
    final rows = await _db.messageDao.getMessages(
      channelId,
      limit: limit,
      beforeId: beforeId,
    );
    return await Message.fromRowsAsync(rows);
  }

  Future<List<Message>> getCachedMessagesAfter(
    String channelId,
    String afterId, {
    int limit = 30,
  }) async {
    final rows = await _db.messageDao.getMessagesAfter(
      channelId,
      afterId,
      limit: limit,
    );
    return await Message.fromRowsAsync(rows);
  }

  Future<List<Message>> getMessages({
    required String channelId,
    int limit = 30,
    String? before,
    String? after,
    String? around,
  }) async {
    final page = await loadMessagePage(
      channelId: channelId,
      limit: limit,
      before: before,
      after: after,
      around: around,
    );
    return page.messages;
  }

  Future<MessageListLoadResult> loadMessagePage({
    required String channelId,
    int limit = 30,
    String? before,
    String? after,
    String? around,
    bool fresh = false,
  }) {
    if (fresh) {
      return _fetchMessagePage(
        channelId: channelId,
        limit: limit,
        before: before,
        after: after,
        around: around,
      );
    }
    final String key =
        '$channelId|${before ?? ''}|${after ?? ''}|${around ?? ''}|$limit';
    // Fork: a page on its way may be older than what the one who asks now has seen already.
    _forkShareOnlyWhatIsNew(channelId, key);
    final Future<MessageListLoadResult>? existing = _inFlightPages[key];
    if (existing != null) {
      return existing;
    }
    final Future<MessageListLoadResult> future =
        _fetchMessagePage(
          channelId: channelId,
          limit: limit,
          before: before,
          after: after,
          around: around,
        ).whenComplete(() {
          _inFlightPages.removeWhere((k, _) => k == key);
        });
    _inFlightPages[key] = future;
    _forkAskedAt[future] = _db.messageDao.forkNews.mark();
    return future;
  }

  Future<MessageListLoadResult> _fetchMessagePage({
    required String channelId,
    int limit = 30,
    String? before,
    String? after,
    String? around,
  }) async {
    final bool isLatestPage = before == null && after == null && around == null;
    final Stopwatch pageStopwatch = Stopwatch()..start();
    final List<String> pageMarks = <String>[];
    void mark(String name) {
      pageMarks.add('$name@${pageStopwatch.elapsedMilliseconds}');
    }

    // Tail read before the fetch keeps rows that arrive in flight: https://feedback.fluxer.com/p/1863
    final String? localTailBeforeFetch = isLatestPage
        ? await _db.messageDao.newestServerMessageId(channelId)
        : null;
    // Fork: what the page is later held to (tyne-chat/tyne#1405).
    final int forkAsked = _db.messageDao.forkNews.mark();

    try {
      final List<MessageResponseSchema> data = await _workerApi.listMessages(
        channelId: channelId,
        limit: limit.toString(),
        before: before,
        after: after,
        around: around,
        withSaved: true,
      );
      mark('http');
      await _db.savedMessageDao.applySavedStates(<String, bool>{
        for (final MessageResponseSchema sdk in data)
          if (sdk.saved case final bool saved) sdk.id: saved,
      });

      final List<Message> embeddedReplyParents = <Message>[];
      for (final sdk in data) {
        final referenced = sdk.referencedMessage;
        if (referenced != null) {
          embeddedReplyParents.add(
            Message.fromReferencedSdk(
              referenced,
              currentUserId: _currentUserId,
            ),
          );
        }
      }

      final mentionCtx =
          await _mentionContextCache?.contextFor(
            currentUserId: _currentUserId,
            channelId: channelId,
          ) ??
          await buildMessageMentionContext(
            _db,
            currentUserId: _currentUserId,
            channelId: channelId,
          );
      mark('ctx');
      final List<Message> messages = data
          .map(
            (sdk) =>
                Message.fromSdk(sdk, currentUserId: _currentUserId).copyWith(
                  isMentioned: messageMentionsUser(
                    mentionCtx,
                    authorId: sdk.author.id,
                    mentionedUserIds: sdk.mentions.map((u) => u.id).toList(),
                    mentionEveryone: sdk.mentionEveryone,
                    mentionRoleIds: sdk.mentionRoles,
                  ),
                ),
          )
          .toList()
          .reversed
          .toList();
      _db.messageDao.forkNews.hearPage(data);
      // Fork: an event that came while the page was on its way is newer (tyne-chat/tyne#1405).
      List<Message> forkCatchUp(List<Message> page) =>
          _forkCatchUpPage(page, asked: forkAsked, mentionCtx: mentionCtx);

      // Fork: a page from before this session is shown until the chat has checked it, which follows every
      // READY, but not stored: it knows less than what is stored since then (tyne-chat/tyne#1430).
      if (_db.messageDao.forkNews.beganSince(forkAsked)) {
        return MessageListLoadResult(
          messages: forkCatchUp(messages),
          embeddedReplyParents: forkCatchUp(embeddedReplyParents),
        );
      }

      final Map<String, db.UsersCompanion> pageUsersById =
          <String, db.UsersCompanion>{};
      for (final sdk in data) {
        if (sdk.webhookId == null) {
          pageUsersById[sdk.author.id] = userFromPartialSdk(sdk.author);
        }
        for (final mention in sdk.mentions) {
          pageUsersById[mention.id] = userFromPartialSdk(mention);
        }
        for (final UserPartialResponse user
            in sdk.users ?? const <UserPartialResponse>[]) {
          pageUsersById[user.id] = userFromPartialSdk(user);
        }
      }
      final bool emptyLatestConfirmed =
          isLatestPage &&
          messages.isEmpty &&
          localTailBeforeFetch != null &&
          await _serverConfirmsMessageGone(channelId, localTailBeforeFetch);
      late final List<Message> persisted;
      await _db.transaction(() async {
        if (pageUsersById.isNotEmpty) {
          await upsertUsersCompanions(_db, pageUsersById.values);
        }
        await upsertKnownPersonasFromSdk(_db, data);
        mark('users');
        persisted = await _upsertKeepingTranslations(forkCatchUp(messages));
        // Fork: the gateway may have told of more since the server put the page together, which is no
        // proof against that (tyne-chat/tyne#1429).
        final List<Message> forkThere = _db.messageDao.forkNews.withTold(
          persisted,
          channelId: channelId,
          before: before,
          after: after,
          reachesStart: data.length < limit && (isLatestPage || before != null),
          reachesEnd: isLatestPage,
        );
        await _pruneStaleMessagesForNetworkPage(
          channelId,
          forkThere,
          isLatestPage: isLatestPage,
          localTailBeforeFetch: localTailBeforeFetch,
          emptyLatestConfirmed: emptyLatestConfirmed,
        );
        await _forkPruneToCursor(channelId, forkThere, cursor: before ?? after);
        await _recordPageSegment(
          channelId,
          persisted,
          before: before,
          after: after,
        );
        mark('persist');

        if (persisted.isNotEmpty) {
          final last = persisted.last;
          await _db.dmChannelDao.updateLastMessage(
            channelId,
            last.id,
            last.content,
            last.authorId,
            last.timestamp,
          );
        }
        mark('tail');
      });
      _forkSawPage(
        channelId,
        persisted,
        asked: forkAsked,
        before: before,
        after: after,
        reachesEnd: isLatestPage,
      );

      if (persisted.any((m) => m.isMentioned)) {
        final ReadStateRepository readStates = ReadStateRepository(
          _client,
          _db,
        );
        await readStates.recomputeMentionsAfterBackfill(
          channelId: channelId,
          currentUserId: _currentUserId,
          allowDecrease: await readStates.cacheCoversAckToTail(channelId),
        );
        mark('mentions');
      }
      debugPrint(
        '[MessageRepo] page ch=$channelId n=${persisted.length} '
        '[${pageMarks.join(' ')}]',
      );

      return MessageListLoadResult(
        messages: forkCatchUp(persisted),
        embeddedReplyParents: forkCatchUp(embeddedReplyParents),
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 200) {
        talker.warning(
          '[MessageRepo] SDK parse failed, '
          'using fallback: ${e.error}',
        );
        final messages = await _getMessagesFallback(
          channelId: channelId,
          limit: limit,
          before: before,
          after: after,
          around: around,
        );
        // Fork: this page was not held to the news (tyne-chat/tyne#1430).
        _db.messageDao.forkHistory.forgetChannel(channelId);
        return MessageListLoadResult(
          messages: _db.messageDao.forkNews.catchUp(messages, asked: forkAsked),
        );
      }
      rethrow;
    }
  }

  Future<Message> fetchMessage({
    required String channelId,
    required String messageId,
  }) async {
    final int forkAsked = _db.messageDao.forkNews.mark();
    try {
      final sdk = await _client.channels.getMessage(
        channelId: channelId,
        messageId: messageId,
      );
      // Fork: a new session has begun meanwhile, and the message may be gone since (tyne-chat/tyne#1446).
      if (_db.messageDao.forkNews.beganSince(forkAsked)) {
        return await fetchMessage(channelId: channelId, messageId: messageId);
      }
      // Fork: an event may have told of a newer copy meanwhile (tyne-chat/tyne#1405).
      if (await _forkNewerThanAnswer(channelId, sdk) case final Message newer) {
        return newer;
      }
      if (sdk.webhookId == null) {
        await _db.userDao.upsertUserIfChanged(userFromPartialSdk(sdk.author));
      }
      await upsertMentionUsersFromSdk(_db, sdk.mentions);
      await upsertSupplementalUsersFromSdk(_db, sdk.users);
      await upsertKnownPersonasFromSdk(_db, [sdk]);
      final message = Message.fromSdk(sdk, currentUserId: _currentUserId)
          .copyWith(
            isMentioned: await resolveMessageMentionsUser(
              _db,
              currentUserId: _currentUserId,
              channelId: channelId,
              authorId: sdk.author.id,
              mentionedUserIds: sdk.mentions.map((u) => u.id).toList(),
              mentionEveryone: sdk.mentionEveryone,
              mentionRoleIds: sdk.mentionRoles,
            ),
          );
      return await _upsertKeepingTranslation(message, forkAsked: forkAsked);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        rethrow;
      }
      throw Exception(
        e.error?.toString() ?? e.message ?? 'Failed to fetch message',
      );
    }
  }

  Future<void> preloadMissingDmPreviews() async {
    final List<db.DmChannel> rows = await _db.dmChannelDao.getDmChannels();
    final Map<String, db.Message> cached = await _db.messageDao
        .getLastMessageForChannels(<String>[
          for (final db.DmChannel row in rows) row.id,
        ]);
    final List<String> missing = <String>[
      for (final db.DmChannel row in rows)
        if (!isDmPersonalNotesType(row.type) &&
            row.lastMessageId != null &&
            cached[row.id]?.id != row.lastMessageId)
          row.id,
    ];
    for (
      int start = 0;
      start < missing.length;
      start += kDmPreviewPreloadBatchSize
    ) {
      final List<String> batch = missing.sublist(
        start,
        min(start + kDmPreviewPreloadBatchSize, missing.length),
      );
      final Response<Map<String, dynamic>> response = await _dio
          .post<Map<String, dynamic>>(
            '/users/@me/preload-messages',
            data: <String, Object>{'channels': batch},
          );
      await _persistPreloadedMessages(<MessageResponseSchema>[
        for (final Object? value
            in (response.data ?? const <String, dynamic>{}).values)
          if (value is Map<String, dynamic>)
            MessageResponseSchema.fromJson(value),
      ]);
    }
  }

  Future<void> _persistPreloadedMessages(
    List<MessageResponseSchema> data,
  ) async {
    if (data.isEmpty) {
      return;
    }
    // Fork: the previews are held to the newest copies too (tyne-chat/tyne#1405).
    data.forEach(_db.messageDao.forkNews.hearAnswer);
    final Map<String, db.UsersCompanion> usersById =
        <String, db.UsersCompanion>{};
    final List<Message> messages = <Message>[];
    for (final MessageResponseSchema sdk in data) {
      if (sdk.webhookId == null) {
        usersById[sdk.author.id] = userFromPartialSdk(sdk.author);
      }
      for (final UserPartialResponse mention in sdk.mentions) {
        usersById[mention.id] = userFromPartialSdk(mention);
      }
      final MessageMentionContext mentionCtx =
          await _mentionContextCache?.contextFor(
            currentUserId: _currentUserId,
            channelId: sdk.channelId,
          ) ??
          await buildMessageMentionContext(
            _db,
            currentUserId: _currentUserId,
            channelId: sdk.channelId,
          );
      messages.add(
        Message.fromSdk(sdk, currentUserId: _currentUserId).copyWith(
          isMentioned: messageMentionsUser(
            mentionCtx,
            authorId: sdk.author.id,
            mentionedUserIds: sdk.mentions.map((u) => u.id).toList(),
            mentionEveryone: sdk.mentionEveryone,
            mentionRoleIds: sdk.mentionRoles,
          ),
        ),
      );
    }
    await _db.transaction(() async {
      await upsertUsersCompanions(_db, usersById.values);
      for (final Message message in await _upsertKeepingTranslations(
        _db.messageDao.forkNews.catchUp(messages),
      )) {
        await _db.dmChannelDao.updateLastMessage(
          message.channelId,
          message.id,
          message.content,
          message.authorId,
          message.timestamp,
        );
      }
    });
  }

  Future<List<Message>> _getMessagesFallback({
    required String channelId,
    int limit = 30,
    String? before,
    String? after,
    String? around,
  }) async {
    final bool isLatestPage = before == null && after == null && around == null;
    final String? localTailBeforeFetch = isLatestPage
        ? await _db.messageDao.newestServerMessageId(channelId)
        : null;
    final queryParams = <String, dynamic>{
      'limit': limit,
      'before': ?before,
      'after': ?after,
      'around': ?around,
    };
    final response = await _dio.get<List<dynamic>>(
      '/channels/$channelId/messages',
      queryParameters: queryParams,
    );
    final data = response.data;
    if (data == null) {
      return [];
    }

    final messages = <Message>[];
    final mentionCtx = await buildMessageMentionContext(
      _db,
      currentUserId: _currentUserId,
      channelId: channelId,
    );
    for (final json in data.reversed) {
      try {
        final map = json as Map<String, dynamic>;
        final author = map['author'] as Map<String, dynamic>;
        messages.add(
          Message(
            id: map['id'] as String,
            channelId: map['channel_id'] as String,
            authorId: author['id'] as String,
            authorName: resolveMessageAuthorNameFromJson(author),
            authorAvatar: author['avatar'] as String?,
            authorAvatarColor: author['avatar_color'] as int?,
            authorIsBot: (author['bot'] as bool?) ?? false,
            authorIsSystem: (author['system'] as bool?) ?? false,
            webhookId: map['webhook_id'] as String?,
            content: (map['content'] as String?) ?? '',
            timestamp: DateTime.parse(map['timestamp'] as String),
            editedTimestamp: map['edited_timestamp'] != null
                ? DateTime.tryParse(map['edited_timestamp'] as String)
                : null,
            embeds:
                (map['embeds'] as List<dynamic>?)
                    ?.map((e) => Embed.fromJson(e as Map<String, dynamic>))
                    .toList() ??
                const [],
            attachments:
                (map['attachments'] as List<dynamic>?)
                    ?.map((e) => Attachment.fromJson(e as Map<String, dynamic>))
                    .toList() ??
                const [],
            stickers:
                (map['stickers'] as List<dynamic>?)
                    ?.map(
                      (e) => MessageSticker.fromJson(e as Map<String, dynamic>),
                    )
                    .toList() ??
                const [],
            replyToId:
                (map['message_reference']
                        as Map<String, dynamic>?)?['message_id']
                    as String?,
            messageReference: map['message_reference'] != null
                ? MessageReference.fromJson(
                    map['message_reference'] as Map<String, dynamic>,
                  )
                : null,
            messageSnapshots:
                (map['message_snapshots'] as List<dynamic>?)
                    ?.map(
                      (e) =>
                          MessageSnapshot.fromJson(e as Map<String, dynamic>),
                    )
                    .toList() ??
                const [],
            isPinned: (map['pinned'] as bool?) ?? false,
            isMentioned: messageMentionsUser(
              mentionCtx,
              authorId: author['id'] as String,
              mentionedUserIds: _mentionedUserIdsFromJson(map),
              mentionEveryone: (map['mention_everyone'] as bool?) ?? false,
              mentionRoleIds:
                  (map['mention_roles'] as List<dynamic>?)
                      ?.map((e) => e.toString())
                      .toList() ??
                  const [],
            ),
            mentionedUserIds: _mentionedUserIdsFromJson(map),
            supplementalUserIds: _supplementalUserIdsFromJson(map),
            type: (map['type'] as int?) ?? 0,
            flags: (map['flags'] as int?) ?? 0,
            version: map['version'] as int?,
          ),
        );

        final String? webhookId = map['webhook_id'] as String?;
        if (webhookId == null) {
          final authorId = author['id'] as String;
          await _db.userDao.upsertUserIfChanged(
            db.UsersCompanion.insert(
              id: authorId,
              username: (author['username'] as String?) ?? '',
              memberSince: Value(dateTimeFromUserSnowflakeOrNull(authorId)),
            ),
          );
          await upsertMentionUsersFromJson(
            _db,
            map['mentions'] as List<dynamic>?,
          );
          await upsertMentionUsersFromJson(_db, map['users'] as List<dynamic>?);
          await upsertKnownPersonasFromJson(_db, map);
        }
      } on Object catch (e) {
        talker.warning('[MessageRepo] Skipping message: $e');
      }
    }

    final bool parsedWholePage = messages.length == data.length;
    if (messages.isNotEmpty) {
      final List<Message> persisted = await _upsertKeepingTranslations(
        messages,
      );
      if (parsedWholePage) {
        await _pruneStaleMessagesForNetworkPage(
          channelId,
          persisted,
          isLatestPage: isLatestPage,
          localTailBeforeFetch: localTailBeforeFetch,
        );
        await _recordPageSegment(
          channelId,
          persisted,
          before: before,
          after: after,
        );
      }

      final last = persisted.last;
      await _db.dmChannelDao.updateLastMessage(
        channelId,
        last.id,
        last.content,
        last.authorId,
        last.timestamp,
      );
      if (persisted.any((m) => m.isMentioned)) {
        final ReadStateRepository readStates = ReadStateRepository(
          _client,
          _db,
        );
        await readStates.recomputeMentionsAfterBackfill(
          channelId: channelId,
          currentUserId: _currentUserId,
          allowDecrease: await readStates.cacheCoversAckToTail(channelId),
        );
      }
      return persisted;
    }

    if (isLatestPage &&
        data.isEmpty &&
        localTailBeforeFetch != null &&
        await _serverConfirmsMessageGone(channelId, localTailBeforeFetch)) {
      await _pruneStaleMessagesForNetworkPage(
        channelId,
        messages,
        isLatestPage: true,
        localTailBeforeFetch: localTailBeforeFetch,
        emptyLatestConfirmed: true,
      );
    }
    return messages;
  }

  Future<bool> _serverConfirmsMessageGone(
    String channelId,
    String messageId,
  ) async {
    try {
      await _client.channels.getMessage(
        channelId: channelId,
        messageId: messageId,
      );
      return false;
    } on DioException catch (e) {
      return e.response?.statusCode == 404;
    } on Object {
      return false;
    }
  }

  Future<void> _recordPageSegment(
    String channelId,
    List<Message> page, {
    String? before,
    String? after,
  }) async {
    if (page.isEmpty) {
      return;
    }
    int? oldest = int.tryParse(page.first.id);
    int? newest = int.tryParse(page.last.id);
    if (oldest == null || newest == null) {
      return;
    }
    final int? beforeCursor = int.tryParse(before ?? '');
    if (beforeCursor != null && beforeCursor > newest) {
      newest = beforeCursor;
    }
    final int? afterCursor = int.tryParse(after ?? '');
    if (afterCursor != null && afterCursor < oldest) {
      oldest = afterCursor;
    }
    await _db.messageSegmentDao.addRange(channelId, oldest, newest);
  }

  Future<Set<String>> _composerDraftReplyMessageIds(String channelId) async {
    final String? replyId = (await _db.composerDraftDao.getDraft(
      channelId,
    ))?.replyToMessageId;
    if (replyId == null || replyId.isEmpty) {
      return const <String>{};
    }
    return <String>{replyId};
  }

  Future<void> _pruneStaleMessagesForNetworkPage(
    String channelId,
    List<Message> networkPage, {
    required bool isLatestPage,
    String? localTailBeforeFetch,
    bool emptyLatestConfirmed = false,
  }) async {
    if (networkPage.isEmpty) {
      if (isLatestPage &&
          emptyLatestConfirmed &&
          localTailBeforeFetch != null) {
        final Set<String> preserveMessageIds =
            await _composerDraftReplyMessageIds(channelId);
        await _db.messageDao.deleteSentMessagesForChannel(
          channelId,
          upToId: localTailBeforeFetch,
          preserveMessageIds: preserveMessageIds,
        );
      }
      return;
    }
    final String oldestId = networkPage.first.id;
    final String newestId = networkPage.last.id;
    final List<String> localIds = await _db.messageDao
        .getMessageIdsInSnowflakeRange(channelId, oldestId, newestId);
    final List<String> staleIds = networkPageStaleLocalIds(
      localMessageIds: localIds,
      networkPage: networkPage,
    );
    await _db.messageDao.deleteMessages(channelId, staleIds);
    if (isLatestPage &&
        localTailBeforeFetch != null &&
        compareSnowflakeIds(localTailBeforeFetch, newestId) > 0) {
      await _db.messageDao.deleteServerMessagesBetween(
        channelId,
        afterId: newestId,
        upToId: localTailBeforeFetch,
      );
    }
  }

  List<String> _mentionedUserIdsFromJson(Map<String, dynamic> map) {
    final mentions = map['mentions'] as List<dynamic>?;
    if (mentions == null) {
      return const [];
    }
    return [
      for (final mention in mentions)
        if (mention is Map<String, dynamic> && mention['id'] != null)
          mention['id'].toString(),
    ];
  }

  List<String> _supplementalUserIdsFromJson(Map<String, dynamic> map) {
    final users = map['users'] as List<dynamic>?;
    if (users == null) {
      return const [];
    }
    return [
      for (final user in users)
        if (user is Map<String, dynamic> && user['id'] != null)
          user['id'].toString(),
    ];
  }

  Future<void> addReaction({
    required String channelId,
    required String messageId,
    required String emoji,
    String? personaId,
  }) async {
    await _client.channels.addReaction(
      channelId: channelId,
      messageId: messageId,
      emoji: emoji,
      sessionId: _gatewaySessionId?.call(),
      body: personaId != null
          ? AddReactionBodySchema({'persona_id': personaId})
          : null,
    );
  }

  Future<void> removeReaction({
    required String channelId,
    required String messageId,
    required String emoji,
    String? personaId,
  }) async {
    await _client.channels.removeOwnReaction(
      channelId: channelId,
      messageId: messageId,
      emoji: emoji,
      sessionId: _gatewaySessionId?.call(),
      personaId: personaId ?? '0',
    );
  }

  Future<void> setPollVotes({
    required String channelId,
    required String messageId,
    required List<int> answerIds,
  }) async {
    await _client.channels.setPollVotes(
      channelId: channelId,
      messageId: messageId,
      body: PollVoteRequest(answerIds: answerIds),
      sessionId: _gatewaySessionId?.call(),
    );
  }

  Future<Message> endPoll({
    required String channelId,
    required String messageId,
  }) async {
    final MessageResponseSchema schema = await _client.channels.endPoll(
      channelId: channelId,
      messageId: messageId,
    );
    return Message.fromSdk(schema, currentUserId: _currentUserId);
  }

  Future<void> removeAllReactionsForEmoji({
    required String channelId,
    required String messageId,
    required String emoji,
  }) async {
    await _client.channels.removeAllReactionsForEmoji(
      channelId: channelId,
      messageId: messageId,
      emoji: emoji,
    );
  }

  Future<void> removeAllReactions({
    required String channelId,
    required String messageId,
  }) async {
    await _client.channels.removeAllReactions(
      channelId: channelId,
      messageId: messageId,
    );
  }

  Future<Message> sendMessage({
    required String channelId,
    required String content,
    String? replyToId,
    bool replyMention = true,
    String? clientNonce,
    List<String> stickerIds = const [],
    String? favoriteItemId,
    List<ApiAttachmentMetadata>? attachmentMetadata,
    List<XFile>? attachmentFiles,
    int? messageFlags,
    bool tts = false,
    PollCreateRequest? poll,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    Map<String, dynamic>? personaData,
  }) async {
    try {
      final Map<String, dynamic> body = buildMessageCreateBody(
        content: content,
        replyToId: replyToId,
        replyMention: replyMention,
        clientNonce: clientNonce,
        stickerIds: stickerIds,
        favoriteItemId: favoriteItemId,
        attachments: attachmentMetadata,
        messageFlags: messageFlags,
        tts: tts,
        poll: poll,
        personaData: personaData,
      );

      if (attachmentFiles != null && attachmentFiles.isNotEmpty) {
        final FormData formData = FormData();
        formData.fields.add(MapEntry('payload_json', jsonEncode(body)));
        for (var i = 0; i < attachmentFiles.length; i++) {
          final XFile x = attachmentFiles[i];
          formData.files.add(
            MapEntry(
              'files[$i]',
              await MultipartFile.fromFile(x.path, filename: x.name),
            ),
          );
        }
        final int forkAsked = _db.messageDao.forkNews.mark();
        final Response<Map<String, dynamic>> response = await _dio
            .post<Map<String, dynamic>>(
              '/channels/$channelId/messages',
              data: formData,
              cancelToken: cancelToken,
              onSendProgress: onSendProgress,
              options: Options(
                contentType: 'multipart/form-data',
                sendTimeout: const Duration(minutes: 30),
                receiveTimeout: const Duration(minutes: 5),
                extra: <String, Object>{
                  if (_currentUserId != null)
                    kForkExpectedSessionUserIdKey: _currentUserId,
                  if (_forkExpectedSessionEpoch != null)
                    kForkExpectedSessionEpochKey: _forkExpectedSessionEpoch,
                  kNoRetryKey: true,
                },
              ),
            );
        final Map<String, dynamic>? data = response.data;
        if (data == null) {
          throw Exception('Empty response from sendMessage');
        }
        final MessageResponseSchema schema = MessageResponseSchema.fromJson(
          data,
        );
        if (!forkCanPersistExpectedSessionResponse()) {
          return Message.fromSdk(schema, currentUserId: _currentUserId);
        }
        // Fork: a copy the gateway stored first is kept (tyne-chat/tyne#1284).
        return await _forkPersistCreatedMessage(
          channelId,
          schema,
          asked: forkAsked,
        );
      }

      final Message sent = await _postMessage(
        channelId,
        body,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
      );
      return sent;
    } on DioException {
      rethrow;
    }
  }

  Future<String?> findUnseenOwnSend({
    required String channelId,
    required String clientNonce,
    required String content,
    required List<String> attachmentFilenames,
    bool forkTakeStoredCopy = false,
  }) async {
    final int? sentAtMs = snowflakeTimestampMsOrNull(clientNonce);
    final String? authorId = _currentUserId;
    if (sentAtMs == null || authorId == null) {
      return null;
    }
    final List<MessageResponseSchema> page = await _workerApi.listMessages(
      channelId: channelId,
      after: snowflakeFromDateTime(
        DateTime.fromMillisecondsSinceEpoch(
          sentAtMs - _kSendLookupClockSkew.inMilliseconds,
        ),
      ),
      limit: '100',
    );
    final List<MessageResponseSchema> ordered = [...page]
      ..sort(
        (MessageResponseSchema a, MessageResponseSchema b) =>
            BigInt.parse(a.id).compareTo(BigInt.parse(b.id)),
      );
    final List<String> expectedNames = [...attachmentFilenames]..sort();
    for (final MessageResponseSchema message in ordered) {
      if (message.author.id != authorId) {
        continue;
      }
      if (message.nonce != null) {
        if (message.nonce == clientNonce) {
          return message.id;
        }
        continue;
      }
      final List<String> names = [
        for (final MessageAttachmentResponse a
            in message.attachments ?? const <MessageAttachmentResponse>[])
          a.filename,
      ]..sort();
      if (message.content.trim() != content.trim() ||
          // Fork: the server changes file names, so upstream missed "my cat.png" (tyne-chat/tyne#1260).
          !forkSameFiles(names, expectedNames)) {
        continue;
      }
      // Fork: a list may have stored this send's message before the lookup (tyne-chat/tyne#1260).
      if (forkTakeStoredCopy &&
          await _forkStoredCopyIsSend(
            channelId: channelId,
            messageId: message.id,
            clientNonce: clientNonce,
            hasFiles: expectedNames.isNotEmpty,
          )) {
        return message.id;
      }
      if (await _db.messageDao.getMessage(channelId, message.id) != null) {
        continue;
      }
      return message.id;
    }
    return null;
  }

  Future<Message> _postMessage(
    String channelId,
    Map<String, dynamic> body, {
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
  }) async {
    final int forkAsked = _db.messageDao.forkNews.mark();
    final Response<Map<String, dynamic>> response = await _dio
        .post<Map<String, dynamic>>(
          '/channels/$channelId/messages',
          data: body,
          cancelToken: cancelToken,
          onSendProgress: onSendProgress,
          options: Options(
            sendTimeout: const Duration(minutes: 5),
            receiveTimeout: const Duration(minutes: 2),
            extra: <String, Object>{
              if (_currentUserId != null)
                kForkExpectedSessionUserIdKey: _currentUserId,
              if (_forkExpectedSessionEpoch != null)
                kForkExpectedSessionEpochKey: _forkExpectedSessionEpoch,
            },
          ),
        );
    final Map<String, dynamic>? data = response.data;
    if (data == null) {
      throw Exception('Empty response from sendMessage');
    }
    final MessageResponseSchema schema = MessageResponseSchema.fromJson(data);
    if (!forkCanPersistExpectedSessionResponse()) {
      return Message.fromSdk(schema, currentUserId: _currentUserId);
    }
    // Fork: a copy the gateway stored first is kept (tyne-chat/tyne#1284).
    return await _forkPersistCreatedMessage(
      channelId,
      schema,
      asked: forkAsked,
    );
  }

  // Fork: [forkAsked] when the answer may add the message: it is stored only in the session that it was
  // asked in. Without, it is about a message that the app has, and changes it if it is still stored
  // (tyne-chat/tyne#1446).
  Future<Message> _persistSdkMessage({
    required String channelId,
    required MessageResponseSchema schema,
    int? forkAsked,
  }) async {
    // Fork: an event may have told of a newer copy already (tyne-chat/tyne#1402).
    if (await _forkNewerThanAnswer(channelId, schema)
        case final Message newer) {
      return newer;
    }
    final Message base = Message.fromSdk(schema, currentUserId: _currentUserId);
    final mentionCtx = await buildMessageMentionContext(
      _db,
      currentUserId: _currentUserId,
      channelId: channelId,
    );
    if (!forkCanPersistExpectedSessionResponse()) {
      return base;
    }
    final Message message = base.copyWith(
      isMentioned: messageMentionsUser(
        mentionCtx,
        authorId: base.authorId,
        mentionedUserIds: base.mentionedUserIds,
        mentionEveryone: schema.mentionEveryone,
        mentionRoleIds: schema.mentionRoles,
      ),
    );
    return await _upsertKeepingTranslation(
      message,
      forkAsked: forkAsked,
      forkOnlyStored: forkAsked == null,
    );
  }

  Future<Message> sendForward({
    required String channelId,
    required String sourceChannelId,
    required String sourceMessageId,
    required String clientNonce,
    String? sourceGuildId,
    List<String>? attachmentIds,
    List<int>? embedIndices,
    int? messageFlags,
    String? personaId,
  }) {
    return _postMessage(
      channelId,
      buildForwardMessageBody(
        sourceChannelId: sourceChannelId,
        sourceMessageId: sourceMessageId,
        sourceGuildId: sourceGuildId,
        attachmentIds: attachmentIds,
        embedIndices: embedIndices,
        clientNonce: clientNonce,
        messageFlags: messageFlags,
        personaId: personaId,
      ),
    );
  }

  Future<Message> editMessage({
    required String channelId,
    required String messageId,
    required String content,
    Map<String, dynamic>? personaData,
    bool updatePersona = false,
  }) async {
    try {
      if (updatePersona) {
        final Response<Map<String, dynamic>> response = await _dio
            .patch<Map<String, dynamic>>(
              '/channels/$channelId/messages/$messageId',
              data: <String, dynamic>{
                'content': content,
                'persona_id': personaData?['id'],
              },
            );
        final Map<String, dynamic>? data = response.data;
        if (data == null) {
          throw Exception('Empty response from editMessage');
        }
        final MessageResponseSchema schema = MessageResponseSchema.fromJson(
          data,
        );
        if (!forkCanPersistExpectedSessionResponse()) {
          return Message.fromSdk(schema, currentUserId: _currentUserId);
        }
        // Fork: the gateway's stored copy of this edit is kept (tyne-chat/tyne#1286).
        return await _forkPersistEditedMessage(channelId, schema);
      }
      final MessageResponseSchema schema = await _client.channels.editMessage(
        channelId: channelId,
        messageId: messageId,
        content: content,
      );
      // Fork: the gateway's stored copy of this edit is kept (tyne-chat/tyne#1286).
      return await _forkPersistEditedMessage(channelId, schema);
    } on DioException {
      rethrow;
    }
  }

  Future<Message> crosspostMessage({
    required String channelId,
    required String messageId,
  }) async {
    final MessageResponseSchema schema = await _client.channels
        .crosspostMessage(channelId: channelId, messageId: messageId);
    return await _persistSdkMessage(channelId: channelId, schema: schema);
  }

  Future<CrosspostSourceResponse> getCrosspostSource({
    required String channelId,
    required String messageId,
  }) {
    return _client.channels.getMessageCrosspostSource(
      channelId: channelId,
      messageId: messageId,
    );
  }

  Future<void> deleteAttachment({
    required String channelId,
    required String messageId,
    required String attachmentId,
  }) async {
    try {
      await _client.channels.deleteMessageAttachment(
        channelId: channelId,
        messageId: messageId,
        attachmentId: attachmentId,
      );
    } on DioException catch (e) {
      throw Exception(userFacingErrorMessage(e, 'Failed to delete attachment'));
    }
  }

  // Sent as JSON since the multipart parser drops a bare attachments field: https://feedback.fluxer.com/p/2012
  Future<Message> editMessageAttachments({
    required String channelId,
    required String messageId,
    required List<MessageAttachmentUpdate> attachmentUpdates,
  }) async {
    try {
      final List<Map<String, dynamic>> attachments = attachmentUpdates
          .map((MessageAttachmentUpdate update) => update.toJson())
          .toList();
      final Response<Map<String, dynamic>> response = await _dio
          .patch<Map<String, dynamic>>(
            '/channels/$channelId/messages/$messageId',
            data: <String, dynamic>{'attachments': attachments},
          );
      final Map<String, dynamic>? data = response.data;
      if (data == null) {
        throw Exception('Empty response from editMessageAttachments');
      }
      final MessageResponseSchema schema = MessageResponseSchema.fromJson(data);
      return await _persistSdkMessage(channelId: channelId, schema: schema);
    } on DioException catch (e) {
      throw Exception(userFacingErrorMessage(e, 'Failed to edit attachments'));
    }
  }

  // Fork: adds files to a message (tyne-chat/tyne#293). The server drops every attachment an edit
  // leaves out, so the ones the message keeps are named first. Files already in storage are only
  // named; otherwise they go with the request, as a send falls back to.
  Future<Message> editMessageWithFiles({
    required String channelId,
    required String messageId,
    required String content,
    required List<String> keptAttachmentIds,
    required List<ApiAttachmentMetadata> attachmentMetadata,
    List<XFile>? attachmentFiles,
    Map<String, dynamic>? personaData,
    bool updatePersona = false,
    CancelToken? cancelToken,
  }) async {
    final String path = '/channels/$channelId/messages/$messageId';
    final Map<String, dynamic> body = <String, dynamic>{
      'content': content,
      if (updatePersona) 'persona_id': personaData?['id'],
      'attachments': <Map<String, dynamic>>[
        for (final String id in keptAttachmentIds)
          MessageAttachmentUpdate(id: id).toJson(),
        for (final ApiAttachmentMetadata attachment in attachmentMetadata)
          attachment.toJson(),
      ],
    };
    final Response<Map<String, dynamic>> response;
    if (attachmentFiles == null || attachmentFiles.isEmpty) {
      response = await _dio.patch<Map<String, dynamic>>(
        path,
        data: body,
        options: Options(extra: <String, Object>{kNoRetryKey: true}),
      );
    } else {
      final FormData formData = FormData();
      formData.fields.add(MapEntry('payload_json', jsonEncode(body)));
      for (var i = 0; i < attachmentFiles.length; i++) {
        final XFile x = attachmentFiles[i];
        formData.files.add(
          MapEntry(
            'files[$i]',
            await MultipartFile.fromFile(x.path, filename: x.name),
          ),
        );
      }
      response = await _dio.patch<Map<String, dynamic>>(
        path,
        data: formData,
        cancelToken: cancelToken,
        options: Options(
          contentType: 'multipart/form-data',
          sendTimeout: const Duration(minutes: 30),
          receiveTimeout: const Duration(minutes: 5),
          extra: <String, Object>{kNoRetryKey: true},
        ),
      );
    }
    final Map<String, dynamic>? data = response.data;
    if (data == null) {
      throw Exception('Empty response from editMessageWithFiles');
    }
    final MessageResponseSchema schema = MessageResponseSchema.fromJson(data);
    // The gateway's stored copy of this edit is kept (tyne-chat/tyne#1286).
    return await _forkPersistEditedMessage(channelId, schema);
  }

  Future<Message> editMessagePersona({
    required String channelId,
    required String messageId,
    required Map<String, dynamic>? personaData,
  }) async {
    try {
      final Response<Map<String, dynamic>> response = await _dio
          .patch<Map<String, dynamic>>(
            '/channels/$channelId/messages/$messageId',
            data: <String, dynamic>{'persona_id': personaData?['id']},
          );
      final Map<String, dynamic>? data = response.data;
      if (data == null) {
        throw Exception('Empty response from editMessagePersona');
      }
      final MessageResponseSchema schema = MessageResponseSchema.fromJson(data);
      return await _persistSdkMessage(channelId: channelId, schema: schema);
    } on DioException catch (e) {
      // i18n-ignore: only logged; changeMessagePersona shows personaChangeMessageFailed.
      throw Exception(userFacingErrorMessage(e, 'Failed to change persona'));
    }
  }

  Future<Message> setMessageFlags({
    required String channelId,
    required String messageId,
    required int flags,
  }) async {
    try {
      final MessageResponseSchema schema = await _client.channels.editMessage(
        channelId: channelId,
        messageId: messageId,
        flags: flags,
      );
      return await _persistSdkMessage(channelId: channelId, schema: schema);
    } on DioException catch (e) {
      throw Exception(
        e.response?.statusMessage ?? 'Failed to update message flags',
      );
    }
  }

  Future<int> purgePersonalNotesMessages(String channelId) async {
    try {
      final response = await _client.channels.purgePersonalNotesMessages(
        channelId: channelId,
      );
      await _db.messageDao.deleteMessagesForChannel(channelId);
      return response.deletedCount;
    } on DioException catch (e) {
      throw Exception(
        e.response?.statusMessage ?? 'Failed to purge personal notes',
      );
    }
  }

  Future<void> deleteMessage({
    required String channelId,
    required String messageId,
  }) async {
    try {
      await _client.channels.deleteMessage(
        channelId: channelId,
        messageId: messageId,
      );
      await _db.messageDao.deleteMessages(channelId, [messageId]);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        await _db.messageDao.deleteMessages(channelId, [messageId]);
        return;
      }
      throw Exception(e.response?.statusMessage ?? 'Failed to delete message');
    }
  }

  Future<Message> _withStoredPollResults(Message message) async {
    if (!(message.poll?.needsStoredResults ?? false)) {
      return message;
    }
    final MessagePoll? stored = await _db.messageDao.getPoll(
      message.channelId,
      message.id,
    );
    return stored == null ? message : message.copyWith(poll: stored);
  }

  Future<List<Message>> _upsertKeepingTranslations(
    List<Message> messages, {
    int? forkAsked,
    bool forkOnlyStored = false,
  }) async {
    if (messages.isEmpty || !forkCanPersistExpectedSessionResponse()) {
      return messages;
    }
    final Map<MessageKey, MessageTranslationSnapshot> snapshots = await _db
        .messageDao
        .getTranslationSnapshots(<MessageKey>[
          for (final Message message in messages)
            (channelId: message.channelId, id: message.id),
        ]);
    if (!forkCanPersistExpectedSessionResponse()) {
      return messages;
    }
    // Fork: the write reads what is stored itself. A send id stored since [snapshots] was read
    // would be lost otherwise (tyne-chat/tyne#1377).
    final bool persisted = await _db.messageDao.forkUpsertMessagesIfAllowed(
      messages.map((Message message) => message.toCompanion()).toList(),
      canPersist: () =>
          forkCanPersistExpectedSessionResponse() &&
          !_forkOvertakenAnswer(messages) &&
          (forkAsked == null || !_db.messageDao.forkNews.beganSince(forkAsked)),
      onlyStored: forkOnlyStored,
    );
    if (!persisted) {
      return messages;
    }
    return <Message>[
      // Fork: a list leaves out which send a message was (tyne-chat/tyne#1260).
      for (final Message message in await _forkWithStoredNonces(messages))
        (await _withStoredPollResults(message)).withStoredTranslation(
          snapshots[(channelId: message.channelId, id: message.id)],
        ),
    ];
  }

  Future<Message> _upsertKeepingTranslation(
    Message message, {
    int? forkAsked,
    bool forkOnlyStored = false,
  }) async {
    final List<Message> persisted = await _upsertKeepingTranslations(
      <Message>[message],
      forkAsked: forkAsked,
      forkOnlyStored: forkOnlyStored,
    );
    // Fork: an event may have come while the answer was stored (tyne-chat/tyne#1402).
    return _db.messageDao.forkNews.catchUp(persisted).first;
  }

  // Fork (tyne-chat/tyne#1402): whether [messages] is one message, an answer, that an event has
  // overtaken: then the database has the event's copy, or is about to. A page is stored whole, and
  // caught up with the events first.
  bool _forkOvertakenAnswer(List<Message> messages) =>
      messages.length == 1 &&
      !identical(_db.messageDao.forkNews.catchUp(messages), messages);

  // Fork (tyne-chat/tyne#1402): the newest copy of the message, when the server's [answer] is older
  // than one already known; else null, and the answer is the newest. The older answer is not stored.
  Future<Message?> _forkNewerThanAnswer(
    String channelId,
    MessageResponseSchema answer,
  ) async {
    if (_db.messageDao.forkNews.hearAnswer(answer)) {
      return null;
    }
    final db.Message? stored = await _db.messageDao.getMessage(
      channelId,
      answer.id,
    );
    final Message known = stored == null
        ? Message.fromSdk(answer, currentUserId: _currentUserId)
        : await _withStoredPollResults(Message.fromRow(stored));
    return _db.messageDao.forkNews.newest(known);
  }

  // Fork (tyne-chat/tyne#1405): a page's messages, brought up to date with the events that came since
  // it was [asked] for.
  List<Message> _forkCatchUpPage(
    List<Message> page, {
    required int asked,
    required MessageMentionContext mentionCtx,
  }) => _db.messageDao.forkNews.catchUp(
    page,
    asked: asked,
    isMentioned: (MessageResponseSchema copy) => messageMentionsUser(
      mentionCtx,
      authorId: copy.author.id,
      mentionedUserIds: copy.mentions
          .map((UserPartialResponse user) => user.id)
          .toList(),
      mentionEveryone: copy.mentionEveryone,
      mentionRoleIds: copy.mentionRoles,
    ),
  );

  // Fork (tyne-chat/tyne#1430): a page also says that there is nothing between it and the message it was
  // asked from, and the notes about the stored history say so too (`_recordPageSegment`). What the
  // database has there was deleted while the phone was away.
  Future<void> _forkPruneToCursor(
    String channelId,
    List<Message> page, {
    required String? cursor,
  }) async {
    if (cursor == null || page.isEmpty) {
      return;
    }
    final bool isAbove = compareSnowflakeIds(page.last.id, cursor) < 0;
    final String edge = isAbove ? page.last.id : page.first.id;
    final List<String> stored = await _db.messageDao
        .getMessageIdsInSnowflakeRange(
          channelId,
          isAbove ? edge : cursor,
          isAbove ? cursor : edge,
        );
    await _db.messageDao.deleteMessages(channelId, <String>[
      for (final String id in stored)
        if (id != edge && id != cursor) id,
    ]);
  }

  final Expando<int> _forkAskedAt = Expando<int>();

  // Fork: a page that was asked for in an earlier session (tyne-chat/tyne#1430), or before news of the
  // channel came (tyne-chat/tyne#1462), is not shared with who asks now: it can lack a message
  // that the list shows already, and would take it away.
  void _forkShareOnlyWhatIsNew(String channelId, String key) {
    final Future<MessageListLoadResult>? onItsWay = _inFlightPages[key];
    if (onItsWay != null &&
        _db.messageDao.forkNews.hasNewsSince(
          channelId,
          _forkAskedAt[onItsWay] ?? 0,
        )) {
      _inFlightPages.removeWhere((k, _) => k == key);
    }
  }

  // Fork (tyne-chat/tyne#1430): notes which stretch of the channel this [page] has shown whole. The
  // message that it was asked from is not on it, and may be gone.
  void _forkSawPage(
    String channelId,
    List<Message> page, {
    required int asked,
    required String? before,
    required String? after,
    required bool reachesEnd,
  }) {
    if (_db.messageDao.forkNews.beganSince(asked)) {
      return;
    }
    final int? cursorBefore = int.tryParse(before ?? '');
    final int? cursorAfter = int.tryParse(after ?? '');
    final int? oldest = int.tryParse(page.firstOrNull?.id ?? '');
    final int? newest = int.tryParse(page.lastOrNull?.id ?? '');
    if (oldest != null && newest != null) {
      _db.messageDao.forkHistory.sawStretch(
        channelId,
        cursorAfter == null ? oldest : cursorAfter + 1,
        cursorBefore == null ? newest : cursorBefore - 1,
      );
    }
    if (reachesEnd) {
      _db.messageDao.forkHistory.sawEnd(channelId, newest ?? 0);
    }
  }

  // Fork (tyne-chat/tyne#1284, `fork_delivered_send.dart`): the answer to a create is the message
  // as created. A copy the gateway has already stored is not older, unless the versions say so, and
  // is kept rather than overwritten. From a server that sends no versions, a gateway write that lands while the answer
  // is being stored can still be overwritten; the list keeps its copy, and the next fetch of the
  // channel puts the stored one right. A transaction around the check and the write would close
  // that gap, but it holds every other write back while the answer is stored
  // (voice_message_recording_controller_fork_test, F-244).
  Future<Message> _forkPersistCreatedMessage(
    String channelId,
    MessageResponseSchema schema, {
    required int asked,
  }) async {
    final bool isOvertaken = _db.messageDao.forkNews.beganSince(asked);
    if (await _forkOvertakenSend(channelId, schema, asked: asked)
        case final Message now) {
      return now;
    }
    // If the server does not say, the answer counts from here on.
    final int counts = isOvertaken ? _db.messageDao.forkNews.mark() : asked;
    if (!forkCanPersistExpectedSessionResponse()) {
      return Message.fromSdk(schema, currentUserId: _currentUserId);
    }
    final bool newest = _db.messageDao.forkNews.isNewer(schema);
    if (await _forkNewerThanAnswer(channelId, schema)
        case final Message newer) {
      return newer;
    }
    final db.Message? stored = newest
        ? null
        : await _db.messageDao.getMessage(channelId, schema.id);
    if (stored != null) {
      // With the version of the event that brought it, for the list to compare.
      return _db.messageDao.forkNews.catchUp(<Message>[
        await _withStoredPollResults(Message.fromRow(stored)),
      ]).single;
    }
    return await _persistSdkMessage(
      channelId: channelId,
      schema: schema,
      forkAsked: counts,
    );
  }

  // Fork (tyne-chat/tyne#1413, `fork_overtaken_send.dart`): the message of a send whose [answer] a new
  // session has overtaken, as the server has it now. If it is gone, the app hears of the deletion, and
  // the list drops the answer. Null when the answer counts: the usual case, or the server does not say.
  Future<Message?> _forkOvertakenSend(
    String channelId,
    MessageResponseSchema answer, {
    required int asked,
  }) async {
    final ForkOvertakenSends? overtaken = _forkOvertakenSends;
    int lookedAt = asked;
    MessageResponseSchema? now;
    try {
      // Again only if yet another session began while the server was asked.
      while (overtaken != null &&
          _db.messageDao.forkNews.beganSince(lookedAt) &&
          await overtaken.canReadHistory(channelId)) {
        lookedAt = _db.messageDao.forkNews.mark();
        final Response<Map<String, dynamic>> response = await _dio
            .get<Map<String, dynamic>>(
              '/channels/$channelId/messages/${answer.id}',
              options: Options(
                receiveTimeout: kForkOvertakenSendTimeout,
                extra: <String, Object>{
                  kForkExpectedSessionUserIdKey: ?_currentUserId,
                  kForkExpectedSessionEpochKey: ?_forkExpectedSessionEpoch,
                  kNoRetryKey: true,
                },
              ),
            );
        now = MessageResponseSchema.fromJson(<String, dynamic>{
          ...response.data!,
          'nonce': answer.nonce,
        });
      }
    } on Object catch (error) {
      if (error is DioException &&
          error.response?.statusCode == 404 &&
          forkCanPersistExpectedSessionResponse()) {
        await _forkHearSendGone(channelId, answer.id);
        return Message.fromSdk(answer, currentUserId: _currentUserId);
      }
      talker.warning('[MessageRepository] sent message not found out: $error');
      return null;
    }
    return now == null || !forkCanPersistExpectedSessionResponse()
        ? null
        : await _persistSdkMessage(
            channelId: channelId,
            schema: now,
            forkAsked: lookedAt,
          );
  }

  Future<void> _forkHearSendGone(String channelId, String messageId) async {
    await _db.messageDao.deleteMessages(channelId, <String>[messageId]);
    _db.messageDao.forkNews.hearGone(messageId);
    _forkOvertakenSends?.hearDeleted(channelId, messageId);
  }

  // Fork (tyne-chat/tyne#1446): the message of the send [local] whose answer was lost, which the channel
  // had a moment ago. If the server says that it is gone, the app hears of the deletion, and the list
  // drops [local].
  Future<Message> forkFetchFoundSend(Message local, String messageId) async {
    try {
      return await forkRememberSendNonce(
        await fetchMessage(channelId: local.channelId, messageId: messageId),
        local.clientNonce!,
      );
    } on DioException catch (error) {
      if (error.response?.statusCode != 404 ||
          !forkCanPersistExpectedSessionResponse()) {
        rethrow;
      }
      await _forkHearSendGone(local.channelId, messageId);
      return local.copyWith(id: messageId);
    }
  }

  // Fork (tyne-chat/tyne#1286, `fork_delivered_edit.dart`): the answer to a content edit is the
  // message as edited. The copy with the higher version is newer (tyne-chat/tyne#1402). If that does
  // not settle it, a copy of the same edit the gateway has already stored (the same content, edited
  // at the same time) is not older, and neither is one edited later, so it is kept rather than
  // overwritten, with the same gap as `_forkPersistCreatedMessage`. The database keeps edit times to the second, so they
  // are compared to the second, and the copy returned takes the answer's exact time back, which the
  // list compares to the millisecond, and its version, which the database does not keep.
  Future<Message> _forkPersistEditedMessage(
    String channelId,
    MessageResponseSchema schema,
  ) async {
    final bool newest = _db.messageDao.forkNews.isNewer(schema);
    if (await _forkNewerThanAnswer(channelId, schema)
        case final Message newer) {
      return newer;
    }
    final db.Message? stored = newest
        ? null
        : await _db.messageDao.getMessage(channelId, schema.id);
    final DateTime? editedAt = schema.editedTimestamp;
    final DateTime? storedEditedAt = stored?.editedTimestamp;
    if (stored != null && editedAt != null && storedEditedAt != null) {
      final int laterBy =
          storedEditedAt.millisecondsSinceEpoch ~/ 1000 -
          editedAt.millisecondsSinceEpoch ~/ 1000;
      if (laterBy > 0) {
        return await _withStoredPollResults(Message.fromRow(stored));
      }
      if (laterBy == 0 && stored.content == schema.content) {
        return await _withStoredPollResults(
          Message.fromRow(
            stored,
          ).copyWith(editedTimestamp: editedAt, version: schema.version),
        );
      }
    }
    return await _persistSdkMessage(channelId: channelId, schema: schema);
  }

  // Fork (tyne-chat/tyne#1260): whether the stored copy of a message without a nonce is the send
  // [clientNonce] whose answer was lost. Upstream took any stored message for one already shown in
  // its own right, so a picture that a list had brought in the meantime was reported as failed. A
  // copy stored with another send's nonce is that send's. One without a nonce came from a list; it
  // is taken only for a send with files, whose names the caller has compared, as the same words can
  // well come from another device.
  Future<bool> _forkStoredCopyIsSend({
    required String channelId,
    required String messageId,
    required String clientNonce,
    required bool hasFiles,
  }) async {
    final db.Message? stored = await _db.messageDao.getMessage(
      channelId,
      messageId,
    );
    if (stored == null) {
      return false;
    }
    final String? storedNonce = stored.clientNonce;
    return storedNonce == null ? hasFiles : storedNonce == clientNonce;
  }

  // Fork (tyne-chat/tyne#1260): records that [message], found in a list, is the send [clientNonce],
  // so that no other pending send is taken for it.
  Future<Message> forkRememberSendNonce(
    Message message,
    String clientNonce,
  ) async {
    final Message known = message.copyWith(clientNonce: clientNonce);
    await _db.messageDao.forkUpsertMessagesIfAllowed(
      <db.MessagesCompanion>[known.toCompanion()],
      canPersist: forkCanPersistExpectedSessionResponse,
      onlyStored: true,
    );
    return known;
  }

  // Fork (tyne-chat/tyne#1260): [messages] from a list, with the nonces the database has for this
  // account's own. Without them the message of one send passes for that of another with the same words.
  Future<List<Message>> _forkWithStoredNonces(List<Message> messages) async {
    final List<MessageKey> own = <MessageKey>[
      for (final Message message in messages)
        if (message.clientNonce == null && message.authorId == _currentUserId)
          (channelId: message.channelId, id: message.id),
    ];
    if (own.isEmpty) {
      return messages;
    }
    final Map<MessageKey, String> nonces = await _db.messageDao
        .forkClientNonces(own);
    return <Message>[
      for (final Message message in messages)
        switch (nonces[(channelId: message.channelId, id: message.id)]) {
          null => message,
          final String nonce => message.copyWith(clientNonce: nonce),
        },
    ];
  }
}
