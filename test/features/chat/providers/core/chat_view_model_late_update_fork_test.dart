// Fork: tyne-chat/tyne#1475. A message is pinned and then deleted, and the
// server announces the pin after the deletion. A phone that was away meanwhile
// hears only of the pin. The model of one message found it
// (fluxer_app/formal/tla/Shown.tla in tyne).
@Tags(['slow'])
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';

import '../../../../fork_support/wait_until.dart';
import '../../../../helpers/chat_view_model_pagination_test_harness.dart';
import '../../../../helpers/fork_held_server.dart';
import '../../../../helpers/fork_late_answer_harness.dart';
import '../../../../helpers/fork_message_gap_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late HeldScene held;

  Future<Message?> stored() =>
      lateAnswerStored(held.scene, HeldScene.messageId);

  Future<void> hear(int version, {String content = 'hello'}) =>
      lateAnswerGatewayUpdate(held.scene, held.copy(content, version: version));

  /// The channel is open with the message, and a new session begins. Returns the
  /// page that the phone asks for then.
  Future<HeldCall> beginSession() async {
    held = await HeldScene.create();
    await held.open(held.copy('hello', version: 1));
    await held.readNewest();
    expect(await stored(), isNotNull);
    final int before = held.server.calls.length;
    held.beginSession();
    await waitUntil(() => held.server.calls.length > before, 'the page');
    return held.server.calls.last;
  }

  /// The server does not have the message any more.
  Future<void> answer(HeldCall page) async {
    page.answer(
      page.body['after'] == null ? held.page(null) : const <Object?>[],
    );
    await paginationFlushAsync();
  }

  test('a pin announced after the deletion does not store the message '
      'again', () async {
    await answer(await beginSession());
    expect(await stored(), isNull, reason: 'before the pin');
    await hear(2);

    expect(held.shown, isNull);
    expect(await stored(), isNull);
  });

  test('nor does the app show it after a restart, while the channel '
      'loads', () async {
    await answer(await beginSession());
    await hear(2);
    held.scene.container.dispose();
    // What the app remembers without the database ends with it.
    held.scene.db.messageDao.forkBeginSession();
    final ProviderContainer restarted = paginationContainer(
      held.scene.db,
      held.server,
    );
    addTearDown(restarted.dispose);
    final int before = held.server.calls.length;
    final Future<void> opened = restarted
        .read(chatViewModelProvider.notifier)
        .switchChannel(kGapChannelId);
    await waitUntil(() => held.server.calls.length > before, 'the page');
    List<String> shown() => <String>[
      for (final Message message
          in restarted.read(chatViewModelProvider).messages)
        message.id,
    ];
    final List<String> meanwhile = shown();
    await answer(held.server.calls.last);
    await held.settle(opened);

    expect(meanwhile, isNot(contains(HeldScene.messageId)));
    expect(shown(), hasLength(3));
  });

  test('a change to a message that the phone has is stored', () async {
    held = await HeldScene.create();
    await held.open(held.copy('hello', version: 1));
    await hear(2, content: 'hello, all');

    expect((await stored())!.content, 'hello, all');
  });
}
