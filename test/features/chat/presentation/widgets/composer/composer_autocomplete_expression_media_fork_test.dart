// Fork: stickers and saved media in the `:` expression autocomplete, under the
// settings "Show stickers" and "Show saved media in expression autocomplete"
// (tyne-chat/tyne#777). They are listed after the emojis only while the
// composer holds nothing but the `:query` (or a persona tag the send uses up),
// and a pick goes out through the composer's existing sticker and saved media
// handlers. Kept out of upstream's composer tests.
import 'dart:async';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/api/fork_session_request_guard.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' as db;
import 'package:fluxer_app/core/platform/fluxer_platform.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/router/route_state_providers.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/channels/domain/channel.dart';
import 'package:fluxer_app/features/channels/providers/channel_providers.dart';
import 'package:fluxer_app/features/chat/domain/cloud_composer_attachments.dart';
import 'package:fluxer_app/features/chat/domain/gif_selection.dart';
import 'package:fluxer_app/features/chat/domain/pending_attachment.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/composer/autocomplete_field.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/composer/channel_textarea.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/composer/upload_drop_overlay.dart';
import 'package:fluxer_app/features/chat/providers/channel/message_permissions_provider.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/providers/pickers/emoji_picker_provider.dart';
import 'package:fluxer_app/features/chat/providers/pickers/sticker_picker_provider.dart';
import 'package:fluxer_app/features/chat/providers/upload/cloud_upload_controller.dart';
import 'package:fluxer_app/features/chat/utils/attachments/file_upload_validator.dart';
import 'package:fluxer_app/features/chat/utils/composer/composer_persona_resolution.dart';
import 'package:fluxer_app/features/chat/utils/composer/upload_file.dart';
import 'package:fluxer_app/features/dm/domain/dm_conversation.dart';
import 'package:fluxer_app/features/dm/providers/dm_view_model.dart';
import 'package:fluxer_app/features/favorites/domain/collection.dart';
import 'package:fluxer_app/features/favorites/domain/favorite_item.dart';
import 'package:fluxer_app/features/favorites/providers/items_provider.dart';
import 'package:fluxer_app/features/friends/domain/friend.dart';
import 'package:fluxer_app/features/guild_commands/data/guild_commands_repository.dart';
import 'package:fluxer_app/features/guild_commands/providers/guild_commands_providers.dart';
import 'package:fluxer_app/features/guilds/domain/guild.dart';
import 'package:fluxer_app/features/guilds/providers/guild_list_view_model.dart';
import 'package:fluxer_app/features/mature_content/providers/sensitive_content_provider.dart';
import 'package:fluxer_app/features/profile/domain/persona.dart';
import 'package:fluxer_app/features/profile/providers/persona_providers.dart';
import 'package:fluxer_app/features/settings/providers/preferences/chat_preferences_provider.dart';
import 'package:fluxer_app/features/settings/providers/view_models/user_settings_view_model.dart';
import 'package:fluxer_app/features/ui/emoji_picker/fluxer_emoji_picker_popout.dart';
import 'package:fluxer_app/features/ui/toast/toast_provider.dart';
import 'package:fluxer_app/material_ui.dart' hide SensitiveContent;
import 'package:fluxer_app/shared/utils/emoji/emoji_registry.dart';
import 'package:fluxer_dart/export.dart' hide ChannelType;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../../helpers/composer_channel_textarea_harness.dart';
import '../../../../../helpers/open_test_database.dart';
import '../../../../../helpers/test_l10n.dart';
import '../../../../favorites/support/favorite_fixtures.dart';

const String _channelId = 'general';
const String _guildId = 'guild_1';

const Persona _alpha = Persona(
  id: 'p_alpha',
  name: 'Alpha',
  personaTags: [PersonaTag(prefix: 'a:', suffix: '')],
);

const StickerEntry _waveSticker = StickerEntry(
  id: 's_wave',
  guildId: _guildId,
  name: 'wavey',
  description: '',
  tags: <String>[],
  animated: false,
);

final FavoriteItem _waveFavorite = FavoriteItem(
  favoriteWireFixture(id: 'm_wave', name: 'wave goodbye'),
);

/// The saved media the app holds.
class _Favorites extends FavoriteItemsNotifier {
  _Favorites(this._items);
  final List<FavoriteItem> _items;

  @override
  FavoritesCollection build() => FavoritesCollection(
    byId: <String, FavoriteItem>{
      for (final FavoriteItem item in _items) item.id: item,
    },
  );
}

class _Sensitive extends SensitiveContent {
  @override
  SensitiveContentState build() => const SensitiveContentState();
}

class _FakeGuilds extends GuildListViewModel {
  @override
  GuildListViewState build() => const GuildListViewState(
    guilds: <Guild>[Guild(id: _guildId, name: 'Guild One', ownerId: 'o')],
  );
}

class _Prefs extends ChatPreferences {
  _Prefs(this._state);
  final ChatPreferencesState _state;

  @override
  ChatPreferencesState build() => _state;
}

class _OwnPersonas extends MyPersonasNotifier {
  @override
  AsyncValue<List<Persona>> build() => const AsyncValue.data(<Persona>[_alpha]);

  @override
  Future<void> reloadSilently() async {}
}

class _NoSelection extends ActivePersonaNotifier {
  @override
  ActivePersonaState build() => const ActivePersonaState();
}

/// The composer's chat, recording the sticker and saved media sends.
class _RecordingChat extends MutableChatViewModel {
  final List<({String id, Map<String, dynamic>? persona})> stickers = [];
  final List<({String id, Map<String, dynamic>? persona})> favorites = [];

  @override
  Future<void> sendStickerMessage(
    StickerEntry sticker, {
    Map<String, dynamic>? personaData,
  }) async {
    stickers.add((id: sticker.id, persona: personaData));
  }

  @override
  Future<void> sendFavoriteItemMessage(
    FavoriteItem item, {
    Map<String, dynamic>? personaData,
  }) async {
    favorites.add((id: item.id, persona: personaData));
  }
}

