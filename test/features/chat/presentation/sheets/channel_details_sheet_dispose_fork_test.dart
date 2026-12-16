// Fork: tyne-chat/tyne#1254. ChannelDetailsSheet._setMute toasts through
// _toast after awaiting the mute request, and _toast reads the sheet's
// WidgetRef: a sheet that closed meanwhile threw instead of staying quiet.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/channels/domain/channel.dart';
import 'package:fluxer_app/features/channels/providers/channel_mute_provider.dart';
import 'package:fluxer_app/features/chat/presentation/sheets/channel_details_sheet.dart';
import 'package:fluxer_app/features/guilds/data/guild_user_settings_repository.dart';
import 'package:fluxer_app/features/members/providers/member_list_subscription_provider.dart';
import 'package:fluxer_app/features/settings/providers/preferences/appearance_preferences_provider.dart';
import 'package:fluxer_app/features/ui/toast/toast_provider.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_dart/export.dart';

import '../../../../helpers/open_test_database.dart';
import '../../../../helpers/test_l10n.dart';

const String _guildId = 'guild_1';
const String _channelId = 'chan_1';

class _FakeAppearance extends AppearancePreferences {
  @override
  AppearancePreferencesState build() =>
      const AppearancePreferencesState(showFavorites: false);
}

class _SuspendingGuildUserSettings implements GuildUserSettingsRepository {
  _SuspendingGuildUserSettings(this.completer);

  final Completer<void> completer;
  final List<bool?> mutedWrites = <bool?>[];

  @override
  Future<void> updateChannelOverride({
    required String guildId,
    required String channelId,
    bool? muted,
    int? durationSeconds,
    UserNotificationSettings? messageNotifications,
    bool? collapsed,
    int? flags,
    GuildUserSettingsPersistenceOptions options =
        const GuildUserSettingsPersistenceOptions(),
  }) async {
    mutedWrites.add(muted);
    await completer.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets(
    'unmuting stays quiet when the sheet closes during the request (tyne-chat/tyne#1254)',
    (WidgetTester tester) async {
      final Completer<void> request = Completer<void>();
      final _SuspendingGuildUserSettings settings =
          _SuspendingGuildUserSettings(request);
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          fluxerDatabaseProvider.overrideWithValue(openTestDatabase()),
          appearancePreferencesProvider.overrideWith(_FakeAppearance.new),
          memberListDetailsSubscriptionProvider(
            _guildId,
            _channelId,
            true,
          ).overrideWith((ref) {}),
          mutedChannelIdsProvider(
            _guildId,
          ).overrideWithValue(const AsyncValue<Set<String>>.data({_channelId})),
          guildUserSettingsRepositoryProvider.overrideWithValue(settings),
        ],
      );
      addTearDown(container.dispose);
      final ScrollController scrollController = ScrollController();
      addTearDown(scrollController.dispose);
      final ValueNotifier<bool> mountSheet = ValueNotifier<bool>(true);
      addTearDown(mountSheet.dispose);

      const Channel channel = Channel(
        id: _channelId,
        guildId: _guildId,
        name: 'general',
      );
      final colorTheme = buildDarkColorTheme();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: kTestLocale,
            localizationsDelegates: fluxerLocalizationsDelegates,
            supportedLocales: FluxerLocalizations.supportedLocales,
            theme: buildFluxerTheme(
              colorTheme: colorTheme,
              textTheme: FluxerTextTheme.fromColors(colorTheme),
              layoutTheme: FluxerLayoutTheme.scaled(),
            ),
            home: Scaffold(
              body: ValueListenableBuilder<bool>(
                valueListenable: mountSheet,
                builder: (_, bool mounted, _) => mounted
                    ? ChannelDetailsSheet(
                        channel: channel,
                        dm: null,
                        initialTab: ChannelDetailsInitialTab.members,
                        openSearchImmediately: false,
                        scrollController: scrollController,
                        close: () {},
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final FluxerLocalizations l10n = FluxerLocalizations.of(
        tester.element(find.byType(ChannelDetailsSheet)),
      );
      await tester.tap(find.text(l10n.channelDetailsActionUnmute));
      await tester.pump();
      expect(settings.mutedWrites, <bool?>[false]);

      mountSheet.value = false;
      await tester.pump();
      request.complete();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(container.read(toastProvider), isEmpty);
    },
  );
}
