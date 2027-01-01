// Fork: the row "Keep unused emoji and avatars for" (tyne-chat/tyne#1508).

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/local_settings/local_settings_store.dart';
import 'package:fluxer_app/core/local_settings/local_settings_store_provider.dart';
import 'package:fluxer_app/core/media/fork_kept_images_setting.dart';
import 'package:fluxer_app/core/media/media_cache.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/settings/presentation/widgets/media_cache/clear_row.dart';
import 'package:fluxer_app/features/settings/presentation/widgets/media_cache/fork_keep_small_select.dart';
import 'package:fluxer_app/features/settings/presentation/widgets/media_cache/keep_select.dart';
import 'package:fluxer_app/features/settings/presentation/widgets/media_cache/section.dart';
import 'package:fluxer_app/l10n_fork/fork_localizations_x.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/utils/file_size.dart';

import '../../../../../helpers/fake_media_cache.dart';
import '../../../../../helpers/test_l10n.dart';

class _FakeKeptImages extends ForkKeptImages {
  _FakeKeptImages(this.bytes);

  final int bytes;
  final List<int> applied = <int>[];

  @override
  Future<int> size() async => bytes;

  @override
  Future<void> applySetting(LocalSettingsStore settings) async =>
      applied.add(settings.read(kForkKeptImagesMaxIdleDaysKey));
}

void main() {
  final FluxerLocalizations l10n = testL10n;

  for (final (String name, Size size) in <(String, Size)>[
    ('wide', const Size(1400, 900)),
    ('narrow', const Size(400, 900)),
  ]) {
    testWidgets('stands between the other keep time and "Clear", shows its '
        'space, and applies a choice, $name', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final colorTheme = buildDarkColorTheme();
      final _FakeKeptImages images = _FakeKeptImages(41 << 20);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            localSettingsStoreProvider.overrideWithValue(
              LocalSettingsStore(() => throw StateError('no database')),
            ),
            mediaCacheProvider.overrideWithValue(
              FakeMediaCache(bytes: 200 << 20),
            ),
            forkKeptImagesProvider.overrideWithValue(images),
          ],
          child: MaterialApp(
            locale: kTestLocale,
            localizationsDelegates: fluxerLocalizationsDelegates,
            supportedLocales: FluxerLocalizations.supportedLocales,
            theme: buildFluxerTheme(
              colorTheme: colorTheme,
              textTheme: FluxerTextTheme.fromColors(colorTheme),
              layoutTheme: FluxerLayoutTheme.scaled(),
            ),
            home: const Scaffold(
              body: SingleChildScrollView(child: MediaCacheSection()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      double top(Type row) => tester.getTopLeft(find.byType(row)).dy;
      expect(
        top(ForkMediaCacheKeepSmallSelect),
        greaterThan(top(MediaCacheKeepSelect)),
      );
      expect(
        top(ForkMediaCacheKeepSmallSelect),
        lessThan(top(MediaCacheClearRow)),
      );
      expect(
        find.textContaining(
          l10n.advancedSettingMediaCacheUsage(fileSizeLabel(l10n, 41 << 20)),
          findRichText: true,
        ),
        findsOneWidget,
      );

      await tester.tap(
        findTestText(l10n.fork.advancedSettingKeepSmallImagesYear),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        findTestText(l10n.advancedSettingMediaCacheKeepDays(90)),
      );
      await tester.pumpAndSettle();
      expect(images.applied, <int>[90]);
      expect(
        findTestText(l10n.advancedSettingMediaCacheKeepDays(90)),
        findsOneWidget,
      );
    });
  }
}
