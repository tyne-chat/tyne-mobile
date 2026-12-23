// SPDX-License-Identifier: AGPL-3.0-or-later

// Settings pages behind the app's router, for the tests of what keeps their
// unsaved edits (tyne-chat/tyne#1274, tyne-chat/tyne#463).

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/ui/settings/fluxer_save_bar.dart';
import 'package:fluxer_app/features/ui/settings/fluxer_settings_sheet.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod/src/framework.dart' show Override;

import '../helpers/core_test_provider_overrides.dart';
import '../helpers/test_l10n.dart';
import 'unsaved_sheet.dart';

const Size kForkPhoneSize = Size(412, 915);
const Size kForkWideSize = Size(1280, 900);

/// The app at a home page reading "home", with [page] pushed over it at
/// `/settings`, as the app pushes a settings page. Returns the router.
Future<GoRouter> pumpSettingsPage(
  WidgetTester tester, {
  required WidgetBuilder page,
  Size size = kForkPhoneSize,
  List<Override> overrides = const <Override>[],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final GoRouter router = GoRouter(
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: Text('home')),
      ),
      GoRoute(path: '/other', builder: (_, _) => const Text('other page')),
      GoRoute(
        path: '/settings',
        builder: (BuildContext context, _) => page(context),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: coreTestProviderOverrides(extra: overrides),
      child: MaterialApp.router(
        locale: kTestLocale,
        localizationsDelegates: fluxerLocalizationsDelegates,
        supportedLocales: FluxerLocalizations.supportedLocales,
        theme: forkTestTheme(),
        routerConfig: router,
      ),
    ),
  );
  unawaited(router.push<void>('/settings'));
  await tester.pumpAndSettle();
  return router;
}

/// Android's Back button.
Future<void> pressSystemBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pump();
}

bool saveBarFlashes(WidgetTester tester) =>
    tester.widget<FluxerSaveBar>(find.byType(FluxerSaveBar)).flashing;

/// Lets a flash of the save bar end, and any page that closes finish closing.
Future<void> settleAfterBack(WidgetTester tester) => tester.pumpAndSettle();

/// A page body with one switch that makes an edit, behind the save bar the
/// real pages use.
class ForkEditablePage extends StatefulWidget {
  const ForkEditablePage({super.key});

  @override
  State<ForkEditablePage> createState() => _ForkEditablePageState();
}

class _ForkEditablePageState extends State<ForkEditablePage> {
  bool _edited = false;

  @override
  Widget build(BuildContext context) => FluxerSettingsSheet(
    hasUnsavedChanges: _edited,
    onReset: () => setState(() => _edited = false),
    onSave: () => setState(() => _edited = false),
    child: Center(
      child: TextButton(
        onPressed: () => setState(() => _edited = true),
        child: Text(_edited ? 'edited' : 'edit'),
      ),
    ),
  );
}
