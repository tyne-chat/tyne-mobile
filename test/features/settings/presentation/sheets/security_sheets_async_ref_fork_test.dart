// Fork: tyne-chat/tyne#946 — regression tests for PasswordChangeSheet,
// UsernameClaimAccountSheet, TotpEnableSheet, TotpDisableSheet, and
// applyReplacementSession when dismissed/unmounted mid-flight.
import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/api/fluxer_client_provider.dart';
import 'package:fluxer_app/core/api/fork_session_request_guard.dart';
import 'package:fluxer_app/core/api/session_auth_interceptor.dart';
import 'package:fluxer_app/core/api/sudo_interceptor.dart';
import 'package:fluxer_app/core/database/device/device_database.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' as db;
import 'package:fluxer_app/core/instance/config_snapshot.dart';
import 'package:fluxer_app/core/premium/current_user_entitlements_provider.dart';
import 'package:fluxer_app/core/providers/app/startup_provider.dart';
import 'package:fluxer_app/core/providers/gateway/gateway_provider.dart';
import 'package:fluxer_app/core/providers/gateway/gateway_ready_provider.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/auth/data/auth_repository.dart';
import 'package:fluxer_app/features/auth/data/token_storage.dart';
import 'package:fluxer_app/features/auth/domain/login_result.dart';
import 'package:fluxer_app/features/auth/providers/auth_providers.dart';
import 'package:fluxer_app/features/auth/providers/current_auth_session_provider.dart';
import 'package:fluxer_app/features/recovery_kit/domain/recovery_kit.dart';
import 'package:fluxer_app/features/recovery_kit/presentation/recovery_kit_gate.dart';
import 'package:fluxer_app/features/recovery_kit/presentation/recovery_kit_sheet.dart';
import 'package:fluxer_app/features/recovery_kit/providers/recovery_kit_providers.dart';
import 'package:fluxer_app/features/settings/presentation/sheets/backup_codes_sheet.dart';
import 'package:fluxer_app/features/settings/presentation/sheets/password_change_sheet.dart';
import 'package:fluxer_app/features/settings/presentation/sheets/totp_disable_sheet.dart';
import 'package:fluxer_app/features/settings/presentation/sheets/totp_enable_sheet.dart';
import 'package:fluxer_app/features/settings/presentation/sheets/username_claim_account_sheet.dart';
import 'package:fluxer_app/features/settings/providers/view_models/user_settings_view_model.dart';
import 'package:fluxer_app/features/settings/utils/replacement_session.dart';
import 'package:fluxer_app/features/ui/button/fluxer_button.dart';
import 'package:fluxer_app/features/ui/toast/toast_provider.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_dart/export.dart';
import 'package:fluxer_dart/gateway.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../fork_support/wait_until.dart';
import '../../../../helpers/core_test_provider_overrides.dart';
import '../../../../helpers/open_test_database.dart';
import '../../../../helpers/open_test_device_database.dart';
import '../../../../helpers/test_account_user_id.dart';
import '../../../../helpers/test_l10n.dart';

class _TestUserSettingsViewModel extends UserSettingsViewModel {
  _TestUserSettingsViewModel({
    required this.initialState,
    this.onLoadProfile,
    this.onLoadProfileAsync,
  });

  final UserSettingsViewState initialState;
  final VoidCallback? onLoadProfile;
  final Future<void> Function()? onLoadProfileAsync;

  @override
  UserSettingsViewState build() => initialState;

  @override
  Future<void> loadProfile() async {
    onLoadProfile?.call();
    if (onLoadProfileAsync != null) {
      await onLoadProfileAsync!.call();
    }
  }
}

class _RecordingGatewayConnection extends Fake implements GatewayConnection {
  final List<String> tokens = <String>[];
  final StreamController<GatewayEvent> _events =
      StreamController<GatewayEvent>.broadcast();

  @override
  Stream<GatewayEvent> get events => _events.stream;

  @override
  GatewayCompressionStats get compressionStats => const GatewayCompressionStats(
    frames: 0,
    wireBytes: 0,
    decompressedBytes: 0,
    compressionNegotiated: false,
  );

  void emit(GatewayEvent event) => _events.add(event);

  Future<void> disposeController() => _events.close();

  @override
  void setToken(String token) {
    tokens.add(token);
  }
}

class _RecordingAuthRepository extends Fake
    implements AuthRepository, ForkUserScopedTokenPersistence {
  final List<String> persistedTokens = <String>[];
  final List<(String userId, String token)> userPersistedTokens =
      <(String userId, String token)>[];
  final List<String?> expectedPreviousTokens = <String?>[];
  final List<Set<String>?> expectedPreviousTokenSets = <Set<String>?>[];
  bool persistResult = true;
  ForkTokenPersistOutcome? persistOutcome;

  @override
  Future<void> persistRotatedToken({
    required String userId,
    required String token,
  }) async {
    persistedTokens.add(token);
  }

  @override
  Future<bool> forkPersistRotatedTokenForUser({
    required String userId,
    required String token,
    String? expectedPreviousToken,
    Set<String>? expectedPreviousTokens,
  }) async =>
      await forkPersistSessionTokenForUser(
        userId: userId,
        token: token,
        expectedPreviousToken: expectedPreviousToken,
        expectedPreviousTokens: expectedPreviousTokens,
      ) ==
      ForkTokenPersistOutcome.persisted;

  @override
  Future<ForkTokenPersistOutcome> forkPersistSessionTokenForUser({
    required String userId,
    required String token,
    String? expectedPreviousToken,
    Set<String>? expectedPreviousTokens,
  }) async {
    persistedTokens.add(token);
    userPersistedTokens.add((userId, token));
    this.expectedPreviousTokens.add(expectedPreviousToken);
    expectedPreviousTokenSets.add(expectedPreviousTokens);
    return persistOutcome ??
        (persistResult
            ? ForkTokenPersistOutcome.persisted
            : ForkTokenPersistOutcome.rejectedMismatch);
  }
}

class _SeededAuthTokenNotifier extends FluxerAuthToken {
  @override
  String? build() => 'old-tok';

  @override
  void setToken(String? token, {String? issuerBaseUrl}) {
    state = token;
  }
}

class _EpochTrackingAuthTokenNotifier extends FluxerAuthToken {
  @override
  String? build() => 'old-tok-u1';
}

class _MutableCurrentUserId extends CurrentUserId {
  void clear() => state = null;
}

class _SlowUsersApi implements UsersApi {
  final Completer<UserPasswordUpdateResponse> passwordCompleter =
      Completer<UserPasswordUpdateResponse>();
  final Completer<UserUpdateResponse> claimCompleter =
      Completer<UserUpdateResponse>();
  final Completer<MfaBackupCodesResponse> totpEnableCompleter =
      Completer<MfaBackupCodesResponse>();
  Completer<RecoveryKitCreateResponse>? recoveryKitCompleter;
  int createRecoveryKitCalls = 0;

  @override
  Future<UserPasswordUpdateResponse> updateCurrentUserPassword({
    required UserPasswordUpdateRequest body,
  }) => passwordCompleter.future;

  @override
  Future<UserUpdateResponse> updateCurrentUser({
    UserUpdateWithVerificationRequest? body,
  }) => claimCompleter.future;

  @override
  Future<MfaBackupCodesResponse> enableTotpMfa({
    required EnableMfaTotpRequest body,
  }) => totpEnableCompleter.future;