List<Override> _mediaOverrides({
  bool showStickers = true,
  bool showMemes = true,
}) => <Override>[
  allGuildStickersForPickerProvider.overrideWith(
    (ref) => Stream<List<StickerEntry>>.value(<StickerEntry>[_waveSticker]),
  ),
  frecentStickersProvider.overrideWith(
    (ref) => Future<List<StickerEntry>>.value(const <StickerEntry>[]),
  ),
  favoriteItemsProvider.overrideWith(
    () => _Favorites(<FavoriteItem>[_waveFavorite]),
  ),
  sensitiveContentProvider.overrideWith(_Sensitive.new),
  chatPreferencesProvider.overrideWith(
    () => _Prefs(
      ChatPreferencesState(
        showStickersInExpressionAutocomplete: showStickers,
        showMemesInExpressionAutocomplete: showMemes,
      ),
    ),
  ),
  myPersonasProvider.overrideWith(_OwnPersonas.new),
  activePersonaProvider.overrideWith(_NoSelection.new),
  contextualGuildIdProvider.overrideWithValue(_guildId),
];

Widget _app(Widget child) {
  final colorTheme = buildDarkColorTheme();
  return MaterialApp(
    locale: kTestLocale,
    localizationsDelegates: fluxerLocalizationsDelegates,
    supportedLocales: FluxerLocalizations.supportedLocales,
    theme: buildFluxerTheme(
      colorTheme: colorTheme,
      textTheme: FluxerTextTheme.fromColors(colorTheme),
      layoutTheme: FluxerLayoutTheme.scaled(),
    ),
    home: Scaffold(body: child),
  );
}

