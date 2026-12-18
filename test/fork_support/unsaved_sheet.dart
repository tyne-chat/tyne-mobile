// SPDX-License-Identifier: AGPL-3.0-or-later

// A sheet holding unsaved edits, for the tests of what asks before it leaves
// them (tyne-chat/tyne#1270).

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/ui/bottom_sheet/fluxer_bottom_sheet.dart';
import 'package:fluxer_app/features/ui/bottom_sheet/fork_unsaved_sheets.dart';
import 'package:fluxer_app/material_ui.dart';

/// The app's theme, which the discard question's buttons need.
ThemeData forkTestTheme() {
  final colorTheme = buildDarkColorTheme();
  return buildFluxerTheme(
    colorTheme: colorTheme,
    textTheme: FluxerTextTheme.fromColors(colorTheme),
    layoutTheme: FluxerLayoutTheme.scaled(),
  );
}

/// A sheet marked as holding unsaved edits, and how often they were
/// discarded from outside it.
class ForkUnsavedSheet {
  Route<dynamic>? route;
  int discarded = 0;
}

/// Opens a sheet reading "Unsaved sheet" over [context]'s root navigator and
/// marks it, until the test ends.
Future<ForkUnsavedSheet> openUnsavedSheet(
  WidgetTester tester,
  BuildContext context,
) async {
  final ForkUnsavedSheet sheet = ForkUnsavedSheet();
  FluxerBottomSheet.show<void>(
    context,
    useRootNavigator: true,
    builder: (_, _) => Builder(
      builder: (BuildContext sheetContext) {
        sheet.route = ModalRoute.of(sheetContext);
        return const Text('Unsaved sheet');
      },
    ),
  ).ignore();
  await tester.pumpAndSettle();
  forkUnsavedSheets.mark(
    sheet.route,
    unsaved: true,
    onDiscard: () => sheet.discarded++,
  );
  addTearDown(() => forkUnsavedSheets.mark(sheet.route, unsaved: false));
  return sheet;
}
