import 'dart:async';

import 'package:fluxer_app/core/local_settings/local_settings_store.dart';
import 'package:fluxer_app/core/local_settings/local_settings_store_provider.dart';
import 'package:fluxer_app/core/media/fork_kept_images_setting.dart';
import 'package:fluxer_app/core/talker.dart';
import 'package:fluxer_app/features/settings/providers/preferences/media_cache_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'fork_kept_images_provider.g.dart';

/// For how many days an unused emoji, avatar or community icon stays on this
/// device (tyne-chat/tyne#1508).
@riverpod
class ForkKeptImagesDays extends _$ForkKeptImagesDays {
  @override
  int build() {
    final LocalSettingsStore store = ref.watch(localSettingsStoreProvider);
    void sync() => state = store.read(kForkKeptImagesMaxIdleDaysKey);
    store.addListener(sync);
    ref.onDispose(() => store.removeListener(sync));
    return store.read(kForkKeptImagesMaxIdleDaysKey);
  }

  Future<void> choose(int days) async {
    final LocalSettingsStore store = ref.read(localSettingsStoreProvider)
      ..write(kForkKeptImagesMaxIdleDaysKey, days);
    try {
      await ref.read(forkKeptImagesProvider).applySetting(store);
    } on Object catch (error, stackTrace) {
      talker.warning(
        '[MediaCache] Failed to apply the keep time of small images',
        error,
        stackTrace,
      );
    }
    if (ref.mounted) {
      ref.invalidate(mediaCacheUsageProvider);
    }
  }
}

/// The bytes those images take, read again whenever the whole usage is: after
/// a clear and after any change of the limits.
@riverpod
Future<int> forkKeptImagesUsage(Ref ref) async {
  final ForkKeptImages images = ref.watch(forkKeptImagesProvider);
  final Future<int> all = ref.watch(mediaCacheUsageProvider.future);
  try {
    await all;
  } on Object {
    // The whole usage has its own row; this share may still be readable.
  }
  return await images.size();
}
