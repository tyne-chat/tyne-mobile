// Fork: the media cache settings with the two pools of images
// (tyne-chat/tyne#1508): one limit for both, of which neither loses its half to
// the other, and a keep time for each.

import 'dart:io';
import 'dart:typed_data';

import 'package:cached_network_image_ce/cached_network_image.dart';
// The package's default export is a stub to the analyzer
// (fork_image_cache_manager.dart).
import 'package:cached_network_image_ce/src/cache/default_cache_manager.dart'
    as io_cache;
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/media/disk_image_cache.dart';
import 'package:fluxer_app/core/media/disk_image_cache_limits.dart';
import 'package:fluxer_app/core/media/fork_image_cache_manager.dart';
import 'package:fluxer_app/core/media/fork_image_pool.dart';
import 'package:fluxer_app/core/media/media_cache.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../fork_support/wait_until.dart';

const int _kFileBytes = 1000;

/// Room for ten files.
const DiskImageCacheLimits _kTen = DiskImageCacheLimits(
  maxBytes: 10 * _kFileBytes,
);

String _emoji(int id) => 'https://media.example/emojis/$id.webp?size=48';
String _photo(int id) => 'https://media.example/attachments/4/$id/photo.jpg';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late ForkPooledImageCacheManager cache;
  late BaseCacheManager previous;
  final DateTime start = DateTime(2026, 12, 31);

  ForkPooledImageCacheManager open({Duration trimDelay = Duration.zero}) =>
      createForkImageCacheManager(
        httpClientFactory: () => MockClient(
          (http.Request request) async =>
              http.Response.bytes(Uint8List(_kFileBytes), 200),
        ),
        cacheDirectoryProvider: () async => root,
        trimDelay: trimDelay,
      );

  setUp(() async {
    root = await Directory.systemTemp.createTemp('fork_media_cache_limits');
    // Longer than a test: only the tests of the delayed clean-up wait for it.
    cache = open(trimDelay: const Duration(hours: 1));
    previous = CachedNetworkImageProvider.defaultCacheManager;
    CachedNetworkImageProvider.defaultCacheManager = cache;
  });

  tearDown(() async {
    CachedNetworkImageProvider.defaultCacheManager = previous;
    await cache.dispose();
    await root.delete(recursive: true);
  });

  /// Stores [ids] one minute apart, the first at [time].
  Future<void> store(
    DateTime time,
    String Function(int id) url,
    Iterable<int> ids,
  ) async {
    DateTime at = time;
    for (final int id in ids) {
      await withClock(
        Clock.fixed(at),
        () => cache.putFile(url(id), Uint8List(_kFileBytes)),
      );
      at = at.add(const Duration(minutes: 1));
    }
  }

  Iterable<int> ids(int first, int last) =>
      Iterable<int>.generate(last - first + 1, (int i) => first + i);

  Future<List<int>> kept(
    String Function(int id) url,
    Iterable<int> ids,
  ) async => <int>[
    for (final int id in ids)
      if (await cache.getFileFromCache(url(id)) != null) id,
  ];

  /// The images on disk, without asking the cache: that counts as a use.
  int filesIn(String folder) =>
      Directory('${root.path}$folder/cached_network_image_ce')
          .listSync()
          .whereType<File>()
          .where(
            (File file) =>
                !file.path.endsWith('.hive') && !file.path.endsWith('.lock'),
          )
          .length;
  int photosOnDisk() => filesIn('');
  int emojiOnDisk() => filesIn('/$kForkKeptImagesFolder');

  Future<void> applyAt(DateTime time, DiskImageCacheLimits limits) => withClock(
    Clock.fixed(time),
    () => const MediaCache().applyLimits(limits),
  );

  test('a pool may take what the other leaves, and always half', () {
    int share(int otherHolds) =>
        forkPoolShare(all: 100, otherHolds: otherHolds);
    expect(share(0), 100);
    expect(share(30), 70);
    expect(share(50), 50);
    expect(share(80), 50);
    expect(share(1000), 50);
  });

  test("the settings reach it as upstream's own cache", () async {
    expect(DiskImageCache.active, same(cache));
    await store(start, _emoji, <int>[1, 2]);
    await store(start, _photo, <int>[1]);
    expect(await const MediaCache().size(), 3 * _kFileBytes);
    expect(await cache.kept.getCacheSize(), 2 * _kFileBytes);

    await const MediaCache().clear();
    expect(await const MediaCache().size(), 0);
    expect(cache.kept.heldBytes, 0);
    expect(cache.other.heldBytes, 0);

    await store(start, _emoji, <int>[1]);
    expect(await const MediaCache().size(), _kFileBytes);
  });

  test("other images are fetched again as often as in upstream's cache", () {
    final Object upstream = DiskImageCache();
    expect(
      kForkOtherImagesStalePeriod,
      (upstream as io_cache.DefaultCacheManager).stalePeriod,
    );
    expect(cache.stalePeriod, kForkOtherImagesStalePeriod);
    expect(cache.maxNrOfCacheObjects, DiskImageCache().maxNrOfCacheObjects);
  });

  // One list, least recently used first, would have removed the photos here:
  // every emoji was stored after them.
  test('a flood of emoji leaves the photos alone', () async {
    await store(start, _photo, ids(1, 2));
    await store(start.add(const Duration(hours: 1)), _emoji, ids(1, 30));

    await applyAt(start.add(const Duration(hours: 2)), _kTen);

    expect(await kept(_photo, ids(1, 2)), <int>[1, 2]);
    expect(await kept(_emoji, ids(1, 30)), ids(23, 30));
  });

  test('a flood of photos leaves the emoji alone', () async {
    await store(start, _emoji, ids(1, 3));
    await store(start.add(const Duration(hours: 1)), _photo, ids(1, 30));

    await applyAt(start.add(const Duration(hours: 2)), _kTen);

    expect(await kept(_emoji, ids(1, 3)), <int>[1, 2, 3]);
    expect(await kept(_photo, ids(1, 30)), ids(24, 30));
  });

  test('with too many of both, each keeps its half', () async {
    await store(start, _photo, ids(1, 20));
    await store(start.add(const Duration(hours: 1)), _emoji, ids(1, 20));

    await applyAt(start.add(const Duration(hours: 2)), _kTen);

    expect(await kept(_photo, ids(1, 20)), ids(16, 20));
    expect(await kept(_emoji, ids(1, 20)), ids(16, 20));
  });

  test('one kind alone may fill all of it', () async {
    await store(start, _photo, ids(1, 12));
    await applyAt(start.add(const Duration(hours: 1)), _kTen);
    expect(await kept(_photo, ids(1, 12)), ids(3, 12));
  });

  group('while the app runs,', () {
    setUp(() async {
      await cache.dispose();
      cache = open();
      CachedNetworkImageProvider.defaultCacheManager = cache;
    });

    test('the pool over its half makes room for the other', () async {
      await store(start, _photo, ids(1, 10));
      await applyAt(start.add(const Duration(hours: 1)), _kTen);
      expect(photosOnDisk(), 10);

      // Nothing is stored among the photos from here on.
      await store(start.add(const Duration(hours: 2)), _emoji, ids(1, 3));
      await waitUntil(() => photosOnDisk() == 7, 'the photos to make room');

      expect(await kept(_emoji, ids(1, 3)), <int>[1, 2, 3]);
      expect(await kept(_photo, ids(1, 10)), ids(4, 10));
    });

    test('downloads count too', () async {
      await store(start, _photo, ids(1, 10));
      await applyAt(start.add(const Duration(hours: 1)), _kTen);

      await withClock(
        Clock.fixed(start.add(const Duration(hours: 2))),
        () async {
          for (final int id in ids(1, 3)) {
            await cache
                .getFileStream(_emoji(id))
                .firstWhere((FileResponse response) => response is FileInfo);
          }
        },
      );
      await waitUntil(() => photosOnDisk() == 7, 'the photos to make room');
      expect(cache.kept.heldBytes, 3 * _kFileBytes);
      expect(await cache.kept.getCacheSize(), 3 * _kFileBytes);
    });

    // A file stored again under its key counts twice until it is measured.
    test('a count that was too high is put right when room is made', () async {
      await store(start, _photo, ids(1, 5));
      await applyAt(start.add(const Duration(hours: 1)), _kTen);
      await store(start.add(const Duration(hours: 2)), _photo, ids(1, 5));
      expect(cache.other.heldBytes, 10 * _kFileBytes);

      await store(start.add(const Duration(hours: 3)), _emoji, <int>[1]);
      await waitUntil(
        () => cache.other.heldBytes == 5 * _kFileBytes,
        'the photos to be counted again',
      );
      expect(photosOnDisk(), 5, reason: 'there was room for all');
    });

    test('a limit chosen earlier holds for what is already there after a '
        'start', () async {
      await store(start, _photo, ids(1, 9));
      await store(start, _emoji, ids(1, 9));
      await cache.dispose();

      cache = open();
      CachedNetworkImageProvider.defaultCacheManager = cache;
      // As main.dart does.
      withClock(
        Clock.fixed(start.add(const Duration(hours: 1))),
        () => DiskImageCache.active?.limits = _kTen,
      );
      await waitUntil(
        () => emojiOnDisk() == 5 && photosOnDisk() == 5,
        'both pools to keep to their half',
      );
      expect(await const MediaCache().size(), 10 * _kFileBytes);
    });
  });

  test('each has a keep time of its own', () async {
    await store(start, _emoji, <int>[1]);
    await store(start, _photo, <int>[1]);
    await store(start.add(const Duration(days: 180)), _emoji, <int>[2]);
    await store(start.add(const Duration(days: 180)), _photo, <int>[2]);

    await applyAt(
      start.add(const Duration(days: 200)),
      const DiskImageCacheLimits(),
    );
    expect(await kept(_photo, ids(1, 2)), <int>[2], reason: '30 days');
    expect(await kept(_emoji, ids(1, 2)), <int>[1, 2], reason: 'a year');
  });

  test('a shorter keep time for emoji leaves the photos alone', () async {
    await store(start, _emoji, <int>[1]);
    await store(start, _photo, <int>[1]);
    await store(start.add(const Duration(days: 6)), _emoji, <int>[2]);

    cache.keptMaxIdle = const Duration(days: 7);
    await applyAt(
      start.add(const Duration(days: 8)),
      const DiskImageCacheLimits(),
    );
    expect(await kept(_emoji, ids(1, 2)), <int>[2]);
    expect(await kept(_photo, <int>[1]), <int>[1]);
  });

  test('what was not used goes before anything goes for lack of '
      'room', () async {
    await store(start, _emoji, ids(1, 5));
    await store(start.add(const Duration(days: 9)), _photo, ids(1, 10));

    cache.keptMaxIdle = const Duration(days: 7);
    await applyAt(start.add(const Duration(days: 10)), _kTen);

    expect(await kept(_emoji, ids(1, 5)), isEmpty);
    expect(await kept(_photo, ids(1, 10)), hasLength(10));
  });

  test('small images are fetched ahead only while there is room', () async {
    await store(start, _emoji, ids(1, 30));
    expect(await cache.hasRoomAhead(), isTrue, reason: 'no limit');

    await applyAt(start.add(const Duration(hours: 1)), _kTen);
    expect(await cache.hasRoomAhead(), isFalse);

    await const MediaCache().clear();
    expect(await cache.hasRoomAhead(), isTrue);
  });
}
