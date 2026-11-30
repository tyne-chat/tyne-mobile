// SPDX-License-Identifier: AGPL-3.0-or-later

// Fork: VoiceGridTileActions.openMenu clears overlay menu pin when the tile
// unmounts while its participant context menu is open (tyne-chat/tyne#969).
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' as db;
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/voice/domain/participant_tile_source.dart';
import 'package:fluxer_app/features/voice/presentation/widgets/participant_grid/grid_tile_actions.dart';
import 'package:fluxer_app/features/voice/providers/voice_call_overlay_provider.dart';
import 'package:fluxer_app/features/voice/providers/voice_channel_participants_provider.dart';
import 'package:fluxer_app/features/voice/utils/grid_layout/grid_tile.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_dart/gateway.dart';
import 'package:riverpod/src/framework.dart' show Override;

import '../../../../../helpers/core_test_provider_overrides.dart';
import '../../../../../helpers/input_modality_override.dart';
import '../../../../../helpers/open_test_database.dart';
import '../../../../../helpers/test_l10n.dart';

void main() {
  testWidgets(
    'VoiceGridTileActions.openMenu unpins overlay when caller unmounts mid-menu',
    (WidgetTester tester) async {
      final db.FluxerDatabase database = openTestDatabase();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          ...coreTestProviderOverrides(database: database),
          inputModalityOverride(touch: true),
        ],
      );
      addTearDown(container.dispose);

      final ValueNotifier<bool> mountTile = ValueNotifier<bool>(true);
      addTearDown(mountTile.dispose);

      const VoiceGridTile tile = VoiceGridTile(
        data: VoiceChannelParticipantData(
          userId: 'u2',
          voice: VoiceState(userId: 'u2', channelId: 'voice-1'),
        ),
        source: VoiceParticipantTileSource.camera,
      );

      final colorTheme = buildDarkColorTheme();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            navigatorKey: rootNavigatorKey,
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
                valueListenable: mountTile,
                builder: (_, bool mounted, _) {
                  if (!mounted) {
                    return const SizedBox.shrink();
                  }
                  return Consumer(
                    builder: (BuildContext _, WidgetRef ref, _) =>
                        ElevatedButton(
                          onPressed: () => VoiceGridTileActions(
                            ref: ref,
                            guildId: null,
                            channelId: 'voice-1',
                          ).openMenu(tile, Offset.zero),
                          child: const Text('OpenMenu'),
                        ),
                  );
                },
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OpenMenu'));
      await tester.pumpAndSettle();

      expect(container.read(voiceCallOverlayProvider).isMenuPinned, isTrue);

      mountTile.value = false;
      await tester.pump();

      Navigator.of(rootNavigatorKey.currentContext!).pop();
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 4));

      expect(tester.takeException(), isNull);
      expect(container.read(voiceCallOverlayProvider).isMenuPinned, isFalse);
    },
  );

  testWidgets(
    'VoiceGridTileActions.openMenu opens nothing when the tile unmounts '
    'while the participant is being looked up',
    (WidgetTester tester) async {
      final db.FluxerDatabase database = openTestDatabase();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          ...coreTestProviderOverrides(database: database),
          inputModalityOverride(touch: true),
        ],
      );
      addTearDown(container.dispose);

      final ValueNotifier<bool> mountTile = ValueNotifier<bool>(true);
      addTearDown(mountTile.dispose);

      await tester.pumpWidget(_tileHost(container, mountTile));

      // The participant lookup reads the database; an open transaction holds
      // that read until the tile is gone.
      final Completer<void> releaseLookup = Completer<void>();
      final Future<void> lookupHold = database.transaction(
        () => releaseLookup.future,
      );
      await tester.tap(find.text('OpenMenu'));
      mountTile.value = false;
      await tester.pump();
      releaseLookup.complete();
      await lookupHold;
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 4));

      expect(tester.takeException(), isNull);
      expect(find.byType(BottomSheet), findsNothing);
      expect(container.read(voiceCallOverlayProvider).isMenuPinned, isFalse);
    },
  );
}

Widget _tileHost(ProviderContainer container, ValueNotifier<bool> mountTile) {
  const VoiceGridTile tile = VoiceGridTile(
    data: VoiceChannelParticipantData(
      userId: 'u2',
      voice: VoiceState(userId: 'u2', channelId: 'voice-1'),
    ),
    source: VoiceParticipantTileSource.camera,
  );
  final colorTheme = buildDarkColorTheme();
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      navigatorKey: rootNavigatorKey,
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
          valueListenable: mountTile,
          builder: (_, bool mounted, _) {
            if (!mounted) {
              return const SizedBox.shrink();
            }
            return Consumer(
              builder: (BuildContext _, WidgetRef ref, _) => ElevatedButton(
                onPressed: () => VoiceGridTileActions(
                  ref: ref,
                  guildId: null,
                  channelId: 'voice-1',
                ).openMenu(tile, Offset.zero),
                child: const Text('OpenMenu'),
              ),
            );
          },
        ),
      ),
    ),
  );
}
