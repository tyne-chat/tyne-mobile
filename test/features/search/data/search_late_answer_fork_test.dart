// Fork: tyne-chat/tyne#1412. What a search finds is a picture of the past: what
// the gateway has told of since is newer, among the results and in the
// database. The model is fluxer_app/formal/tla/Lists.tla in tyne.
@Tags(['slow'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/search/domain/query.dart';
import 'package:fluxer_app/features/search/domain/result_page.dart';
import 'package:fluxer_app/features/search/providers/repositories_provider.dart';

import '../../../fork_support/wait_until.dart';
import '../../../helpers/chat_view_model_pagination_test_harness.dart';
import '../../../helpers/fork_held_server.dart';
import '../../../helpers/fork_late_answer_harness.dart';
import '../../../helpers/fork_message_gap_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late HeldScene held;
  late Future<MessageSearchPage> found;

  Future<Message?> stored() =>
      lateAnswerStored(held.scene, HeldScene.messageId);

  /// The channel is open with the message, and somebody searches for it.
  Future<HeldCall> search() async {
    held = await HeldScene.create();
    await held.open(held.copy('hello', version: 2));
    await held.readNewest();
    found = held.scene.container
        .read(messageSearchRepositoryProvider)
        .searchMessages(
          MessageSearchQuery.build(
            channelId: kGapChannelId,
            guildId: 'guild-1',
            rawQuery: 'hello',
          ),
        );
    await waitUntil(() => held.server.searches.isNotEmpty, 'the search');
    return held.server.searches.single;
  }

  /// The message among the results, once the search has been answered.
  Future<Message?> answer(HeldCall search, Map<String, Object?> row) async {
    search.answer(<String, Object?>{
      'messages': <Object?>[row],
      'channels': const <Object?>[],
      'total': 1,
      'hits_per_page': 25,
      'page': 1,
    });
    final MessageSearchPage page = await found;
    await paginationFlushAsync();
    return page.results.map((entry) => entry.message).firstOrNull;
  }

  test('a search finds the edit that came before its answer', () async {
    final HeldCall call = await search();
    await lateAnswerGatewayUpdate(
      held.scene,
      held.copy('hello again', version: 3, edited: 1),
    );
    final Message? result = await answer(call, held.copy('hello', version: 2));

    expect(result?.content, 'hello again');
  });

  test('and not a message that was deleted before it', () async {
    final HeldCall call = await search();
    await lateAnswerGatewayDelete(held.scene, HeldScene.messageId);
    final Message? result = await answer(call, held.copy('hello', version: 2));

    expect(result, isNull);
    expect(await stored(), isNull);
  });

  test('it does not take an embed out of the database', () async {
    final HeldCall call = await search();
    await lateAnswerGatewayUpdate(
      held.scene,
      held.copy('hello', version: 3, withEmbed: true),
    );
    expect((await stored())?.embeds, isNotEmpty, reason: 'before the answer');
    await answer(call, held.copy('hello', version: 2));

    expect((await stored())?.embeds, isNotEmpty);
  });

  test('nor does an older event after it', () async {
    final HeldCall call = await search();
    await answer(call, held.copy('hello', version: 4, withEmbed: true));
    await lateAnswerGatewayUpdate(held.scene, held.copy('hello', version: 3));

    expect((await stored())?.embeds, isNotEmpty);
  });

  test('nor does it bring back a message that was deleted while the phone was '
      'away', () async {
    final HeldCall call = await search();
    final int before = held.server.calls.length;
    held.beginSession();
    await waitUntil(() => held.server.calls.length > before, 'the page');
    final HeldCall page = held.server.calls.last;
    page.answer(
      page.body['after'] == null ? held.page(null) : const <Object?>[],
    );
    await paginationFlushAsync();
    expect(await stored(), isNull, reason: 'before the answer');
    await answer(call, held.copy('hello', version: 2));

    expect(held.shown, isNull);
    expect(await stored(), isNull);
  });
}
