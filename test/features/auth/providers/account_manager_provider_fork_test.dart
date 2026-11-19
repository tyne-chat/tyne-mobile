import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/account_sessions/controller.dart';
import 'package:fluxer_app/core/api/fluxer_client_provider.dart';
import 'package:fluxer_app/core/database/device/device_database.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/core/synced_preferences/engine/synced_preferences_store.dart';
import 'package:fluxer_app/features/auth/providers/account_manager_provider.dart';
import 'package:fluxer_app/features/auth/providers/auth_providers.dart';
import 'package:fluxer_app/features/chat/data/channel_persona_mention_cache.dart';

import '../../../helpers/fake_account_sessions.dart';
import '../../../helpers/open_test_database.dart';
import '../../../helpers/open_test_device_database.dart';
import 'account_manager_provider_test.dart' hide main;

/// Upstream's fake, plus the sign-out call it leaves unimplemented.
class _SignOutAuthRepository extends ForkFakeAuthRepository {
  _SignOutAuthRepository({super.targetBaseUrl});

  final List<String> loggedOut = <String>[];

  @override
  Future<void> logout(String userId) async => loggedOut.add(userId);
}

/// The mention cache as the account left it: one of its private personas, with its use count.
void _seedAccountsPersonas() {
  ChannelPersonaMentionCache.instance.setChannelPersonas('channel-1', [
    <String, dynamic>{
      'id': 'persona-private',
      'name': 'Private persona',
      'visibility': 'private',
      'use_count': 12,
    },
  ], guildId: 'guild-1');
  expect(ChannelPersonaMentionCache.instance.cachedItems, isNotEmpty);
}

void main() {
  // Signing out clears the app badge over a platform channel, which needs a
  // binding; the binding mocks HTTP, which the fake API server needs real.
  TestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = null;
  setUp(ChannelPersonaMentionCache.instance.clear);
  tearDown(ChannelPersonaMentionCache.instance.clear);

  test('an expired session empties the persona mention cache', () async {
    final ForkFakeApiServer server = await ForkFakeApiServer.start();
    addTearDown(server.close);
    server.statusCode = HttpStatus.unauthorized;
    final (:container, :device, sessions: _) = forkUpstream.harness(
      baseUrl: server.baseUrl,
    );
    await forkUpstream.signIn(container, device);
    _seedAccountsPersonas();

    final bool expired = await container
        .read(accountManagerProvider.notifier)
        .expireSessionIfInvalid();

    expect(expired, isTrue);
    expect(ChannelPersonaMentionCache.instance.cachedItems, isEmpty);
  });

  test('signing out empties the persona mention cache', () async {
    final ForkFakeApiServer server = await ForkFakeApiServer.start();
    addTearDown(server.close);
    final DeviceDatabase device = openTestDeviceDatabase();
    final repository = _SignOutAuthRepository(targetBaseUrl: server.baseUrl);
    final container = ProviderContainer(
      overrides: [
        fluxerDatabaseProvider.overrideWithValue(openTestDatabase()),
        deviceDatabaseProvider.overrideWithValue(device),
        accountSessionsProvider.overrideWithValue(FakeAccountSessions(device)),
        fluxerBaseUrlProvider.overrideWithValue(server.baseUrl),
        authRepositoryProvider.overrideWithValue(repository),
        syncedPreferencesStoreProvider.overrideWith(SyncedPreferencesStore.new),
      ],
    );
    addTearDown(container.dispose);
    await forkUpstream.signIn(container, device);
    _seedAccountsPersonas();

    await container.read(accountManagerProvider.notifier).signOut('user-1');

    expect(repository.loggedOut, ['user-1']);
    expect(container.read(authStateProvider), isFalse);
    expect(ChannelPersonaMentionCache.instance.cachedItems, isEmpty);
  });
}
