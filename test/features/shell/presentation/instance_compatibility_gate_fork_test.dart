// Fork: when the instance needs a newer app, the gate's "Update" button
// updates Tyne, not Fluxer's app (tyne-chat/tyne#1026): the in-app updater on
// Android, Tyne's latest release when it has nothing to install, and
// TestFlight on iOS.

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/instance/instance_discovery_service.dart';
import 'package:fluxer_app/core/providers/instance/active_instance_compatibility_provider.dart';
import 'package:fluxer_app/core/providers/instance/well_known_provider.dart';
import 'package:fluxer_app/core/updater/app_update_info.dart';
import 'package:fluxer_app/core/updater/app_update_provider.dart';
import 'package:fluxer_app/core/updater/app_update_service.dart';
import 'package:fluxer_app/features/auth/providers/account_manager_provider.dart';
import 'package:fluxer_app/features/shell/presentation/instance_compatibility_gate.dart';
import 'package:fluxer_app/features/shell/presentation/instance_compatibility_gate_fork.dart';
import 'package:fluxer_app/features/updater/presentation/app_update_sheet.dart';
import 'package:fluxer_app/material_ui.dart';

import '../../../helpers/fake_well_known.dart';
import '../../../helpers/pump_fluxer_app.dart';
import '../../../helpers/test_l10n.dart';

const AppUpdateInfo _release = AppUpdateInfo(
  tagName: 'v9.9.9',
  version: '9.9.9',
  title: 'Tyne 9.9.9',
  releaseNotes: 'Works with the newer server.',
  downloadUrl:
      'https://github.com/tyne-chat/tyne-mobile/releases/download/v9.9.9/tyne.apk',
  fileName: 'tyne.apk',
  fileSizeBytes: 1024,
  sha256: '',
);

class _Updater extends AppUpdateService {
  _Updater({this.release, this.fails = false});

  final AppUpdateInfo? release;
  final bool fails;
  int checks = 0;

  @override
  Future<AppUpdateInfo?> checkForUpdate() async {
    checks++;
    if (fails) {
      throw const AppUpdateCheckException('offline');
    }
    return release;
  }
}

class _NoAccounts extends AccountManager {
  @override
  Future<void> loadAccounts() async {}
}

/// The URLs the app asked the system to open.
List<String> _recordLaunches(WidgetTester tester) {
  const MethodChannel channel = MethodChannel(
    'plugins.flutter.io/url_launcher',
  );
  final List<String> launched = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
    MethodCall call,
  ) async {
    if (call.method == 'launch') {
      launched.add((call.arguments as Map<Object?, Object?>)['url']! as String);
    }
    return true;
  });
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      null,
    ),
  );
  return launched;
}

Future<void> _pumpGate(WidgetTester tester, _Updater updater) async {
  await tester.pumpWidget(
    pumpFluxerApp(
      overrides: [
        activeInstanceCompatibilityProvider.overrideWithValue(
          const ActiveInstanceCompatibilityIssue(
            reason: InstanceDiscoveryFailureReason.requiresNewerClient,
            domain: 'chat.example',
          ),
        ),
        wellKnownProvider.overrideWith(FakeWellKnown.new),
        accountManagerProvider.overrideWith(_NoAccounts.new),
        appUpdateServiceProvider.overrideWithValue(updater),
      ],
      child: const InstanceCompatibilityGate(child: SizedBox.shrink()),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tapUpdate(WidgetTester tester) async {
  await tester.tap(find.text(testL10n.instanceCompatibilityUpdateApp));
  await tester.pumpAndSettle();
}

void main() {
  tearDown(() {
    AppUpdateService.platformOverride = null;
    debugForkAppUpdateIsIOS = null;
  });

  group('on Android', () {
    setUp(() {
      AppUpdateService.platformOverride = true;
      debugForkAppUpdateIsIOS = false;
    });

    testWidgets("shows the updater's sheet over the gate for a newer release", (
      WidgetTester tester,
    ) async {
      final List<String> launched = _recordLaunches(tester);
      final _Updater updater = _Updater(release: _release);
      await _pumpGate(tester, updater);

      await _tapUpdate(tester);

      expect(updater.checks, 1);
      expect(find.byType(AppUpdateSheet), findsOneWidget);
      expect(find.text('Tyne 9.9.9'), findsOneWidget);
      expect(launched, isEmpty);
    });

    testWidgets('asks no more when the updater already knows the release', (
      WidgetTester tester,
    ) async {
      final List<String> launched = _recordLaunches(tester);
      final _Updater updater = _Updater(release: _release);
      await _pumpGate(tester, updater);
      await ProviderScope.containerOf(
        tester.element(find.byType(InstanceCompatibilityGate)),
      ).read(appUpdateProvider.notifier).checkForUpdate();

      await _tapUpdate(tester);

      expect(updater.checks, 1);
      expect(find.byType(AppUpdateSheet), findsOneWidget);
      expect(launched, isEmpty);
    });

    for (final (String what, _Updater updater) in <(String, _Updater)>[
      ('finds nothing newer', _Updater()),
      ('cannot tell', _Updater(fails: true)),
    ]) {
      testWidgets("opens Tyne's latest release when the updater $what", (
        WidgetTester tester,
      ) async {
        final List<String> launched = _recordLaunches(tester);
        await _pumpGate(tester, updater);

        await _tapUpdate(tester);

        expect(find.byType(AppUpdateSheet), findsNothing);
        expect(launched, <String>[
          'https://github.com/tyne-chat/tyne-mobile/releases/latest',
        ]);
      });
    }
  });

  testWidgets("without the in-app updater, opens Tyne's latest release", (
    WidgetTester tester,
  ) async {
    AppUpdateService.platformOverride = false;
    debugForkAppUpdateIsIOS = false;
    final List<String> launched = _recordLaunches(tester);
    final _Updater updater = _Updater(release: _release);
    await _pumpGate(tester, updater);

    await _tapUpdate(tester);

    expect(updater.checks, 0);
    expect(launched, <String>[
      'https://github.com/tyne-chat/tyne-mobile/releases/latest',
    ]);
  });

  testWidgets("on iOS, opens Tyne's TestFlight", (WidgetTester tester) async {
    AppUpdateService.platformOverride = false;
    debugForkAppUpdateIsIOS = true;
    final List<String> launched = _recordLaunches(tester);
    final _Updater updater = _Updater(release: _release);
    await _pumpGate(tester, updater);

    await _tapUpdate(tester);

    expect(updater.checks, 0);
    expect(launched, <String>['https://testflight.apple.com/join/MJtxfkND']);
  });
}