void main() {
  setUpAll(() async {
    await EmojiRegistry.preload();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('the `:` list on its own', () {
    late TextEditingController text;
    late List<StickerEntry> pickedStickers;
    late List<FavoriteItem> pickedFavorites;
    late List<String> textAtPick;

    Future<void> pump(
      WidgetTester tester, {
      bool showStickers = true,
      bool showMemes = true,
    }) async {
      final db.FluxerDatabase database = openTestDatabase();
      text = TextEditingController();
      addTearDown(text.dispose);
      final FocusNode focus = FocusNode();
      addTearDown(focus.dispose);
      pickedStickers = <StickerEntry>[];
      pickedFavorites = <FavoriteItem>[];
      textAtPick = <String>[];
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            fluxerDatabaseProvider.overrideWithValue(database),
            activeGuildIdProvider.overrideWith((ref) => _guildId),
            guildListViewModelProvider.overrideWith(_FakeGuilds.new),
            allGuildEmojisForPickerProvider.overrideWith(
              (ref) => Stream<List<GuildEmojiEntry>>.value(<GuildEmojiEntry>[
                GuildEmojiEntry(
                  id: 'e1',
                  name: 'wavecat',
                  animated: false,
                  guildId: _guildId,
                ),
              ]),
            ),
            channelMessagePermissionsProvider(_channelId).overrideWith(
              (ref) => Future<ChannelMessagePermissions>.value(
                ChannelMessagePermissions.all,
              ),
            ),
            dmViewModelProvider.overrideWithValue(
              const DmViewState(
                conversations: <DmConversation>[],
                friendsList: <Friend>[],
                activeTab: FriendsTab.online,
                searchQuery: '',
              ),
            ),
            ..._mediaOverrides(
              showStickers: showStickers,
              showMemes: showMemes,
            ),
          ],
          child: _app(
            ComposerAutocompleteField(
              controller: text,
              focusNode: focus,
              channelId: _channelId,
              onSelectSticker: (StickerEntry s) {
                textAtPick.add(text.text);
                pickedStickers.add(s);
              },
              onSelectFavoriteItem: (FavoriteItem item) {
                textAtPick.add(text.text);
                pickedFavorites.add(item);
              },
              child: TextField(controller: text, focusNode: focus),
            ),
          ),
        ),
      );
    }

    Future<void> type(WidgetTester tester, String value) async {
      text.value = TextEditingValue(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      );
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
    }

    testWidgets('with both settings on, stickers and saved media follow '
        'the emojis', (tester) async {
      await pump(tester);
      await type(tester, ':wave');

      expect(find.text(':wavecat:'), findsWidgets);
      expect(find.text('wavey'), findsOneWidget);
      expect(find.text('wave goodbye'), findsOneWidget);
      final double emojiY = tester.getTopLeft(find.text(':wavecat:').first).dy;
      final double stickerY = tester.getTopLeft(find.text('wavey')).dy;
      final double memeY = tester.getTopLeft(find.text('wave goodbye')).dy;
      expect(emojiY, lessThan(stickerY));
      expect(stickerY, lessThan(memeY));
    });

    testWidgets('each setting turns its own kind off; emojis stay', (
      tester,
    ) async {
      await pump(tester, showStickers: false);
      await type(tester, ':wave');
      expect(find.text(':wavecat:'), findsWidgets);
      expect(find.text('wavey'), findsNothing);
      expect(find.text('wave goodbye'), findsOneWidget);
    });

    testWidgets('saved media off', (tester) async {
      await pump(tester, showMemes: false);
      await type(tester, ':wave');
      expect(find.text(':wavecat:'), findsWidgets);
      expect(find.text('wavey'), findsOneWidget);
      expect(find.text('wave goodbye'), findsNothing);
    });

    testWidgets('with other text in the composer, only emojis are offered', (
      tester,
    ) async {
      await pump(tester);
      await type(tester, 'hello :wave');
      expect(find.text(':wavecat:'), findsWidgets);
      expect(find.text('wavey'), findsNothing);
      expect(find.text('wave goodbye'), findsNothing);
    });

    testWidgets(
      'unmounting while stickers load does not read frecentStickersProvider on a disposed ref',
      (tester) async {
        final db.FluxerDatabase database = openTestDatabase();
        final Completer<List<StickerEntry>> stickerCompleter =
            Completer<List<StickerEntry>>();
        final TextEditingController localText = TextEditingController();
        addTearDown(localText.dispose);
        final FocusNode localFocus = FocusNode();
        addTearDown(localFocus.dispose);

        final ValueNotifier<bool> mountedFlag = ValueNotifier<bool>(true);
        addTearDown(mountedFlag.dispose);

        final ProviderContainer container = ProviderContainer(
          overrides: [
            fluxerDatabaseProvider.overrideWithValue(database),
            activeGuildIdProvider.overrideWith((ref) => _guildId),
            guildListViewModelProvider.overrideWith(_FakeGuilds.new),
            allGuildEmojisForPickerProvider.overrideWith(
              (ref) => Stream<List<GuildEmojiEntry>>.value(
                const <GuildEmojiEntry>[],
              ),
            ),
            channelMessagePermissionsProvider(_channelId).overrideWith(
              (ref) => Future<ChannelMessagePermissions>.value(
                ChannelMessagePermissions.all,
              ),
            ),
            dmViewModelProvider.overrideWithValue(
              const DmViewState(
                conversations: <DmConversation>[],
                friendsList: <Friend>[],
                activeTab: FriendsTab.online,
                searchQuery: '',
              ),
            ),
            allGuildStickersForPickerProvider.overrideWith(
              (ref) => Stream<List<StickerEntry>>.fromFuture(
                stickerCompleter.future,
              ),
            ),
            frecentStickersProvider.overrideWith(
              (ref) => Future<List<StickerEntry>>.value(const <StickerEntry>[]),
            ),
            favoriteItemsProvider.overrideWith(
              () => _Favorites(const <FavoriteItem>[]),
            ),
            chatPreferencesProvider.overrideWith(
              () => _Prefs(
                const ChatPreferencesState(
                  showMemesInExpressionAutocomplete: false,
                ),
              ),
            ),
            myPersonasProvider.overrideWith(_OwnPersonas.new),
            activePersonaProvider.overrideWith(_NoSelection.new),
            contextualGuildIdProvider.overrideWithValue(_guildId),
          ],
        );
        addTearDown(container.dispose);
        final ProviderSubscription<AsyncValue<List<StickerEntry>>> stickerSub =
            container.listen(allGuildStickersForPickerProvider, (_, _) {});
        addTearDown(stickerSub.close);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: ValueListenableBuilder<bool>(
              valueListenable: mountedFlag,
              builder: (BuildContext context, bool show, Widget? _) {
                if (!show) {
                  return const SizedBox.shrink();
                }
                return _app(
                  ComposerAutocompleteField(
                    controller: localText,
                    focusNode: localFocus,
                    channelId: _channelId,
                    onSelectSticker: (StickerEntry _) {},
                    child: TextField(
                      controller: localText,
                      focusNode: localFocus,
                    ),
                  ),
                );
              },
            ),
          ),
        );

        localText.value = const TextEditingValue(
          text: ':wave',
          selection: TextSelection.collapsed(offset: 5),
        );
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 150));

        // Unmount the composer while ProviderScope remains alive and stickers complete.
        mountedFlag.value = false;
        await tester.pump();
        stickerCompleter.complete(const <StickerEntry>[_waveSticker]);
        await tester.pump();
        await tester.pump();

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('a persona tag alone still offers them', (tester) async {
      await pump(tester);
      await type(tester, 'a: :wave');
      expect(find.text('wavey'), findsOneWidget);
      expect(find.text('wave goodbye'), findsOneWidget);
    });

    testWidgets('picking a sticker hands it over with the query taken out', (
      tester,
    ) async {
      await pump(tester);
      await type(tester, 'a: :wave');
      await tester.tap(find.text('wavey'));
      await tester.pump();
      expect(pickedStickers.map((StickerEntry s) => s.id), <String>['s_wave']);
      expect(textAtPick, <String>['a: ']);
    });

    testWidgets('picking saved media hands it over with the query taken out', (
      tester,
    ) async {
      await pump(tester);
      await type(tester, ':wave');
      await tester.tap(find.text('wave goodbye'));
      await tester.pump();
      expect(pickedFavorites.map((FavoriteItem item) => item.id), <String>[
        'm_wave',
      ]);
      expect(textAtPick, <String>['']);
    });

    testWidgets('a pick after other text was typed sends nothing', (
      tester,
    ) async {
      await pump(tester);
      await type(tester, ':wave');
      expect(find.text('wavey'), findsOneWidget);
      // Text added before the list catches up.
      text.value = const TextEditingValue(
        text: 'hi :wave',
        selection: TextSelection.collapsed(offset: 8),
      );
      await tester.tap(find.text('wavey'), warnIfMissed: false);
      await tester.pump();
      expect(pickedStickers, isEmpty);
      expect(text.text, 'hi :wave');
    });
  });

  group('in the channel composer', () {
    late _RecordingChat chat;

    Future<ProviderContainer> pumpComposer(WidgetTester tester) async {
      chat = _RecordingChat();
      final ProviderContainer container =
          await pumpComposerChannelTextareaHarness(
            tester,
            extraOverrides: _mediaOverrides(),
            // The harness already overrides these two; here the chat records
            // the sends and the stickers' community is known.
            home: ProviderScope(
              overrides: [
                chatViewModelProvider.overrideWith(() => chat),
                guildListViewModelProvider.overrideWith(_FakeGuilds.new),
              ],
              child: const Scaffold(body: ChannelTextarea()),
            ),
          );
      return container;
    }

    Future<void> type(WidgetTester tester, String value) async {
      await tester.enterText(channelComposerField(), value);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 150));
    }

    testWidgets('a sticker picked from `:` goes out through the sticker send '
        'and empties the composer', (tester) async {
      await pumpComposer(tester);
      await type(tester, ':wave');
      expect(find.text('wavey'), findsOneWidget);

      await tester.tap(find.text('wavey'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(chat.stickers.map((s) => s.id), <String>['s_wave']);
      expect(chat.stickers.single.persona, isNull);
      expect(chat.sentTexts, isEmpty);
      final EditableText field = tester.widget<EditableText>(
        find.byType(EditableText).first,
      );
      expect(field.controller.text, isEmpty);
      expect(chat.state.messageText, isEmpty);
    });

    testWidgets('a persona tag before the query sends it as that persona', (
      tester,
    ) async {
      await pumpComposer(tester);
      await type(tester, 'a: :wave');
      await tester.tap(find.text('wave goodbye'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(chat.favorites.map((m) => m.id), <String>['m_wave']);
      expect(chat.favorites.single.persona?['id'], _alpha.id);
    });
  });

  group('Round 11 composer session and teardown safety '
      '(F-254, F-256, F-260, F-263, F-264)', () {
    List<Override> safetyOverrides({
      required _GatedPersonas personas,
      ActivePersonaNotifier Function()? activePersona,
      List<Override> extra = const <Override>[],
    }) => <Override>[
      myPersonasProvider.overrideWith(() => personas),
      activePersonaProvider.overrideWith(
        activePersona ?? _LatchedSelection.new,
      ),
      userSettingsViewModelProvider.overrideWith(_FakeUserSettings.new),
      contextualGuildIdProvider.overrideWithValue(_guildId),
      ...extra,
    ];

    Widget scopedComposer(_RecordingMediaAndTextChat chat, Widget child) =>
        ProviderScope(
          overrides: <Override>[chatViewModelProvider.overrideWith(() => chat)],
          child: Scaffold(body: child),
        );

    testWidgets(
      'ChannelTextarea aborts cleanly when unmounted before persona load resolves (F-256)',
      (WidgetTester tester) async {
        final _GatedPersonas personas = _GatedPersonas();
        final _RecordingMediaAndTextChat chat = _RecordingMediaAndTextChat();
        await pumpComposerChannelTextareaHarness(
          tester,
          extraOverrides: safetyOverrides(personas: personas),
          home: scopedComposer(chat, const ChannelTextarea()),
        );

        await tester.enterText(channelComposerField(), 'hello world');
        await tester.pump();
        await tester.tap(
          find.byKey(const ValueKey<String>('mobile-composer-send')),
        );
        for (int i = 0; i < 40 && !personas.waitReached.isCompleted; i++) {
          await tester.pump(const Duration(milliseconds: 5));
        }
        expect(personas.waitReached.isCompleted, isTrue);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();

        personas.finishWith(<Persona>[_alpha]);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(tester.takeException(), isNull);
        expect(chat.sentTexts, isEmpty);
      },
    );

    testWidgets(
      'stale Send-as-account toast action after session bump leaves next send persona intact (F-254)',
      (WidgetTester tester) async {
        final _GatedPersonas personas = _GatedPersonas();
        final _RecordingMediaAndTextChat chat = _RecordingMediaAndTextChat();
        final ProviderContainer container =
            await pumpComposerChannelTextareaHarness(
              tester,
              extraOverrides: safetyOverrides(personas: personas),
              home: scopedComposer(chat, const ChannelTextarea()),
            );

        await tester.enterText(channelComposerField(), 'held message');
        await tester.pump();
        await tester.tap(
          find.byKey(const ValueKey<String>('mobile-composer-send')),
        );
        for (int i = 0; i < 40 && !personas.waitReached.isCompleted; i++) {
          await tester.pump(const Duration(milliseconds: 5));
        }
        expect(personas.waitReached.isCompleted, isTrue);

        personas.finishWith(null);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        final List<ToastEntry> toasts = container.read(toastProvider);
        expect(toasts, hasLength(1));
        final VoidCallback? staleAction = toasts.single.toast.action?.onPressed;
        expect(staleAction, isNotNull);

        container.read(forkAuthSessionEpochProvider.notifier).bump();
        staleAction!();
        await tester.pump();

        expect(container.read(personaSendAsAccountOnceProvider), isEmpty);

        container.read(toastProvider.notifier).dismiss(toasts.single.id);
        await tester.pump(const Duration(milliseconds: 500));

        personas.resetHoldForLoaded(<Persona>[_alpha]);
        await tester.enterText(channelComposerField(), 'a:real msg');
        await tester.pump();
        await tester.tap(
          find.byKey(const ValueKey<String>('mobile-composer-send')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(chat.textWithPersona, hasLength(1));
        expect(chat.textWithPersona.single.text, 'real msg');
        expect(chat.textWithPersona.single.persona?['id'], _alpha.id);
      },
    );

    testWidgets(
      'ChannelTextarea GIF auto-send aborts on session epoch bump during persona wait (F-260, F-263)',
      (WidgetTester tester) async {
        final _GatedPersonas personas = _GatedPersonas();
        final _RecordingMediaAndTextChat chat = _RecordingMediaAndTextChat(
          initialText: '',
        );
        final ProviderContainer container =
            await pumpComposerChannelTextareaHarness(
              tester,
              extraOverrides: safetyOverrides(personas: personas),
              home: scopedComposer(chat, const ChannelTextarea()),
            );
        debugSetFluxerRuntimeMobileFormFactor(value: false);
        addTearDown(() => debugSetFluxerRuntimeMobileFormFactor(value: null));
        tester.view.physicalSize = const Size(1200, 900);
        await tester.pump();

        final FluxerEmojiPickerPopout gifPopout = tester
            .widget<FluxerEmojiPickerPopout>(
              find.byType(FluxerEmojiPickerPopout),
            );
        gifPopout.onGifSelected!(
          const FluxerSelectedGif(
            url: 'https://media.invalid/fun.gif',
            autoSend: true,
          ),
        );
        for (int i = 0; i < 40 && !personas.waitReached.isCompleted; i++) {
          await tester.pump(const Duration(milliseconds: 5));
        }
        expect(personas.waitReached.isCompleted, isTrue);

        container.read(forkAuthSessionEpochProvider.notifier).bump();
        personas.finishWith(<Persona>[_alpha]);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(tester.takeException(), isNull);
        expect(chat.standaloneSends, isEmpty);
      },
    );

    testWidgets(
      'UploadDropOverlay Shift-drop aborts and cancels staged files when session changes during persona wait (F-264)',
      (WidgetTester tester) async {
        final _GatedPersonas personas = _GatedPersonas();
        final _RecordingMediaAndTextChat chat = _RecordingMediaAndTextChat();
        final _TestDropUploadController uploads = _TestDropUploadController();
        debugSetFluxerRuntimeMobileFormFactor(value: false);
        addTearDown(() => debugSetFluxerRuntimeMobileFormFactor(value: null));

        final ProviderContainer container =
            await pumpComposerChannelTextareaHarness(
              tester,
              extraOverrides: safetyOverrides(
                personas: personas,
                extra: <Override>[
                  cloudUploadControllerProvider(
                    kComposerHarnessUserId,
                    kComposerHarnessChannelA,
                  ).overrideWith(() => uploads),
                ],
              ),
              home: scopedComposer(
                chat,
                const UploadDropOverlay(
                  channelId: kComposerHarnessChannelA,
                  child: SizedBox.expand(),
                ),
              ),
            );

        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        addTearDown(() => tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft));

        final DropTarget dropTarget = tester.widget<DropTarget>(
          find.byType(DropTarget),
        );
        dropTarget.onDragDone!(
          DropDoneDetails(
            files: <DropItem>[
              DropItemFile.fromData(
                Uint8List.fromList(<int>[1, 2, 3]),
                name: 'a.png',
              ),
            ],
            localPosition: Offset.zero,
            globalPosition: Offset.zero,
          ),
        );
        for (int i = 0; i < 40 && !personas.waitReached.isCompleted; i++) {
          await tester.pump(const Duration(milliseconds: 5));
        }
        expect(personas.waitReached.isCompleted, isTrue);

        container.read(forkAuthSessionEpochProvider.notifier).bump();
        personas.finishWith(<Persona>[_alpha]);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(tester.takeException(), isNull);
        expect(chat.sentTexts, isEmpty);
        expect(uploads.cancelledIdBatches, <List<int>>[
          <int>[42],
        ]);
      },
    );

    testWidgets(
      'held Send-as-account toast refuses to mark or send once composer draft text changed (F-269)',
      (WidgetTester tester) async {
        final _GatedPersonas personas = _GatedPersonas();
        final _RecordingMediaAndTextChat chat = _RecordingMediaAndTextChat();
        final ProviderContainer container =
            await pumpComposerChannelTextareaHarness(
              tester,
              extraOverrides: safetyOverrides(personas: personas),
              home: scopedComposer(chat, const ChannelTextarea()),
            );

        await tester.enterText(channelComposerField(), 'held draft');
        await tester.pump();
        await tester.tap(
          find.byKey(const ValueKey<String>('mobile-composer-send')),
        );
        for (int i = 0; i < 40 && !personas.waitReached.isCompleted; i++) {
          await tester.pump(const Duration(milliseconds: 5));
        }
        expect(personas.waitReached.isCompleted, isTrue);

        personas.finishWith(null);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        final List<ToastEntry> toasts = container.read(toastProvider);
        expect(toasts, hasLength(1));
        final VoidCallback? toastAction = toasts.single.toast.action?.onPressed;
        expect(toastAction, isNotNull);

        await tester.enterText(channelComposerField(), 'edited secret draft');
        await tester.pump();

        toastAction!();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(container.read(personaSendAsAccountOnceProvider), isEmpty);
        expect(chat.textWithPersona, isEmpty);
      },
    );

    testWidgets(
      'UploadDropOverlay normal drop without Shift stays staged when Shift is pressed mid-staging (F-271, F-282)',
      (WidgetTester tester) async {
        final _GatedPersonas personas = _GatedPersonas(
          initialPersonas: <Persona>[_alpha],
        );
        final _RecordingMediaAndTextChat chat = _RecordingMediaAndTextChat(
          initialText: 'staged-only',
        );
        final _GatedAddDropUploadController uploads =
            _GatedAddDropUploadController();
        debugSetFluxerRuntimeMobileFormFactor(value: false);
        addTearDown(() => debugSetFluxerRuntimeMobileFormFactor(value: null));

        final ProviderContainer container =
            await pumpComposerChannelTextareaHarness(
              tester,
              extraOverrides: safetyOverrides(
                personas: personas,
                extra: <Override>[
                  cloudUploadControllerProvider(
                    kComposerHarnessUserId,
                    kComposerHarnessChannelA,
                  ).overrideWith(() => uploads),
                ],
              ),
              home: scopedComposer(
                chat,
                const UploadDropOverlay(
                  channelId: kComposerHarnessChannelA,
                  child: SizedBox.expand(),
                ),
              ),
            );
        await tester.pump();

        final DropTarget dropTarget = tester.widget<DropTarget>(
          find.byType(DropTarget),
        );
        dropTarget.onDragDone!(
          DropDoneDetails(
            files: <DropItem>[
              DropItemFile.fromData(
                Uint8List.fromList(<int>[1, 2, 3]),
                name: 'b.png',
              ),
            ],
            localPosition: Offset.zero,
            globalPosition: Offset.zero,
          ),
        );
        for (int i = 0; i < 40 && !uploads.addReached.isCompleted; i++) {
          await tester.pump(const Duration(milliseconds: 5));
        }
        expect(uploads.addReached.isCompleted, isTrue);

        // Press Shift after dropping while files are still staging.
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        addTearDown(() => tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft));

        uploads.addGate.complete();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(tester.takeException(), isNull);
        expect(chat.sentTexts, isEmpty);
        expect(uploads.cancelledIdBatches, isEmpty);
        expect(
          container
              .read(
                cloudUploadControllerProvider(
                  kComposerHarnessUserId,
                  kComposerHarnessChannelA,
                ),
              )
              .items
              .map((PendingAttachment item) => item.id),
          <int>[42],
        );

        // Control: dropping with Shift already held reaches the fake sender.
        uploads.armNextGate();
        dropTarget.onDragDone!(
          DropDoneDetails(
            files: <DropItem>[
              DropItemFile.fromData(
                Uint8List.fromList(<int>[4, 5, 6]),
                name: 'c.png',
              ),
            ],
            localPosition: Offset.zero,
            globalPosition: Offset.zero,
          ),
        );
        for (int i = 0; i < 40 && !uploads.addReached.isCompleted; i++) {
          await tester.pump(const Duration(milliseconds: 5));
        }
        expect(uploads.addReached.isCompleted, isTrue);
        uploads.addGate.complete();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(tester.takeException(), isNull);
        expect(chat.sentTexts, <String>['staged-only']);
        expect(uploads.cancelledIdBatches, isEmpty);
      },
    );

    testWidgets(
      'ChannelTextarea successful persona load aborts and preserves replacement draft (F-279)',
      (WidgetTester tester) async {
        final _GatedPersonas personas = _GatedPersonas();
        final _RecordingMediaAndTextChat chat = _RecordingMediaAndTextChat();
        final ProviderContainer container =
            await pumpComposerChannelTextareaHarness(
              tester,
              extraOverrides: safetyOverrides(personas: personas),
              home: scopedComposer(chat, const ChannelTextarea()),
            );

        await tester.enterText(channelComposerField(), 'a: initial draft');
        await tester.pump();
        await tester.tap(
          find.byKey(const ValueKey<String>('mobile-composer-send')),
        );
        for (int i = 0; i < 40 && !personas.waitReached.isCompleted; i++) {
          await tester.pump(const Duration(milliseconds: 5));
        }
        expect(personas.waitReached.isCompleted, isTrue);

        // User edits the composer to a replacement draft while personas load.
        await tester.enterText(channelComposerField(), 'replacement draft');
        await tester.pump();

        // Persona resolution succeeds afterwards.
        personas.finishWith(<Persona>[_alpha]);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(tester.takeException(), isNull);
        expect(chat.textWithPersona, isEmpty);
        expect(chat.sentTexts, isEmpty);
        expect(container.read(toastProvider), isEmpty);
        expect(chat.state.messageText, 'replacement draft');
        final TextField composer = tester.widget<TextField>(
          channelComposerField(),
        );
        expect(composer.controller?.text, 'replacement draft');

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 1));
      },
    );

    testWidgets(
      'UploadDropOverlay paused Shift-drop aborts and leaves files staged if a normal drop adds files during persona wait (F-281)',
      (WidgetTester tester) async {
        final _GatedPersonas personas = _GatedPersonas();
        final _RecordingMediaAndTextChat chat = _RecordingMediaAndTextChat(
          initialText: 'drop-text',
        );
        final _TestDropUploadController uploads = _TestDropUploadController();
        debugSetFluxerRuntimeMobileFormFactor(value: false);
        addTearDown(() => debugSetFluxerRuntimeMobileFormFactor(value: null));

        final ProviderContainer container =
            await pumpComposerChannelTextareaHarness(
              tester,
              extraOverrides: safetyOverrides(
                personas: personas,
                extra: <Override>[
                  cloudUploadControllerProvider(
                    kComposerHarnessUserId,
                    kComposerHarnessChannelA,
                  ).overrideWith(() => uploads),
                ],
              ),
              home: scopedComposer(
                chat,
                const UploadDropOverlay(
                  channelId: kComposerHarnessChannelA,
                  child: SizedBox.expand(),
                ),
              ),
            );

        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        final DropTarget dropTarget = tester.widget<DropTarget>(
          find.byType(DropTarget),
        );
        dropTarget.onDragDone!(
          DropDoneDetails(
            files: <DropItem>[
              DropItemFile.fromData(
                Uint8List.fromList(<int>[1, 2, 3]),
                name: 'shift-a.png',
              ),
            ],
            localPosition: Offset.zero,
            globalPosition: Offset.zero,
          ),
        );
        for (int i = 0; i < 40 && !personas.waitReached.isCompleted; i++) {
          await tester.pump(const Duration(milliseconds: 5));
        }
        expect(personas.waitReached.isCompleted, isTrue);

        // User releases Shift and performs a normal drop while the first is waiting.
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        dropTarget.onDragDone!(
          DropDoneDetails(
            files: <DropItem>[
              DropItemFile.fromData(
                Uint8List.fromList(<int>[4, 5, 6]),
                name: 'normal-b.png',
              ),
            ],
            localPosition: Offset.zero,
            globalPosition: Offset.zero,
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        personas.finishWith(<Persona>[_alpha]);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(tester.takeException(), isNull);
        expect(chat.sentTexts, isEmpty);
        expect(uploads.cancelledIdBatches, isEmpty);
        expect(
          container
              .read(
                cloudUploadControllerProvider(
                  kComposerHarnessUserId,
                  kComposerHarnessChannelA,
                ),
              )
              .items
              .map((PendingAttachment item) => item.id)
              .toList(),
          <int>[42, 43],
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 1));
      },
    );

    testWidgets(
      'guild command completion preserves a replacement draft and still clears an unchanged draft after same-account epoch bump (F-299/F-268)',
      (WidgetTester tester) async {
        final _GatedPersonas personas = _GatedPersonas(
          initialPersonas: <Persona>[_alpha],
        );
        final _RecordingMediaAndTextChat chat = _RecordingMediaAndTextChat(
          initialText: '',
        );
        final _GatedComposerGuildCommandsRepository repo =
            _GatedComposerGuildCommandsRepository(
              FluxerClient(
                Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1')),
                baseUrl: 'https://api.fluxer.test/v1',
              ),
              commands: <GuildCommandResponseSchema>[
                GuildCommandResponseSchema.fromJson(<String, Object?>{
                  'id': 'cmd-tuck',
                  'guild_id': _guildId,
                  'name': 'tuck',
                  'description': 'Tucks in',
                  'kind': 'basic',
                  'input_mode': 'optional',
                  'input_type': 'text',
                  'input_hint': null,
                  'creator_id': '1',
                  'created_at': '2026-10-30T00:00:00.000Z',
                  'updated_at': '2026-10-30T00:00:00.000Z',
                }),
              ],
            );

        final ProviderContainer container =
            await pumpComposerChannelTextareaHarness(
              tester,
              extraOverrides: safetyOverrides(
                personas: personas,
                extra: <Override>[
                  guildCommandsRepositoryProvider.overrideWithValue(repo),
                  guildCommandsSidebarProvider.overrideWithValue(
                    const <({String id, String name})>[
                      (id: _guildId, name: 'Guild 1'),
                    ],
                  ),
                  channelByIdProvider(kComposerHarnessChannelA).overrideWith(
                    (Ref ref) => Stream<Channel?>.value(
                      const Channel(
                        id: kComposerHarnessChannelA,
                        guildId: _guildId,
                        name: 'general',
                      ),
                    ),
                  ),
                ],
              ),
              home: scopedComposer(chat, const ChannelTextarea()),
            );
        await container.read(
          channelByIdProvider(kComposerHarnessChannelA).future,
        );

        await tester.enterText(channelComposerField(), '/tuck hello');
        await tester.pump();
        await tester.tap(
          find.byKey(const ValueKey<String>('mobile-composer-send')),
        );
        for (int i = 0; i < 40 && !repo.runReached.isCompleted; i++) {
          await tester.pump(const Duration(milliseconds: 5));
        }
        expect(repo.runReached.isCompleted, isTrue);

        // User edits the composer before the command HTTP response returns.
        await tester.enterText(
          channelComposerField(),
          'replacement after command',
        );
        await tester.pump();
        repo.runGate.complete();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(repo.runCalls, 1);
        expect(chat.sentTexts, isEmpty);
        final TextField composerAfterEdit = tester.widget<TextField>(
          channelComposerField(),
        );
        expect(composerAfterEdit.controller?.text, 'replacement after command');
        expect(chat.state.messageText, 'replacement after command');

        // Same-account epoch bump with unchanged text still clears on completion.
        repo.armRunGate();
        await tester.enterText(channelComposerField(), '/tuck unchanged');
        await tester.pump();
        await tester.tap(
          find.byKey(const ValueKey<String>('mobile-composer-send')),
        );
        for (int i = 0; i < 40 && !repo.runReached.isCompleted; i++) {
          await tester.pump(const Duration(milliseconds: 5));
        }
        expect(repo.runReached.isCompleted, isTrue);

        container.read(forkAuthSessionEpochProvider.notifier).bump();
        repo.runGate.complete();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(repo.runCalls, 2);
        expect(
          tester.widget<TextField>(channelComposerField()).controller?.text,
          isEmpty,
        );
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 1));
      },
    );

    testWidgets(
      'persona tag-only completion keeps the selected persona while preserving a replacement draft typed during selection (F-299)',
      (WidgetTester tester) async {
        final _GatedPersonas personas = _GatedPersonas(
          initialPersonas: <Persona>[_alpha],
        );
        final _GatedSelectPersonaNotifier activePersonas =
            _GatedSelectPersonaNotifier();
        final _RecordingMediaAndTextChat chat = _RecordingMediaAndTextChat(
          initialText: '',
        );

        await pumpComposerChannelTextareaHarness(
          tester,
          extraOverrides: safetyOverrides(
            personas: personas,
            activePersona: () => activePersonas,
          ),
          home: scopedComposer(chat, const ChannelTextarea()),
        );

        await tester.enterText(channelComposerField(), 'a:');
        await tester.pump();
        await tester.tap(
          find.byKey(const ValueKey<String>('mobile-composer-send')),
        );
        for (
          int i = 0;
          i < 40 && !activePersonas.selectReached.isCompleted;
          i++
        ) {
          await tester.pump(const Duration(milliseconds: 5));
        }
        expect(activePersonas.selectReached.isCompleted, isTrue);

        await tester.enterText(channelComposerField(), 'next message draft');
        await tester.pump();
        activePersonas.selectGate.complete();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(activePersonas.selectedId, 'p_alpha');
        expect(chat.sentTexts, isEmpty);
        expect(
          tester.widget<TextField>(channelComposerField()).controller?.text,
          'next message draft',
        );
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 1));
      },
    );

    testWidgets(
      'unrecognized slash command awaiting command load aborts instead of claiming a file staged afterward (F-300)',
      (WidgetTester tester) async {
        final _GatedPersonas personas = _GatedPersonas(
          initialPersonas: <Persona>[_alpha],
        );
        final _RecordingMediaAndTextChat chat = _RecordingMediaAndTextChat(
          initialText: '',
        );
        final _TestDropUploadController uploads = _TestDropUploadController();
        final _GatedComposerGuildCommandsRepository repo =
            _GatedComposerGuildCommandsRepository(
              FluxerClient(
                Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1')),
                baseUrl: 'https://api.fluxer.test/v1',
              ),
              commands: const <GuildCommandResponseSchema>[],
              gateListMine: true,
            );

        final ProviderContainer container =
            await pumpComposerChannelTextareaHarness(
              tester,
              extraOverrides: safetyOverrides(
                personas: personas,
                extra: <Override>[
                  guildCommandsRepositoryProvider.overrideWithValue(repo),
                  guildCommandsSidebarProvider.overrideWithValue(
                    const <({String id, String name})>[
                      (id: _guildId, name: 'Guild 1'),
                    ],
                  ),
                  channelByIdProvider(kComposerHarnessChannelA).overrideWith(
                    (Ref ref) => Stream<Channel?>.value(
                      const Channel(
                        id: kComposerHarnessChannelA,
                        guildId: _guildId,
                        name: 'general',
                      ),
                    ),
                  ),
                  cloudUploadControllerProvider(
                    kComposerHarnessUserId,
                    kComposerHarnessChannelA,
                  ).overrideWith(() => uploads),
                ],
              ),
              home: scopedComposer(chat, const ChannelTextarea()),
            );
        await container.read(
          channelByIdProvider(kComposerHarnessChannelA).future,
        );

        await tester.enterText(channelComposerField(), '/unknown hello');
        await tester.pump();
        await tester.tap(
          find.byKey(const ValueKey<String>('mobile-composer-send')),
        );
        for (int i = 0; i < 40 && !repo.listReached.isCompleted; i++) {
          await tester.pump(const Duration(milliseconds: 5));
        }
        expect(repo.listReached.isCompleted, isTrue);

        await container
            .read(
              cloudUploadControllerProvider(
                kComposerHarnessUserId,
                kComposerHarnessChannelA,
              ).notifier,
            )
            .forkAddFilesReturningIds(<ComposerUploadFile>[
              composerUploadFile(
                DropItemFile.fromData(
                  Uint8List.fromList(<int>[1, 2, 3]),
                  name: 'late.png',
                ),
              ),
            ]);
        await tester.pump();

        repo.listGate.complete();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(chat.sentTexts, isEmpty);
        expect(uploads.cancelledIdBatches, isEmpty);
        expect(
          container
              .read(
                cloudUploadControllerProvider(
                  kComposerHarnessUserId,
                  kComposerHarnessChannelA,
                ),
              )
              .items
              .map((PendingAttachment item) => item.id)
              .toList(),
          <int>[42],
        );
        expect(
          tester.widget<TextField>(channelComposerField()).controller?.text,
          '/unknown hello',
        );
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 1));
      },
    );
  });
}

