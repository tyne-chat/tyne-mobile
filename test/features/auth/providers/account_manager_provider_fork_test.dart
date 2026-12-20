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
import 'package:fluxer_app/features/profile/data/persona_edit_drafts.dart';
import 'package:fluxer_app/features/profile/data/persona_prefs.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

/// What the fork keeps on the device for [accountId].
Future<void> _keepOnDevice(String accountId) async {
  final PersonaPrefs prefs = (await PersonaPrefs.load(accountId))!;
  await prefs.setString(PersonaPref.activeId, 'persona-of-$accountId');
  await prefs.setString(PersonaPref.usage, '{"persona-of-$accountId":{}}');
  await savePersonaEditDraft(
    accountId,
    personaEditDraftKey(),
    PersonaEditDraft(
      form: const <String, Object?>{'name': 'typed'},
      base: const <String, Object?>{},
      savedAt: DateTime.now(),
    ),
  );
  final SharedPreferences all = await SharedPreferences.getInstance();
  await all.setString('signal_bar_snapshot_v1_$accountId', '{}');
  expect(await _keptFor(accountId), hasLength(4));
}

Future<List<String>> _keptFor(String accountId) async => <String>[
  for (final String key in (await SharedPreferences.getInstance()).getKeys())
    if (key.endsWith('_$accountId')) key,
];

void main() {
  // Signing out clears the app badge over a platform channel, which needs a
  // binding; the binding mocks HTTP, which the fake API server needs real.
  TestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = null;
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  // tyne-chat/tyne#1299: an account's persona selection and usage counts, its
  // unsaved persona edits and its signal bar copy are kept per account, and go
  // with the account they belong to, no other.
  test('an expired session keeps what the device holds for it', () async {
    final ForkFakeApiServer server = await ForkFakeApiServer.start();
    addTearDown(server.close);
    server.statusCode = HttpStatus.unauthorized;
    final (:container, :device, sessions: _) = forkUpstream.harness(
      baseUrl: server.baseUrl,
    );
    await forkUpstream.signIn(container, device);
    await _keepOnDevice('user-1');

    final bool expired = await container
        .read(accountManagerProvider.notifier)
        .expireSessionIfInvalid();

    expect(expired, isTrue);
    expect(await _keptFor('user-1'), hasLength(4));
  });

  test("signing out drops it, and keeps the other account's", () async {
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
    await _keepOnDevice('user-1');
    await _keepOnDevice('user-2');

    await container.read(accountManagerProvider.notifier).signOut('user-1');

    expect(repository.loggedOut, ['user-1']);
    expect(container.read(authStateProvider), isFalse);
    expect(await _keptFor('user-1'), isEmpty);
    expect(await _keptFor('user-2'), hasLength(4));
  });

  test("removing another account drops only that one's", () async {
    final ForkFakeApiServer server = await ForkFakeApiServer.start();
    addTearDown(server.close);
    final (:container, :device, sessions: _) = forkUpstream.harness(
      baseUrl: server.baseUrl,
    );
    await forkUpstream.signIn(container, device);
    await _keepOnDevice('user-1');
    await _keepOnDevice('user-2');

    await container
        .read(accountManagerProvider.notifier)
        .removeAccount('user-2');

    expect(await _keptFor('user-1'), hasLength(4));
    expect(await _keptFor('user-2'), isEmpty);
  });
}
