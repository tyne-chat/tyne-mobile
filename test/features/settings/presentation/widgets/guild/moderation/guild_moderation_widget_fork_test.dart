// Content filtering in community moderation settings (tyne-chat/tyne#1049). A
// community listed in Explore chooses its own filter: upstream keeps it on
// "Filter everyone" and shows a note saying it can't be changed while the
// community is listed. And the section is hidden on an instance that runs no
// NSFW classifier, where the filter does nothing.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/instance/instance_runtime_config.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/guilds/domain/guild.dart';
import 'package:fluxer_app/features/settings/domain/guild/guild_settings_details.dart';
import 'package:fluxer_app/features/settings/presentation/widgets/guild/moderation/guild_moderation_widget.dart';
import 'package:fluxer_app/features/settings/providers/guild/guild_settings_tab_providers.dart';
import 'package:fluxer_app/features/settings/providers/view_models/user_settings_view_model.dart';
import 'package:fluxer_app/features/ui/radio_group/fluxer_radio_group.dart';
import 'package:fluxer_app/features/ui/settings/fluxer_save_bar.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_dart/export.dart';

import '../../../../../../helpers/core_test_provider_overrides.dart';
import '../../../../../../helpers/instance_runtime_config_override.dart';
import '../../../../../../helpers/pump_fluxer_app.dart';
import '../../../../../../helpers/test_l10n.dart';

const String _guildId = 'guild-1';

class _FixedUserSettings extends UserSettingsViewModel {
  @override
  UserSettingsViewState build() => const UserSettingsViewState(
    userId: 'member-1',
    username: 'member',
    displayName: 'member',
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

class _RecordingModerationActions extends GuildSettingsModerationActions {
  _RecordingModerationActions(this._requests);

  final List<GuildUpdateRequest> _requests;

  @override
  void build(String guildId) {}

  @override
  Future<void> updateModeration(GuildUpdateRequest body) async {
    _requests.add(body);
  }
}

const InstanceRuntimeConfig _noClassifier = InstanceRuntimeConfig(
  productName: 'Tyne',
  selfHosted: true,
  stripeEnabled: false,
  emailsEnabled: true,
  voiceEnabled: true,
  presignedAttachmentUploads: true,
  gifEnabled: true,
  blueskyEnabled: true,
  gifAttributionRequired: false,
  singleCommunity: false,
  directMessagesDisabled: false,
  registrationClosed: false,
  adminRegistrationUrlsEnabled: false,
  collectDateOfBirth: true,
  nsfwClassifierEnabled: false,
);

Future<List<GuildUpdateRequest>> _pumpListedGuild(
  WidgetTester tester, {
  required int explicitContentFilter,
  InstanceRuntimeConfig config = InstanceRuntimeConfig.defaults,
}) async {
  final List<GuildUpdateRequest> requests = <GuildUpdateRequest>[];
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: coreTestProviderOverrides(
        extra: [
          instanceRuntimeConfigOverride(config),
          currentUserIdProvider.overrideWithValue('member-1'),
          userSettingsViewModelProvider.overrideWith(_FixedUserSettings.new),
          guildSettingsModerationActionsProvider(
            _guildId,
          ).overrideWith(() => _RecordingModerationActions(requests)),
        ],
      ),
      child: MaterialApp(
        locale: kTestLocale,
        localizationsDelegates: fluxerLocalizationsDelegates,
        supportedLocales: FluxerLocalizations.supportedLocales,
        theme: buildFluxerTheme(
          colorTheme: buildDarkColorTheme(),
          textTheme: FluxerTextTheme.fromColors(buildDarkColorTheme()),
          layoutTheme: FluxerLayoutTheme.scaled(),
        ),
        home: Scaffold(
          body: GuildModerationWidget(
            guildId: _guildId,
            details: GuildSettingsDetails(
              guild: const Guild(
                id: _guildId,
                name: 'Guild',
                ownerId: 'owner-1',
                verificationLevel: 2,
                features: <String>['DISCOVERABLE'],
              ),
              explicitContentFilter: explicitContentFilter,
            ),
          ),
        ),
      ),
    ),
  );
  await pumpFluxerFramesQuick(tester);
  return requests;
}

Finder _contentFilterGroup() {
  return find
      .byWidgetPredicate((Widget widget) => widget is FluxerRadioGroup<int>)
      .at(1);
}

void main() {
  testWidgets('shows no Explore note on the content filter', (
    WidgetTester tester,
  ) async {
    await _pumpListedGuild(tester, explicitContentFilter: 2);
    expect(
      find.text(testL10n.guildSettingsModerationContentFilterDiscoveryNote),
      findsNothing,
    );
    expect(
      tester.widget<FluxerRadioGroup<int>>(_contentFilterGroup()).value,
      2,
    );
  });

  testWidgets('saves Off for a community listed in Explore', (
    WidgetTester tester,
  ) async {
    final List<GuildUpdateRequest> requests = await _pumpListedGuild(
      tester,
      explicitContentFilter: 2,
    );
    await tester.tap(
      find.descendant(
        of: _contentFilterGroup(),
        matching: find.text(testL10n.guildSettingsContentFilterOff),
      ),
    );
    await pumpFluxerFramesQuick(tester);
    expect(
      tester.widget<FluxerRadioGroup<int>>(_contentFilterGroup()).value,
      0,
    );
    final FluxerSaveBar saveBar = tester.widget<FluxerSaveBar>(
      find.byType(FluxerSaveBar),
    );
    expect(saveBar.visible, isTrue);
    saveBar.onSave();
    await pumpFluxerFramesQuick(tester);
    expect(requests, hasLength(1));
    expect(
      requests.single.explicitContentFilter,
      GuildExplicitContentFilterInput.disabled,
    );
  });

  testWidgets('hides content filtering on an instance with no classifier', (
    WidgetTester tester,
  ) async {
    await _pumpListedGuild(
      tester,
      explicitContentFilter: 2,
      config: _noClassifier,
    );
    expect(
      find.text(testL10n.guildSettingsModerationContentFilterTitle),
      findsNothing,
    );
    expect(
      find.byWidgetPredicate(
        (Widget widget) => widget is FluxerRadioGroup<int>,
      ),
      findsOneWidget,
    );
    expect(
      find.text(testL10n.guildSettingsModerationVerificationTitle),
      findsOneWidget,
    );
  });

  testWidgets('shows content filtering on an instance with a classifier', (
    WidgetTester tester,
  ) async {
    await _pumpListedGuild(tester, explicitContentFilter: 2);
    expect(
      find.text(testL10n.guildSettingsModerationContentFilterTitle),
      findsOneWidget,
    );
  });
}