class _GatedPersonas extends MyPersonasNotifier {
  _GatedPersonas({this.initialPersonas});

  final List<Persona>? initialPersonas;
  Completer<List<Persona>?> _loadCompleter = Completer<List<Persona>?>();
  Completer<void> waitReached = Completer<void>();

  @override
  AsyncValue<List<Persona>> build() => initialPersonas != null
      ? AsyncValue<List<Persona>>.data(initialPersonas!)
      : const AsyncValue<List<Persona>>.loading();

  @override
  bool get hadPersonas => true;

  @override
  Future<List<Persona>?> whenLoaded({
    Duration timeout = const Duration(seconds: 5),
  }) {
    if (!waitReached.isCompleted) {
      waitReached.complete();
    }
    if (initialPersonas != null) {
      return Future<List<Persona>?>.value(initialPersonas);
    }
    return _loadCompleter.future;
  }

  void finishWith(List<Persona>? result) {
    if (result != null) {
      state = AsyncValue<List<Persona>>.data(result);
    }
    if (!_loadCompleter.isCompleted) {
      _loadCompleter.complete(result);
    }
  }

  void resetHoldForLoaded(List<Persona> personas) {
    waitReached = Completer<void>();
    _loadCompleter = Completer<List<Persona>?>()..complete(personas);
    state = AsyncValue<List<Persona>>.data(personas);
  }
}

