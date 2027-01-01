import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/gateway/providers/event_providers.dart';
import 'package:fluxer_app/core/platform/fluxer_platform.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/core/theme/fluxer_color_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/channel/channel_header.dart';
import 'package:fluxer_app/features/ui/voice/channel_control_expandable_sheet.dart';
import 'package:fluxer_app/features/ui/voice/participant_media_tile.dart';
import 'package:fluxer_app/features/voice/domain/local_voice_state_data.dart';
import 'package:fluxer_app/features/voice/presentation/widgets/participant_grid/participant_grid.dart';
import 'package:fluxer_app/features/voice/providers/call_display_preferences_provider.dart';
import 'package:fluxer_app/features/voice/providers/call_layout_provider.dart';
import 'package:fluxer_app/features/voice/providers/call_overlay_provider.dart';
import 'package:fluxer_app/features/voice/providers/channel_participants_provider.dart';
import 'package:fluxer_app/features/voice/providers/local_voice_state_provider.dart';
import 'package:fluxer_app/features/voice/providers/screen_share_fullscreen_provider.dart';
import 'package:fluxer_app/features/voice/providers/session_provider.dart';
import 'package:fluxer_app/features/voice/providers/session_state.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/providers/guild_user_display_provider.dart';
import 'package:fluxer_app/shared/utils/guild_user_display.dart';
import 'package:fluxer_dart/gateway.dart';
import 'package:visibility_detector/visibility_detector.dart';
import '../helpers/instance_runtime_config_override.dart';
import '../helpers/open_test_database.dart';
import '../helpers/test_l10n.dart';

// Fork: a voice channel's page on a phone or tablet, with the header, the call
// and its controls, for tests of what is where (tyne-chat/tyne#1398).

const String callGuildId = 'g1';
const String callChannelId = 'voice-1';
const String callMe = 'me';
const Size callPhone = Size(390, 844);

/// Before the tests of a file, in its `main`.
void setUpCallPages() {
  setUp(() {
    debugSetFluxerRuntimeMobileFormFactor(value: true);
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
  });

  tearDown(() {
    debugSetFluxerRuntimeMobileFormFactor(value: null);
    VisibilityDetectorController.instance.updateInterval = const Duration(
      milliseconds: 500,
    );
  });
}

VoiceState callVoice(String userId, {bool camera = true}) => VoiceState(
  userId: userId,
  guildId: callGuildId,
  channelId: callChannelId,
  connectionId: 'connection-$userId',
  selfVideo: camera,
);

List<Rect> rectsOf(WidgetTester tester, Finder finder) => <Rect>[
  for (final Element element in finder.evaluate())
    tester.getRect(find.byElementPredicate((Element e) => e == element)),
];

List<Rect> picturesOf(WidgetTester tester, String userId) => rectsOf(
  tester,
  find.byWidgetPredicate(
    (Widget widget) =>
        widget is VoiceParticipantMediaTile && widget.userId == userId,
  ),
);

Future<void> endCallPage(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 4));
  await releaseTestWidgetTree(tester);
}

class CallPage {
  CallPage(this.container, this._friends, this._voices);

  final ProviderContainer container;
  final List<String> _friends;
  final Map<String, VoiceState> _voices;

  static final String key = voiceChannelParticipantsFamilyKey(
    callGuildId,
    callChannelId,
  );

  bool get shown =>
      container.read(voiceCallDisplayPreferencesProvider).showOwnCamera;

  bool get controlsShown =>
      container.read(voiceCallOverlayProvider).showsOverlay;

  bool get isFullscreen =>
      container.read(voiceScreenShareFullscreenProvider).userExpanded;

  void show({required bool value}) => container
      .read(voiceCallDisplayPreferencesProvider.notifier)
      .setShowOwnCamera(value: value);

  /// They fade after a while otherwise, and the tiles' buttons with them.
  void keepControls({bool value = true}) => container
      .read(voiceCallOverlayProvider.notifier)
      .setKeyboardPinned(value: value);

  void setVoice(VoiceState voice) {
    _voices[voice.userId] = voice;
    _changed();
  }

