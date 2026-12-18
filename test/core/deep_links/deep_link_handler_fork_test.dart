// SPDX-License-Identifier: AGPL-3.0-or-later

// tyne-chat/tyne#1270: a link or a notification asks before it leaves a sheet
// with unsaved edits.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/deep_links/deep_link_handler.dart';
import 'package:fluxer_app/core/providers/app/splash_exit_allowed_provider.dart';
import 'package:fluxer_app/core/providers/gateway/gateway_ready_provider.dart';
import 'package:fluxer_app/core/providers/gateway/reconnect_provider.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/core/router/route_names.dart';
import 'package:fluxer_app/features/ui/settings/fork_discard_changes_sheet.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../fork_support/discard_changes.dart';
import '../../fork_support/unsaved_sheet.dart';
import '../../helpers/test_l10n.dart';

class _QuietDeepLinkHandler extends DeepLinkHandler {
  // No platform links in a test.
  @override
  void build() {}
}

void main() {
  testWidgets('a link asks before it leaves unsaved edits', (tester) async {
    late BuildContext homeContext;
    final GoRouter router = GoRouter(
      initialLocation: RoutePaths.me,
      routes: <RouteBase>[
        GoRoute(
          path: RoutePaths.me,
          builder: (BuildContext context, _) {
            homeContext = context;
            return const Scaffold(body: Text('Home'));
          },
        ),
        GoRoute(
          path: RoutePaths.discover,
          builder: (_, _) => const Scaffold(body: Text('Discover')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          fluxerRouterProvider.overrideWithValue(router),
          deepLinkHandlerProvider.overrideWith(_QuietDeepLinkHandler.new),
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
    final ProviderContainer container = ProviderScope.containerOf(homeContext)
      ..read(authStateProvider.notifier).setAuthenticated(value: true)
      ..read(gatewayReadyProvider.notifier).setReady()
      ..read(gatewayConnectionFailedProvider.notifier).setFailed(value: false)
      ..read(splashExitAllowedProvider.notifier).allow();
    final ForkUnsavedSheet sheet = await openUnsavedSheet(tester, homeContext);
    void openDiscover() => container
        .read(deepLinkHandlerProvider.notifier)
        .handlePath(RoutePaths.discover);

    openDiscover();
    await tester.pumpAndSettle();
    expect(find.byType(ForkDiscardChangesBody), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.text('Unsaved sheet'), findsOneWidget);
    expect(find.text('Discover'), findsNothing);
    expect(sheet.discarded, 0);

    openDiscover();
    await pressDiscardChanges(tester);
    expect(find.text('Discover'), findsOneWidget);
    expect(find.text('Unsaved sheet'), findsNothing);
    expect(sheet.discarded, 1);
  });
}
