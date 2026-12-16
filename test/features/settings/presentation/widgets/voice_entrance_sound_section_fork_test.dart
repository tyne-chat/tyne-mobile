// Fork: tyne-chat/tyne#1254. _VoiceEntranceSoundSectionState toasts a failed
// upload or update from its catch blocks through _toast, which reads the
// section's WidgetRef: a section that closed while the request ran threw
// from the catch instead of staying quiet.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/limits/instance_limit_provider.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/guilds/domain/guild.dart';
import 'package:fluxer_app/features/guilds/providers/guild_list_view_model.dart';
import 'package:fluxer_app/features/settings/presentation/widgets/voice_entrance_sound_section.dart';
import 'package:fluxer_app/features/settings/providers/preferences/entrance_sound_library_provider.dart';
import 'package:fluxer_app/features/ui/toast/toast_provider.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_dart/constants.dart';
import 'package:fluxer_dart/export.dart';

import '../../../../helpers/core_test_provider_overrides.dart';
import '../../../../helpers/open_test_database.dart';
import '../../../../helpers/test_l10n.dart';

class _EmptyGuildListViewModel extends GuildListViewModel {
  @override
  GuildListViewState build() => const GuildListViewState(guilds: <Guild>[]);
}

class _SuspendingEntranceSoundLibrary extends EntranceSoundLibrary {
  final Completer<void> selection = Completer<void>();
  int selectCalls = 0;

  @override
  Future<EntranceSoundLibraryState> build() async => EntranceSoundLibraryState(
    sounds: <EntranceSoundResponse>[
      EntranceSoundResponse(
        id: '500',
        name: 'Chime',
        hash: 'hash',
        extensionEnum: EntranceSoundResponseExtensionExtensionEnum.mp3,
        contentType: 'audio/mpeg',
        durationMs: 1000,
        sizeBytes: 1000,
        url: 'https://media.example/chime.mp3',
        createdAt: DateTime.utc(2026),
      ),
    ],
  );

  @override
  Future<void> select({required String scopeId, String? soundId}) async {
    selectCalls++;
    await selection.future;
  }
}

void main() {
  testWidgets(
    'a failed update stays quiet when the section closed meanwhile (tyne-chat/tyne#1254)',
    (WidgetTester tester) async {
      // The section builds an audioplayers AudioPlayer, which talks to its
      // platform channels (one per player id) as soon as it exists.
      tester.binding.defaultBinaryMessenger.allMessagesHandler =
          (String channel, MessageHandler? handler, ByteData? message) {
            if (channel.startsWith('xyz.luan/audioplayers')) {
              return Future<ByteData?>.value(
                const StandardMethodCodec().encodeSuccessEnvelope(null),
              );
            }
            return handler?.call(message);
          };
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.allMessagesHandler = null,
      );
      final _SuspendingEntranceSoundLibrary library =
          _SuspendingEntranceSoundLibrary();
      final ProviderContainer container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: openTestDatabase(),
          extra: <Override>[
            instanceFeatureEnabledProvider(
              LimitKeys.featureVoiceEntranceSounds,
            ).overrideWithValue(true),
            entranceSoundLibraryProvider.overrideWith(() => library),
            guildListViewModelProvider.overrideWith(
              _EmptyGuildListViewModel.new,
            ),
          ],
        ),
      );
      addTearDown(container.dispose);
      final ValueNotifier<bool> mountSection = ValueNotifier<bool>(true);
      addTearDown(mountSection.dispose);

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
                valueListenable: mountSection,
                builder: (_, bool mounted, _) => mounted
                    ? const SingleChildScrollView(
                        child: VoiceEntranceSoundSection(),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // A sound's play and delete buttons overflow the radio item's 20-pixel
      // leading slot, a layout problem of its own; take that error here so
      // this test checks only what follows.
      final Object? layout = tester.takeException();
      expect(
        layout,
        anyOf(
          isNull,
          isA<FlutterError>().having(
            (FlutterError e) => e.message,
            'message',
            contains('overflowed'),
          ),
        ),
      );

      await tester.tap(find.text('Chime'));
      await tester.pump();
      expect(library.selectCalls, 1);

      mountSection.value = false;
      await tester.pump();
      library.selection.completeError(StateError('offline'));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(container.read(toastProvider), isEmpty);
    },
  );
}
