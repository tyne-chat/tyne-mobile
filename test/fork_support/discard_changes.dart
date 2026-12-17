// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/ui/button/fluxer_button.dart';
import 'package:fluxer_app/features/ui/settings/fork_discard_changes_sheet.dart';

/// Answers the confirmation that Reset, or a changed copy's Cancel, opens
/// (tyne-chat/tyne#1258) with Discard changes, once Discard takes taps.
Future<void> pressDiscardChanges(WidgetTester tester) async {
  await tester.pumpAndSettle();
  expect(find.byType(ForkDiscardChangesBody), findsOneWidget);
  // Fake time: Discard ignores taps for a moment after the sheet opens.
  await tester.pump(kForkDiscardArmDelay);
  await tester.tap(find.widgetWithText(FluxerButton, 'Discard changes'));
  await tester.pumpAndSettle();
}
