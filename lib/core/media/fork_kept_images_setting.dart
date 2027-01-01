// Fork: how long an emoji, avatar or community icon that is not used stays on
// this device (tyne-chat/tyne#1508). They have a pool of their own
// (fork_image_cache_manager.dart), so upstream's "Keep unused media for" is
// about everything else.

import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/local_settings/local_setting_codec.dart';
import 'package:fluxer_app/core/local_settings/local_setting_key.dart';
import 'package:fluxer_app/core/local_settings/local_settings_store.dart';
import 'package:fluxer_app/core/media/fork_image_cache_manager.dart';

/// The choice that says "1 year", and the default.
const int kForkKeptImagesYearDays = 365;

const List<int> kForkKeptImagesDayChoices = <int>[
  7,
  30,
  90,
  kForkKeptImagesYearDays,
];

const DeviceSettingKey<int> kForkKeptImagesMaxIdleDaysKey =
    DeviceSettingKey<int>(
      'fork_kept_images_max_idle_days',
      defaultValue: kForkKeptImagesYearDays,
      codec: IntSettingCodec(),
    );

final Provider<ForkKeptImages> forkKeptImagesProvider =
    Provider<ForkKeptImages>((Ref ref) => const ForkKeptImages());

/// The small images' pool of the cache the app uses, as the settings see it.
class ForkKeptImages {
  const ForkKeptImages();

  ForkPooledImageCacheManager? get _cache =>
      switch (CachedNetworkImageProvider.defaultCacheManager) {
        final ForkPooledImageCacheManager cache => cache,
        _ => null,
      };

  /// The bytes it takes on this device.
  Future<int> size() async => await _cache?.kept.getCacheSize() ?? 0;

  /// Takes the choice in [settings] without removing anything yet: the pool
  /// does that when it is opened.
  void readSetting(LocalSettingsStore settings) => _cache?.keptMaxIdle =
      Duration(days: settings.read(kForkKeptImagesMaxIdleDaysKey));

  /// Takes it and removes what was not used for that long.
  Future<void> applySetting(LocalSettingsStore settings) async {
    readSetting(settings);
    await _cache?.startCleanup();
  }
}