  void setFriends(List<String> friends) {
    _friends
      ..clear()
      ..addAll(friends);
    _changed();
  }

  void _changed() {
    container
        .read(voiceStatesMapProvider(readAccountUserId(container)).notifier)
        .updateBulk(_voices.values.toList());
    container
      ..invalidate(voiceChannelParticipantsProvider(key))
      ..invalidate(voiceChannelGridStructureProvider(key));
  }
}

Future<CallPage> pumpCallPage(
  WidgetTester tester, {
  Size size = callPhone,
  VoiceCallLayoutMode mode = VoiceCallLayoutMode.grid,
  TextDirection direction = TextDirection.ltr,
  List<String> friends = const <String>['friend'],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final List<String> present = <String>[...friends];
  final Map<String, VoiceState> voices = <String, VoiceState>{
    for (final String id in <String>[callMe, ...friends]) id: callVoice(id),
  };
  final ProviderContainer container = ProviderContainer(
    overrides: [
      instanceRuntimeConfigOverride(),
      fluxerDatabaseProvider.overrideWithValue(openTestDatabase()),
      voiceSessionProvider.overrideWith(_ConnectedVoiceSession.new),
      currentUserIdProvider.overrideWithValue(callMe),
      localVoiceStateProvider.overrideWithValue(const LocalVoiceStateData()),
      guildUserDisplayFromDbProvider.overrideWith(
        (Ref ref, (String, String?) args) =>
            const AsyncValue<GuildUserDisplay?>.data(null),
      ),
      voiceChannelGridStructureProvider(CallPage.key).overrideWith(
        (Ref ref) => <String>[
          for (final String id in <String>[callMe, ...present])
            '$id:${voices[id]!.selfVideo}',
        ].join(';'),
      ),
      voiceChannelParticipantsProvider(CallPage.key).overrideWith(
        (Ref ref) => <VoiceChannelParticipantData>[
          for (final String id in <String>[callMe, ...present])
            VoiceChannelParticipantData(userId: id, voice: voices[id]!),
        ],
      ),
    ],
  );
  addTearDown(container.dispose);
  container
      .read(voiceStatesMapProvider(readAccountUserId(container)).notifier)
      .updateBulk(voices.values.toList());
  container.read(voiceCallLayoutProvider.notifier).setMode(mode);
  final FluxerColorTheme colorTheme = buildDarkColorTheme();
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: kTestLocale,
        localizationsDelegates: fluxerLocalizationsDelegates,
        supportedLocales: FluxerLocalizations.supportedLocales,
        theme: buildFluxerTheme(
          colorTheme: colorTheme,
          textTheme: FluxerTextTheme.fromColors(colorTheme),
          layoutTheme: FluxerLayoutTheme.scaled(),
        ),
        builder: (BuildContext _, Widget? child) =>
            Directionality(textDirection: direction, child: child!),
        home: const Scaffold(
          body: Stack(
            children: <Widget>[
              VoiceCallMobilePageLayout(
                channelId: callChannelId,
                child: VoiceParticipantGrid(
                  guildId: callGuildId,
                  channelId: callChannelId,
                ),
              ),
              Positioned(top: 0, left: 0, right: 0, child: _FadingHeader()),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  return CallPage(container, present, voices);
}

/// The header as a voice channel's page has it, over the call.
class _FadingHeader extends ConsumerWidget {
  const _FadingHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool shown = ref.watch(voiceCallOverlayProvider).showsOverlay;
    return IgnorePointer(
      ignoring: !shown,
      child: Opacity(
        opacity: shown ? 1 : 0,
        child: const ChannelHeader(
          channelId: callChannelId,
          forceVoiceCallStyle: true,
        ),
      ),
    );
  }
}

class _ConnectedVoiceSession extends VoiceSession {
  @override
  VoiceSessionState build() => const VoiceSessionState(
    isConnected: true,
    guildId: callGuildId,
    channelId: callChannelId,
    activeConnectionId: 'connection-$callMe',
  );

  @override
  void updateViewerStreamKeys(List<String> viewerStreamKeys) {}
}
