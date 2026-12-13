// Fork: tests the fork adds, kept out of upstream's user_profile_view_test.dart so that file stays as
// upstream has it.

import 'dart:async';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/chat/utils/messages/fork_blocked_persona.dart';
import 'package:fluxer_app/features/dm/data/dm_repository.dart';
import 'package:fluxer_app/features/dm/domain/dm_conversation.dart';
import 'package:fluxer_app/features/dm/providers/dm_providers.dart';
import 'package:fluxer_app/features/friends/domain/friend.dart';
import 'package:fluxer_app/features/guilds/domain/guild.dart';
import 'package:fluxer_app/features/guilds/providers/guild_list_view_model.dart';
import 'package:fluxer_app/features/profile/domain/imported_placeholder.dart';
import 'package:fluxer_app/features/profile/domain/persona.dart';
import 'package:fluxer_app/features/profile/domain/public_persona.dart';
import 'package:fluxer_app/features/profile/presentation/widgets/bio_card.dart';
import 'package:fluxer_app/features/profile/presentation/widgets/imported_user_tag.dart';
import 'package:fluxer_app/features/profile/presentation/widgets/persona_gallery_entry.dart';
import 'package:fluxer_app/features/profile/presentation/widgets/relationship_button.dart';
import 'package:fluxer_app/features/profile/presentation/widgets/user_profile_action_card_row.dart';
import 'package:fluxer_app/features/profile/presentation/widgets/user_profile_view.dart';
import 'package:fluxer_app/features/profile/providers/imported_conversation_provider.dart';
import 'package:fluxer_app/features/profile/providers/mutual_groups_provider.dart';
import 'package:fluxer_app/features/profile/providers/persona_blocks_provider.dart';
import 'package:fluxer_app/features/profile/providers/persona_providers.dart';
import 'package:fluxer_app/features/profile/providers/public_persona_list_provider.dart';
import 'package:fluxer_app/features/profile/providers/user_relationship_provider.dart';
import 'package:fluxer_app/features/ui/button/fluxer_button.dart';
import 'package:fluxer_app/features/ui/toast/fluxer_toast_overlay.dart';
import 'package:fluxer_app/l10n_fork/fork_localizations_x.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/icons/phosphor.dart';
import 'package:fluxer_app/shared/providers/input_modality_provider.dart';
import 'package:fluxer_app/shared/utils/fluxer_haptics.dart';
import 'package:fluxer_dart/export.dart';
import 'package:riverpod/src/framework.dart' show Override;

import '../../../../helpers/input_modality_override.dart';
import '../../../../helpers/open_test_database.dart';
import '../../../../helpers/test_l10n.dart';
import 'user_profile_view_test.dart' hide main;

class _FakeMyPersonasNotifier extends MyPersonasNotifier {
  _FakeMyPersonasNotifier(this._initial);
  final List<Persona> _initial;

  @override
  AsyncValue<List<Persona>> build() => AsyncValue.data(_initial);
}

/// Personas that have not arrived, because the load is running or has failed.
class _UnloadedPersonas extends MyPersonasNotifier {
  _UnloadedPersonas(this._state);
  final AsyncValue<List<Persona>> _state;

  /// How often the list was asked for.
  static int loads = 0;

  @override
  AsyncValue<List<Persona>> build() {
    loads++;
    return _state;
  }
}

class _EmptyGuildList extends GuildListViewModel {
  @override
  GuildListViewState build() => const GuildListViewState(guilds: <Guild>[]);
}

class _NoBlockedPersonas extends PersonaBlocksNotifier {
  @override
  Set<String> build() => const <String>{};
}

/// Starts from [initial] and records each block and unblock, which succeed
/// at once, as the server's answer would replace the list.
class _SpyPersonaBlocks extends PersonaBlocksNotifier {
  _SpyPersonaBlocks(this.initial);

  final Set<String> initial;
  final List<String> calls = <String>[];

  @override
  Set<String> build() => initial;

  @override
  Future<void> block(String userId, String personaId) async {
    calls.add('block $userId:$personaId');
    replaceKeys(<String>{...state, personaBlockKey(userId, personaId)});
  }

