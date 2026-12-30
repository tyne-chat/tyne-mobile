// Fork: tyne-chat/tyne#1412. An answer with my mentions is a picture of the
// past, and it took the place of the whole feed: a mention that had come
// meanwhile was gone, one that had been removed was back. The server also files
// a mention some time after it has announced the message, so an answer can lack
// one that came before the question. The model is
// fluxer_app/formal/tla/Lists.tla in tyne.
@Tags(['slow'])
library;

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/notifications/data/mention_feed_write_batcher.dart';
import 'package:fluxer_app/features/notifications/providers/mention_filters_provider.dart';
import 'package:fluxer_app/features/notifications/providers/notifications_providers.dart';

import '../../../fork_support/wait_until.dart';
import '../../../helpers/chat_view_model_pagination_test_harness.dart';
import '../../../helpers/fork_held_server.dart';
import '../../../helpers/fork_late_answer_harness.dart';
import '../../../helpers/fork_message_gap_harness.dart';

const int _pageSize = 50;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late HeldScene held;

  setUp(() async {
    held = await HeldScene.create();
    held.scene.container.listen(mentionFeedCoordinatorProvider, (_, _) {});
  });

  MentionFeedCoordinator feed() =>
      held.scene.container.read(mentionFeedCoordinatorProvider.notifier);

  MentionFeedUiState shown() =>
      held.scene.container.read(mentionFeedCoordinatorProvider);

  /// Mention number [index], the higher the newer.
  String id(int index) => gapHistoryId(1000 + index);

  Map<String, Object?> mention(
    int index, {
    int version = 1,
    bool everyone = false,
    bool withEmbed = false,
  }) => <String, Object?>{
    ...lateAnswerRow(id(index), 'nonce', withEmbed: withEmbed),
    ...<String, Object?>{
      for (final MapEntry<String, Object?>(:key, :value)
          in paginationMessageJson(
            id: id(index),
            channelId: kGapChannelId,
            authorId: 'other',
          ).entries)
        if (key == 'author') key: value,
    },
    'nonce': null,
    'version': version,
    'mention_everyone': everyone,
    'mentions': <Object?>[
      if (!everyone)
        <String, Object?>{
          'id': 'me',
          'username': 'user-me',
          'discriminator': '0001',
          'flags': 0,
        },
    ],
  };

  Future<List<int>> mentions() async {
    final Map<String, int> indexes = <String, int>{
      for (int i = 0; i < 200; i++) id(i): i,
    };
    return <int>[
      for (final row
          in await held.scene.db.notificationDao.getMentionFeedOrdered())
        indexes[row.messageId]!,
    ];
  }

  Future<Message?> stored(int index) => lateAnswerStored(held.scene, id(index));

  Future<HeldCall> asked(void Function() action) async {
    final int before = held.server.mentions.length;
    action();
    await waitUntil(
      () => held.server.mentions.length > before,
      'the mentions to be asked for',
    );
    return held.server.mentions.last;
  }

  Future<HeldCall> refresh() => asked(() => unawaited(feed().refresh()));

  Future<void> answer(HeldCall call, List<Map<String, Object?>> rows) async {
    call.answer(rows);
    await paginationFlushAsync();
  }

  test('a mention that comes while the answer is on its way stays', () async {
    final HeldCall call = await refresh();
    await lateAnswerGatewayCreate(held.scene, mention(2));
    expect(await mentions(), <int>[2], reason: 'before the answer');
    await answer(call, <Map<String, Object?>>[mention(1)]);

    expect(await mentions(), <int>[2, 1]);
  });

  test('so does one that came just before the question, and that the server '
      'has not filed yet', () async {
    await lateAnswerGatewayCreate(held.scene, mention(2));
    final HeldCall call = await refresh();
    await answer(call, <Map<String, Object?>>[mention(1)]);

    expect(await mentions(), <int>[2, 1]);
  });

  test('but not one that the filters leave out by now', () async {
    await lateAnswerGatewayCreate(held.scene, mention(2, everyone: true));
    await answer(await refresh(), <Map<String, Object?>>[
      mention(2, everyone: true),
      mention(1),
    ]);
    expect(await mentions(), <int>[2, 1]);
    final HeldCall call = await asked(
      () => held.scene.container
          .read(mentionFiltersPreferencesProvider.notifier)
          .set(const MentionFilters(includeEveryone: false)),
    );
    await answer(call, <Map<String, Object?>>[mention(1)]);

    expect(await mentions(), <int>[1]);
  });

  test('nor one from the last session that the server no longer has', () async {
    await lateAnswerGatewayCreate(held.scene, mention(2));
    await answer(await refresh(), <Map<String, Object?>>[
      mention(2),
      mention(1),
    ]);
    final HeldCall call = await asked(held.beginSession);
    await answer(call, <Map<String, Object?>>[mention(1)]);

    expect(await mentions(), <int>[1]);
  });

  test('nor one that belongs on a further page', () async {
    await lateAnswerGatewayCreate(held.scene, mention(1));
    final HeldCall call = await refresh();
    await answer(call, <Map<String, Object?>>[
      for (int i = _pageSize; i > 0; i--) mention(i + 1),
    ]);

    expect((await mentions()).last, 2);
    expect(await mentions(), hasLength(_pageSize));
    expect(shown().hasMore, isTrue);
  });

  test('a message deleted while the answer is on its way stays away', () async {
    final HeldCall call = await refresh();
    await lateAnswerGatewayDelete(held.scene, id(2));
    await answer(call, <Map<String, Object?>>[mention(2), mention(1)]);

    expect(await mentions(), <int>[1]);
    expect(await stored(2), isNull);
  });

  test('and so does a mention that was taken off the list', () async {
    await answer(await refresh(), <Map<String, Object?>>[
      mention(2),
      mention(1),
    ]);
    final HeldCall call = await refresh();
    await held.scene.db.notificationDao.deleteMentionRow(id(2));
    await answer(call, <Map<String, Object?>>[mention(2), mention(1)]);

    expect(await mentions(), <int>[1]);
  });

  test('a message deleted before its mention is written is not on the '
      'list', () async {
    await lateAnswerGatewayDelete(held.scene, id(2));
    final MentionFeedWriteBatcher batcher = MentionFeedWriteBatcher(
      database: held.scene.db,
    )..enqueue(messageId: id(2), channelId: kGapChannelId);
    await batcher.flush();

    expect(await mentions(), isEmpty);
  });

  test('an answer from before a new session is asked for again, '
      'once', () async {
    final HeldCall call = await refresh();
    held.beginSession();
    await paginationFlushAsync();
    expect(held.server.mentions, hasLength(1));
    // The second message was deleted while the phone was away.
    final HeldCall again = await asked(
      () => call.answer(<Object?>[mention(2), mention(1)]),
    );
    expect(await mentions(), isEmpty);
    expect(await stored(2), isNull);
    expect(shown().busy, isTrue);
    await answer(again, <Map<String, Object?>>[mention(1)]);

    expect(await mentions(), <int>[1]);
    expect(await stored(2), isNull);
    expect(shown().busy, isFalse);
    expect(held.server.mentions, hasLength(2));
  });

  test('the last question counts, not the last answer', () async {
    final HeldCall first = await refresh();
    final HeldCall second = await refresh();
    await answer(second, <Map<String, Object?>>[mention(2)]);
    await answer(first, <Map<String, Object?>>[mention(1)]);

    expect(await mentions(), <int>[2]);
    expect(shown().busy, isFalse);
    expect(held.server.mentions, hasLength(2));
  });

  test('also when it fails', () async {
    final HeldCall first = await refresh();
    final HeldCall second = await refresh();
    first.refuse();
    await paginationFlushAsync();
    expect(shown().busy, isTrue);
    expect(shown().lastError, isNull);
    await answer(second, <Map<String, Object?>>[mention(2)]);

    expect(await mentions(), <int>[2]);
    expect(shown().lastError, isNull);
    expect(held.server.mentions, hasLength(2));
  });

  test('a further page does not go on a list that was loaded anew', () async {
    await answer(await refresh(), <Map<String, Object?>>[
      for (int i = _pageSize; i > 0; i--) mention(i + 10),
    ]);
    final HeldCall page = await asked(
      () => unawaited(feed().loadMorePage(beforeMessageId: id(11))),
    );
    final HeldCall anew = await refresh();
    await answer(anew, <Map<String, Object?>>[
      for (int i = _pageSize; i > 0; i--) mention(i + 13),
    ]);
    await answer(page, <Map<String, Object?>>[mention(10)]);

    // Number 13 would be missing between them.
    expect((await mentions()).last, 14);
    expect(shown().hasMore, isTrue);
    expect(shown().busy, isFalse);
  });

  test('nor does one from before a new session, whose list says whether '
      'there are more', () async {
    await answer(await refresh(), <Map<String, Object?>>[
      for (int i = _pageSize; i > 0; i--) mention(i + 10),
    ]);
    final HeldCall page = await asked(
      () => unawaited(feed().loadMorePage(beforeMessageId: id(11))),
    );
    final HeldCall anew = await asked(held.beginSession);
    await answer(page, <Map<String, Object?>>[mention(10)]);
    expect(shown().busy, isTrue);
    await answer(anew, <Map<String, Object?>>[mention(12), mention(11)]);

    expect(await mentions(), <int>[12, 11]);
    expect(shown().hasMore, isFalse);
    expect(shown().busy, isFalse);
    expect(held.server.mentions, hasLength(3));
  });

  test('otherwise it goes at the end, without what is gone', () async {
    await answer(await refresh(), <Map<String, Object?>>[
      for (int i = _pageSize; i > 0; i--) mention(i + 10),
    ]);
    final HeldCall page = await asked(
      () => unawaited(feed().loadMorePage(beforeMessageId: id(11))),
    );
    await lateAnswerGatewayCreate(held.scene, mention(61));
    await lateAnswerGatewayDelete(held.scene, id(10));
    await answer(page, <Map<String, Object?>>[mention(10), mention(9)]);

    final List<int> all = await mentions();
    expect(all.first, 61);
    expect(all.skip(_pageSize), <int>[11, 9]);
    expect(await stored(10), isNull);
    expect(shown().hasMore, isFalse);
  });

  test('mentions do not take an embed out of the database', () async {
    await lateAnswerGatewayCreate(held.scene, mention(2));
    final HeldCall call = await refresh();
    await lateAnswerGatewayUpdate(
      held.scene,
      mention(2, version: 2, withEmbed: true),
    );
    expect((await stored(2))?.embeds, isNotEmpty, reason: 'before the answer');
    await answer(call, <Map<String, Object?>>[mention(2)]);

    expect((await stored(2))?.embeds, isNotEmpty);
  });

  test('nor does an older event after them', () async {
    final HeldCall call = await refresh();
    await answer(call, <Map<String, Object?>>[
      mention(2, version: 3, withEmbed: true),
    ]);
    await lateAnswerGatewayUpdate(held.scene, mention(2, version: 2));

    expect((await stored(2))?.embeds, isNotEmpty);
  });
}
