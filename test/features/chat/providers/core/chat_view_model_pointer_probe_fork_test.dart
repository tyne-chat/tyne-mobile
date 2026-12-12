// Fork: tyne-chat/tyne#946. ChatViewModel lives for the whole app, so what it
// learned from the server in one session must not answer for the next one.
// Upstream's 39c692d40b caches whether the server still has the message a
// channel's last-message pointer names; an account switch has to drop that
// answer like the other per-session state.
import 'dart:async';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/api/fluxer_client_provider.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' hide Message;
import 'package:fluxer_app/core/providers/app/ui_lifecycle_provider.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/features/channels/data/ack_batcher.dart';
import 'package:fluxer_app/features/channels/providers/ack_batcher_provider.dart';
import 'package:fluxer_app/features/channels/providers/read_state_write_batcher_provider.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/providers/core/read_viewport_provider.dart';
import 'package:fluxer_app/shared/services/guild_member_hydration_service.dart';
import 'package:fluxer_dart/export.dart';

import '../../../../helpers/chat_view_model_pagination_test_harness.dart';
import '../../../../helpers/fork_message_gap_harness.dart';
import '../../../../helpers/noop_guild_member_hydration_service.dart';
import '../../../../helpers/open_test_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  ProviderContainer containerFor(FluxerDatabase db, GapServer server) {
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.app/v1'))
      ..httpClientAdapter = server;
    final FluxerClient client = FluxerClient(
      dio,
      baseUrl: 'https://api.fluxer.app/v1',
    );
    return ProviderContainer(
      overrides: [
        fluxerDatabaseProvider.overrideWithValue(db),
        appUiForegroundProvider.overrideWithValue(true),
        fluxerDioProvider.overrideWithValue(dio),
        fluxerClientProvider.overrideWithValue(client),
        ackBatcherProvider.overrideWith((Ref ref) {
          final AckBatcher batcher = AckBatcher(
            client: client,
            batchDelay: Duration.zero,
          );
          ref.onDispose(() {
            unawaited(batcher.dispose());
          });
          return batcher;
        }),
        guildMemberHydrationServiceProvider.overrideWithValue(
          NoopGuildMemberHydrationService(database: db),
        ),
      ],
    );
  }

  Future<void> markReadBefore(FluxerDatabase db, String messageId) =>
      db.readStateDao.upsertReadState(
        ReadStatesCompanion(
          channelId: const Value(kGapChannelId),
          lastMessageId: Value(messageId),
          mentionCount: const Value(0),
        ),
      );

  Future<void> openAtTail(ProviderContainer container) async {
    await container
        .read(chatViewModelProvider.notifier)
        .switchChannel(kGapChannelId);
    container
        .read(chatReadViewportProvider.notifier)
        .setViewportActive(channelId: kGapChannelId, isActive: true);
    container
        .read(chatReadViewportProvider.notifier)
        .updateViewport(
          channelId: kGapChannelId,
          nearLoadedTail: true,
          distanceFromBottom: 0,
          sampledTailId: null,
        );
    await paginationFlushAsync();
  }

  test(
    'after an account switch the deleted-pointer check asks the server again',
    () async {
      final FluxerDatabase db = openTestDatabase();
      addTearDown(db.close);
      // The channel is empty on the server, but its stored last message
      // (#5) is newer than the read mark (#1): that message was deleted.
      final GapServer server = GapServer(historyLength: 0);
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(
          id: kGapChannelId,
          guildId: 'guild-1',
          name: 'lounge',
          lastMessageId: Value(gapHistoryId(5)),
        ),
      );
      await markReadBefore(db, gapHistoryId(1));
      final ProviderContainer container = containerFor(db, server);
      addTearDown(container.dispose);
      container.read(currentUserIdProvider.notifier).set('me');

      await openAtTail(container);
      // The page loads around the read mark; the check asks for the latest
      // page.
      expect(
        server.requests.where((String request) => request == 'latest'),
        hasLength(1),
      );
      // Upstream's ReadStateWriteBatcher keeps the mark in memory until it is
      // reported, so read the mark the app sees, not only the stored one.
      final ReadState? firstAck = container
          .read(readStateWriteBatcherProvider)
          .effectiveReadState(
            kGapChannelId,
            await db.readStateDao.getReadState(kGapChannelId),
          );
      expect(firstAck?.lastMessageId, gapHistoryId(5));

      container.read(currentUserIdProvider.notifier).set('someone-else');
      // The new account's READY drops the marks held in memory
      // (event_handler.dart); this test has no gateway.
      container.read(readStateWriteBatcherProvider).clearAll();
      await paginationFlushAsync();
      await markReadBefore(db, gapHistoryId(1));
      server.requests.clear();

      await openAtTail(container);

      expect(
        server.requests.where((String request) => request == 'latest'),
        hasLength(1),
        reason:
            'the new account checks the pointer with its own request rather '
            "than reusing the previous account's answer",
      );
    },
  );
}