class _LatchedSelection extends ActivePersonaNotifier {
  @override
  ActivePersonaState build() => const ActivePersonaState(
    mode: PersonaMode.last,
    scope: PersonaScope.channel,
    channelPersonaIds: <String, String>{kComposerHarnessChannelA: 'p_alpha'},
  );

  @override
  bool get channelStatesLoaded => true;
}

class _FakeUserSettings extends UserSettingsViewModel {
  @override
  UserSettingsViewState build() => const UserSettingsViewState(
    userId: kComposerHarnessUserId,
    username: 'tester',
    displayName: 'Tester',
    discriminator: '0001',
    avatar: null,
    avatarColor: null,
    memberSince: null,
    status: 'online',
    messageDisplayCompact: false,
    developerMode: false,
    trustedDomains: <String>[],
  );
}

class _RecordingMediaAndTextChat extends _RecordingChat {
  _RecordingMediaAndTextChat({this.initialText = 'draft-a'});

  final String initialText;
  final List<({String? text, Map<String, dynamic>? persona})> textWithPersona =
      <({String? text, Map<String, dynamic>? persona})>[];
  final List<({String text, Map<String, dynamic>? persona})> standaloneSends =
      <({String text, Map<String, dynamic>? persona})>[];

  @override
  ChatViewState build() => super.build().copyWith(messageText: initialText);

