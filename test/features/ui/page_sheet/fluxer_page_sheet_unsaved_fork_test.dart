// SPDX-License-Identifier: AGPL-3.0-or-later

// A phone's user settings pages are page sheets. One with unsaved edits stays
// open on every way out: the header's back arrow, system Back, and on iOS a
// drag of the sheet (tyne-chat/tyne#463, tyne-chat/tyne#348).

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/ui/page_sheet/fluxer_page_sheet.dart';
import 'package:fluxer_app/material_ui.dart';

import '../../../fork_support/discard_changes.dart';
import '../../../fork_support/unsaved_settings_pages.dart';

/// Opens the settings list's root sheet, then a page over it, as User Settings
/// does on a phone; [pageOnly] opens the page as the root sheet.
Future<void> _openPage(WidgetTester tester, {bool pageOnly = false}) async {
  late BuildContext home;
  await pumpSettingsPage(
    tester,
    page: (_) => Builder(
      builder: (BuildContext context) {
        home = context;
        return const Scaffold(body: Text('behind'));
      },
    ),
  );
  Future<void> openPage(
    BuildContext context,
    FluxerPageSheetPresentation presentation,
  ) => FluxerPageSheet.showScrollable<void>(
    context,
    title: 'Profile',
    presentation: presentation,
    builder: (_, _, _) => const ForkEditablePage(),
  );
  if (pageOnly) {
    unawaited(openPage(home, FluxerPageSheetPresentation.root));
    await tester.pumpAndSettle();
    return;
  }
  late BuildContext list;
  unawaited(
    FluxerPageSheet.showScrollable<void>(
      home,
      title: 'Settings',
      presentation: FluxerPageSheetPresentation.root,
      builder: (BuildContext context, _, _) {
        list = context;
        return const Text('settings list');
      },
    ),
  );
  await tester.pumpAndSettle();
  unawaited(openPage(list, FluxerPageSheetPresentation.nested));
  await tester.pumpAndSettle();
}

Future<void> _edit(WidgetTester tester) async {
  await tester.tap(find.text('edit'));
  await tester.pumpAndSettle();
}

void main() {
  const TargetPlatformVariant phones = TargetPlatformVariant(<TargetPlatform>{
    TargetPlatform.android,
    TargetPlatform.iOS,
  });

  testWidgets('the back arrow leaves a page without edits', (tester) async {
    await _openPage(tester);
    await tester.tap(find.byTooltip('Back').last);
    await tester.pumpAndSettle();
    expect(find.byType(ForkEditablePage), findsNothing);
    expect(find.text('settings list'), findsOneWidget);
  }, variant: phones);

  testWidgets('the back arrow keeps the edits until they are reset', (
    tester,
  ) async {
    await _openPage(tester);
    await _edit(tester);
    await tester.tap(find.byTooltip('Back').last);
    await tester.pump();
    expect(saveBarFlashes(tester), isTrue);
    await settleAfterBack(tester);
    expect(find.text('edited'), findsOneWidget);

    await tester.tap(find.text('Reset'));
    await pressDiscardChanges(tester);
    await tester.tap(find.byTooltip('Back').last);
    await tester.pumpAndSettle();
    expect(find.byType(ForkEditablePage), findsNothing);
  }, variant: phones);

  testWidgets('system Back keeps the edits', (tester) async {
    await _openPage(tester);
    await _edit(tester);
    await pressSystemBack(tester);
    expect(saveBarFlashes(tester), isTrue);
    await settleAfterBack(tester);
    expect(find.text('edited'), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('Close keeps the edits of a page opened alone', (tester) async {
    await _openPage(tester, pageOnly: true);
    await _edit(tester);
    await tester.tap(find.byTooltip('Close'));
    await tester.pump();
    expect(saveBarFlashes(tester), isTrue);
    await settleAfterBack(tester);
    expect(find.text('edited'), findsOneWidget);
  }, variant: phones);

  testWidgets('dragging the sheet down closes it only without edits', (
    tester,
  ) async {
    await _openPage(tester);
    await _edit(tester);
    await tester.fling(find.text('Profile'), const Offset(0, 500), 2000);
    await tester.pumpAndSettle();
    expect(find.text('edited'), findsOneWidget);

    await tester.tap(find.text('Reset'));
    await pressDiscardChanges(tester);
    await tester.fling(find.text('Profile'), const Offset(0, 500), 2000);
    await tester.pumpAndSettle();
    expect(find.byType(ForkEditablePage), findsNothing);
    expect(find.text('behind'), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
