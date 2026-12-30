// Fork: tyne-chat/tyne#1412. An answer with the pins of a channel is a picture
// of the past: what the gateway has told of since is newer, on the list and in
// the database. The model is fluxer_app/formal/tla/Lists.tla in tyne.
@Tags(['slow'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/data/channel_pins_repository.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/providers/channel/details_providers.dart';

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

  /// The message as the open list of pins shows it.
  Message? listed() => held.scene.container
      .read(channelPinsProvider(kGapChannelId))
      .value
      ?.items
      .map((PinnedMessageEntry entry) => entry.message)
      .where((Message message) => message.id == HeldScene.messageId)
      .firstOrNull;

  Map<String, Object?> pinned(
    String content, {
    required int version,
    bool withEmbed = false,
    int edited = 0,
  }) => <String, Object?>{
    ...held.copy(
      content,
      version: version,
      withEmbed: withEmbed,
      edited: edited,
    ),
    'pinned': true,
  };

  Future<void> answer(HeldCall pins, List<Map<String, Object?>> rows) async {
    pins.answer(<String, Object?>{
      'items': <Object?>[
        for (final Map<String, Object?> row in rows)
          <String, Object?>{
            'message': row,
            'pinned_at': '2026-12-27T21:00:00.000Z',
          },
      ],
      'has_more': false,
    });
    await paginationFlushAsync();
  }

  Future<HeldCall> nextPins(void Function() action) async {
    final int before = held.server.pins.length;
    action();
    await waitUntil(() => held.server.pins.length > before, 'the pins');
    return held.server.pins.last;
  }

  /// The channel is open with the message, pinned, and somebody opens its pins.
  Future<HeldCall> openPins() async {
    held = await HeldScene.create();
    await held.open(pinned('hello', version: 2));
    await held.readNewest();
    return await nextPins(
      () => held.scene.container.listen(
        channelPinsProvider(kGapChannelId),
        (_, _) {},
      ),
    );
  }

  test('pins show an edit that came before their answer', () async {
    final HeldCall pins = await openPins();
    await lateAnswerGatewayUpdate(
      held.scene,
      pinned('edited', version: 3, edited: 1),
    );
    await answer(pins, <Map<String, Object?>>[pinned('hello', version: 2)]);

    expect(listed()?.content, 'edited');
  });

  test('and not a message that was deleted before it', () async {
    final HeldCall pins = await openPins();
    await lateAnswerGatewayDelete(held.scene, HeldScene.messageId);
    await answer(pins, <Map<String, Object?>>[pinned('hello', version: 2)]);

    expect(listed(), isNull);
    expect(await stored(), isNull);
  });

  test('they do not take an embed out of the database', () async {
    final HeldCall pins = await openPins();
    await lateAnswerGatewayUpdate(
      held.scene,
      pinned('hello', version: 3, withEmbed: true),
    );
    expect((await stored())?.embeds, isNotEmpty, reason: 'before the answer');
    await answer(pins, <Map<String, Object?>>[pinned('hello', version: 2)]);

    expect((await stored())?.embeds, isNotEmpty);
  });

  /// A new session begins, and the message was deleted while the phone was away.
  /// Returns the page that the chat has asked for.
  Future<HeldCall> beginSession() async {
    final int before = held.server.calls.length;
    held.beginSession();
    await waitUntil(() => held.server.calls.length > before, 'the page');
    return held.server.calls.last;
  }

  test('nor bring back a message that was deleted while the phone was '
      'away', () async {
    final HeldCall pins = await openPins();
    final HeldCall page = await beginSession();
    page.answer(
      page.body['after'] == null ? held.page(null) : const <Object?>[],
    );
    await paginationFlushAsync();
    expect(await stored(), isNull, reason: 'before the answer');
    await answer(pins, <Map<String, Object?>>[pinned('hello', version: 2)]);

    expect(held.shown, isNull);
    expect(await stored(), isNull);
  });

  test('news that is older than the answer changes nothing', () async {
    final HeldCall pins = await openPins();
    await answer(pins, <Map<String, Object?>>[
      pinned('hello', version: 4, withEmbed: true),
    ]);
    // Announced late: the server tells of an embed before a pin that it made first.
    await lateAnswerGatewayUpdate(held.scene, pinned('hello', version: 3));

    expect(listed()?.embeds, isNotEmpty);
    expect((await stored())?.embeds, isNotEmpty);
  });

  test('open pins are asked for again in a new session', () async {
    final HeldCall pins = await openPins();
    await answer(pins, <Map<String, Object?>>[pinned('hello', version: 2)]);
    expect(listed()?.content, 'hello');
    held.beginSession();
    await paginationFlushAsync();

    expect(held.server.pins, hasLength(2));
    await answer(held.server.pins.last, const <Map<String, Object?>>[]);
    expect(listed(), isNull);
  });
}
