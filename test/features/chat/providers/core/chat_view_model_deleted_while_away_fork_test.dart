// Fork: tyne-chat/tyne#1409. The newest message is deleted while the phone has
// no connection, so no event tells of it. After the reconnect the message must
// leave the screen and the database, also for a reader who has scrolled up,
// whose list is reloaded around what is on screen.
@Tags(['slow'])
library;

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' hide Message;
import 'package:fluxer_app/core/providers/gateway/session_recovery_provider.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/providers/core/read_viewport_provider.dart';

import '../../../../helpers/chat_view_model_pagination_test_harness.dart';
import '../../../../helpers/fork_late_answer_harness.dart';
import '../../../../helpers/fork_message_gap_harness.dart';

void _reader(ProviderContainer container, {required bool atBottom}) {
  container.read(chatReadViewportProvider.notifier)
    ..setViewportActive(channelId: kGapChannelId, isActive: true)
    ..updateViewport(
      channelId: kGapChannelId,
      nearLoadedTail: atBottom,
      distanceFromBottom: atBottom ? 0 : 900,
      sampledTailId: null,
    );
}

List<String> _shown(LateAnswerScene scene) => <String>[
  for (final Message message in lateAnswerState(scene).messages) message.id,
];

Future<void> _settle() async {
  for (int i = 0; i < 20; i++) {
    await paginationFlushAsync();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final bool atBottom in <bool>[true, false]) {
    for (final int back in <int>[1, 2]) {
      test('${atBottom ? 'at the bottom' : 'scrolled up'}, '
          'message $back from the end, deleted while away, is gone after the '
          'reconnect', () async {
        final LateAnswerScene scene = await openLateAnswerChannel();
        final String newest = scene.server.historyIds.last;
        final String gone =
            scene.server.historyIds[scene.server.history.length - back];
        // The server goes on naming the deleted message as the channel's newest.
        await scene.db.channelDao.upsertChannel(
          ChannelsCompanion.insert(
            id: kGapChannelId,
            guildId: 'guild-1',
            name: 'lounge',
            lastMessageId: Value<String?>(newest),
          ),
        );
        _reader(scene.container, atBottom: atBottom);
        await _settle();
        expect(_shown(scene), contains(gone));

        scene.server.history.removeWhere(
          (Map<String, Object?> row) => row['id'] == gone,
        );
        final int before = scene.server.requests.length;
        scene.container.read(gatewayFullRecoveryProvider.notifier).bump();
        await _settle();
        expect(_shown(scene), isNot(contains(gone)));
        expect(await lateAnswerStored(scene, gone), isNull);
        expect(
          _shown(scene),
          scene.server.historyIds.skip(
            scene.server.history.length - _shown(scene).length,
          ),
        );
        // One reload, not a loop of questions about the message that is gone.
        expect(scene.server.requests.length - before, lessThanOrEqualTo(4));
      });
    }
  }

  test('a reload shows the pages it got when only the question about later '
      'messages fails', () async {
    final LateAnswerScene scene = await openLateAnswerChannel();
    final String newest = scene.server.historyIds.last;
    final String older =
        scene.server.historyIds[scene.server.history.length - 3];
    _reader(scene.container, atBottom: false);
    await _settle();

    scene.server
      ..history.removeWhere(
        (Map<String, Object?> row) => row['id'] == newest || row['id'] == older,
      )
      ..afterStatus = 500;
    scene.container.read(gatewayFullRecoveryProvider.notifier).bump();
    await _settle();
    expect(scene.server.requests.last, startsWith('after'));
    expect(_shown(scene), isNot(contains(older)));
    expect(_shown(scene), contains(newest));
    expect(lateAnswerState(scene).errorMessage, isNull);

    scene.server.afterStatus = null;
    scene.container.read(gatewayFullRecoveryProvider.notifier).bump();
    await _settle();
    expect(_shown(scene), isNot(contains(newest)));
  });

  test('a message of mine sent while the list was reloading stays', () async {
    final LateAnswerScene scene = await openLateAnswerChannel();
    _reader(scene.container, atBottom: false);
    await _settle();
    scene.container.read(gatewayFullRecoveryProvider.notifier).bump();
    await scene.notifier.sendMessage(text: 'just now');
    await _settle();
    expect(
      lateAnswerState(scene).messages.map((Message m) => m.content),
      contains('just now'),
    );
  });
}
