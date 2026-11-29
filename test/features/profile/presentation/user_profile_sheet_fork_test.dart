// SPDX-License-Identifier: AGPL-3.0-or-later

// Fork: desktop pointer UI must still open persona profiles in the full
// sheet/dialog instead of the account popout card or desktop account modal
// (tyne-chat/tyne#969).
import 'dart:async';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/profile/domain/public_persona.dart';
import 'package:fluxer_app/features/profile/presentation/user_profile_sheet.dart';
import 'package:fluxer_app/features/profile/presentation/widgets/full_profile/content.dart';
import 'package:fluxer_app/features/profile/presentation/widgets/user_profile_popout_card.dart';
import 'package:fluxer_app/features/profile/presentation/widgets/user_profile_view.dart';
import 'package:fluxer_app/features/profile/providers/public_persona_list_provider.dart';
import 'package:fluxer_app/features/profile/providers/public_persona_provider.dart';
import 'package:fluxer_app/features/ui/desktop_surface/fluxer_desktop_surface.dart';
import 'package:fluxer_app/features/ui/toast/fluxer_toast_overlay.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/utils/fluxer_haptics.dart';
import 'package:fluxer_dart/export.dart';
import 'package:riverpod/src/framework.dart' show Override;

import '../../../helpers/input_modality_override.dart';
import '../../../helpers/open_test_database.dart';
import '../../../helpers/test_l10n.dart';
import 'widgets/user_profile_view_test.dart' hide main;

const PersonaProfileKey _kPersonaKey = (
  userId: forkKOtherUserId,
  personaId: 'p1',
);

const PublicPersona _kPublicPersona = PublicPersona(id: 'p1', name: 'Ada');

Message _personaMessage({String? personaId = 'p1'}) => Message(
  id: 'm1',
  channelId: 'c1',
  authorId: forkKOtherUserId,
  authorName: 'PT Nick',
  content: 'hello',
  timestamp: DateTime.utc(2026),
  personaId: personaId,
  personaName: 'Ada',
);

Widget _host(
  WidgetTester tester, {
  required Future<void> Function(BuildContext context) onOpen,
}) {
  tester.view.physicalSize = const Size(1000, 700);
  tester.view.devicePixelRatio = 1;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  final colorTheme = buildDarkColorTheme();
  return ProviderScope(
    overrides: forkUpstream.otherUserOverrides(
      Future<UserProfileFullResponse?>.value(),
      null,
    ),
    child: ProviderScope(
      overrides: <Override>[
        inputModalityOverride(touch: false),
        fluxerDatabaseProvider.overrideWithValue(openTestDatabase()),
        publicPersonaListProvider(forkKOtherUserId).overrideWith(
          (Ref ref) => const PublicPersonaListLoaded(
            PublicPersonaList(personas: <PublicPersona>[_kPublicPersona]),
          ),
        ),
        publicPersonaProvider(
          _kPersonaKey,
        ).overrideWith((Ref ref) => _kPublicPersona),
        personaProfilePrivateProvider(
          _kPersonaKey,
        ).overrideWith((Ref ref) => false),
      ],
      child: MaterialApp(
        locale: kTestLocale,
        localizationsDelegates: FluxerLocalizations.localizationsDelegates,
        supportedLocales: FluxerLocalizations.supportedLocales,
        theme: buildFluxerTheme(
          colorTheme: colorTheme,
          textTheme: FluxerTextTheme.fromColors(colorTheme),
          layoutTheme: FluxerLayoutTheme.scaled(),
        ),
        home: FluxerToastOverlay(
          child: Scaffold(
            body: Builder(
              builder: (BuildContext context) => TextButton(
                onPressed: () => unawaited(onOpen(context)),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  setUp(() => FluxerHaptics.enabled = false);
  tearDown(() => FluxerHaptics.enabled = true);

  group('FluxerUserProfileSheet desktop persona routing', () {
    testWidgets(
      'show(personaId:) opens persona sheet instead of popout/modal',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          _host(
            tester,
            onOpen: (BuildContext context) => FluxerUserProfileSheet.show(
              context,
              userId: forkKOtherUserId,
              personaId: 'p1',
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(find.byType(FluxerDesktopPopoutPanel), findsNothing);
        expect(find.byType(UserProfilePopoutCard), findsNothing);
        expect(find.byType(UserProfileModalContent), findsNothing);
        expect(find.byType(UserProfileView), findsOneWidget);
        expect(find.text('Ada'), findsWidgets);
        await releaseTestWidgetTree(tester);
      },
    );

    testWidgets(
      'show(message:) with message.isPersona opens persona sheet even if personaId is omitted',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          _host(
            tester,
            onOpen: (BuildContext context) => FluxerUserProfileSheet.show(
              context,
              userId: forkKOtherUserId,
              message: _personaMessage(personaId: null),
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(find.byType(FluxerDesktopPopoutPanel), findsNothing);
        expect(find.byType(UserProfilePopoutCard), findsNothing);
        expect(find.byType(UserProfileModalContent), findsNothing);
        expect(find.byType(UserProfileView), findsOneWidget);
        expect(find.text('Ada'), findsWidgets);
        await releaseTestWidgetTree(tester);
      },
    );

    testWidgets(
      'showFull(personaId: / message.isPersona) opens persona sheet instead of desktop modal',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          _host(
            tester,
            onOpen: (BuildContext context) => FluxerUserProfileSheet.showFull(
              context,
              userId: forkKOtherUserId,
              personaId: 'p1',
              message: _personaMessage(),
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(find.byType(UserProfileModalContent), findsNothing);
        expect(find.byType(UserProfileView), findsOneWidget);
        expect(find.text('Ada'), findsWidgets);
        await releaseTestWidgetTree(tester);
      },
    );
  });
}
