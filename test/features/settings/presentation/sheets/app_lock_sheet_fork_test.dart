// Fork: tyne-chat/tyne#1254. _AppLockSheetBodyState._setOrChangePin read its
// app lock controller through a getter over the sheet's WidgetRef after the
// PIN setup sheet returned. When the app lock sheet underneath had closed
// meanwhile, that read threw and the PIN the user had just confirmed was not
// saved.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/app_lock/app_lock_config.dart';
import 'package:fluxer_app/core/app_lock/app_lock_controller.dart';
import 'package:fluxer_app/core/app_lock/biometric_authenticator.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/app_lock/presentation/pin_input.dart';
import 'package:fluxer_app/features/settings/presentation/sheets/app_lock_sheet.dart';
import 'package:fluxer_app/material_ui.dart';

import '../../../../helpers/core_test_provider_overrides.dart';
import '../../../../helpers/open_test_database.dart';
import '../../../../helpers/test_l10n.dart';

class _RecordingAppLockController extends AppLockController {
  final List<String> pins = <String>[];

  @override
  AppLockState build() => const AppLockState(loaded: true);

  @override
  Future<void> load() async {}

  @override
  Future<List<AppLockBiometricKind>> availableBiometricKinds() async =>
      const <AppLockBiometricKind>[];

  @override
  Future<void> setPin(String pin) async {
    pins.add(pin);
  }
}

void main() {
  testWidgets(
    'a confirmed PIN is saved when the app lock sheet closed meanwhile (tyne-chat/tyne#1254)',
    (WidgetTester tester) async {
      final _RecordingAppLockController appLock = _RecordingAppLockController();
      final ProviderContainer container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: openTestDatabase(),
          extra: <Override>[
            appLockControllerProvider.overrideWith(() => appLock),
          ],
        ),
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
            home: Scaffold(
              body: Builder(
                builder: (BuildContext context) => TextButton(
                  onPressed: () => showAppLockSheet(context),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      final Finder setPin = find.text(testL10n.appLockSetPinButton);
      expect(setPin, findsOneWidget);
      final Route<dynamic> appLockRoute = ModalRoute.of(
        tester.element(setPin),
      )!;

      await tester.tap(setPin);
      await tester.pumpAndSettle();
      expect(find.byType(AppLockPinInput), findsOneWidget);

      appLockRoute.navigator!.removeRoute(appLockRoute);
      await tester.pumpAndSettle();
      expect(setPin, findsNothing);

      final String pin = '1' * appLockPinLength;
      tester
          .widget<AppLockPinInput>(find.byType(AppLockPinInput))
          .onCompleted(pin);
      await tester.pump();
      tester
          .widget<AppLockPinInput>(find.byType(AppLockPinInput))
          .onCompleted(pin);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(appLock.pins, <String>[pin]);
    },
  );
}
