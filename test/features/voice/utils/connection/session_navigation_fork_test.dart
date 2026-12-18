// SPDX-License-Identifier: AGPL-3.0-or-later

// tyne-chat/tyne#1270: opening a call asks before it leaves a sheet with
// unsaved edits.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/features/ui/settings/fork_discard_changes_sheet.dart';
import 'package:fluxer_app/features/voice/providers/session_state.dart';
import 'package:fluxer_app/features/voice/utils/connection/session_navigation.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../fork_support/discard_changes.dart';
import '../../../../fork_support/unsaved_sheet.dart';
import '../../../../helpers/test_l10n.dart';
import 'session_navigation_test.dart' hide main;

void main() {
  testWidgets('opening the call asks before it leaves unsaved edits', (
    tester,
  ) async {
    const VoiceSessionState dmVoice = VoiceSessionState(
      isConnected: true,
      channelId: 'dm1',
    );
    final GoRouter router = forkUpstream.buildRouter();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          fluxerRouterProvider.overrideWithValue(router),
          ...forkUpstream.voiceNavigationOverrides(),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: kTestLocale,
          localizationsDelegates: fluxerLocalizationsDelegates,
          supportedLocales: FluxerLocalizations.supportedLocales,
          theme: forkTestTheme(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final ForkUnsavedSheet sheet = await openUnsavedSheet(
      tester,
      rootNavigatorKey.currentContext!,
    );
    void openCall() => navigateToActiveVoiceSession(
      rootNavigatorKey.currentContext!,
      voice: dmVoice,
    );

    openCall();
    await tester.pumpAndSettle();
    expect(find.byType(ForkDiscardChangesBody), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.text('Unsaved sheet'), findsOneWidget);
    expect(find.text('dm-call'), findsNothing);

    openCall();
    await pressDiscardChanges(tester);
    expect(find.text('dm-call'), findsOneWidget);
    expect(find.text('Unsaved sheet'), findsNothing);
    expect(sheet.discarded, 1);
  });
}