  @override
  Future<void> sendMessage({
    String? text,
    bool tts = false,
    Map<String, dynamic>? personaData,
    List<String> stickerIds = const <String>[],
  }) async {
    await super.sendMessage(
      text: text,
      tts: tts,
      personaData: personaData,
      stickerIds: stickerIds,
    );
    textWithPersona.add((text: text, persona: personaData));
  }

  @override
  Future<void> sendStandaloneMessage(
    String content, {
    Map<String, dynamic>? personaData,
  }) async {
    standaloneSends.add((text: content, persona: personaData));
  }
}

class _TestDropUploadController extends CloudUploadController {
  final List<List<int>> cancelledIdBatches = <List<int>>[];
  String _channelId = kComposerHarnessChannelA;
  int _nextId = 42;

  @override
  CloudComposerAttachments build(String accountUserId, String channelId) {
    _channelId = channelId;
    return CloudComposerAttachments.empty;
  }

  @override
  Future<(FileUploadValidationResult, List<int>)> forkAddFilesReturningIds(
    List<ComposerUploadFile> files, {
    int? forkSessionEpoch,
    List<int>? liveCreatedIdsOut,
  }) async {
    final List<PendingAttachment> created = <PendingAttachment>[];
    final List<int> ids = <int>[];
    for (final ComposerUploadFile uploadFile in files) {
      final int id = _nextId++;
      ids.add(id);
      created.add(
        PendingAttachment(
          id: id,
          channelId: _channelId,
          file: uploadFile.file,
          filename: uploadFile.file.name,
          size: 3,
          contentType: 'image/png',
          status: PendingAttachmentStatus.pending,
          uploadProgress: 0,
        ),
      );
    }
    state = CloudComposerAttachments(<PendingAttachment>[
      ...state.items,
      ...created,
    ]);
    liveCreatedIdsOut?.addAll(ids);
    return (const FileUploadValidationResult.success(), ids);
  }