  @override
  Future<void> unblock(String userId, String personaId) async {
    calls.add('unblock $userId:$personaId');
    replaceKeys(<String>{...state}..remove(personaBlockKey(userId, personaId)));
  }
}

/// Records whose DM channel was asked for. The request never answers: these
/// tests are about what happens before it, and an answer would navigate.
class _SpyDmRepository implements DmRepository {
  final List<String> asked = <String>[];

  @override
  Future<String> ensureDmChannel(String userId) {
    asked.add(userId);
    return Completer<String>().future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // The test above opens the app's own database and never closes it.
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  setUp(() {
    FluxerHaptics.enabled = false;
  });

  tearDown(() {
    FluxerHaptics.enabled = true;
  });

  testWidgets(
    'own persona profile resolves from myPersonasProvider and displays edit button',
    (tester) async {
      final ScrollController scrollController = ScrollController();
      addTearDown(scrollController.dispose);

      const testPersona = Persona(
        id: 'persona_1',
        name: 'Sneaks Test',
        bio: 'Sneaky bio',
        personaTags: [PersonaTag(prefix: 'Snk:')],
      );

      final colorTheme = buildDarkColorTheme();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...forkUpstream.overrides(),
            myPersonasProvider.overrideWith(
              () => _FakeMyPersonasNotifier([testPersona]),
            ),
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
                body: UserProfileView(
                  userId: forkKUserId,
                  personaId: 'persona_1',
                  autoFocusNote: false,
                  scrollController: scrollController,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sneaks Test'), findsOneWidget);
      expect(find.text(testL10n.fork.personaEditPersona), findsOneWidget);
    },
  );

  Future<void> pumpOwnPersonaProfile(
    WidgetTester tester,
    AsyncValue<List<Persona>> personas,
  ) async {
    final ScrollController scrollController = ScrollController();
    addTearDown(scrollController.dispose);
    _UnloadedPersonas.loads = 0;

    final colorTheme = buildDarkColorTheme();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...forkUpstream.overrides(),
          // With no persona loaded the view looks in the device's database.
          fluxerDatabaseProvider.overrideWithValue(openTestDatabase()),
          myPersonasProvider.overrideWith(() => _UnloadedPersonas(personas)),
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
              body: UserProfileView(
                userId: forkKUserId,
                personaId: 'persona_1',
                autoFocusNote: false,
                scrollController: scrollController,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('Edit does not open before the personas have loaded', (
    tester,
  ) async {
    await pumpOwnPersonaProfile(tester, const AsyncValue.loading());

    await tester.tap(find.byType(FluxerButton).last, warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(TextField), findsNothing);
    await releaseTestWidgetTree(tester);
  });

  testWidgets('Edit asks for the personas again after a failed load', (
    tester,
  ) async {
    await pumpOwnPersonaProfile(
      tester,
      AsyncValue.error(Exception('offline'), StackTrace.empty),
    );
    final int loads = _UnloadedPersonas.loads;

    await tester.tap(find.text(testL10n.fork.personaEditPersona));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(TextField), findsNothing);
    expect(_UnloadedPersonas.loads, loads + 1);
    await releaseTestWidgetTree(tester);
  });

  group('imported placeholder accounts (tyne-chat/tyne#682)', () {
    UserProfileFullResponse profile({required int flags, bool bot = false}) =>
        UserProfileFullResponse(
          user: UserPartialResponse(
            id: forkKOtherUserId,
            username: 'generalstrax',
            discriminator: '4821',
            globalName: 'generalstrax',
            avatar: null,
            avatarColor: null,
            flags: flags,
            bot: bot,
          ),
          userProfile: const UserProfileFullResponseUserProfile(
            bio: null,
            pronouns: null,
            banner: null,
            accentColor: null,
          ),
          timezoneOffset: null,
        );

    Future<void> pumpProfile(
      WidgetTester tester, {
      required int flags,
      bool bot = false,
      bool popout = false,
    }) async {
      final ScrollController scrollController = ScrollController();
      addTearDown(scrollController.dispose);
      final colorTheme = buildDarkColorTheme();
      await tester.pumpWidget(
        ProviderScope(
          overrides: forkUpstream.otherUserOverrides(
            Future<UserProfileFullResponse?>.value(
              profile(flags: flags, bot: bot),
            ),
            null,
          ),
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
                body: UserProfileView(
                  userId: forkKOtherUserId,
                  autoFocusNote: false,
                  popout: popout,
                  scrollController: scrollController,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    final Finder addFriend = find.descendant(
      of: find.byType(UserProfileRelationshipButton),
      matching: find.byType(PhosphorIcon),
    );

    test("the flag is the server's IMPORTED bit", () {
      expect(kForkUserFlagImported, 1073741824);
      expect(isImportedPlaceholder(kForkUserFlagImported | 1), isTrue);
      expect(isImportedPlaceholder(0), isFalse);
      expect(isImportedPlaceholder(null), isFalse);
    });

    testWidgets('a full profile shows the tag and offers no Message or Add '
        'friend', (tester) async {
      await pumpProfile(tester, flags: kForkUserFlagImported);

      expect(find.byType(ImportedUserTag), findsOneWidget);
      expect(
        find.text(testL10n.fork.importedUserTag.toUpperCase()),
        findsOneWidget,
      );
      expect(find.text(testL10n.userProfileMessage), findsNothing);
      expect(find.text(testL10n.userProfileVoiceCall), findsNothing);
      expect(addFriend, findsNothing);
      await releaseTestWidgetTree(tester);
    });

    testWidgets('an ordinary account keeps Message and Add friend', (
      tester,
    ) async {
      await pumpProfile(tester, flags: 0);

      expect(find.byType(ImportedUserTag), findsNothing);
      expect(find.text(testL10n.userProfileMessage), findsOneWidget);
      expect(addFriend, findsOneWidget);
      await releaseTestWidgetTree(tester);
    });

    testWidgets('the popout shows the tag and no Message', (tester) async {
      await pumpProfile(tester, flags: kForkUserFlagImported, popout: true);

      expect(find.byType(ImportedUserTag), findsOneWidget);
      expect(find.text(testL10n.userProfileMessage), findsNothing);
      await releaseTestWidgetTree(tester);
    });

    testWidgets('the popout of an ordinary account keeps Message', (
      tester,
    ) async {
      await pumpProfile(tester, flags: 0, popout: true);

      expect(find.byType(ImportedUserTag), findsNothing);
      expect(find.text(testL10n.userProfileMessage), findsOneWidget);
      await releaseTestWidgetTree(tester);
    });

    testWidgets('a bot the import made shows the tag, in the full profile '
        'and the popout', (tester) async {
      await pumpProfile(tester, flags: kForkUserFlagImported, bot: true);
      expect(find.byType(ImportedUserTag), findsOneWidget);
      expect(find.text(testL10n.userProfileMessage), findsNothing);
      await releaseTestWidgetTree(tester);

      await pumpProfile(
        tester,
        flags: kForkUserFlagImported,
        bot: true,
        popout: true,
      );
      expect(find.byType(ImportedUserTag), findsOneWidget);
      await releaseTestWidgetTree(tester);
    });

    testWidgets('another bot shows no Imported tag', (tester) async {
      await pumpProfile(tester, flags: 0, bot: true);
      expect(find.byType(ImportedUserTag), findsNothing);
      await releaseTestWidgetTree(tester);
    });
  });

  group('desktop account profile modal (tyne-chat/tyne#969)', () {
    UserProfileFullResponse modalProfile({
      required int flags,
      bool bot = false,
    }) => UserProfileFullResponse(
      user: UserPartialResponse(
        id: forkKOtherUserId,
        username: 'generalstrax',
        discriminator: '4821',
        globalName: 'generalstrax',
        avatar: null,
        avatarColor: null,
        flags: flags,
        bot: bot,
      ),
      userProfile: const UserProfileFullResponseUserProfile(
        bio: null,
        pronouns: null,
        banner: null,
        accentColor: null,
      ),
      timezoneOffset: null,
    );

    Future<void> pumpModal(
      WidgetTester tester, {
      required String userId,
      required List<Override> baseOverrides,
      List<Override> extraOverrides = const <Override>[],
    }) async {
      tester.view.physicalSize = const Size(1000, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      final ScrollController scrollController = ScrollController();
      addTearDown(scrollController.dispose);
      final colorTheme = buildDarkColorTheme();
      await tester.pumpWidget(
        ProviderScope(
          overrides: baseOverrides,
          child: ProviderScope(
            overrides: <Override>[
              inputModalityOverride(touch: false),
              guildListViewModelProvider.overrideWith(_EmptyGuildList.new),
              mutualGroupsProvider(
                userId,
              ).overrideWithValue(const <DmConversation>[]),
              fluxerDatabaseProvider.overrideWithValue(openTestDatabase()),
              ...extraOverrides,
            ],
            child: MaterialApp(
              locale: kTestLocale,
              localizationsDelegates:
                  FluxerLocalizations.localizationsDelegates,
              supportedLocales: FluxerLocalizations.supportedLocales,
              theme: buildFluxerTheme(
                colorTheme: colorTheme,
                textTheme: FluxerTextTheme.fromColors(colorTheme),
                layoutTheme: FluxerLayoutTheme.scaled(),
              ),
              home: DesktopPointerUiScope(
                child: FluxerToastOverlay(
                  child: Scaffold(
                    body: UserProfileView(
                      userId: userId,
                      autoFocusNote: false,
                      modal: true,
                      useCurrentUserCache: userId == forkKUserId,
                      scrollController: scrollController,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets(
      'imported placeholder modal without imported DM shows tag and omits Message/Open DM/Add friend',
      (tester) async {
        await pumpModal(
          tester,
          userId: forkKOtherUserId,
          baseOverrides: forkUpstream.otherUserOverrides(
            Future<UserProfileFullResponse?>.value(
              modalProfile(flags: kForkUserFlagImported),
            ),
            null,
          ),
          extraOverrides: <Override>[
            importedConversationProvider(
              forkKOtherUserId,
            ).overrideWith((Ref ref) => null),
          ],
        );

        expect(find.byType(ImportedUserTag), findsOneWidget);
        expect(find.text(testL10n.userProfileMessage), findsNothing);
        expect(find.text(testL10n.userProfileOpenDm), findsNothing);
        expect(
          find.byWidgetPredicate(
            (Widget w) =>
                w is PhosphorIcon && w.icon == PhosphorIconsFill.userPlus,
          ),
          findsNothing,
        );
        await releaseTestWidgetTree(tester);
      },
    );

    testWidgets(
      'imported placeholder modal with imported DM shows Open DM and omits Message/Add friend',
      (tester) async {
        await pumpModal(
          tester,
          userId: forkKOtherUserId,
          baseOverrides: forkUpstream.otherUserOverrides(
            Future<UserProfileFullResponse?>.value(
              modalProfile(flags: kForkUserFlagImported),
            ),
            null,
          ),
          extraOverrides: <Override>[
            importedConversationProvider(
              forkKOtherUserId,
            ).overrideWith((Ref ref) => 'dm_imported_1'),
          ],
        );

        expect(find.byType(ImportedUserTag), findsOneWidget);
        expect(find.text(testL10n.userProfileOpenDm), findsOneWidget);
        expect(find.text(testL10n.userProfileMessage), findsNothing);
        expect(
          find.byWidgetPredicate(
            (Widget w) =>
                w is PhosphorIcon && w.icon == PhosphorIconsFill.userPlus,
          ),
          findsNothing,
        );
        await releaseTestWidgetTree(tester);
      },
    );

    testWidgets(
      'imported bot modal shows Imported tag and no persona gallery',
      (tester) async {
        await pumpModal(
          tester,
          userId: forkKOtherUserId,
          baseOverrides: forkUpstream.otherUserOverrides(
            Future<UserProfileFullResponse?>.value(
              modalProfile(flags: kForkUserFlagImported, bot: true),
            ),
            null,
          ),
          extraOverrides: <Override>[
            importedConversationProvider(
              forkKOtherUserId,
            ).overrideWith((Ref ref) => null),
          ],
        );

        expect(find.byType(ImportedUserTag), findsOneWidget);
        expect(find.byType(PersonaGalleryRow), findsNothing);
        await releaseTestWidgetTree(tester);
      },
    );

    testWidgets(
      'ordinary account modal shows display tag pill and Personas gallery row',
      (tester) async {
        await pumpModal(
          tester,
          userId: forkKOtherUserId,
          baseOverrides: forkUpstream.otherUserOverrides(
            Future<UserProfileFullResponse?>.value(modalProfile(flags: 0)),
            null,
          ),
          extraOverrides: <Override>[
            publicPersonaListProvider(forkKOtherUserId).overrideWith(
              (Ref ref) => const PublicPersonaListLoaded(
                PublicPersonaList(
                  personas: <PublicPersona>[
                    PublicPersona(id: 'p1', name: 'Ada'),
                  ],
                  displayTagText: 'SYS',
                ),
              ),
            ),
          ],
        );

        expect(find.text('SYS'), findsOneWidget);
        expect(find.byType(PersonaGalleryPill), findsOneWidget);
        expect(find.byType(PersonaGalleryRow), findsOneWidget);
        await releaseTestWidgetTree(tester);
      },
    );

    testWidgets(
      'own account modal shows Personas gallery section in Overview',
      (tester) async {
        await pumpModal(
          tester,
          userId: forkKUserId,
          baseOverrides: forkUpstream.overrides(),
          extraOverrides: <Override>[
            myPersonasProvider.overrideWith(
              () => _FakeMyPersonasNotifier(const <Persona>[
                Persona(id: 'p1', name: 'Sneaks'),
              ]),
            ),
          ],
        );

        expect(find.byType(PersonaGalleryPill), findsOneWidget);
        expect(find.byType(PersonaGalleryRow), findsOneWidget);
        await releaseTestWidgetTree(tester);
      },
    );

    testWidgets(
      'imported placeholder More menu keeps Copy Username and hides Block/Report/Call',
      (tester) async {
        await pumpModal(
          tester,
          userId: forkKOtherUserId,
          baseOverrides: forkUpstream.otherUserOverrides(
            Future<UserProfileFullResponse?>.value(
              modalProfile(flags: kForkUserFlagImported),
            ),
            null,
          ),
          extraOverrides: <Override>[
            importedConversationProvider(
              forkKOtherUserId,
            ).overrideWith((Ref ref) => null),
          ],
        );

        await tester.tap(
          find.byWidgetPredicate(
            (Widget w) =>
                w is PhosphorIcon && w.icon == PhosphorIconsBold.dotsThree,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(testL10n.userProfileCopyUsername), findsOneWidget);
        expect(find.text(testL10n.userMenuBlock), findsNothing);
        expect(find.text(testL10n.userMenuReportProfile), findsNothing);
        expect(find.text(testL10n.userMenuRemoveFriend), findsNothing);
        expect(find.text(testL10n.userMenuStartVoiceCall), findsNothing);
        await releaseTestWidgetTree(tester);
      },
    );
  });

  // Another account's persona 'p1' ('Ada'), its account named [ownerName].
  const String ownerName = 'Owner Name';

  Future<_SpyDmRepository> pumpPersonaProfile(
    WidgetTester tester, {
    required bool blocked,
    PersonaBlocksNotifier Function() personaBlocks = _NoBlockedPersonas.new,
    String? bio,
  }) async {
    final ScrollController scrollController = ScrollController();
    addTearDown(scrollController.dispose);
    final _SpyDmRepository dms = _SpyDmRepository();
    final colorTheme = buildDarkColorTheme();
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          ...forkUpstream.otherUserOverrides(
            Future<UserProfileFullResponse?>.value(
              const UserProfileFullResponse(
                user: UserPartialResponse(
                  id: forkKOtherUserId,
                  username: 'owner',
                  discriminator: '0001',
                  globalName: ownerName,
                  avatar: null,
                  avatarColor: null,
                  flags: 0,
                ),
                userProfile: UserProfileFullResponseUserProfile(
                  bio: null,
                  pronouns: null,
                  banner: null,
                  accentColor: null,
                ),
                timezoneOffset: null,
              ),
            ),
            null,
          ),
          userRelationshipProvider(userId: forkKOtherUserId).overrideWith(
            (Ref ref) => Stream<Friend?>.value(
              blocked
                  ? const Friend(
                      id: forkKOtherUserId,
                      username: 'owner',
                      friendStatus: FriendStatus.blocked,
                    )
                  : null,
            ),
          ),
          blockedPersonaKeysProvider.overrideWith(personaBlocks),
          dmRepositoryProvider.overrideWithValue(dms),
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
              body: UserProfileView(
                userId: forkKOtherUserId,
                personaId: 'p1',
                personaProfile: PublicPersona(id: 'p1', name: 'Ada', bio: bio),
                autoFocusNote: false,
                scrollController: scrollController,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return dms;
  }

  group("a persona's Message for a blocked account (tyne-chat/tyne#422)", () {
    final Finder blockedNotice = find.text(
      testL10n.userProfileOpenBlockedDmDescription(ownerName),
    );

    testWidgets("asks first, as the account's own profile does", (
      tester,
    ) async {
      final _SpyDmRepository dms = await pumpPersonaProfile(
        tester,
        blocked: true,
      );

      expect(find.text(testL10n.userProfileMessage), findsNothing);
      await tester.tap(find.text(testL10n.userProfileOpenDm));
      await tester.pumpAndSettle();

      expect(blockedNotice, findsOneWidget);
      expect(dms.asked, isEmpty);

      await tester.tap(
        find.descendant(
          // The sheet's own column: its one button confirms.
          of: find
              .ancestor(of: blockedNotice, matching: find.byType(Column))
              .first,
          matching: find.byType(FluxerButton),
        ),
      );
      await tester.pumpAndSettle();

      expect(dms.asked, <String>[forkKOtherUserId]);
      await releaseTestWidgetTree(tester);
    });

    testWidgets('opens the DM straight away when the account is not blocked', (
      tester,
    ) async {
      final _SpyDmRepository dms = await pumpPersonaProfile(
        tester,
        blocked: false,
      );

      await tester.tap(find.text(testL10n.userProfileMessage));
      await tester.pumpAndSettle();

      expect(blockedNotice, findsNothing);
      expect(dms.asked, <String>[forkKOtherUserId]);
      await releaseTestWidgetTree(tester);
    });
  });

  testWidgets(
    "a persona's profile is laid out as the account card: Message under the "
    'name, then the bio in an About me card (tyne-chat/tyne#1234)',
    (tester) async {
      await pumpPersonaProfile(
        tester,
        blocked: false,
        bio: 'Writes the late shift.',
      );

      final Finder tiles = find.byType(UserProfileActionCardRow);
      final Finder about = find.byType(UserProfileBioCard);
      expect(about, findsOneWidget);
      expect(
        tester.widget<UserProfileBioCard>(about).bio,
        'Writes the late shift.',
      );
      expect(
        find.descendant(
          of: about,
          matching: find.text(testL10n.userProfileAboutMe),
        ),
        findsOneWidget,
      );
      // The account's Member since is not the persona's.
      expect(find.text(testL10n.userProfileMemberSince), findsNothing);

      final double nameTop = tester.getTopLeft(find.text('Ada')).dy;
      final double tileTop = tester.getTopLeft(tiles).dy;
      final double aboutTop = tester.getTopLeft(about).dy;
      final double mainAccountTop = tester
          .getTopLeft(find.text(testL10n.fork.personaMainAccount))
          .dy;
      expect(nameTop, lessThan(tileTop));
      expect(tileTop, lessThan(aboutTop));
      expect(aboutTop, lessThan(mainAccountTop));
      await releaseTestWidgetTree(tester);
    },
  );

  group(
    'Block persona where Block is for an account (tyne-chat/tyne#1234)',
    () {
      final Finder moreButton = find.byWidgetPredicate(
        (Widget w) =>
            w is PhosphorIcon && w.icon == PhosphorIconsBold.dotsThree,
      );
      final Finder unblockButton = find.byWidgetPredicate(
        (Widget w) => w is PhosphorIcon && w.icon == PhosphorIconsFill.prohibit,
      );
      final String key = personaBlockKey(forkKOtherUserId, 'p1');

      testWidgets('a "…" at the top right holds Block persona, and Message '
          "is the account card's tile, without call tiles", (tester) async {
        final _SpyPersonaBlocks blocks = _SpyPersonaBlocks(const <String>{});
        await pumpPersonaProfile(
          tester,
          blocked: false,
          personaBlocks: () => blocks,
        );

        expect(find.text(testL10n.fork.personaBlockButton), findsNothing);
        expect(unblockButton, findsNothing);
        final Finder tiles = find.byType(UserProfileActionCardRow);
        expect(tiles, findsOneWidget);
        expect(
          find.descendant(
            of: tiles,
            matching: find.text(testL10n.userProfileMessage),
          ),
          findsOneWidget,
        );
        expect(find.text(testL10n.userProfileVoiceCall), findsNothing);
        expect(find.text(testL10n.userProfileVideoCall), findsNothing);
        expect(
          tester.getSize(tiles).width,
          greaterThan(tester.getSize(find.byType(UserProfileView)).width / 2),
        );

        await tester.tap(moreButton);
        await tester.pumpAndSettle();
        await tester.tap(find.text(testL10n.fork.personaBlockConfirmTitle));
        await tester.pumpAndSettle();

        expect(
          find.text(
            testL10n.fork.personaBlockConfirmDescription('Ada', ownerName),
          ),
          findsOneWidget,
        );
        expect(blocks.calls, isEmpty);
        await tester.tap(
          find.widgetWithText(FluxerButton, testL10n.fork.personaBlockButton),
        );
        await tester.pumpAndSettle();

        expect(blocks.calls, <String>['block $forkKOtherUserId:p1']);
        expect(unblockButton, findsOneWidget);
        await releaseTestWidgetTree(tester);
      });

      testWidgets(
        'while blocked, a round Unblock beside it asks, then unblocks',
        (tester) async {
          final _SpyPersonaBlocks blocks = _SpyPersonaBlocks(<String>{key});
          await pumpPersonaProfile(
            tester,
            blocked: false,
            personaBlocks: () => blocks,
          );

          await tester.tap(unblockButton);
          await tester.pumpAndSettle();
          expect(
            find.text(testL10n.fork.personaUnblockConfirmDescription('Ada')),
            findsOneWidget,
          );
          await tester.tap(
            find.widgetWithText(
              FluxerButton,
              testL10n.fork.personaUnblockButton,
            ),
          );
          await tester.pumpAndSettle();

          expect(blocks.calls, <String>['unblock $forkKOtherUserId:p1']);
          expect(unblockButton, findsNothing);
          await releaseTestWidgetTree(tester);
        },
      );

      testWidgets('while blocked, the "…" says Unblock persona', (
        tester,
      ) async {
        final _SpyPersonaBlocks blocks = _SpyPersonaBlocks(<String>{key});
        await pumpPersonaProfile(
          tester,
          blocked: false,
          personaBlocks: () => blocks,
        );

        await tester.tap(moreButton);
        await tester.pumpAndSettle();
        expect(find.text(testL10n.fork.personaBlockConfirmTitle), findsNothing);
        await tester.tap(find.text(testL10n.fork.personaUnblockConfirmTitle));
        await tester.pumpAndSettle();
        await tester.tap(
          find.widgetWithText(FluxerButton, testL10n.fork.personaUnblockButton),
        );
        await tester.pumpAndSettle();

        expect(blocks.calls, <String>['unblock $forkKOtherUserId:p1']);
        await releaseTestWidgetTree(tester);
      });
    },
  );
}
