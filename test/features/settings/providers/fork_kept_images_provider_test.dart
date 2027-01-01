// Fork: "Keep unused emoji and avatars for" (tyne-chat/tyne#1508).

import 'dart:io';

import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/database/device/device_database.dart';
import 'package:fluxer_app/core/local_settings/local_settings_store.dart';
import 'package:fluxer_app/core/local_settings/local_settings_store_provider.dart';
import 'package:fluxer_app/core/media/fork_image_cache_manager.dart';
import 'package:fluxer_app/core/media/fork_kept_images_setting.dart';
import 'package:fluxer_app/features/settings/providers/preferences/fork_kept_images_provider.dart';
import 'package:fluxer_app/features/settings/providers/preferences/media_cache_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late DeviceDatabase database;
  late LocalSettingsStore settings;
  late Directory root;
  late ForkPooledImageCacheManager cache;
  late BaseCacheManager previous;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    database = DeviceDatabase.using(NativeDatabase.memory());
    settings = LocalSettingsStore(() => database);
    await settings.load();
    root = await Directory.systemTemp.createTemp('fork_kept_images');
    cache = createForkImageCacheManager(
      cacheDirectoryProvider: () async => root,
    );
    previous = CachedNetworkImageProvider.defaultCacheManager;
    CachedNetworkImageProvider.defaultCacheManager = cache;
  });

  tearDown(() async {
    CachedNetworkImageProvider.defaultCacheManager = previous;
    await cache.dispose();
    await root.delete(recursive: true);
    settings.dispose();
    await database.close();
  });

  ProviderContainer open() {
    final ProviderContainer container = ProviderContainer(
      overrides: [localSettingsStoreProvider.overrideWithValue(settings)],
    );
    addTearDown(container.dispose);
    container
      ..listen(forkKeptImagesDaysProvider, (_, _) {})
      ..listen(forkKeptImagesUsageProvider, (_, _) {});
    return container;
  }

  test('a year unless somebody chose less', () {
    expect(open().read(forkKeptImagesDaysProvider), 365);
    const ForkKeptImages().readSetting(settings);
    expect(cache.keptMaxIdle, kForkKeptImagesStalePeriod);
  });

  test('a choice applies right away and survives a restart', () async {
    final ProviderContainer container = open();
    await container.read(forkKeptImagesDaysProvider.notifier).choose(30);
    expect(container.read(forkKeptImagesDaysProvider), 30);
    expect(cache.keptMaxIdle, const Duration(days: 30));
    expect(
      cache.maxIdleDuration,
      const Duration(days: 30),
      reason: "upstream's own setting",
    );

    await settings.flush();
    final LocalSettingsStore restarted = LocalSettingsStore(() => database);
    addTearDown(restarted.dispose);
    await restarted.load();
    cache.keptMaxIdle = kForkKeptImagesStalePeriod;
    const ForkKeptImages().readSetting(restarted);
    expect(cache.keptMaxIdle, const Duration(days: 30));
  });

  test('it shows its own share, and a clear refreshes it', () async {
    await cache.putFile('https://media.example/emojis/1.webp?size=48', <int>[
      1,
      2,
      3,
    ]);
    await cache.putFile('https://media.example/attachments/4/5/a.jpg', <int>[
      1,
      2,
      3,
      4,
      5,
    ]);
    final ProviderContainer container = open();
    expect(await container.read(mediaCacheUsageProvider.future), 8);
    expect(await container.read(forkKeptImagesUsageProvider.future), 3);

    await container.read(mediaCacheUsageProvider.notifier).clear();
    expect(await container.read(forkKeptImagesUsageProvider.future), 0);
  });
}
