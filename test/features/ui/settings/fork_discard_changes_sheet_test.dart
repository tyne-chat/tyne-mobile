// SPDX-License-Identifier: AGPL-3.0-or-later

// tyne-chat/tyne#1258: Reset asks before it throws unsaved changes away, and
// neither a double tap nor a fumble on the keyboard gets through the question.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/ui/button/fluxer_button.dart';
import 'package:fluxer_app/features/ui/settings/fluxer_settings_sheet.dart';
import 'package:fluxer_app/features/ui/settings/fluxer_unsaved_changes_banner.dart';
import 'package:fluxer_app/features/ui/settings/fluxer_unsaved_changes_entry.dart';
import 'package:fluxer_app/features/ui/settings/fork_discard_changes_sheet.dart';
import 'package:fluxer_app/material_ui.dart';

import '../../../fork_support/discard_changes.dart';
import '../../../helpers/input_modality_override.dart';
import '../../../helpers/pump_fluxer_app.dart';
import '../../../helpers/wide_layout_test_sizes.dart';

void main() {
  late int resets;

  setUp(() => resets = 0);

  Future<void> pumpSaveBar(WidgetTester tester, {bool wide = false}) async {
    if (wide) {
      tester.view
        ..physicalSize = kWideTestViewportSize
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }
    await tester.pumpWidget(
      pumpFluxerApp(
        overrides: [if (wide) inputModalityOverride(touch: false)],
        child: Scaffold(
          body: FluxerSettingsSheet(
            hasUnsavedChanges: true,
            onReset: () => resets++,
            onSave: () {},
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  FluxerButton button(WidgetTester tester, String label) =>
      tester.widget<FluxerButton>(find.widgetWithText(FluxerButton, label));

  bool sheetShown() =>
      find.byType(ForkDiscardChangesBody).evaluate().isNotEmpty;

  testWidgets('Reset asks, and Keep editing keeps the changes', (tester) async {
    await pumpSaveBar(tester);

    await tester.tap(find.widgetWithText(FluxerButton, 'Reset'));
    await tester.pumpAndSettle();
    expect(find.text('Discard unsaved changes?'), findsOneWidget);
    expect(resets, 0);

    await tester.tap(find.widgetWithText(FluxerButton, 'Keep editing'));
    await tester.pumpAndSettle();
    expect(sheetShown(), isFalse);
    expect(resets, 0);
  });

  testWidgets('Discard changes resets', (tester) async {
    await pumpSaveBar(tester);

    await tester.tap(find.widgetWithText(FluxerButton, 'Reset'));
    await pressDiscardChanges(tester);
    expect(sheetShown(), isFalse);
    expect(resets, 1);
  });

  testWidgets('Discard takes nothing until a moment after the sheet opens', (
    tester,
  ) async {
    await pumpSaveBar(tester);

    await tester.tap(find.widgetWithText(FluxerButton, 'Reset'));
    await tester.pump();
    // As a second tap of a double tap on Reset would, before the sheet is
    // even up.
    button(tester, 'Discard changes').onPressed!();
    await tester.pump(kForkDiscardArmDelay ~/ 2);
    button(tester, 'Discard changes').onPressed!();
    await tester.pump();
    expect(sheetShown(), isTrue);
    expect(resets, 0);

    await tester.pump(kForkDiscardArmDelay);
    button(tester, 'Discard changes').onPressed!();
    await tester.pumpAndSettle();
    expect(sheetShown(), isFalse);
    expect(resets, 1);
  });

  testWidgets(
    'a key held from before the sheet opened presses neither button',
    (tester) async {
      await pumpSaveBar(tester);

      // The Enter that pressed Reset, still down: its repeats reach the sheet.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await tester.tap(find.widgetWithText(FluxerButton, 'Reset'));
      await tester.pumpAndSettle();
      await tester.pump(kForkDiscardArmDelay);

      button(tester, 'Discard changes').onPressed!();
      button(tester, 'Keep editing').onPressed!();
      await tester.pumpAndSettle();
      expect(sheetShown(), isTrue);
      expect(resets, 0);

      // Let go and press again: that press is meant for the sheet.
      await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
      button(tester, 'Discard changes').onPressed!();
      await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(sheetShown(), isFalse);
      expect(resets, 1);
    },
  );

  testWidgets('Space, Space from Reset keeps the changes', (tester) async {
    await pumpSaveBar(tester, wide: true);

    Focus.of(tester.element(find.text('Reset'))).requestFocus();
    await tester.pump();
    // Space presses Reset and is held long enough to repeat, then pressed
    // again, as fast fingers would.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(sheetShown(), isTrue);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(sheetShown(), isTrue, reason: 'a repeat is not a press');
    await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();

    // The second press went to Keep editing, which has the focus.
    expect(sheetShown(), isFalse);
    expect(resets, 0);
  });

  testWidgets('the header banner Reset asks too', (tester) async {
    await tester.pumpWidget(
      pumpFluxerApp(
        child: Scaffold(
          body: FluxerUnsavedChangesBanner(
            entry: FluxerUnsavedChangesEntry(
              hasUnsavedChanges: true,
              onReset: () => resets++,
              onSave: () {},
            ),
            flashing: false,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FluxerButton, 'Reset'));
    await tester.pumpAndSettle();
    expect(resets, 0);
    await pressDiscardChanges(tester);
    expect(resets, 1);
  });
}
