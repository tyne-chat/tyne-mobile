// Fork: tyne-chat/tyne#1254. RegisterScreen._pickDateOfBirth set the picked
// date after awaiting the Material date picker, through _setDateOfBirth, which
// calls setState and reads the screen's WidgetRef: a screen that closed while
// the picker was open threw when the picker returned. The picker now lives in
// DateOfBirthField._pick, whose onChanged still lands in RegisterScreen.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/auth/presentation/widgets/register_screen.dart';
import 'package:fluxer_app/features/auth/providers/registration_draft_provider.dart';
import 'package:fluxer_app/material_ui.dart';

import '../../../../helpers/test_l10n.dart';
import 'register_screen_test.dart' hide main;

void main() {
  testWidgets(
    'a date picked after the screen closed is dropped quietly (tyne-chat/tyne#1254)',
    (WidgetTester tester) async {
      final ProviderContainer container = forkUpstream.containerFor(
        forkUpstream.snapshot(selfHosted: true),
      );
      final ValueNotifier<bool> mountScreen = ValueNotifier<bool>(true);
      addTearDown(mountScreen.dispose);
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
              body: ValueListenableBuilder<bool>(
                valueListenable: mountScreen,
                builder: (_, bool mounted, _) => mounted
                    ? SingleChildScrollView(
                        child: RegisterScreen(onBack: () {}),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final Finder dateField = find.byWidgetPredicate(
        (Widget w) =>
            w is Semantics &&
            (w.properties.button ?? false) &&
            w.properties.label == testL10n.registerDateOfBirth,
      );
      await tester.ensureVisible(dateField);
      await tester.pumpAndSettle();
      await tester.tap(dateField);
      await tester.pumpAndSettle();
      expect(find.byType(DatePickerDialog), findsOneWidget);

      mountScreen.value = false;
      await tester.pump();
      final MaterialLocalizations material = MaterialLocalizations.of(
        tester.element(find.byType(DatePickerDialog)),
      );
      await tester.tap(find.text(material.okButtonLabel));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(DatePickerDialog), findsNothing);
      expect(container.read(registrationDraftProvider).birthYear, isNull);
    },
  );
}
