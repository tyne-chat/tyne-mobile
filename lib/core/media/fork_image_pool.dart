// Fork: one of the two stores behind the app's images
// (fork_image_cache_manager.dart). Its limits can change while it is open, and
// it knows how much it holds, which the package keeps to itself.

import 'dart:async';
import 'dart:math' as math;

import 'package:cached_network_image_ce/cached_network_image.dart';
// The package's default export is a stub to the analyzer
// (fork_image_cache_manager.dart).
// ignore: implementation_imports
import 'package:cached_network_image_ce/src/cache/default_cache_manager.dart'
    as io_cache;
import 'package:http/http.dart' as http;

/// How many bytes one pool may hold of the [all] that two pools share, when
/// the other one holds [otherHolds].
///
/// What the other leaves free, and never less than half: however much the
/// other holds, it cannot push this one below that (tyne-chat/tyne#1508).
int forkPoolShare({required int all, required int otherHolds}) =>
    math.max(all ~/ 2, all - otherHolds);

class ForkImagePool extends io_cache.DefaultCacheManager {
  factory ForkImagePool({
    required Duration stalePeriod,
    required int Function() maxObjects,
    required int Function() maxBytes,
    required Duration Function() maxIdle,
    required void Function() onStored,
    required http.Client Function() httpClientFactory,
    required io_cache.CacheDirectoryProvider cacheDirectoryProvider,
    required List<HttpInterceptor> httpInterceptors,
    required List<CacheInterceptor> cacheInterceptors,
  }) {
    final _HeldBytes held = _HeldBytes(maxBytes, onStored);
    return ForkImagePool._(
      held,
      maxObjects,
      maxIdle,
      stalePeriod: stalePeriod,
      httpClientFactory: httpClientFactory,
      cacheDirectoryProvider: cacheDirectoryProvider,
      httpInterceptors: httpInterceptors,
      // Last, so it sees only what the others let through.
      cacheInterceptors: <CacheInterceptor>[
        ...cacheInterceptors,
        _CountStored(held),
      ],
      cleanupStrategy: _CountedLru(held),
    );
  }

  ForkImagePool._(
    this._held,
    this._maxObjects,
    this._maxIdle, {
    required super.stalePeriod,
    required super.httpClientFactory,
    required super.cacheDirectoryProvider,
    required super.httpInterceptors,
    required super.cacheInterceptors,
    required super.cleanupStrategy,
  });

  final _HeldBytes _held;
  final int Function() _maxObjects;
  final Duration Function() _maxIdle;

  /// The bytes it holds, as far as known without reading every file: what was
  /// stored since [measure], less what was removed for lack of room. A file
  /// replaced or removed by name still counts until the next measure, so this
  /// can be too high, which costs the other pool some room, never its half.
  int get heldBytes => _held.bytes;

  /// Whether it holds more than it may right now.
  bool get isOverItsShare => _held.bytes > _held.max();

  /// Whether one more file means that another one goes.
  bool get isFull => _held.bytes >= _held.max();

  // The package reads these each time it stores a file or cleans up.
  @override
  int get maxNrOfCacheObjects => _maxObjects();

  // Never null: the package asks once, when it opens, whether there is a limit.
  @override
  int get maxCacheSizeInBytes => _held.max();

  @override
  Duration get maxIdleDuration => _maxIdle();

  /// Reads how much it really holds. What is stored meanwhile is added, though
  /// it may have been read too: better too high than too low.
  Future<void> measure() async {
    final int before = _held.stored;
    final int size = await getCacheSize();
    _held.bytes = size + _held.stored - before;
  }

  @override
  Future<void> emptyCache() async {
    await super.emptyCache();
    _held.bytes = 0;
  }

  @override
  // The return type is `package:file`'s `File`, as in
  // fork_image_cache_manager.dart.
  // ignore: always_declare_return_types
  putFile(
    String url,
    List<int> fileBytes, {
    String? key,
    String? eTag,
    Duration maxAge = const Duration(days: 30),
    String fileExtension = 'file',
  }) {
    // One larger than the limit is handed over without being kept.
    if (fileBytes.length <= _held.max()) {
      _held.add(fileBytes.length);
    }
    return super.putFile(
      url,
      fileBytes,
      key: key,
      eTag: eTag,
      maxAge: maxAge,
      fileExtension: fileExtension,
    );
  }
}

class _HeldBytes {
  _HeldBytes(this.max, this._onStored);

  final int Function() max;
  final void Function() _onStored;
  int bytes = 0;

  /// All that was ever added in this run of the app.
  int stored = 0;

  void add(int length) {
    bytes += length;
    stored += length;
    _onStored();
  }
}

/// Counts each download that is stored.
class _CountStored extends CacheInterceptor {
  const _CountStored(this._held);

  final _HeldBytes _held;

  @override
  void onStore(CacheStoreData data, CacheStoreHandler handler) {
    _held.add(data.metadata.length);
    handler.next(data);
  }
}

/// The package's order, least recently used first. It is given every entry
/// whenever there are too many, which is the moment to count them again.
class _CountedLru extends CleanupStrategy {
  const _CountedLru(this._held);

  final _HeldBytes _held;

  @override
  List<MapEntry<String, io_cache.CacheEntryMetadata>> sortForEviction(
    List<MapEntry<String, io_cache.CacheEntryMetadata>> entries,
  ) {
    int bytes = 0;
    for (final MapEntry<String, io_cache.CacheEntryMetadata> entry in entries) {
      bytes += entry.value.length;
    }
    // The package now removes entries until the rest fits.
    _held.bytes = math.min(bytes, _held.max());
    return const LruCleanupStrategy().sortForEviction(entries);
  }
}