  @override
  void forkCancelAttachmentsByIds(Iterable<int> attachmentIds) {
    cancelledIdBatches.add(attachmentIds.toList());
  }
}

class _GatedAddDropUploadController extends _TestDropUploadController {
  Completer<void> addReached = Completer<void>();
  Completer<void> addGate = Completer<void>();

  void armNextGate() {
    addReached = Completer<void>();
    addGate = Completer<void>();
  }

  @override
  Future<(FileUploadValidationResult, List<int>)> forkAddFilesReturningIds(
    List<ComposerUploadFile> files, {
    int? forkSessionEpoch,
    List<int>? liveCreatedIdsOut,
  }) async {
    if (!addReached.isCompleted) {
      addReached.complete();
    }
    await addGate.future;
    return await super.forkAddFilesReturningIds(
      files,
      forkSessionEpoch: forkSessionEpoch,
      liveCreatedIdsOut: liveCreatedIdsOut,
    );
  }
}

class _GatedSelectPersonaNotifier extends ActivePersonaNotifier {
  final Completer<void> selectReached = Completer<void>();
  final Completer<void> selectGate = Completer<void>();
  String? selectedId;

  @override
  ActivePersonaState build() => const ActivePersonaState(
    mode: PersonaMode.last,
    scope: PersonaScope.channel,
  );

