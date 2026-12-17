// SPDX-License-Identifier: AGPL-3.0-or-later

// tyne-chat/tyne#1270: a sheet holding unsaved edits stays open when the route
// changes, and the router hears when the last such sheet is done.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/ui/bottom_sheet/fluxer_bottom_sheet.dart';
import 'package:fluxer_app/features/ui/bottom_sheet/fork_unsaved_sheets.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../helpers/test_l10n.dart';

void main() {
  group('ForkUnsavedSheets', () {
    test('holds marked routes, and tells listeners once per change', () async {
      final ForkUnsavedSheets sheets = ForkUnsavedSheets();
      addTearDown(sheets.dispose);
      final Route<void> route = MaterialPageRoute<void>(
        builder: (_) => const SizedBox(),
      );
      int heard = 0;
      sheets
        ..addListener(() => heard++)
        ..mark(route, unsaved: true);
      expect(sheets.holds(route), isTrue);
      expect(sheets.isEmpty, isFalse);
      expect(heard, 0, reason: 'listeners hear in a microtask');
      sheets.mark(route, unsaved: true);
      await Future<void>.value();
      expect(heard, 1);

      sheets
        ..mark(route, unsaved: false)
        ..mark(null, unsaved: true);
      await Future<void>.value();
      expect(sheets.isEmpty, isTrue);
      expect(heard, 2);
    });

    test('the router hears of changes until it is disposed', () async {
      int refreshes = 0;
      final Provider<int> router = Provider<int>((Ref ref) {
        forkRefreshRouterOnUnsavedSheets(ref, () => refreshes++);
        return 0;
      });
      final ProviderContainer container = ProviderContainer()..read(router);
      final Route<void> route = MaterialPageRoute<void>(
        builder: (_) => const SizedBox(),
      );

      forkUnsavedSheets.mark(route, unsaved: true);
      await Future<void>.value();
      expect(refreshes, 1);
      expect(forkHoldsReconnecting(), isTrue);

      container.dispose();
      forkUnsavedSheets.mark(route, unsaved: false);
      await Future<void>.value();
      expect(refreshes, 1);
      expect(forkHoldsReconnecting(), isFalse);
    });
  });

  group('a sheet over the app when the route changes', () {
    late GoRouter router;
    late BuildContext pageContext;
    Route<dynamic>? sheetRoute;

    Future<void> pumpApp(WidgetTester tester) async {
      tester.view
        ..physicalSize = const Size(400, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      router = GoRouter(
        initialLocation: '/a',
        routes: <RouteBase>[
          ShellRoute(
            builder: (_, _, Widget child) => Scaffold(body: child),
            routes: <RouteBase>[
              GoRoute(
                path: '/a',
                builder: (BuildContext context, _) {
                  pageContext = context;
                  return const Text('Page A');
                },
              ),
              GoRoute(path: '/b', builder: (_, _) => const Text('Page B')),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      final colorTheme = buildDarkColorTheme();
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            routerConfig: router,
            locale: kTestLocale,
            localizationsDelegates: fluxerLocalizationsDelegates,
            supportedLocales: FluxerLocalizations.supportedLocales,
            theme: buildFluxerTheme(
              colorTheme: colorTheme,
              textTheme: FluxerTextTheme.fromColors(colorTheme),
              layoutTheme: FluxerLayoutTheme.scaled(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      FluxerBottomSheet.show<void>(
        pageContext,
        useRootNavigator: true,
        builder: (BuildContext sheetContext, VoidCallback close) => Builder(
          builder: (BuildContext context) {
            sheetRoute = ModalRoute.of(context);
            return const Text('Sheet');
          },
        ),
      ).ignore();
      await tester.pumpAndSettle();
      expect(find.text('Sheet'), findsOneWidget);
    }

    tearDown(() => forkUnsavedSheets.mark(sheetRoute, unsaved: false));

    testWidgets('closes, as upstream has it', (tester) async {
      await pumpApp(tester);

      router.go('/b');
      await tester.pumpAndSettle();
      expect(find.text('Page B'), findsOneWidget);
      expect(find.text('Sheet'), findsNothing);
    });

    testWidgets('stays while it holds unsaved edits', (tester) async {
      await pumpApp(tester);
      forkUnsavedSheets.mark(sheetRoute, unsaved: true);

      router.go('/b');
      await tester.pumpAndSettle();
      expect(find.text('Page B'), findsOneWidget);
      expect(find.text('Sheet'), findsOneWidget);

      // Done with its edits, it closes at the next route change, not this
      // one's late echo.
      forkUnsavedSheets.mark(sheetRoute, unsaved: false);
      await tester.pumpAndSettle();
      expect(find.text('Sheet'), findsOneWidget);
      router.go('/a');
      await tester.pumpAndSettle();
      expect(find.text('Sheet'), findsNothing);
    });
  });
}
