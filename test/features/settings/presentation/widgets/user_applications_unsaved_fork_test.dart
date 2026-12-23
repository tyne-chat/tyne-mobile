// SPDX-License-Identifier: AGPL-3.0-or-later

// An application's details go back to the list from inside the page: its own
// button and, on a phone, system Back. Both wait for unsaved edits
// (tyne-chat/tyne#1274).

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/settings/presentation/widgets/user_applications.dart';
import 'package:fluxer_app/features/settings/providers/view_models/applications_view_model.dart';
import 'package:fluxer_app/features/ui/settings/fork_unsaved_page_guard.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_dart/export.dart';

import '../../../../fork_support/discard_changes.dart';
import '../../../../fork_support/unsaved_settings_pages.dart';

class _OneApplication extends ApplicationsViewModel {
  static const ApplicationResponse _app = ApplicationResponse(
    id: '1472966805036568643',
    name: 'Bot',
    redirectUris: <String>[],
    botPublic: true,
    botRequireCodeGrant: false,
  );

  @override
  ApplicationsViewState build() => ApplicationsViewState(
    isLoading: false,
    applications: const <ApplicationResponse>[_app],
    selectedAppId: _app.id,
    selectedApplication: _app,
  );
}

void main() {
  Future<void> openEdited(WidgetTester tester) async {
    await pumpSettingsPage(
      tester,
      overrides: [
        applicationsViewModelProvider.overrideWith(_OneApplication.new),
      ],
      page: (_) =>
          const Scaffold(body: ForkUnsavedPageGuard(child: UserApplications())),
    );
    await tester.enterText(find.widgetWithText(TextField, 'Bot'), 'Renamed');
    await tester.pumpAndSettle();
  }

  Finder edited() => find.widgetWithText(TextField, 'Renamed');

  testWidgets('Back to list keeps an edited application, until it is reset', (
    tester,
  ) async {
    await openEdited(tester);
    await tester.tap(find.text('Back to list'));
    await tester.pump();
    expect(saveBarFlashes(tester), isTrue);
    await settleAfterBack(tester);
    expect(edited(), findsOneWidget);

    await tester.tap(find.text('Reset'));
    await pressDiscardChanges(tester);
    await tester.tap(find.text('Back to list'));
    await tester.pumpAndSettle();
    expect(find.text('Back to list'), findsNothing);
    expect(find.byType(UserApplications), findsOneWidget);
  });

  testWidgets('system Back keeps it too', (tester) async {
    await openEdited(tester);
    await pressSystemBack(tester);
    await settleAfterBack(tester);
    expect(edited(), findsOneWidget);
  });
}
