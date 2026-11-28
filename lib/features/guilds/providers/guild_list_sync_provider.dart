import 'dart:async';

import 'package:fluxer_app/core/providers/gateway/gateway_session_recovery_provider.dart';
import 'package:fluxer_app/core/talker.dart';
import 'package:fluxer_app/features/guilds/providers/guild_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'guild_list_sync_provider.g.dart';

@Riverpod(keepAlive: true)
class GuildListSync extends _$GuildListSync {
  bool _syncScheduled = false;
  // Fork: reset _syncScheduled and invalidate in-flight delayed sweep across rebuilds (tyne-chat/tyne#955).
  int _forkGeneration = 0;

  @override
  void build() {
    ++_forkGeneration;
    _syncScheduled = false;
    ref.listen<int>(gatewayFullRecoveryProvider, (int? previous, int next) {
      if (next > 0 && previous != next) {
        _scheduleSync();
      }
    });
    if (ref.read(gatewayFullRecoveryProvider) > 0) {
      _scheduleSync();
    }
  }

  void _scheduleSync() {
    if (_syncScheduled) {
      return;
    }
    _syncScheduled = true;
    final int generation = _forkGeneration;
    unawaited(() async {
      await Future<void>.delayed(kFullRecoverySweepDelay);
      if (!ref.mounted || generation != _forkGeneration) {
        return;
      }
      _syncScheduled = false;
      await _sync();
    }());
  }

  Future<void> _sync() async {
    try {
      await ref.read(guildRepositoryProvider).syncServers();
    } on Exception catch (e, st) {
      talker.warning('[GuildListSync] Failed to sync: $e', st);
    }
  }
}