  @override
  bool get channelStatesLoaded => true;

  @override
  Future<void> setActivePersona(
    String? id, {
    bool latch = true,
    PersonaMode? mode,
    String? channelId,
  }) async {
    selectedId = id;
    if (!selectReached.isCompleted) {
      selectReached.complete();
    }
    await selectGate.future;
    if (channelId != null && id != null) {
      state = state.copyWith(
        channelPersonaIds: <String, String>{
          ...state.channelPersonaIds,
          channelId: id,
        },
      );
    }
  }
}

class _GatedComposerGuildCommandsRepository extends GuildCommandsRepository {
  _GatedComposerGuildCommandsRepository(
    super._client, {
    required this.commands,
    this.gateListMine = false,
  });

  final List<GuildCommandResponseSchema> commands;
  final bool gateListMine;
  final Completer<void> listReached = Completer<void>();
  final Completer<void> listGate = Completer<void>();
  Completer<void> runReached = Completer<void>();
  Completer<void> runGate = Completer<void>();
  int runCalls = 0;

  void armRunGate() {
    runReached = Completer<void>();
    runGate = Completer<void>();
  }

  @override
  Future<List<GuildCommandResponseSchema>> listMine() async {
    if (gateListMine) {
      if (!listReached.isCompleted) {
        listReached.complete();
      }
      await listGate.future;
    }
    return commands;
  }

  @override
  Future<void> run({
    required String channelId,
    required String commandId,
    required String input,
    required String? personaId,
    required String nonce,
  }) async {
    runCalls++;
    if (!runReached.isCompleted) {
      runReached.complete();
    }
    await runGate.future;
  }
}
