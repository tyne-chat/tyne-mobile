// Fork: regression test proving GuildListSync resets _syncScheduled and
// ignores stale recovery timers across rebuilds (tyne-chat/tyne#955).

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/providers/gateway/gateway_session_recovery_provider.dart';
import 'package:fluxer_app/features/guilds/data/guild_repository.dart';
import 'package:fluxer_app/features/guilds/providers/guild_list_sync_provider.dart';
import 'package:fluxer_app/features/guilds/providers/guild_providers.dart';

class _RecordingGuildRepository extends Fake implements GuildRepository {
  int syncCallCount = 0;

  @override
  Future<void> syncServers() async {
    syncCallCount++;
  }
}

void main() {
  test('invalidation resets _syncScheduled and cancels stale recovery timer', () {
    fakeAsync((FakeAsync async) {
      final _RecordingGuildRepository repo = _RecordingGuildRepository();
      final ProviderContainer container = ProviderContainer(
        overrides: [guildRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);

      container.read(guildListSyncProvider);
      container.read(gatewayFullRecoveryProvider.notifier).bump();

      final Duration half = kFullRecoverySweepDelay ~/ 2;
      async.elapse(half);
      container
        ..invalidate(guildListSyncProvider)
        ..read(guildListSyncProvider);

      // The timer scheduled before invalidation must not fire at its old deadline.
      async.elapse(kFullRecoverySweepDelay - half);
      expect(repo.syncCallCount, 0);

      // After a full sweep delay from rebuild, the new build syncs once.
      async.elapse(half);
      expect(repo.syncCallCount, 1);
    });
  });
}