  @override
  Future<RecoveryKitCreateResponse> createRecoveryKit({
    SudoVerificationSchema? body,
  }) {
    createRecoveryKitCalls++;
    if (recoveryKitCompleter != null) {
      return recoveryKitCompleter!.future;
    }
    return Future<RecoveryKitCreateResponse>.value(
      RecoveryKitCreateResponse(
        recoveryKey: 'AAAA-BBBB-CCCC-DDDD-EEEE-FFFF-GGGG-HHHH',
        createdAt: DateTime.utc(2026, 11, 26),
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _UsersTestClient extends FluxerClient {
  _UsersTestClient(this._users) : super(Dio());

  final UsersApi _users;

  @override
  UsersApi get users => _users;
}

class _SlowTotpDisableAdapter implements HttpClientAdapter {
  final Completer<void> disableCompleter = Completer<void>();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path.endsWith('/users/@me/mfa/backup-codes')) {
      return ResponseBody.fromString(
        jsonEncode(<String, Object?>{
          'backup_codes': <Map<String, Object?>>[
            <String, Object?>{'code': 'UNUS-ED01', 'consumed': false},
          ],
        }),
        200,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    }
    if (options.path.endsWith('/users/@me/mfa/totp/disable')) {
      await disableCompleter.future;
      return ResponseBody.fromString('', 204);
    }
    return ResponseBody.fromString('{}', 404);
  }

  @override
  void close({bool force = false}) {}
}

class _LogoutStubAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await requestStream?.drain<void>();
    if (options.path.endsWith('/auth/login')) {
      return ResponseBody.fromString(
        jsonEncode(<String, Object?>{'user_id': 'u1', 'token': 'fresh-tok-u1'}),
        200,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    }
    return ResponseBody.fromString('{}', 204);
  }

  @override
  void close({bool force = false}) {}
}

class _SudoPasswordRetryAdapter implements HttpClientAdapter {
  final List<(String method, String path, String? auth)> requests =
      <(String method, String path, String? auth)>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await requestStream?.drain<void>();
    requests.add((
      options.method,
      options.path,
      options.headers['Authorization'] as String?,
    ));
    return ResponseBody.fromString(
      jsonEncode(<String, Object?>{
        'code': 'SUDO_MODE_REQUIRED',
        'has_mfa': false,
        'methods': <String, Object?>{'password': true},
      }),
      403,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Widget _wrapWithApp(ProviderContainer container, Widget home) {
  final colorTheme = buildDarkColorTheme();
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      navigatorKey: rootNavigatorKey,
      locale: kTestLocale,
      localizationsDelegates: fluxerLocalizationsDelegates,
      supportedLocales: FluxerLocalizations.supportedLocales,
      theme: buildFluxerTheme(
        colorTheme: colorTheme,
        textTheme: FluxerTextTheme.fromColors(colorTheme),
        layoutTheme: FluxerLayoutTheme.scaled(),
      ),
      home: home,
    ),
  );
}

void main() {
  testWidgets(
    'PasswordChangeSheet dismissed during updateCurrentUserPassword still applies replacement session, shows toast, reloads profile, and presents recovery kit without StateError',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(600, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final db.FluxerDatabase database = openTestDatabase();
      final _SlowUsersApi usersApi = _SlowUsersApi();
      final _RecordingGatewayConnection gateway = _RecordingGatewayConnection();
      final _RecordingAuthRepository authRepo = _RecordingAuthRepository();
      int loadProfileCalls = 0;

      final ProviderContainer container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: database,
          extra: [
            userSettingsViewModelProvider.overrideWith(
              () => _TestUserSettingsViewModel(
                initialState: const UserSettingsViewState(
                  userId: kTestAccountUserId,
                  username: 'neo',
                  displayName: 'Neo',
                  discriminator: '0001',
                  avatar: null,
                  avatarColor: null,
                  memberSince: null,
                  status: 'online',
                  messageDisplayCompact: false,
                  developerMode: false,
                  trustedDomains: <String>[],
                  usernameSignIn: true,
                ),
                onLoadProfile: () => loadProfileCalls++,
              ),
            ),
            fluxerClientProvider.overrideWithValue(_UsersTestClient(usersApi)),
            gatewayConnectionProvider.overrideWithValue(gateway),
            authRepositoryProvider.overrideWithValue(authRepo),
            fluxerAuthTokenProvider.overrideWith(_SeededAuthTokenNotifier.new),
          ],
        ),
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        _wrapWithApp(
          container,
          Scaffold(
            body: Consumer(
              builder: (BuildContext context, WidgetRef ref, _) => Center(
                child: ElevatedButton(
                  onPressed: () => PasswordChangeSheet.show(context, ref),
                  child: const Text('Change Password'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Change Password'));
      await tester.pumpAndSettle();

      final Finder fields = find.byType(EditableText);
      await tester.enterText(fields.at(0), 'new-secret-pass');
      await tester.enterText(fields.at(1), 'new-secret-pass');
      await tester.pump();

      final Finder submitButton = find.widgetWithText(
        FluxerButton,
        testL10n.passwordChangeSubmit,
      );
      await tester.ensureVisible(submitButton);
      await tester.pumpAndSettle();
      await tester.tap(submitButton);
      await tester.pump();

      // Dismiss the sheet while `updateCurrentUserPassword` is in flight.
      Navigator.of(rootNavigatorKey.currentContext!).pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(PasswordChangeSheet), findsNothing);

      usersApi.passwordCompleter.complete(
        const UserPasswordUpdateResponse(
          token: 'rot-tok-1',
          authSessionIdHash: 'hash-1',
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(tester.takeException(), isNull);
      expect(gateway.tokens, <String>['rot-tok-1']);
      expect(authRepo.persistedTokens, <String>['rot-tok-1']);
      expect(container.read(currentAuthSessionIdHashProvider), 'hash-1');
      expect(loadProfileCalls, 1);
      expect(
        container.read(toastProvider).single.toast.message,
        testL10n.passwordChangeSuccess,
      );
      expect(
        container.read(pendingRecoveryKitProvider)?.recoveryKey,
        'AAAA-BBBB-CCCC-DDDD-EEEE-FFFF-GGGG-HHHH',
      );
    },
  );

  testWidgets(
    'UsernameClaimAccountSheet unmounted during updateCurrentUser still applies replacement session, shows toast, reloads profile, and presents recovery kit without StateError',
    (WidgetTester tester) async {
      final db.FluxerDatabase database = openTestDatabase();
      final _SlowUsersApi usersApi = _SlowUsersApi();
      final _RecordingGatewayConnection gateway = _RecordingGatewayConnection();
      final _RecordingAuthRepository authRepo = _RecordingAuthRepository();
      final ValueNotifier<bool> mountSheet = ValueNotifier<bool>(true);
      addTearDown(mountSheet.dispose);
      int loadProfileCalls = 0;

      final ProviderContainer container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: database,
          extra: [
            userSettingsViewModelProvider.overrideWith(
              () => _TestUserSettingsViewModel(
                initialState: const UserSettingsViewState(
                  userId: kTestAccountUserId,
                  username: 'neo',
                  displayName: 'Neo',
                  discriminator: '0001',
                  avatar: null,
                  avatarColor: null,
                  memberSince: null,
                  status: 'online',
                  messageDisplayCompact: false,
                  developerMode: false,
                  trustedDomains: <String>[],
                ),
                onLoadProfile: () => loadProfileCalls++,
              ),
            ),
            fluxerClientProvider.overrideWithValue(_UsersTestClient(usersApi)),
            gatewayConnectionProvider.overrideWithValue(gateway),
            authRepositoryProvider.overrideWithValue(authRepo),
            fluxerAuthTokenProvider.overrideWith(_SeededAuthTokenNotifier.new),
          ],
        ),
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        _wrapWithApp(
          container,
          Scaffold(
            body: ValueListenableBuilder<bool>(
              valueListenable: mountSheet,
              builder: (_, bool mounted, _) => mounted
                  ? const UsernameClaimAccountSheet()
                  : const SizedBox.shrink(),
            ),
          ),
        ),
      );

      final Finder fields = find.byType(EditableText);
      await tester.enterText(fields.at(0), 'trinity');
      await tester.enterText(fields.at(1), 'claim-pass-1');
      await tester.enterText(fields.at(2), 'claim-pass-1');
      await tester.pump();

      await tester.ensureVisible(find.text(testL10n.claimAccount));
      await tester.pump();
      await tester.tap(find.text(testL10n.claimAccount));
      await tester.pump();

      // Unmount the sheet while `updateCurrentUser` is in flight.
      mountSheet.value = false;
      await tester.pump();

      usersApi.claimCompleter.complete(
        UserUpdateResponse.fromJson(<String, Object?>{
          'id': kTestAccountUserId,
          'username': 'trinity',
          'discriminator': '0002',
          'token': 'claim-tok',
          'auth_session_id_hash': 'claim-hash',
        }),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(tester.takeException(), isNull);
      expect(gateway.tokens, <String>['claim-tok']);
      expect(authRepo.persistedTokens, <String>['claim-tok']);
      expect(container.read(currentAuthSessionIdHashProvider), 'claim-hash');
      expect(loadProfileCalls, 1);
      expect(
        container.read(toastProvider).single.toast.message,
        testL10n.claimAccountSuccess,
      );
      expect(
        container.read(pendingRecoveryKitProvider)?.recoveryKey,
        'AAAA-BBBB-CCCC-DDDD-EEEE-FFFF-GGGG-HHHH',
      );
    },
  );

  testWidgets(
    'TotpEnableSheet and TotpDisableSheet dismissed mid-submit still show toasts, reload profile, and open BackupCodesSheet without StateError',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(600, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final db.FluxerDatabase database = openTestDatabase();
      final _SlowUsersApi usersApi = _SlowUsersApi();
      final _SlowTotpDisableAdapter disableAdapter = _SlowTotpDisableAdapter();
      final Dio disableDio = Dio()..httpClientAdapter = disableAdapter;
      int loadProfileCalls = 0;

      final ProviderContainer container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: database,
          extra: [
            userSettingsViewModelProvider.overrideWith(
              () => _TestUserSettingsViewModel(
                initialState: const UserSettingsViewState(
                  userId: kTestAccountUserId,
                  username: 'neo',
                  displayName: 'Neo',
                  discriminator: '0001',
                  avatar: null,
                  avatarColor: null,
                  memberSince: null,
                  status: 'online',
                  messageDisplayCompact: false,
                  developerMode: false,
                  trustedDomains: <String>[],
                  email: 'neo@example.com',
                ),
                onLoadProfile: () => loadProfileCalls++,
              ),
            ),
            fluxerClientProvider.overrideWithValue(_UsersTestClient(usersApi)),
            fluxerDioProvider.overrideWithValue(disableDio),
          ],
        ),
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        _wrapWithApp(
          container,
          Scaffold(
            body: Consumer(
              builder: (BuildContext context, WidgetRef ref, _) => Column(
                children: <Widget>[
                  ElevatedButton(
                    onPressed: () => TotpEnableSheet.show(context, ref),
                    child: const Text('Enable TOTP'),
                  ),
                  ElevatedButton(
                    onPressed: () => TotpDisableSheet.show(context, ref),
                    child: const Text('Disable TOTP'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      // 1. TotpEnableSheet: submit -> dismiss sheet -> complete -> verify toast,
      // profile reload, and BackupCodesSheet shown on root navigator.
      await tester.tap(find.text('Enable TOTP'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find
            .descendant(
              of: find.byType(TotpEnableSheet),
              matching: find.byType(EditableText),
            )
            .last,
        '123456',
      );
      await tester.pump();
      final Finder continueButton = find.widgetWithText(
        FluxerButton,
        testL10n.continueAction,
      );
      await tester.ensureVisible(continueButton);
      await tester.pumpAndSettle();
      await tester.tap(continueButton);
      await tester.pump();

      Navigator.of(rootNavigatorKey.currentContext!).pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(TotpEnableSheet), findsNothing);

      usersApi.totpEnableCompleter.complete(
        const MfaBackupCodesResponse(
          backupCodes: <MfaBackupCodesResponseBackupCodes>[
            MfaBackupCodesResponseBackupCodes(
              code: 'ABCD-EFGH',
              consumed: false,
            ),
          ],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(tester.takeException(), isNull);
      expect(loadProfileCalls, 1);
      expect(
        container.read(toastProvider).last.toast.message,
        testL10n.totpEnableSuccess,
      );
      expect(find.byType(BackupCodesSheet), findsOneWidget);
      expect(find.text('ABCD-EFGH'), findsOneWidget);

      // Dismiss BackupCodesSheet so we can test TotpDisableSheet cleanly.
      Navigator.of(rootNavigatorKey.currentContext!).pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // 2. TotpDisableSheet: submit -> dismiss sheet -> complete -> verify toast
      // and profile reload.
      await tester.tap(find.text('Disable TOTP'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(EditableText).first, '654321');
      await tester.pump();
      final Finder disableContinueButton = find.widgetWithText(
        FluxerButton,
        testL10n.continueAction,
      );
      await tester.ensureVisible(disableContinueButton);
      await tester.pumpAndSettle();
      await tester.tap(disableContinueButton);
      await tester.pump();
      await tester.pump();

      Navigator.of(rootNavigatorKey.currentContext!).pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(TotpDisableSheet), findsNothing);

      disableAdapter.disableCompleter.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(tester.takeException(), isNull);
      expect(loadProfileCalls, 2);
      expect(
        container.read(toastProvider).last.toast.message,
        testL10n.totpDisableSuccess,
      );
    },
  );

  testWidgets(
    'delayed PasswordChangeSheet response after account switch persists for initiating user without overwriting active user token, gateway, or epoch (F-136, F-150)',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(600, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final db.FluxerDatabase database = openTestDatabase();
      final _SlowUsersApi usersApi = _SlowUsersApi();
      final _RecordingGatewayConnection gateway = _RecordingGatewayConnection();
      final _RecordingAuthRepository authRepo = _RecordingAuthRepository();
      int loadProfileCalls = 0;

      final ProviderContainer container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: database,
          extra: [
            currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
            fluxerBaseUrlProvider.overrideWithValue('https://api.fluxer.test'),
            fluxerAuthTokenProvider.overrideWith(
              _EpochTrackingAuthTokenNotifier.new,
            ),
            userSettingsViewModelProvider.overrideWith(
              () => _TestUserSettingsViewModel(
                initialState: const UserSettingsViewState(
                  userId: 'u1',
                  username: 'alice',
                  displayName: 'Alice',
                  discriminator: '0001',
                  avatar: null,
                  avatarColor: null,
                  memberSince: null,
                  status: 'online',
                  messageDisplayCompact: false,
                  developerMode: false,
                  trustedDomains: <String>[],
                  usernameSignIn: true,
                ),
                onLoadProfile: () => loadProfileCalls++,
              ),
            ),
            fluxerClientProvider.overrideWithValue(_UsersTestClient(usersApi)),
            gatewayConnectionProvider.overrideWithValue(gateway),
            authRepositoryProvider.overrideWithValue(authRepo),
          ],
        ),
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      container
          .read(currentAuthSessionIdHashProvider.notifier)
          .update('hash-u1');

      await tester.pumpWidget(
        _wrapWithApp(
          container,
          Scaffold(
            body: Consumer(
              builder: (BuildContext context, WidgetRef ref, _) => Center(
                child: ElevatedButton(
                  onPressed: () => PasswordChangeSheet.show(context, ref),
                  child: const Text('Change Password'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Change Password'));
      await tester.pumpAndSettle();

      final Finder fields = find.byType(EditableText);
      await tester.enterText(fields.at(0), 'new-secret-pass');
      await tester.enterText(fields.at(1), 'new-secret-pass');
      await tester.pump();

      final Finder submitButton = find.widgetWithText(
        FluxerButton,
        testL10n.passwordChangeSubmit,
      );
      await tester.ensureVisible(submitButton);
      await tester.pumpAndSettle();
      await tester.tap(submitButton);
      await tester.pump();

      // Switch to u2 before u1's password-change response completes.
      container.read(currentUserIdProvider.notifier).set('u2');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u2', issuerBaseUrl: 'https://api.fluxer.test');
      await tester.pump();
      container
          .read(currentAuthSessionIdHashProvider.notifier)
          .update('hash-u2');
      final int epochBeforeResponse = container.read(
        forkAuthSessionEpochProvider,
      );

      usersApi.passwordCompleter.complete(
        const UserPasswordUpdateResponse(
          token: 'rot-tok-u1',
          authSessionIdHash: 'hash-u1-rotated',
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(container.read(fluxerAuthTokenProvider), 'tok-u2');
      expect(container.read(forkAuthSessionEpochProvider), epochBeforeResponse);
      expect(container.read(currentAuthSessionIdHashProvider), 'hash-u2');
      expect(gateway.tokens, isNot(contains('rot-tok-u1')));
      expect(authRepo.userPersistedTokens, <(String, String)>[
        ('u1', 'rot-tok-u1'),
      ]);
      expect(loadProfileCalls, 0);
      expect(container.read(toastProvider), isEmpty);
      expect(container.read(pendingRecoveryKitProvider), isNull);

      // Same-account replacement rotation updates u2's token without bumping epoch.
      final bool appliedLive = await applyReplacementSessionInContainer(
        container,
        token: 'rot-tok-u2',
        authSessionIdHash: 'hash-u2-rotated',
      );
      expect(appliedLive, isTrue);
      expect(container.read(fluxerAuthTokenProvider), 'rot-tok-u2');
      expect(container.read(forkAuthSessionEpochProvider), epochBeforeResponse);
      expect(
        container.read(currentAuthSessionIdHashProvider),
        'hash-u2-rotated',
      );
      expect(gateway.tokens, <String>['rot-tok-u2']);
      expect(authRepo.userPersistedTokens, <(String, String)>[
        ('u1', 'rot-tok-u1'),
        ('u2', 'rot-tok-u2'),
      ]);
      expect(authRepo.expectedPreviousTokens, <String?>[
        'old-tok-u1',
        'tok-u2',
      ]);
    },
  );

  test(
    'delayed password-change response after logout and same-user re-login does not overwrite newer token in ForkAuthRepository (F-136, F-169)',
    () async {
      final db.FluxerDatabase database = openTestDatabase();
      final DeviceDatabase device = openTestDeviceDatabase();
      final MapAuthTokenStorage tokenStorage = MapAuthTokenStorage();
      final _RecordingGatewayConnection gateway = _RecordingGatewayConnection();
      final Dio authDio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test'))
        ..httpClientAdapter = _LogoutStubAdapter();
      final ForkAuthRepository authRepo = ForkAuthRepository(
        FluxerClient(authDio, baseUrl: 'https://api.fluxer.test'),
        device,
        tokenStorage,
        readInstanceSnapshot: InstanceConfigSnapshot.officialDefault,
      );

      final ProviderContainer container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: database,
          extra: [
            currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
            fluxerBaseUrlProvider.overrideWithValue('https://api.fluxer.test'),
            fluxerAuthTokenProvider.overrideWith(
              _EpochTrackingAuthTokenNotifier.new,
            ),
            gatewayConnectionProvider.overrideWithValue(gateway),
            authRepositoryProvider.overrideWithValue(authRepo),
          ],
        ),
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      await tokenStorage.saveToken(userId: 'u1', token: 'old-tok-u1');
      await device.accountDao.saveTestAccount(userId: 'u1', username: 'alice');
      final ForkReplacementSessionOrigin origin =
          captureForkReplacementSessionOrigin(container);

      await authRepo.logout('u1');
      expect(await tokenStorage.readToken('u1'), isNull);

      await authRepo.login(email: 'alice@example.com', password: 'pw');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('fresh-tok-u1', issuerBaseUrl: 'https://api.fluxer.test');

      final bool applied = await applyReplacementSessionInContainer(
        container,
        token: 'stale-rot-u1',
        authSessionIdHash: 'hash-stale-u1',
        forkOrigin: origin,
      );

      expect(applied, isFalse);
      expect(container.read(fluxerAuthTokenProvider), 'fresh-tok-u1');
      expect(gateway.tokens, isEmpty);
      expect(await tokenStorage.readToken('u1'), 'fresh-tok-u1');
    },
  );

  testWidgets(
    'SudoInterceptor retry for PasswordChangeSheet is cancelled before sending next account token after account switch (F-157)',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(600, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final db.FluxerDatabase database = openTestDatabase();
      final _SudoPasswordRetryAdapter adapter = _SudoPasswordRetryAdapter();
      final Completer<Map<String, dynamic>?> sudoCompleter =
          Completer<Map<String, dynamic>?>();
      final Completer<void> sudoShown = Completer<void>();

      late ProviderContainer container;
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapter;
      dio.interceptors.addAll(<Interceptor>[
        SessionAuthInterceptor(
          readToken: () => container.read(fluxerAuthTokenProvider),
          readCurrentUserId: () => container.read(currentUserIdProvider),
          readSessionEpoch: () => container.read(forkAuthSessionEpochProvider),
        ),
        SudoInterceptor(
          dio: dio,
          showSudoSheet: (_) {
            if (!sudoShown.isCompleted) {
              sudoShown.complete();
            }
            return sudoCompleter.future;
          },
        ),
      ]);
      final FluxerClient realClient = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );

      container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: database,
          extra: [
            currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
            fluxerBaseUrlProvider.overrideWithValue(
              'https://api.fluxer.test/v1',
            ),
            fluxerAuthTokenProvider.overrideWith(
              _EpochTrackingAuthTokenNotifier.new,
            ),
            userSettingsViewModelProvider.overrideWith(
              () => _TestUserSettingsViewModel(
                initialState: const UserSettingsViewState(
                  userId: 'u1',
                  username: 'alice',
                  displayName: 'Alice',
                  discriminator: '0001',
                  avatar: null,
                  avatarColor: null,
                  memberSince: null,
                  status: 'online',
                  messageDisplayCompact: false,
                  developerMode: false,
                  trustedDomains: <String>[],
                  usernameSignIn: true,
                ),
              ),
            ),
            fluxerClientProvider.overrideWithValue(realClient),
            fluxerDioProvider.overrideWithValue(dio),
          ],
        ),
      );
      addTearDown(container.dispose);
      container.read(currentUserIdProvider.notifier).set('u1');

      await tester.pumpWidget(
        _wrapWithApp(
          container,
          Scaffold(
            body: Consumer(
              builder: (BuildContext context, WidgetRef ref, _) =>
                  ElevatedButton(
                    onPressed: () => PasswordChangeSheet.show(context, ref),
                    child: const Text('Change Password'),
                  ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Change Password'));
      await tester.pumpAndSettle();

      final Finder fields = find.byType(EditableText);
      await tester.enterText(fields.at(0), 'new-secret-pass');
      await tester.enterText(fields.at(1), 'new-secret-pass');
      await tester.pump();
      final Finder submitButton = find.widgetWithText(
        FluxerButton,
        testL10n.passwordChangeSubmit,
      );
      await tester.ensureVisible(submitButton);
      await tester.pumpAndSettle();
      await tester.tap(submitButton);
      for (int i = 0; i < 40 && !sudoShown.isCompleted; i++) {
        await tester.pump(const Duration(milliseconds: 10));
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      }
      expect(sudoShown.isCompleted, isTrue);

      container.read(currentUserIdProvider.notifier).set('u2');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u2', issuerBaseUrl: 'https://api.fluxer.test/v1');
      sudoCompleter.complete(<String, dynamic>{'password': 'old-password'});
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(adapter.requests, hasLength(1));
      expect(adapter.requests.single.$3, 'old-tok-u1');
    },
  );

  testWidgets(
    'recovery kit creation and presentation abort on account switch during loadProfile() or createRecoveryKit() (F-158, F-168)',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(600, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final db.FluxerDatabase database = openTestDatabase();
      final Completer<void> loadProfileCompleter = Completer<void>();
      final Completer<void> loadProfileStarted = Completer<void>();
      final _SlowUsersApi usersApi = _SlowUsersApi();
      final _RecordingAuthRepository authRepo = _RecordingAuthRepository();

      final ProviderContainer container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: database,
          extra: [
            currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
            fluxerBaseUrlProvider.overrideWithValue('https://api.fluxer.test'),
            fluxerAuthTokenProvider.overrideWith(
              _EpochTrackingAuthTokenNotifier.new,
            ),
            userSettingsViewModelProvider.overrideWith(
              () => _TestUserSettingsViewModel(
                initialState: const UserSettingsViewState(
                  userId: 'u1',
                  username: 'alice',
                  displayName: 'Alice',
                  discriminator: '0001',
                  avatar: null,
                  avatarColor: null,
                  memberSince: null,
                  status: 'online',
                  messageDisplayCompact: false,
                  developerMode: false,
                  trustedDomains: <String>[],
                  usernameSignIn: true,
                ),
                onLoadProfileAsync: () {
                  if (!loadProfileStarted.isCompleted) {
                    loadProfileStarted.complete();
                  }
                  return loadProfileCompleter.future;
                },
              ),
            ),
            fluxerClientProvider.overrideWithValue(_UsersTestClient(usersApi)),
            gatewayConnectionProvider.overrideWithValue(
              _RecordingGatewayConnection(),
            ),
            authRepositoryProvider.overrideWithValue(authRepo),
          ],
        ),
      );
      addTearDown(container.dispose);

      // Part 1: switch during loadProfile() aborts before createRecoveryKit.
      container.read(currentUserIdProvider.notifier).set('u1');
      await tester.pumpWidget(
        _wrapWithApp(
          container,
          Scaffold(
            body: Consumer(
              builder: (BuildContext context, WidgetRef ref, _) =>
                  ElevatedButton(
                    onPressed: () => PasswordChangeSheet.show(context, ref),
                    child: const Text('Change Password'),
                  ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Change Password'));
      await tester.pumpAndSettle();
      final Finder fields = find.byType(EditableText);
      await tester.enterText(fields.at(0), 'new-secret-pass');
      await tester.enterText(fields.at(1), 'new-secret-pass');
      await tester.pump();
      final Finder submitButton = find.widgetWithText(
        FluxerButton,
        testL10n.passwordChangeSubmit,
      );
      await tester.ensureVisible(submitButton);
      await tester.pumpAndSettle();
      await tester.tap(submitButton);
      await tester.pump();
      usersApi.passwordCompleter.complete(
        const UserPasswordUpdateResponse(
          token: 'rot-tok-u1',
          authSessionIdHash: 'hash-u1-rot',
        ),
      );
      for (int i = 0; i < 40 && !loadProfileStarted.isCompleted; i++) {
        await tester.pump(const Duration(milliseconds: 10));
      }
      expect(loadProfileStarted.isCompleted, isTrue);

      container.read(currentUserIdProvider.notifier).set('u2');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u2', issuerBaseUrl: 'https://api.fluxer.test');
      loadProfileCompleter.complete();
      await tester.pumpAndSettle();

      expect(usersApi.createRecoveryKitCalls, 0);
      expect(container.read(pendingRecoveryKitProvider), isNull);

      // Part 2: switch while createRecoveryKit() is in-flight prevents present().
      container.read(currentUserIdProvider.notifier).set('u1');
      final ForkReplacementSessionOrigin kitOrigin =
          captureForkReplacementSessionOrigin(container);
      final Completer<RecoveryKitCreateResponse> kitCompleter =
          Completer<RecoveryKitCreateResponse>();
      usersApi.recoveryKitCompleter = kitCompleter;
      final Future<void> kitFuture = container
          .read(pendingRecoveryKitProvider.notifier)
          .forkCreateAndPresent(
            forkOrigin: kitOrigin,
            reason: RecoveryKitReason.replaced,
            password: 'pw',
          );
      await tester.pump();
      expect(usersApi.createRecoveryKitCalls, 1);

      container.read(currentUserIdProvider.notifier).set('u2');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u2', issuerBaseUrl: 'https://api.fluxer.test');
      kitCompleter.complete(
        RecoveryKitCreateResponse(
          recoveryKey: 'STALE-KEY-U1',
          createdAt: DateTime.utc(2026, 11, 27),
        ),
      );
      await kitFuture;
      await tester.pump();

      expect(container.read(pendingRecoveryKitProvider), isNull);
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'separate ForkAuthRepository instances sharing one AuthTokenStorage serialize user token writes so stale rotation cannot overwrite fresh login (F-136, F-169)',
    () async {
      final DeviceDatabase device = openTestDeviceDatabase();
      await device.accountDao.saveTestAccount(userId: 'u1');
      final _DelayedAuthTokenStorage storage = _DelayedAuthTokenStorage();
      await storage.saveToken(userId: 'u1', token: 'old-tok-u1');

      final ForkAuthRepository repoA = ForkAuthRepository(
        FluxerClient(
          Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1')),
          baseUrl: 'https://api.fluxer.test/v1',
        ),
        device,
        storage,
        readInstanceSnapshot: InstanceConfigSnapshot.officialDefault,
      );
      final Dio loginDio =
          Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
            ..httpClientAdapter = const _LoginSuccessAdapter(
              userId: 'u1',
              token: 'fresh-tok-u1',
            );
      final ForkAuthRepository repoB = ForkAuthRepository(
        FluxerClient(loginDio, baseUrl: 'https://api.fluxer.test/v1'),
        device,
        storage,
        readInstanceSnapshot: InstanceConfigSnapshot.officialDefault,
      );

      // Pause repoA while holding the storage-level lock before writing.
      final Completer<void> readReached = Completer<void>();
      final Completer<void> readGate = Completer<void>();
      storage
        ..readReached = readReached
        ..readGate = readGate;

      final Future<bool> staleFirst = repoA.forkPersistRotatedTokenForUser(
        userId: 'u1',
        token: 'stale-rot-1',
        expectedPreviousToken: 'old-tok-u1',
      );
      await readReached.future;

      bool loginCompleted = false;
      final Future<LoginResult> loginFuture = repoB
          .login(email: 'alice@example.com', password: 'pw')
          .whenComplete(() => loginCompleted = true);
      await pumpEventQueue();
      expect(loginCompleted, isFalse);

      readGate.complete();
      expect(await staleFirst, isTrue);
      expect(await loginFuture, isA<LoginSuccess>());
      expect(storage.tokens['u1'], 'fresh-tok-u1');

      // Reverse order: repoB saves a fresh login paused inside its lock while
      // repoA attempts a stale expected-previous-token write; repoA waits for
      // repoB's lock and aborts instead of overwriting.
      final Completer<void> saveReached = Completer<void>();
      final Completer<void> saveGate = Completer<void>();
      storage
        ..pauseSaveToken = 'fresh-tok-2'
        ..saveReached = saveReached
        ..saveGate = saveGate;
      final Dio loginDio2 =
          Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
            ..httpClientAdapter = const _LoginSuccessAdapter(
              userId: 'u1',
              token: 'fresh-tok-2',
            );
      final ForkAuthRepository repoB2 = ForkAuthRepository(
        FluxerClient(loginDio2, baseUrl: 'https://api.fluxer.test/v1'),
        device,
        storage,
        readInstanceSnapshot: InstanceConfigSnapshot.officialDefault,
      );

      final Future<LoginResult> freshSecond = repoB2.login(
        email: 'alice@example.com',
        password: 'pw',
      );
      await saveReached.future;

      bool staleSecondDone = false;
      final Future<bool> staleSecond = repoA
          .forkPersistRotatedTokenForUser(
            userId: 'u1',
            token: 'stale-rot-2',
            expectedPreviousToken: 'fresh-tok-u1',
          )
          .whenComplete(() => staleSecondDone = true);
      await pumpEventQueue();
      expect(staleSecondDone, isFalse);

      saveGate.complete();
      expect(await freshSecond, isA<LoginSuccess>());
      expect(await staleSecond, isFalse);
      expect(storage.tokens['u1'], 'fresh-tok-2');
    },
  );

  test(
    'applyReplacementSessionInContainer persists after in-session forkRotateToken microtask race, tracks SudoInterceptor dispatched tokens across account switch, and aborts live mutation when storage rejects (F-173, F-183, F-186)',
    () async {
      final db.FluxerDatabase database = openTestDatabase();
      final DeviceDatabase device = openTestDeviceDatabase();
      await device.accountDao.saveTestAccount(userId: 'u1');
      final MapAuthTokenStorage storage = MapAuthTokenStorage();
      await storage.saveToken(userId: 'u1', token: 'tok-1');

      final ForkAuthRepository realAuthRepo = ForkAuthRepository(
        FluxerClient(
          Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1')),
          baseUrl: 'https://api.fluxer.test/v1',
        ),
        device,
        storage,
        readInstanceSnapshot: InstanceConfigSnapshot.officialDefault,
      );
      final _RecordingGatewayConnection gateway = _RecordingGatewayConnection();

      final ProviderContainer container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: database,
          extra: [
            currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
            fluxerBaseUrlProvider.overrideWithValue('https://api.fluxer.test'),
            fluxerAuthTokenProvider.overrideWith(
              _EpochTrackingAuthTokenNotifier.new,
            ),
            gatewayConnectionProvider.overrideWithValue(gateway),
            authRepositoryProvider.overrideWithValue(realAuthRepo),
          ],
        ),
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-1', issuerBaseUrl: 'https://api.fluxer.test');
      container
          .read(currentAuthSessionIdHashProvider.notifier)
          .update('hash-1');

      // 1. In-session rotation + unawaited persistRotatedToken microtask race.
      final ForkReplacementSessionOrigin raceOrigin =
          captureForkReplacementSessionOrigin(container);
      container
          .read(fluxerAuthTokenProvider.notifier)
          .forkRotateToken('tok-2', issuerBaseUrl: 'https://api.fluxer.test');
      unawaited(realAuthRepo.persistRotatedToken(userId: 'u1', token: 'tok-2'));

      final bool appliedAfterRace = await applyReplacementSessionInContainer(
        container,
        forkOrigin: raceOrigin,
        token: 'pwd-tok-3',
        authSessionIdHash: 'hash-3',
      );
      expect(appliedAfterRace, isTrue);
      expect(await storage.readToken('u1'), 'pwd-tok-3');
      expect(container.read(fluxerAuthTokenProvider), 'pwd-tok-3');
      expect(container.read(currentAuthSessionIdHashProvider), 'hash-3');

      // 2. Dispatched SSO-rotated token through real SessionAuthInterceptor +
      // SudoInterceptor followed by account switch u1 -> u2.
      final ForkReplacementSessionOrigin sudoOrigin =
          captureForkReplacementSessionOrigin(container);
      final _SudoTokenRotationAdapter sudoAdapter = _SudoTokenRotationAdapter();
      final Dio sudoDio = Dio(
        BaseOptions(baseUrl: 'https://api.fluxer.test/v1'),
      )..httpClientAdapter = sudoAdapter;
      sudoDio.interceptors.add(
        SessionAuthInterceptor(
          readCurrentUserId: () => container.read(currentUserIdProvider),
          readSessionEpoch: () => container.read(forkAuthSessionEpochProvider),
          readToken: () => container.read(fluxerAuthTokenProvider),
          readTokenBaseUrl: () =>
              container.read(fluxerAuthTokenProvider.notifier).issuerBaseUrl,
        ),
      );
      sudoDio.interceptors.add(
        SudoInterceptor(
          dio: sudoDio,
          showSudoSheet: (_) async {
            container
                .read(fluxerAuthTokenProvider.notifier)
                .forkRotateToken(
                  'sudo-tok-2',
                  issuerBaseUrl: 'https://api.fluxer.test',
                );
            await realAuthRepo.persistRotatedToken(
              userId: 'u1',
              token: 'sudo-tok-2',
            );
            return const <String, dynamic>{kSudoSsoReauthedKey: true};
          },
        ),
      );

      final Response<dynamic> retriedResponse =
          await forkRunWithExpectedSession<Response<dynamic>>(
            userId: sudoOrigin.userId,
            sessionEpoch: sudoOrigin.sessionEpoch,
            dispatchedTokens: sudoOrigin.acceptedPreviousTokens,
            action: () => sudoDio.post<dynamic>(
              '/users/@me/password',
              options: forkSessionExtraOptions(),
            ),
          );
      expect(retriedResponse.statusCode, 200);
      expect(sudoAdapter.seenAuthHeaders, <String?>['pwd-tok-3', 'sudo-tok-2']);
      expect(sudoOrigin.acceptedPreviousTokens, contains('sudo-tok-2'));

      container.read(currentUserIdProvider.notifier).set('u2');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u2', issuerBaseUrl: 'https://api.fluxer.test');
      container
          .read(currentAuthSessionIdHashProvider.notifier)
          .update('hash-u2');

      final bool appliedPostSwitch = await applyReplacementSessionInContainer(
        container,
        forkOrigin: sudoOrigin,
        token: 'pwd-tok-4',
        authSessionIdHash: 'hash-4',
      );
      expect(appliedPostSwitch, isFalse);
      expect(await storage.readToken('u1'), 'pwd-tok-4');
      expect(container.read(fluxerAuthTokenProvider), 'tok-u2');
      expect(container.read(currentAuthSessionIdHashProvider), 'hash-u2');

      // 3. Persistence returning false refuses to mutate live providers.
      final _RecordingAuthRepository rejectingRepo = _RecordingAuthRepository()
        ..persistResult = false;
      final _RecordingGatewayConnection rejectingGateway =
          _RecordingGatewayConnection();
      final ProviderContainer rejectContainer = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: database,
          extra: [
            currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
            fluxerBaseUrlProvider.overrideWithValue('https://api.fluxer.test'),
            fluxerAuthTokenProvider.overrideWith(
              _EpochTrackingAuthTokenNotifier.new,
            ),
            gatewayConnectionProvider.overrideWithValue(rejectingGateway),
            authRepositoryProvider.overrideWithValue(rejectingRepo),
          ],
        ),
      );
      addTearDown(rejectContainer.dispose);
      rejectContainer.read(currentUserIdProvider.notifier).set('u1');
      rejectContainer
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('live-tok', issuerBaseUrl: 'https://api.fluxer.test');
      rejectContainer
          .read(currentAuthSessionIdHashProvider.notifier)
          .update('live-hash');

      final bool rejectedResult = await applyReplacementSessionInContainer(
        rejectContainer,
        token: 'dropped-tok',
        authSessionIdHash: 'dropped-hash',
      );
      expect(rejectedResult, isFalse);
      expect(rejectContainer.read(fluxerAuthTokenProvider), 'live-tok');
      expect(
        rejectContainer.read(currentAuthSessionIdHashProvider),
        'live-hash',
      );
      expect(rejectingGateway.tokens, isEmpty);
    },
  );

  test(
    'real UserSettingsViewModel.loadProfile skips applying private profile and entitlements after account switch while still applying when same session stays active (F-174, F-191)',
    () async {
      final db.FluxerDatabase database = openTestDatabase();
      final _DelayedProfileUsersApi usersApi = _DelayedProfileUsersApi();
      final ProviderContainer container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: database,
          extra: [
            currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
            userSettingsViewModelProvider.overrideWith(
              UserSettingsViewModel.new,
            ),
            fluxerBaseUrlProvider.overrideWithValue('https://api.fluxer.test'),
            fluxerAuthTokenProvider.overrideWith(
              _EpochTrackingAuthTokenNotifier.new,
            ),
            fluxerClientProvider.overrideWithValue(_UsersTestClient(usersApi)),
          ],
        ),
      );
      addTearDown(container.dispose);

      container.listen<UserSettingsViewState>(
        userSettingsViewModelProvider,
        (_, _) {},
        fireImmediately: true,
      );

      container.read(currentUserIdProvider.notifier).set('u1');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u1', issuerBaseUrl: 'https://api.fluxer.test');

      final Completer<UserPrivateResponse> staleCompleter =
          Completer<UserPrivateResponse>();
      usersApi.nextCompleter = staleCompleter;
      final Future<void> u1Load = container
          .read(userSettingsViewModelProvider.notifier)
          .loadProfile();

      container.read(currentUserIdProvider.notifier).set('u2');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u2', issuerBaseUrl: 'https://api.fluxer.test');
      expect(container.read(userSettingsViewModelProvider).userId, 'u2');

      staleCompleter.complete(
        _privateUserFixture(
          'u1',
          email: 'alice@example.com',
          mfaEnabled: true,
          premiumType: UserPremiumTypes.subscription,
          traits: const <String>['premium'],
        ),
      );
      await u1Load;
      await pumpEventQueue();

      final UserSettingsViewState u2State = container.read(
        userSettingsViewModelProvider,
      );
      expect(u2State.userId, 'u2');
      expect(u2State.email, isNull);
      expect(u2State.mfaEnabled, isFalse);
      expect(u2State.isPremium, isFalse);
      expect(
        container
            .read(currentUserEntitlementsProvider('u2'))
            .isEffectivelyPremium,
        isFalse,
      );

      // Same-session loadProfile applies private profile and entitlements.
      final Completer<UserPrivateResponse> activeCompleter =
          Completer<UserPrivateResponse>();
      usersApi.nextCompleter = activeCompleter;
      final Future<void> u2Load = container
          .read(userSettingsViewModelProvider.notifier)
          .loadProfile();
      activeCompleter.complete(
        _privateUserFixture(
          'u2',
          email: 'bob@example.com',
          mfaEnabled: true,
          premiumType: UserPremiumTypes.subscription,
          traits: const <String>['premium'],
        ),
      );
      await u2Load;
      await pumpEventQueue();

      final UserSettingsViewState updatedU2 = container.read(
        userSettingsViewModelProvider,
      );
      expect(updatedU2.email, 'bob@example.com');
      expect(updatedU2.mfaEnabled, isTrue);
      expect(updatedU2.isPremium, isTrue);
      expect(
        container
            .read(currentUserEntitlementsProvider('u2'))
            .isEffectivelyPremium,
        isTrue,
      );
    },
  );

  testWidgets(
    'PendingRecoveryKit.createAndPresent and RecoveryKitGate reminder abort across account switch before publishing key (F-189)',
    (WidgetTester tester) async {
      final db.FluxerDatabase database = openTestDatabase();
      final _SlowUsersApi usersApi = _SlowUsersApi()
        ..recoveryKitCompleter = Completer<RecoveryKitCreateResponse>();
      final GoRouter router = GoRouter(
        navigatorKey: rootNavigatorKey,
        initialLocation: '/',
        routes: <RouteBase>[
          GoRoute(
            path: '/',
            builder: (_, _) =>
                const RecoveryKitGate(child: Scaffold(body: SizedBox.shrink())),
          ),
        ],
      );
      addTearDown(router.dispose);

      final ProviderContainer container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: database,
          extra: [
            currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
            fluxerBaseUrlProvider.overrideWithValue('https://api.fluxer.test'),
            fluxerAuthTokenProvider.overrideWith(
              _EpochTrackingAuthTokenNotifier.new,
            ),
            fluxerClientProvider.overrideWithValue(_UsersTestClient(usersApi)),
            appStartupProvider.overrideWith(_ReadyAppStartup.new),
            authStateProvider.overrideWith(_AuthedState.new),
            fluxerRouterProvider.overrideWithValue(router),
            recoveryKitStatusProvider.overrideWith(
              (Ref ref) => const RecoveryKitStatusResponse(
                hasRecoveryKit: false,
                createdAt: null,
              ),
            ),
            userSettingsViewModelProvider.overrideWith(
              () => _TestUserSettingsViewModel(
                initialState: const UserSettingsViewState(
                  userId: 'u1',
                  username: 'alice',
                  displayName: 'Alice',
                  discriminator: '0001',
                  avatar: null,
                  avatarColor: null,
                  memberSince: null,
                  status: 'online',
                  messageDisplayCompact: false,
                  developerMode: false,
                  trustedDomains: <String>[],
                  usernameSignIn: true,
                  isProfileLoaded: true,
                  passwordLastChangedAt: '2026-11-27T00:00:00.000Z',
                ),
              ),
            ),
          ],
        ),
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u1', issuerBaseUrl: 'https://api.fluxer.test');

      // 1. Direct createAndPresent aborted by account switch while pending.
      final Future<void> directCreate = container
          .read(pendingRecoveryKitProvider.notifier)
          .createAndPresent(reason: RecoveryKitReason.created);
      container.read(currentUserIdProvider.notifier).set('u2');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u2', issuerBaseUrl: 'https://api.fluxer.test');
      usersApi.recoveryKitCompleter!.complete(
        RecoveryKitCreateResponse(
          recoveryKey: 'STALE-DIRECT-KEY',
          createdAt: DateTime.utc(2026, 11, 27),
        ),
      );
      await directCreate;
      expect(container.read(pendingRecoveryKitProvider), isNull);

      // 2. RecoveryKitGate reminder confirmation followed by switch mid-request.
      container.read(currentUserIdProvider.notifier).set('u1');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u1', issuerBaseUrl: 'https://api.fluxer.test');
      usersApi
        ..createRecoveryKitCalls = 0
        ..recoveryKitCompleter = Completer<RecoveryKitCreateResponse>();

      await container.read(appStartupProvider.future);
      final colorTheme = buildDarkColorTheme();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            routerConfig: router,
            locale: kTestLocale,
            localizationsDelegates: fluxerLocalizationsDelegates,
            supportedLocales: FluxerLocalizations.supportedLocales,
            theme: buildFluxerTheme(
              colorTheme: colorTheme,
              textTheme: FluxerTextTheme.fromColors(colorTheme),
              layoutTheme: FluxerLayoutTheme.scaled(),
            ),
          ),
        ),
      );
      container.read(gatewayReadyProvider.notifier).setReady();
      await tester.pump();
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();

      final Finder createBtn = find.text(testL10n.recoveryKitCreate);
      expect(createBtn, findsOneWidget);
      await tester.tap(createBtn);
      await tester.pump();
      expect(usersApi.createRecoveryKitCalls, 1);

      container.read(currentUserIdProvider.notifier).set('u2');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u2', issuerBaseUrl: 'https://api.fluxer.test');
      usersApi.recoveryKitCompleter!.complete(
        RecoveryKitCreateResponse(
          recoveryKey: 'STALE-GATE-KEY',
          createdAt: DateTime.utc(2026, 11, 27),
        ),
      );
      await tester.pumpAndSettle();

      expect(container.read(pendingRecoveryKitProvider), isNull);
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'overlapping persistRotatedToken and forkPersistSessionTokenForUser serialize without registration deadlock (F-173, F-192, F-202)',
    () async {
      final DeviceDatabase device = openTestDeviceDatabase();
      final _StrictStorageStub storage = _StrictStorageStub();
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test'));
      final ForkAuthRepository authRepo = ForkAuthRepository(
        FluxerClient(dio, baseUrl: 'https://api.fluxer.test'),
        device,
        storage,
        readInstanceSnapshot: InstanceConfigSnapshot.officialDefault,
      );

      await device.accountDao.saveTestAccount(userId: 'u1', username: 'alice');
      await storage.saveToken(userId: 'u1', token: 'old-tok-u1');
      storage.yieldOnSave = true;

      final Future<void> activeRotateFuture = authRepo.persistRotatedToken(
        userId: 'u1',
        token: 'tok-2',
      );
      final Future<ForkTokenPersistOutcome> sessionRotateFuture = authRepo
          .forkPersistSessionTokenForUser(
            userId: 'u1',
            token: 'pwd-tok-3',
            expectedPreviousTokens: <String>{'old-tok-u1', 'tok-2'},
          );

      final ForkTokenPersistOutcome outcome = await sessionRotateFuture;
      await activeRotateFuture;

      expect(outcome, ForkTokenPersistOutcome.persisted);
      expect(await storage.readToken('u1'), 'pwd-tok-3');
    },
  );

  // Each loaded account has a container, a repository and a token storage of
  // its own; they share the device database (tyne-chat/tyne#1299).
  test("a new token is stored although the account's container closes while "
      'the server answers', () async {
    final DeviceDatabase device = openTestDeviceDatabase();
    final _StrictStorageStub storage = _StrictStorageStub();
    final ProviderContainer container = ProviderContainer(
      overrides: coreTestProviderOverrides(
        database: openTestDatabase(),
        extra: [
          currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
          fluxerBaseUrlProvider.overrideWithValue('https://api.fluxer.test'),
          fluxerAuthTokenProvider.overrideWith(
            _EpochTrackingAuthTokenNotifier.new,
          ),
          gatewayConnectionProvider.overrideWithValue(
            _RecordingGatewayConnection(),
          ),
          authRepositoryProvider.overrideWithValue(
            _authRepository(device, storage),
          ),
        ],
      ),
    );
    addTearDown(container.dispose);
    container.read(currentUserIdProvider.notifier).set('u1');
    await device.accountDao.saveTestAccount(userId: 'u1', username: 'alice');
    await storage.saveToken(userId: 'u1', token: 'old-tok-u1');
    final ForkReplacementSessionOrigin origin =
        captureForkReplacementSessionOrigin(container);

    container.dispose();
    final bool shown = await applyReplacementSessionInContainer(
      container,
      token: 'new-tok-u1',
      authSessionIdHash: 'hash',
      forkOrigin: origin,
    );

    expect(shown, isFalse, reason: 'nothing is left to show it to');
    expect(await storage.readToken('u1'), 'new-tok-u1');
  });

  test('two repositories on one device take turns with an account', () async {
    final DeviceDatabase device = openTestDeviceDatabase();
    final MapAuthTokenStorage tokens = MapAuthTokenStorage();
    final _SharedTokens first = _SharedTokens(tokens);
    final _SharedTokens second = _SharedTokens(tokens);
    await device.accountDao.saveTestAccount(userId: 'u1', username: 'alice');
    await tokens.saveToken(userId: 'u1', token: 'old-tok-u1');
    first.saveGate = Completer<void>();

    final Future<void> rotation = _authRepository(
      device,
      first,
    ).persistRotatedToken(userId: 'u1', token: 'new-tok-u1');
    await waitUntil(() => first.saves == 1, 'the first repository to save');
    final Future<void> removal = _authRepository(
      device,
      second,
    ).removeStoredAccount('u1');
    await pumpEventQueue();
    expect(second.deletes, 0, reason: 'it waits for the save');

    first.saveGate!.complete();
    await Future.wait<void>(<Future<void>>[rotation, removal]);

    expect(await tokens.readToken('u1'), isNull);
  });

  test(
    'gateway rotation queued behind paused password rotation inherits accepted token and wins storage and memory (F-194)',
    () async {
      final db.FluxerDatabase database = openTestDatabase();
      final DeviceDatabase device = openTestDeviceDatabase();
      final _DelayedAuthTokenStorage storage = _DelayedAuthTokenStorage();
      final _RecordingGatewayConnection gateway = _RecordingGatewayConnection();
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test'));
      final ForkAuthRepository authRepo = ForkAuthRepository(
        FluxerClient(dio, baseUrl: 'https://api.fluxer.test'),
        device,
        storage,
        readInstanceSnapshot: InstanceConfigSnapshot.officialDefault,
      );
      final ProviderContainer container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: database,
          extra: [
            currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
            fluxerBaseUrlProvider.overrideWithValue('https://api.fluxer.test'),
            fluxerAuthTokenProvider.overrideWith(
              _EpochTrackingAuthTokenNotifier.new,
            ),
            gatewayConnectionProvider.overrideWithValue(gateway),
            authRepositoryProvider.overrideWithValue(authRepo),
          ],
        ),
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      await device.accountDao.saveTestAccount(userId: 'u1', username: 'alice');
      await storage.saveToken(userId: 'u1', token: 'old-tok-u1');
      final ForkReplacementSessionOrigin origin =
          captureForkReplacementSessionOrigin(container);

      final Completer<void> saveReached = Completer<void>();
      final Completer<void> saveGate = Completer<void>();
      storage
        ..pauseSaveToken = 'pwd-tok-P'
        ..saveReached = saveReached
        ..saveGate = saveGate;

      final Future<bool> pwdFuture = applyReplacementSessionInContainer(
        container,
        token: 'pwd-tok-P',
        authSessionIdHash: 'hash-p',
        forkOrigin: origin,
      );
      await saveReached.future;

      final Future<bool> gwFuture = forkApplyGatewayTokenRotation(
        container,
        forkOrigin: origin,
        token: 'gw-tok-G',
        gatewayConnection: gateway,
      );
      saveGate.complete();

      expect(await pwdFuture, isTrue);
      expect(await gwFuture, isTrue);
      expect(await storage.readToken('u1'), 'gw-tok-G');
      expect(container.read(fluxerAuthTokenProvider), 'gw-tok-G');
      expect(gateway.tokens.last, 'gw-tok-G');
    },
  );

  test(
    'stale SSO in-session token rotation rejects after same-user epoch bump (F-193)',
    () async {
      final db.FluxerDatabase database = openTestDatabase();
      final DeviceDatabase device = openTestDeviceDatabase();
      final MapAuthTokenStorage storage = MapAuthTokenStorage();
      final _RecordingGatewayConnection gateway = _RecordingGatewayConnection();
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test'));
      final ForkAuthRepository authRepo = ForkAuthRepository(
        FluxerClient(dio, baseUrl: 'https://api.fluxer.test'),
        device,
        storage,
        readInstanceSnapshot: InstanceConfigSnapshot.officialDefault,
      );
      final ProviderContainer container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: database,
          extra: [
            currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
            fluxerBaseUrlProvider.overrideWithValue('https://api.fluxer.test'),
            fluxerAuthTokenProvider.overrideWith(
              _EpochTrackingAuthTokenNotifier.new,
            ),
            gatewayConnectionProvider.overrideWithValue(gateway),
            authRepositoryProvider.overrideWithValue(authRepo),
          ],
        ),
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      await device.accountDao.saveTestAccount(userId: 'u1', username: 'alice');
      await storage.saveToken(userId: 'u1', token: 'old-tok-u1');
      final ForkReplacementSessionOrigin ssoOrigin =
          captureForkReplacementSessionOrigin(container);

      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('relogin-tok-u1', issuerBaseUrl: 'https://api.fluxer.test');
      await storage.saveToken(userId: 'u1', token: 'relogin-tok-u1');

      final bool applied = await forkApplyInSessionTokenRotation(
        container,
        forkOrigin: ssoOrigin,
        token: 'sso-stale',
      );

      expect(applied, isFalse);
      expect(container.read(fluxerAuthTokenProvider), 'relogin-tok-u1');
      expect(await storage.readToken('u1'), 'relogin-tok-u1');
      expect(gateway.tokens, isEmpty);
    },
  );

  test(
    'removeStoredAccount serializes behind in-flight token rotation and leaves account deleted (F-204)',
    () async {
      final DeviceDatabase device = openTestDeviceDatabase();
      final _DelayedAuthTokenStorage storage = _DelayedAuthTokenStorage();
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test'));
      final ForkAuthRepository authRepo = ForkAuthRepository(
        FluxerClient(dio, baseUrl: 'https://api.fluxer.test'),
        device,
        storage,
        readInstanceSnapshot: InstanceConfigSnapshot.officialDefault,
      );

      await device.accountDao.saveTestAccount(userId: 'u1', username: 'alice');
      await storage.saveToken(userId: 'u1', token: 'old-tok-u1');

      final Completer<void> readReached = Completer<void>();
      final Completer<void> readGate = Completer<void>();
      storage
        ..readReached = readReached
        ..readGate = readGate;

      final Future<ForkTokenPersistOutcome> persistFuture = authRepo
          .forkPersistSessionTokenForUser(
            userId: 'u1',
            token: 'rot-tok',
            expectedPreviousToken: 'old-tok-u1',
          );
      await readReached.future;

      final Future<void> removeFuture = authRepo.removeStoredAccount('u1');
      await Future<void>.delayed(Duration.zero);
      readGate.complete();

      expect(await persistFuture, ForkTokenPersistOutcome.persisted);
      await removeFuture;
      expect(await storage.readToken('u1'), isNull);
      expect(await device.accountDao.getAccount('u1'), isNull);
    },
  );

  test(
    'transient keystore read error preserves valid credential and retries cleanly while true mismatch rejects (F-205)',
    () async {
      final db.FluxerDatabase database = openTestDatabase();
      final DeviceDatabase device = openTestDeviceDatabase();
      final _StrictStorageStub storage = _StrictStorageStub();
      final _RecordingGatewayConnection gateway = _RecordingGatewayConnection();
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test'));
      final ForkAuthRepository authRepo = ForkAuthRepository(
        FluxerClient(dio, baseUrl: 'https://api.fluxer.test'),
        device,
        storage,
        readInstanceSnapshot: InstanceConfigSnapshot.officialDefault,
      );
      final ProviderContainer container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: database,
          extra: [
            currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
            fluxerBaseUrlProvider.overrideWithValue('https://api.fluxer.test'),
            fluxerAuthTokenProvider.overrideWith(
              _EpochTrackingAuthTokenNotifier.new,
            ),
            gatewayConnectionProvider.overrideWithValue(gateway),
            authRepositoryProvider.overrideWithValue(authRepo),
          ],
        ),
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      await device.accountDao.saveTestAccount(userId: 'u1', username: 'alice');
      await storage.saveToken(userId: 'u1', token: 'old-tok-u1');
      final ForkReplacementSessionOrigin origin =
          captureForkReplacementSessionOrigin(container);

      storage.throwOnStrictRead = true;
      final bool applied = await applyReplacementSessionInContainer(
        container,
        token: 'pwd-valid',
        authSessionIdHash: 'hash-valid',
        forkOrigin: origin,
      );
      expect(applied, isTrue);
      expect(container.read(fluxerAuthTokenProvider), 'pwd-valid');
      expect(gateway.tokens.last, 'pwd-valid');
      expect(await storage.readToken('u1'), 'old-tok-u1');

      storage.throwOnStrictRead = false;
      await waitUntil(
        () => storage.tokens['u1'] == 'pwd-valid',
        'the token save retried once the keystore unlocks',
      );
      expect(await storage.readToken('u1'), 'pwd-valid');

      await storage.saveToken(userId: 'u1', token: 'unrelated-tok');
      final bool mismatchApplied = await applyReplacementSessionInContainer(
        container,
        token: 'stale-tok',
        authSessionIdHash: 'hash-stale',
        forkOrigin: origin,
      );
      expect(mismatchApplied, isFalse);
      expect(container.read(fluxerAuthTokenProvider), 'pwd-valid');
      expect(await storage.readToken('u1'), 'unrelated-tok');
    },
  );

  testWidgets(
    'RecoveryKitSheet hides recovery key and dismisses automatically on account switch (F-195)',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db.FluxerDatabase database = openTestDatabase();
      final _SlowUsersApi usersApi = _SlowUsersApi();
      final _RecordingGatewayConnection gateway = _RecordingGatewayConnection();
      final _RecordingAuthRepository authRepo = _RecordingAuthRepository();

      final ProviderContainer container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: database,
          extra: [
            currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
            fluxerBaseUrlProvider.overrideWithValue('https://api.fluxer.test'),
            fluxerAuthTokenProvider.overrideWith(
              _EpochTrackingAuthTokenNotifier.new,
            ),
            userSettingsViewModelProvider.overrideWith(
              () => _TestUserSettingsViewModel(
                initialState: const UserSettingsViewState(
                  userId: 'u1',
                  username: 'alice',
                  displayName: 'Alice',
                  discriminator: '0001',
                  avatar: null,
                  avatarColor: null,
                  memberSince: null,
                  status: 'online',
                  messageDisplayCompact: false,
                  developerMode: false,
                  trustedDomains: <String>[],
                  usernameSignIn: true,
                ),
              ),
            ),
            fluxerClientProvider.overrideWithValue(_UsersTestClient(usersApi)),
            gatewayConnectionProvider.overrideWithValue(gateway),
            authRepositoryProvider.overrideWithValue(authRepo),
          ],
        ),
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      final ForkReplacementSessionOrigin origin =
          captureForkReplacementSessionOrigin(container);
      final RecoveryKit kit = RecoveryKit(
        recoveryKey: 'ABCD-1234-EFGH-5678-JKLM-9012-NPQR-3456',
        createdAt: DateTime.utc(2026, 11, 27),
        reason: RecoveryKitReason.created,
      );

      await tester.pumpWidget(
        _wrapWithApp(
          container,
          Scaffold(
            body: Center(
              child: Builder(
                builder: (BuildContext context) => ElevatedButton(
                  onPressed: () => unawaited(
                    RecoveryKitSheet.forkShow(context, kit, forkOrigin: origin),
                  ),
                  child: const Text('Open Kit'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Kit'));
      await tester.pumpAndSettle();
      expect(find.byType(RecoveryKitSheet), findsOneWidget);
      expect(find.text('ABCD'), findsOneWidget);

      container.read(currentUserIdProvider.notifier).set('u2');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u2', issuerBaseUrl: 'https://api.fluxer.test');
      await tester.pumpAndSettle();

      expect(find.text('ABCD'), findsNothing);
      expect(find.byType(RecoveryKitSheet), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'RecoveryKitSheet guards Copy across session changes and removes only its own route when covered by a dialog (F-195)',
    (WidgetTester tester) async {
      final db.FluxerDatabase database = openTestDatabase();
      final _SlowUsersApi usersApi = _SlowUsersApi();
      final _RecordingGatewayConnection gateway = _RecordingGatewayConnection();
      final _RecordingAuthRepository authRepo = _RecordingAuthRepository();
      addTearDown(gateway.disposeController);

      final List<String> copiedTexts = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (
            MethodCall call,
          ) async {
            if (call.method == 'Clipboard.setData') {
              final Map<dynamic, dynamic>? args =
                  call.arguments as Map<dynamic, dynamic>?;
              copiedTexts.add(args?['text'] as String? ?? '');
            }
            return null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null),
      );

      final ProviderContainer container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: database,
          extra: [
            currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
            fluxerBaseUrlProvider.overrideWithValue('https://api.fluxer.test'),
            fluxerAuthTokenProvider.overrideWith(
              _EpochTrackingAuthTokenNotifier.new,
            ),
            userSettingsViewModelProvider.overrideWith(
              () => _TestUserSettingsViewModel(
                initialState: const UserSettingsViewState(
                  userId: 'u1',
                  username: 'alice',
                  displayName: 'Alice',
                  discriminator: '0001',
                  avatar: null,
                  avatarColor: null,
                  memberSince: null,
                  status: 'online',
                  messageDisplayCompact: false,
                  developerMode: false,
                  trustedDomains: <String>[],
                  usernameSignIn: true,
                ),
              ),
            ),
            fluxerClientProvider.overrideWithValue(_UsersTestClient(usersApi)),
            gatewayConnectionProvider.overrideWithValue(gateway),
            authRepositoryProvider.overrideWithValue(authRepo),
          ],
        ),
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      final ForkReplacementSessionOrigin origin =
          captureForkReplacementSessionOrigin(container);
      final RecoveryKit kit = RecoveryKit(
        recoveryKey: 'ABCD-1234-EFGH-5678-JKLM-9012-NPQR-3456',
        createdAt: DateTime.utc(2026, 11, 27),
        reason: RecoveryKitReason.created,
      );

      await tester.pumpWidget(
        _wrapWithApp(
          container,
          Scaffold(
            body: Center(
              child: Builder(
                builder: (BuildContext context) => ElevatedButton(
                  onPressed: () => unawaited(
                    RecoveryKitSheet.forkShow(context, kit, forkOrigin: origin),
                  ),
                  child: const Text('Open Kit Covered'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Kit Covered'));
      await tester.pumpAndSettle();
      final FluxerButton copyButton = tester.widget<FluxerButton>(
        find.ancestor(
          of: find.text(testL10n.recoveryKitCopy),
          matching: find.byType(FluxerButton),
        ),
      );
      final BuildContext sheetInnerContext = tester.element(
        find.byType(RecoveryKitSheet),
      );
      showDialog<void>(
        context: sheetInnerContext,
        builder: (_) => const AlertDialog(content: Text('Covering Dialog')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Covering Dialog'), findsOneWidget);

      container.read(currentUserIdProvider.notifier).set('u2');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u2', issuerBaseUrl: 'https://api.fluxer.test');
      copyButton.onPressed?.call();
      await tester.pumpAndSettle();

      expect(copiedTexts, isEmpty);
      expect(find.byType(RecoveryKitSheet), findsNothing);
      expect(find.text('Covering Dialog'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'storage retry backs off across multiple transient AuthTokenStorageException failures and persists after foreground switch (F-205, F-211)',
    () async {
      final db.FluxerDatabase database = openTestDatabase();
      final DeviceDatabase device = openTestDeviceDatabase();
      final _RecordingGatewayConnection gateway = _RecordingGatewayConnection();
      final _FlakyStrictStorageStub storage = _FlakyStrictStorageStub(
        failFirstSaves: 2,
      );
      await storage.saveToken(userId: 'u1', token: 'old-tok-u1');
      await storage.saveToken(userId: 'u2', token: 'old-tok-u2');
      await device.accountDao.saveTestAccount(
        userId: 'u2',
        username: 'bob',
        discriminator: '0002',
      );
      await device.accountDao.saveTestAccount(
        userId: 'u1',
        username: 'alice',
        discriminator: '0001',
      );
      await device.accountDao.setActiveUserId('u1');

      final ProviderContainer container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: database,
          extra: [
            currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
            fluxerBaseUrlProvider.overrideWithValue('https://api.fluxer.test'),
            fluxerAuthTokenProvider.overrideWith(
              _EpochTrackingAuthTokenNotifier.new,
            ),
            gatewayConnectionProvider.overrideWithValue(gateway),
            authTokenStorageProvider.overrideWithValue(storage),
            authRepositoryProvider.overrideWith(
              (Ref ref) => ForkAuthRepository(
                FluxerClient(Dio(), baseUrl: 'https://api.fluxer.test'),
                device,
                storage,
                readInstanceSnapshot: () => const InstanceConfigSnapshot(
                  apiBaseUrl: 'https://api.fluxer.test',
                  gatewayUrl: 'wss://gateway.fluxer.test',
                  displayDomain: 'api.fluxer.test',
                ),
              ),
            ),
          ],
        ),
      );
      addTearDown(() async {
        container.dispose();
        await gateway.disposeController();
      });

      container.read(currentUserIdProvider.notifier).set('u1');
      final ForkReplacementSessionOrigin origin =
          captureForkReplacementSessionOrigin(container);
      storage.throwOnSaveErrors = true;

      final bool applied = await applyReplacementSessionInContainer(
        container,
        token: 'rep-tok-u1',
        authSessionIdHash: 'rep-hash-u1',
        forkOrigin: origin,
      );
      expect(applied, isTrue);
      expect(container.read(fluxerAuthTokenProvider), 'rep-tok-u1');
      expect(await storage.readToken('u1'), 'old-tok-u1');

      // Switch foreground account to u2 before retries complete.
      container.read(currentUserIdProvider.notifier).set('u2');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('old-tok-u2', issuerBaseUrl: 'https://api.fluxer.test');

      await waitUntil(
        () => storage.lastPersistedFor('u1') == 'rep-tok-u1',
        'backoff retries to persist u1 replacement token',
      );
      expect(await storage.readToken('u1'), 'rep-tok-u1');
      expect(storage.saveAttemptCount('u1', 'rep-tok-u1'), 3);
      expect(await storage.readToken('u2'), 'old-tok-u2');
    },
  );

  test(
    'gateway AUTH_SESSION_CHANGE token and hash execute atomically in FIFO queue behind overlapping password rotation (F-210)',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final db.FluxerDatabase database = openTestDatabase();
      final DeviceDatabase device = openTestDeviceDatabase();
      final _RecordingGatewayConnection gateway = _RecordingGatewayConnection();
      final _DelayedAuthTokenStorage storage = _DelayedAuthTokenStorage();
      await storage.saveToken(userId: 'u1', token: 'old-tok-u1');
      await device.accountDao.saveTestAccount(
        userId: 'u1',
        username: 'alice',
        discriminator: '0001',
      );

      final Completer<void> saveReached = Completer<void>();
      final Completer<void> saveGate = Completer<void>();
      storage
        ..pauseSaveToken = 'pwd-tok-1'
        ..saveReached = saveReached
        ..saveGate = saveGate;

      final ProviderContainer container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: database,
          extra: [
            currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
            fluxerBaseUrlProvider.overrideWithValue('https://api.fluxer.test'),
            fluxerAuthTokenProvider.overrideWith(
              _EpochTrackingAuthTokenNotifier.new,
            ),
            gatewayConnectionProvider.overrideWithValue(gateway),
            authTokenStorageProvider.overrideWithValue(storage),
            authRepositoryProvider.overrideWith(
              (Ref ref) => ForkAuthRepository(
                FluxerClient(Dio(), baseUrl: 'https://api.fluxer.test'),
                device,
                storage,
                readInstanceSnapshot: () => const InstanceConfigSnapshot(
                  apiBaseUrl: 'https://api.fluxer.test',
                  gatewayUrl: 'wss://gateway.fluxer.test',
                  displayDomain: 'api.fluxer.test',
                ),
              ),
            ),
          ],
        ),
      );
      addTearDown(() async {
        container.dispose();
        await gateway.disposeController();
      });

      container.read(currentUserIdProvider.notifier).set('u1');
      container.read(gatewayEventListenerProvider);
      final ForkReplacementSessionOrigin pwdOrigin =
          captureForkReplacementSessionOrigin(container);

      final Future<bool> pwdFuture = applyReplacementSessionInContainer(
        container,
        token: 'pwd-tok-1',
        authSessionIdHash: 'pwd-hash-1',
        forkOrigin: pwdOrigin,
      );
      await saveReached.future;

      gateway.emit(
        const AuthSessionChangeEvent(
          newToken: 'gw-tok-2',
          newAuthSessionIdHash: 'gw-hash-2',
        ),
      );
      await Future<void>.delayed(Duration.zero);

      saveGate.complete();
      expect(await pwdFuture, isTrue);

      await waitUntil(
        () =>
            container.read(fluxerAuthTokenProvider) == 'gw-tok-2' &&
            container.read(currentAuthSessionIdHashProvider) == 'gw-hash-2',
        'gateway session rotation to apply both token and hash after pwd rotation',
      );
      expect(gateway.tokens.last, 'gw-tok-2');
      expect(await storage.readToken('u1'), 'gw-tok-2');
    },
  );

  test(
    'newer READY authSessionIdHash is not overwritten by an earlier queued AUTH_SESSION_CHANGE finishing storage write (F-210)',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final db.FluxerDatabase database = openTestDatabase();
      final DeviceDatabase device = openTestDeviceDatabase();
      final _RecordingGatewayConnection gateway = _RecordingGatewayConnection();
      final _DelayedAuthTokenStorage storage = _DelayedAuthTokenStorage();
      await storage.saveToken(userId: 'u1', token: 'old-tok-u1');
      await device.accountDao.saveTestAccount(
        userId: 'u1',
        username: 'alice',
        discriminator: '0001',
      );

      final Completer<void> saveReached = Completer<void>();
      final Completer<void> saveGate = Completer<void>();
      storage
        ..pauseSaveToken = 'gw-tok-1'
        ..saveReached = saveReached
        ..saveGate = saveGate;

      final ProviderContainer container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: database,
          extra: [
            currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
            fluxerBaseUrlProvider.overrideWithValue('https://api.fluxer.test'),
            fluxerAuthTokenProvider.overrideWith(
              _EpochTrackingAuthTokenNotifier.new,
            ),
            gatewayConnectionProvider.overrideWithValue(gateway),
            authTokenStorageProvider.overrideWithValue(storage),
            authRepositoryProvider.overrideWith(
              (Ref ref) => ForkAuthRepository(
                FluxerClient(Dio(), baseUrl: 'https://api.fluxer.test'),
                device,
                storage,
                readInstanceSnapshot: () => const InstanceConfigSnapshot(
                  apiBaseUrl: 'https://api.fluxer.test',
                  gatewayUrl: 'wss://gateway.fluxer.test',
                  displayDomain: 'api.fluxer.test',
                ),
              ),
            ),
          ],
        ),
      );
      addTearDown(() async {
        container.dispose();
        await gateway.disposeController();
        await database.close();
      });

      container.read(currentUserIdProvider.notifier).set('u1');
      container.read(gatewayEventListenerProvider);

      gateway.emit(
        const AuthSessionChangeEvent(
          newToken: 'gw-tok-1',
          newAuthSessionIdHash: 'gw-hash-1',
        ),
      );
      await saveReached.future;

      gateway.emit(
        ReadyEvent(
          sessionId: 'session-ready-2',
          user: UserPrivateResponse.fromJson(<String, Object?>{
            'id': 'u1',
            'username': 'alice',
            'discriminator': '0001',
            'global_name': null,
            'avatar': null,
            'avatar_color': null,
            'bot': false,
            'system': false,
            'flags': 0,
            'is_staff': false,
            'acls': <String>[],
            'traits': <String>[],
            'email': null,
            'phone': null,
            'bio': null,
            'pronouns': null,
            'accent_color': null,
            'banner': null,
            'banner_color': null,
            'mfa_enabled': false,
            'verified': true,
            'has_verified_phone': false,
            'premium_type': null,
            'premium_since': null,
            'premium_until': null,
            'premium_will_cancel': false,
            'premium_billing_cycle': null,
            'premium_lifetime_sequence': null,
            'premium_badge_hidden': false,
            'premium_badge_masked': false,
            'premium_badge_timestamp_hidden': false,
            'premium_badge_sequence_hidden': false,
            'premium_purchase_disabled': false,
            'premium_enabled_override': false,
            'premium_discriminator': false,
            'premium_perks_disabled': false,
            'password_last_changed_at': null,
            'required_actions': <String>[],
            'nsfw_allowed': true,
            'has_dismissed_premium_onboarding': false,
            'has_ever_purchased': false,
            'has_unread_gift_inventory': false,
            'unread_gift_inventory_count': 0,
            'used_mobile_client': true,
            'pending_bulk_message_deletion': null,
          }),
          privateChannels: const <ChannelResponse>[],
          relationships: const <RelationshipResponse>[],
          readStates: const <GatewayReadState>[],
          presences: const <Map<String, dynamic>>[],
          users: const <Map<String, dynamic>>[],
          authSessionIdHash: 'ready-hash-2',
        ),
      );
      await waitUntil(
        () =>
            container.read(currentAuthSessionIdHashProvider) == 'ready-hash-2',
        'READY hash to update immediately while earlier gateway rotation saves',
      );

      saveGate.complete();
      await waitUntil(
        () => container.read(fluxerAuthTokenProvider) == 'gw-tok-1',
        'queued gateway token rotation to complete after READY',
      );
      await waitUntil(
        () => storage.tokens['u1'] == 'gw-tok-1',
        'the rotated gateway token to be saved',
      );

      expect(container.read(currentAuthSessionIdHashProvider), 'ready-hash-2');
      expect(gateway.tokens.last, 'gw-tok-1');
      expect(await storage.readToken('u1'), 'gw-tok-1');
      // READY started a signal bar refresh, which may still be running when
      // the container is disposed; it then ends quietly (tyne-chat/tyne#1020).
    },
  );

  test(
    'storage retry continues past initial 6 backoff attempts until transient AuthTokenStorageException recovers (F-211)',
    () async {
      debugForkStorageRetryDelayOverride = (_) =>
          const Duration(milliseconds: 5);
      addTearDown(() => debugForkStorageRetryDelayOverride = null);

      final db.FluxerDatabase database = openTestDatabase();
      final DeviceDatabase device = openTestDeviceDatabase();
      final _RecordingGatewayConnection gateway = _RecordingGatewayConnection();
      final _FlakyStrictStorageStub storage = _FlakyStrictStorageStub(
        failFirstSaves: 8,
      );
      await storage.saveToken(userId: 'u1', token: 'old-tok-u1');
      await device.accountDao.saveTestAccount(
        userId: 'u1',
        username: 'alice',
        discriminator: '0001',
      );
      await device.accountDao.setActiveUserId('u1');

      final ProviderContainer container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: database,
          extra: [
            currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
            fluxerBaseUrlProvider.overrideWithValue('https://api.fluxer.test'),
            fluxerAuthTokenProvider.overrideWith(
              _EpochTrackingAuthTokenNotifier.new,
            ),
            gatewayConnectionProvider.overrideWithValue(gateway),
            authTokenStorageProvider.overrideWithValue(storage),
            authRepositoryProvider.overrideWith(
              (Ref ref) => ForkAuthRepository(
                FluxerClient(Dio(), baseUrl: 'https://api.fluxer.test'),
                device,
                storage,
                readInstanceSnapshot: () => const InstanceConfigSnapshot(
                  apiBaseUrl: 'https://api.fluxer.test',
                  gatewayUrl: 'wss://gateway.fluxer.test',
                  displayDomain: 'api.fluxer.test',
                ),
              ),
            ),
          ],
        ),
      );
      addTearDown(() async {
        container.dispose();
        await gateway.disposeController();
        await database.close();
      });

      container.read(currentUserIdProvider.notifier).set('u1');
      final ForkReplacementSessionOrigin origin =
          captureForkReplacementSessionOrigin(container);
      storage.throwOnSaveErrors = true;

      final bool applied = await applyReplacementSessionInContainer(
        container,
        token: 'rep-tok-u1',
        authSessionIdHash: 'rep-hash-u1',
        forkOrigin: origin,
      );
      expect(applied, isTrue);
      expect(container.read(fluxerAuthTokenProvider), 'rep-tok-u1');

      await waitUntil(
        () => storage.lastPersistedFor('u1') == 'rep-tok-u1',
        'clamped backoff retries to persist u1 replacement token after 8 transient failures',
      );
      expect(await storage.readToken('u1'), 'rep-tok-u1');
      expect(storage.saveAttemptCount('u1', 'rep-tok-u1'), 9);
    },
  );
}

class _DelayedAuthTokenStorage extends MapAuthTokenStorage {
  Completer<void>? readReached;
  Completer<void>? readGate;
  String? pauseSaveToken;
  Completer<void>? saveReached;
  Completer<void>? saveGate;

  @override
  Future<String?> readToken(String userId) async {
    final Completer<void>? reached = readReached;
    final Completer<void>? gate = readGate;
    if (reached != null && !reached.isCompleted) {
      readReached = null;
      readGate = null;
      reached.complete();
      if (gate != null) {
        await gate.future;
      }
    }
    return await super.readToken(userId);
  }

  @override
  Future<void> saveToken({
    required String userId,
    required String token,
  }) async {
    if (pauseSaveToken == token) {
      pauseSaveToken = null;
      final Completer<void>? reached = saveReached;
      final Completer<void>? gate = saveGate;
      saveReached = null;
      saveGate = null;
      if (reached != null && !reached.isCompleted) {
        reached.complete();
      }
      if (gate != null) {
        await gate.future;
      }
    }
    await super.saveToken(userId: userId, token: token);
  }
}

ForkAuthRepository _authRepository(
  DeviceDatabase device,
  AuthTokenStorage storage,
) => ForkAuthRepository(
  FluxerClient(
    Dio(BaseOptions(baseUrl: 'https://api.fluxer.test')),
    baseUrl: 'https://api.fluxer.test',
  ),
  device,
  storage,
  readInstanceSnapshot: InstanceConfigSnapshot.officialDefault,
);

/// One of several storages over the same tokens, as each account's container
/// has its own over the device's secure storage.
class _SharedTokens extends Fake implements AuthTokenStorage {
  _SharedTokens(this._tokens);

  final MapAuthTokenStorage _tokens;
  Completer<void>? saveGate;
  int saves = 0;
  int deletes = 0;

  @override
  Future<String?> readToken(String userId) => _tokens.readToken(userId);

  @override
  Future<void> saveToken({
    required String userId,
    required String token,
  }) async {
    saves++;
    await saveGate?.future;
    await _tokens.saveToken(userId: userId, token: token);
  }

  @override
  Future<void> deleteToken(String userId) {
    deletes++;
    return _tokens.deleteToken(userId);
  }
}

class _StrictStorageStub extends MapAuthTokenStorage
    implements ForkStrictAuthTokenStorage {
  bool throwOnStrictRead = false;
  bool yieldOnSave = false;

  @override
  Future<String?> forkReadTokenOrThrow(String userId) async {
    if (throwOnStrictRead) {
      throw AuthTokenStorageException(
        StateError('keystore temporarily locked'),
      );
    }
    return await super.readToken(userId);
  }

  @override
  Future<void> saveToken({
    required String userId,
    required String token,
  }) async {
    if (yieldOnSave) {
      await Future<void>.delayed(Duration.zero);
    }
    await super.saveToken(userId: userId, token: token);
  }
}

class _LoginSuccessAdapter implements HttpClientAdapter {
  const _LoginSuccessAdapter({required this.userId, required this.token});

  final String userId;
  final String token;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await requestStream?.drain<void>();
    if (options.path.endsWith('/auth/login')) {
      return ResponseBody.fromString(
        jsonEncode(<String, Object?>{'user_id': userId, 'token': token}),
        200,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    }
    return ResponseBody.fromString('{}', 404);
  }

  @override
  void close({bool force = false}) {}
}

class _SudoTokenRotationAdapter implements HttpClientAdapter {
  final List<String?> seenAuthHeaders = <String?>[];
  int _attempts = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await requestStream?.drain<void>();
    seenAuthHeaders.add(options.headers['Authorization'] as String?);
    _attempts++;
    if (_attempts == 1) {
      return ResponseBody.fromString(
        jsonEncode(<String, Object?>{
          'code': 'SUDO_MODE_REQUIRED',
          'has_mfa': false,
          'methods': <String, Object?>{'password': false, 'sso_reauth': true},
        }),
        403,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    }
    return ResponseBody.fromString(
      jsonEncode(<String, Object?>{
        'token': 'pwd-tok-4',
        'auth_session_id_hash': 'hash-4',
      }),
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _DelayedProfileUsersApi implements UsersApi {
  Completer<UserPrivateResponse>? nextCompleter;

  @override
  Future<UserPrivateResponse> getCurrentUser() => nextCompleter!.future;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _ReadyAppStartup extends AppStartup {
  @override
  Future<void> build() async {}
}

class _AuthedState extends AuthState {
  @override
  bool build() => true;
}

UserPrivateResponse _privateUserFixture(
  String id, {
  String? email,
  bool mfaEnabled = false,
  UserPremiumTypes? premiumType,
  List<String> traits = const <String>[],
}) {
  return UserPrivateResponse(
    hasVerifiedPhone: false,
    username: 'user-$id',
    discriminator: '0001',
    globalName: null,
    avatar: null,
    avatarColor: null,
    privacyAgreedAt: null,
    termsAgreedAt: null,
    pendingBulkMessageDeletion: null,
    flags: 0,
    unreadGiftInventoryCount: 0,
    isStaff: false,
    acls: const <String>[],
    traits: traits,
    email: email,
    hasUnreadGiftInventory: false,
    hasEverPurchased:
        premiumType != null && premiumType != UserPremiumTypes.none,
    id: id,
    bio: null,
    pronouns: null,
    accentColor: null,
    banner: null,
    hasDismissedPremiumOnboarding: false,
    bannerColor: null,
    mfaEnabled: mfaEnabled,
    nsfwAllowed: true,
    verified: true,
    premiumType: premiumType,
    premiumSince: '2026-03-14T00:00:00.000Z',
    premiumUntil: null,
    premiumWillCancel: false,
    premiumBillingCycle: 'monthly',
    premiumLifetimeSequence: null,
    premiumGraceEndsAt: null,
    premiumDiscriminator: false,
    requiredActions: const <String>[],
    premiumBadgeMasked: false,
    premiumBadgeTimestampHidden: false,
    premiumBadgeSequenceHidden: false,
    premiumPurchaseDisabled: false,
    premiumEnabledOverride: false,
    passwordLastChangedAt: null,
    lastVoiceActivitySharingChangeAt: null,
    premiumBadgeHidden: false,
    premiumPerksDisabled: false,
    hiddenProfileBadges: const <String>[],
  );
}

class _FlakyStrictStorageStub extends MapAuthTokenStorage
    implements ForkStrictAuthTokenStorage {
  _FlakyStrictStorageStub({this.failFirstSaves = 0});

  final int failFirstSaves;
  bool throwOnSaveErrors = false;
  final Map<(String, String), int> _saveAttempts = <(String, String), int>{};
  final Map<String, String> _lastPersisted = <String, String>{};

  int saveAttemptCount(String userId, String token) =>
      _saveAttempts[(userId, token)] ?? 0;

  String? lastPersistedFor(String userId) => _lastPersisted[userId];

  @override
  Future<String?> forkReadTokenOrThrow(String userId) =>
      super.readToken(userId);

  @override
  Future<void> saveToken({
    required String userId,
    required String token,
  }) async {
    if (throwOnSaveErrors) {
      final int attempt = (_saveAttempts[(userId, token)] ?? 0) + 1;
      _saveAttempts[(userId, token)] = attempt;
      if (attempt <= failFirstSaves) {
        throw AuthTokenStorageException(
          StateError('transient keystore write lock #$attempt'),
        );
      }
    }
    await super.saveToken(userId: userId, token: token);
    _lastPersisted[userId] = token;
  }
}
