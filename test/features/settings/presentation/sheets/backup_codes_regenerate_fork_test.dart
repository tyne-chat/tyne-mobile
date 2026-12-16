// Fork: the Backup codes row replaces the codes and shows the new set once,
// because the server keeps backup codes only as hashes and cannot show them
// again.
import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/api/fluxer_client_provider.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/settings/presentation/sheets/backup_codes_regenerate_fork.dart';
import 'package:fluxer_app/features/settings/presentation/sheets/backup_codes_sheet.dart';
import 'package:fluxer_app/features/ui/toast/fluxer_toast.dart';
import 'package:fluxer_app/features/ui/toast/toast_provider.dart';
import 'package:fluxer_app/l10n_fork/fork_localizations_x.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_dart/export.dart';

import '../../../../fork_support/wait_until.dart';
import '../../../../helpers/test_l10n.dart';

class _RecordingUsersApi implements UsersApi {
  final List<MfaBackupCodesRequest> requests = <MfaBackupCodesRequest>[];
  Completer<MfaBackupCodesResponse> response =
      Completer<MfaBackupCodesResponse>();

  @override
  Future<MfaBackupCodesResponse> getBackupCodesMfa({
    required MfaBackupCodesRequest body,
  }) {
    requests.add(body);
    return response.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeClient extends FluxerClient {
  _FakeClient(this._users) : super(Dio());

  final UsersApi _users;

  @override
  UsersApi get users => _users;
}

MfaBackupCodesResponse _newCodes() => MfaBackupCodesResponse(
  backupCodes: <MfaBackupCodesResponseBackupCodes>[
    for (int i = 0; i < 10; i++)
      MfaBackupCodesResponseBackupCodes(code: 'newcode$i', consumed: false),
  ],
);

const String _openSettings = 'Open settings';
const String _generate = 'Generate';

/// A home page that opens a settings page holding the button, so a test can
/// close the settings page while the request runs.
Future<ProviderContainer> _pump(
  WidgetTester tester,
  _RecordingUsersApi api,
) async {
  final ProviderContainer container = ProviderContainer(
    overrides: [fluxerClientProvider.overrideWithValue(_FakeClient(api))],
  );
  addTearDown(container.dispose);
  final colorTheme = buildDarkColorTheme();
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: kTestLocale,
        localizationsDelegates: fluxerLocalizationsDelegates,
        supportedLocales: FluxerLocalizations.supportedLocales,
        theme: buildFluxerTheme(
          colorTheme: colorTheme,
          textTheme: FluxerTextTheme.fromColors(colorTheme),
          layoutTheme: FluxerLayoutTheme.scaled(),
        ),
        home: Builder(
          builder: (homeContext) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(homeContext).push(
                MaterialPageRoute<void>(
                  builder: (_) => Scaffold(
                    body: Consumer(
                      builder: (context, ref, _) => TextButton(
                        onPressed: () =>
                            forkRegenerateBackupCodes(context, ref),
                        child: const Text(_generate),
                      ),
                    ),
                  ),
                ),
              ),
              child: const Text(_openSettings),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text(_openSettings));
  await tester.pumpAndSettle();
  return container;
}

Future<void> _confirm(WidgetTester tester) async {
  await tester.tap(find.text(_generate));
  await tester.pumpAndSettle();
  expect(find.text(testL10n.fork.backupCodesRegenerateTitle), findsWidgets);
  await tester.tap(find.text(testL10n.continueAction));
  await tester.pump();
}

void main() {
  testWidgets('confirming replaces the codes and shows the new set', (
    tester,
  ) async {
    final api = _RecordingUsersApi();
    await _pump(tester, api);

    await _confirm(tester);
    expect(api.requests, hasLength(1));
    expect(api.requests.single.regenerate, isTrue);

    api.response.complete(_newCodes());
    await pumpUntil(
      tester,
      () => find.byType(BackupCodesSheet).evaluate().isNotEmpty,
      'the backup codes sheet',
    );
    await tester.pumpAndSettle();
    expect(find.text('newcode0'), findsOneWidget);
    expect(find.text('newcode9'), findsOneWidget);
  });

  testWidgets('cancelling sends nothing', (tester) async {
    final api = _RecordingUsersApi();
    await _pump(tester, api);

    await tester.tap(find.text(_generate));
    await tester.pumpAndSettle();
    await tester.tap(find.text(testL10n.cancel));
    await tester.pumpAndSettle();

    expect(api.requests, isEmpty);
    expect(find.byType(BackupCodesSheet), findsNothing);
  });

  testWidgets(
    'shows the new set although the settings page closed during the request',
    (tester) async {
      final api = _RecordingUsersApi();
      await _pump(tester, api);

      await _confirm(tester);
      expect(api.requests, hasLength(1));
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.text(_generate))).pop();
      await tester.pumpAndSettle();
      expect(find.text(_generate), findsNothing);

      api.response.complete(_newCodes());
      await pumpUntil(
        tester,
        () => find.byType(BackupCodesSheet).evaluate().isNotEmpty,
        'the backup codes sheet',
      );
      await tester.pumpAndSettle();
      expect(find.text('newcode0'), findsOneWidget);
    },
  );

  testWidgets('shows the API error in a danger toast when it fails', (
    tester,
  ) async {
    final api = _RecordingUsersApi();
    final container = await _pump(tester, api);

    await _confirm(tester);
    final RequestOptions options = RequestOptions(
      path: '/users/@me/mfa/backup-codes',
    );
    api.response.completeError(
      DioException(
        requestOptions: options,
        response: Response<dynamic>(
          requestOptions: options,
          statusCode: 403,
          data: <String, dynamic>{
            'code': 'BACKUP_CODES_REQUIRE_TWO_FACTOR',
            'message': 'Two-factor authentication is required.',
          },
        ),
      ),
    );
    await pumpUntil(
      tester,
      () => container.read(toastProvider).isNotEmpty,
      'the error toast',
    );

    final FluxerToast toast = container.read(toastProvider).single.toast;
    expect(toast.message, 'Two-factor authentication is required.');
    expect(toast.variant, FluxerToastVariant.danger);
    expect(find.byType(BackupCodesSheet), findsNothing);
    await tester.pump(const Duration(seconds: 5));
  });
}
