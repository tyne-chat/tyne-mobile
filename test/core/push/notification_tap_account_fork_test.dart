// SPDX-License-Identifier: AGPL-3.0-or-later

// tyne-chat/tyne#1270: a notification tap asks before it leaves a sheet with
// unsaved edits, before it switches account or queues its page.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/push/notification/pending_path_provider.dart';
import 'package:fluxer_app/core/push/notification/tap_handler.dart';
import 'package:fluxer_app/features/ui/settings/fork_discard_changes_sheet.dart';
import 'package:fluxer_app/material_ui.dart';

import '../../fork_support/discard_changes.dart';
import '../../fork_support/unsaved_sheet.dart';
import '../../helpers/test_l10n.dart';

void main() {
  testWidgets('a notification tap asks before it leaves unsaved edits', (
    tester,
  ) async {
    late BuildContext homeContext;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: kTestLocale,
          localizationsDelegates: fluxerLocalizationsDelegates,
          supportedLocales: FluxerLocalizations.supportedLocales,
          theme: forkTestTheme(),
          home: Builder(
            builder: (BuildContext context) {
              homeContext = context;
              return const Scaffold(body: Text('Home'));
            },
          ),
        ),
      ),
    );
    final ProviderContainer container = ProviderScope.containerOf(homeContext);
    final ForkUnsavedSheet sheet = await openUnsavedSheet(tester, homeContext);
    const String path = '/channels/@me/dm-1/msg-9';
    void tap() => container
        .read(pushNotificationTapHandlerProvider.notifier)
        .handlePayload(<String, String>{'url': path});

    tap();
    await tester.pumpAndSettle();
    expect(find.byType(ForkDiscardChangesBody), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.text('Unsaved sheet'), findsOneWidget);
    expect(container.read(pendingPushNotificationPathProvider), isNull);

    tap();
    await pressDiscardChanges(tester);
    expect(find.text('Unsaved sheet'), findsNothing);
    expect(sheet.discarded, 1);
    // Not signed in here, so the page waits for the app to be ready.
    expect(container.read(pendingPushNotificationPathProvider)?.path, path);
  });
}
