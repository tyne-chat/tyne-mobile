// Fork: tyne-chat/tyne#1412. A forum shows the first message of each post, and
// asks for them itself. The answer is a picture of the past, so it goes through
// the same rules as the other lists that do (`fork_answered_list.dart`).
@Tags(['slow'])
library;

import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' hide Message;
import 'package:fluxer_app/core/gateway/event_handler.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/features/channels/domain/channel.dart'
    show ChannelType;
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/providers/messages/realtime_events.dart';
import 'package:fluxer_app/features/chat/providers/messages/realtime_provider.dart';
import 'package:fluxer_app/features/forum/data/forum_repository.dart';
import 'package:fluxer_app/features/forum/providers/first_messages_provider.dart';
import 'package:fluxer_app/features/forum/providers/posts_provider.dart';
import 'package:fluxer_dart/gateway.dart';

import '../../fork_support/wait_until.dart';
import '../../helpers/chat_view_model_pagination_test_harness.dart';
import '../../helpers/fork_held_server.dart';
import '../../helpers/fork_late_answer_harness.dart';
import '../../helpers/fork_message_gap_harness.dart';

const String _forumId = '900';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final String post = gapHistoryId(500);
  final String other = gapHistoryId(501);

  late HeldScene held;

  setUp(() async {
    held = await HeldScene.create();
    held.scene.container.listen(
      forumFirstMessagesProvider(readAccountUserId(held.scene.container)),
      (_, _) {},
    );
  });

  ForumFirstMessages list() => held.scene.container.read(
    forumFirstMessagesProvider(
      readAccountUserId(held.scene.container),
    ).notifier,
  );

  Map<String, Message?> shown() => held.scene.container.read(
    forumFirstMessagesProvider(readAccountUserId(held.scene.container)),
  );

  String? text([String? id]) => shown()[id ?? post]?.content;

  /// The first message of a post has the post's id.
  Map<String, Object?> first(String content, {int version = 1, String? id}) =>
      <String, Object?>{
        ...lateAnswerRow(id ?? post, 'nonce', content: content),
        'channel_id': id ?? post,
        'version': version,
      };

  Future<HeldCall> asked([List<String>? ids]) async {
    final int before = held.server.posts.length;
    list().request(
      guildId: 'guild-1',
      forumId: _forumId,
      postIds: ids ?? <String>[post],
    );
    await waitUntil(
      () => held.server.posts.length > before,
      'the first messages to be asked for',
    );
    return held.server.posts.last;
  }

  Future<void> answer(HeldCall call, Map<String, Object?>? message) async {
    call.answer(<String, Object?>{
      'threads': <String, Object?>{
        post: <String, Object?>{'first_message': message},
      },
    });
    await paginationFlushAsync();
  }

  test('an edit that comes while the answer is on its way counts', () async {
    final HeldCall call = await asked();
    await lateAnswerGatewayUpdate(held.scene, first('new', version: 2));
    await answer(call, first('old'));

    expect(text(), 'new');
  });

  test('so does a deletion', () async {
    final HeldCall call = await asked();
    await lateAnswerGatewayDelete(held.scene, post, channelId: post);
    await answer(call, first('old'));

    expect(shown(), <String, Message?>{post: null});
  });

  test('news that is older than the answer changes nothing', () async {
    final HeldCall call = await asked();
    await answer(call, first('new', version: 2));
    await lateAnswerGatewayUpdate(held.scene, first('old'));

    expect(text(), 'new');
  });

  test('what a search brings is brought up to date as well', () async {
    await held.scene.db.channelDao.upsertChannel(
      ChannelsCompanion.insert(
        id: _forumId,
        guildId: 'guild-1',
        name: 'forum',
        type: Value(ChannelType.guildForum.wireValue),
      ),
    );
    held.scene.container.listen(forumPostsProvider(_forumId), (_, _) {});
    held.scene.container
        .read(forumPostsProvider(_forumId).notifier)
        .ensureLoaded();
    await waitUntil(
      () => held.server.postSearches.isNotEmpty,
      'the archived posts to be asked for',
    );
    await lateAnswerGatewayUpdate(held.scene, first('new', version: 2));
    await lateAnswerGatewayDelete(held.scene, other, channelId: other);
    held.server.postSearches.single.answer(<String, Object?>{
      'threads': <Object?>[],
      'members': <Object?>[],
      'first_messages': <Object?>[first('old'), first('gone', id: other)],
      'has_more': false,
      'total_results': 2,
    });
    await waitUntil(() => shown().isNotEmpty, 'the first messages');
    await paginationFlushAsync();

    expect(text(), 'new');
    expect(text(other), isNull);
  });

  test('so is the answer to a new post, whose embed can come first', () async {
    final Future<({String postId, Message? firstMessage})> made = held
        .scene
        .container
        .read(forumRepositoryProvider)
        .createPost(
          guildId: 'guild-1',
          forumId: _forumId,
          draft: const ForumPostDraft(name: 'A song', content: kLateAnswerLink),
        );
    await waitUntil(() => held.server.newPosts.isNotEmpty, 'the new post');
    await lateAnswerGatewayUpdate(held.scene, <String, Object?>{
      ...first(kLateAnswerLink, version: 2),
      'embeds': lateAnswerRow(post, 'nonce', withEmbed: true)['embeds'],
    });
    held.server.newPosts.single.answer(<String, Object?>{
      'id': post,
      'type': 11,
      'guild_id': 'guild-1',
      'parent_id': _forumId,
      'name': 'A song',
      'message': first(kLateAnswerLink),
    });

    expect((await made).firstMessage!.embeds, hasLength(1));
  });

  group('after a lost connection', () {
    test('the posts on screen are asked for once more', () async {
      await answer(await asked(), first('old'));
      held.beginSession();
      final HeldCall call = await asked();
      expect(text(), 'old', reason: 'until the answer comes');
      await answer(call, null);
      expect(shown(), <String, Message?>{post: null});

      list().request(
        guildId: 'guild-1',
        forumId: _forumId,
        postIds: <String>[post, other],
      );
      await waitUntil(() => held.server.posts.length == 3, 'the other post');
      expect(held.server.posts.last.body['thread_ids'], <String>[other]);
    });

    test('an answer from before it does not count', () async {
      final HeldCall before = await asked();
      held.beginSession();
      final HeldCall after = await asked();
      await answer(after, null);
      await answer(before, first('gone'));

      expect(shown(), <String, Message?>{post: null});
    });

    test('nor does it stand for the question that is still open', () async {
      final HeldCall before = await asked();
      held.beginSession();
      await answer(before, first('gone'));
      expect(shown(), isEmpty);

      await answer(await asked(), first('there', version: 2));
      expect(text(), 'there');
    });
  });

  // The card takes the message from the database when somebody reacts, and a
  // post that was opened before has a copy there from that time.
  test(
    'a reaction counts on from the answer, not from an earlier visit',
    () async {
      Future<void> store(List<Reaction> reactions) =>
          held.scene.db.messageDao.upsertMessage(
            MessagesCompanion.insert(
              id: post,
              channelId: post,
              authorId: 'me',
              content: 'from an earlier visit',
              timestamp: DateTime.utc(2026, 12, 27),
              reactionsJson: Value(jsonEncode(reactions)),
            ),
          );
      await store(const <Reaction>[Reaction(emoji: '👍', count: 1)]);
      await answer(await asked(), <String, Object?>{
        ...first('new', version: 2),
        'reactions': <Object?>[
          <String, Object?>{
            'emoji': <String, Object?>{'id': null, 'name': '👍'},
            'count': 5,
          },
        ],
      });
      expect(shown()[post]!.reactions.single.count, 5);

      await GatewayEventHandler(
        database: held.scene.db,
        currentUserId: 'me',
      ).handle(
        MessageReactionAddEvent(
          channelId: post,
          messageId: post,
          userId: 'other',
          emoji: const ReactionEmoji(name: '👍'),
        ),
      );
      held.scene.container
          .read(messageRealtimeBusProvider)
          .emit(MessageReactionsChanged(channelId: post, messageId: post));
      await paginationFlushAsync();

      expect(text(), 'new');
      expect(shown()[post]!.reactions.single.count, 6);
    },
  );

  test('a post that nobody has opened is not stored', () async {
    await answer(await asked(), first('new'));

    expect(await held.scene.db.messageDao.getMessage(post, post), isNull);
  });
}
