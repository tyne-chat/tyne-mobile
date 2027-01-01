// Fork: the image cache manager with the fork's HTTP client, which does not
// keep an answer the server said not to keep (tyne-chat/tyne#1090), and with a
// pool of its own for the small images the app shows everywhere
// (tyne-chat/tyne#1092).
//
// Upstream keeps every image in one pool of 5,000 files, whatever their size,
// and at each start deletes the ones downloaded longest ago until 5,000 are
// left. The emoji picker of one large server is 4,000 files, so emoji,
// avatars and server icons were pushed out by attachments and by each other
// and downloaded again. They now have a pool that holds far more of them, and
// both pools delete what was used longest ago, not what was downloaded
// longest ago.
//
// It answers as upstream's DiskImageCache, so the media cache settings, the
// usage they show and "Clear" reach both pools (tyne-chat/tyne#1508). A member
// upstream adds to that class has to be answered here too, or the app does not
// compile.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cached_network_image_ce/cached_network_image.dart';
// The package exports its cache manager through a conditional export. Its
// default, which the analyzer reads, is a stub without `httpClientFactory`;
// this is the class every platform of this app gets (all have `dart:io`).
// ignore: implementation_imports
import 'package:cached_network_image_ce/src/cache/default_cache_manager.dart'
    as io_cache;
import 'package:cryptography/cryptography.dart';
import 'package:fluxer_app/core/media/disk_image_cache.dart';
import 'package:fluxer_app/core/media/disk_image_cache_limits.dart';
import 'package:fluxer_app/core/media/fork_emoji_still_batcher.dart';
import 'package:fluxer_app/core/media/fork_image_http_client.dart';
import 'package:fluxer_app/core/media/fork_image_pool.dart';
import 'package:fluxer_app/core/talker.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

/// How long the copy of an answer that is not kept stays for its reader.
const Duration kForkUnkeptAnswerLifetime = Duration(minutes: 1);

/// The folder under the system's temporary files where the package puts the
/// copies of answers it does not keep.
const String _kUnkeptCopiesFolder = 'cached_network_image_ce_nocache';

/// Names the folder of each cache's copies there, as the package does.
final Sha256 _kUnkeptCopiesSha256 = Sha256();

/// How often, and how long apart, a copy not written yet is looked for again.
const int _kUnkeptCopyTries = 10;
const Duration _kUnkeptCopyRetry = Duration(milliseconds: 200);

/// How many small images the pool of their own holds.
const int kForkKeptImagesMaxObjects = 30000;

/// How long a small image is used before it is fetched again, and how long one
/// that is not used stays, unless somebody chose a shorter time.
const Duration kForkKeptImagesStalePeriod = Duration(days: 365);

/// How long any other image is used before it is fetched again: upstream's
/// DiskImageCache has the same (fork_image_cache_manager_test.dart).
const Duration kForkOtherImagesStalePeriod = Duration(days: 30);

/// How long after a file was stored past the limit the pool that did not store
/// it is asked to make room. The package protects a file for as long after its
/// last use.
const Duration kForkPoolTrimDelay = Duration(seconds: 30);

/// The largest requested size that still counts as a small image.
const int kForkKeptImageMaxSize = 256;

/// The folder of the small images' pool, inside the other pool's folder.
const String kForkKeptImagesFolder = 'fork_kept_images';

/// Whether [url] is a small image the app shows everywhere and keeps in a
/// pool of its own: an emoji, an avatar or a server icon from the media
/// proxy, at a size of at most [kForkKeptImageMaxSize].
bool isForkKeptImageUrl(String url) {
  final Uri? uri = Uri.tryParse(url);
  if (uri == null) {
    return false;
  }
  final List<String> segments = uri.pathSegments;
  if (segments.length < 2 ||
      !segments
          .sublist(0, segments.length - 1)
          .any(const <String>{'emojis', 'avatars', 'icons'}.contains)) {
    return false;
  }
  final String? size = uri.queryParameters['size'];
  if (size == null) {
    return true;
  }
  final int? pixels = int.tryParse(size);
  return pixels != null && pixels <= kForkKeptImageMaxSize;
}

/// The cache manager upstream configures, with upstream's limits for
/// everything but the small images, downloading through
/// [createForkImageHttpClient]. Tests give their own client and folders.
ForkPooledImageCacheManager createForkImageCacheManager({
  http.Client Function() httpClientFactory = createForkImageHttpClient,
  io_cache.CacheDirectoryProvider cacheDirectoryProvider =
      getTemporaryDirectory,
  Duration unkeptAnswerLifetime = kForkUnkeptAnswerLifetime,
  int keptImagesMaxObjects = kForkKeptImagesMaxObjects,
  int? otherImagesMaxObjects,
  Duration trimDelay = kForkPoolTrimDelay,
}) {
  // One client, so both pools share its places and its queue.
  http.Client? client;
  http.Client sharedClient() => client ??= httpClientFactory();

  late final ForkPooledImageCacheManager manager;

  final ForkUnkeptAnswers unkept = ForkUnkeptAnswers(unkeptAnswerLifetime);
  final ForkImagePool other = ForkImagePool(
    stalePeriod: kForkOtherImagesStalePeriod,
    maxObjects: () => otherImagesMaxObjects ?? manager.maxNrOfCacheObjects,
    maxBytes: () => manager._shareBeside(manager.kept),
    maxIdle: () => manager.maxIdleDuration,
    onStored: () => manager._onStored(),
    httpClientFactory: sharedClient,
    cacheDirectoryProvider: cacheDirectoryProvider,
    httpInterceptors: <HttpInterceptor>[unkept.answers],
    cacheInterceptors: <CacheInterceptor>[unkept.storing],
  );
  final ForkUnkeptAnswers unkeptSmall = ForkUnkeptAnswers(unkeptAnswerLifetime);
  final ForkEmojiStillBatcher batcher = ForkEmojiStillBatcher(
    client: sharedClient,
    lifetime: kForkKeptImagesStalePeriod,
  );
  final ForkImagePool kept = ForkImagePool(
    stalePeriod: kForkKeptImagesStalePeriod,
    maxObjects: () => keptImagesMaxObjects,
    maxBytes: () => manager._shareBeside(manager.other),
    maxIdle: () => manager.keptMaxIdle,
    onStored: () => manager._onStored(),
    httpClientFactory: sharedClient,
    cacheDirectoryProvider: () async => Directory(
      '${(await cacheDirectoryProvider()).path}/$kForkKeptImagesFolder',
    ),
    httpInterceptors: <HttpInterceptor>[unkeptSmall.answers],
    cacheInterceptors: <CacheInterceptor>[
      // A small image downloaded before it had a pool of its own is used
      // from where it is.
      _UseTheOtherPool(other),
      // The stills of emoji it has nowhere are asked for many at a time
      // (tyne-chat/tyne#1093).
      batcher,
      unkeptSmall.storing,
    ],
  );
  batcher.cache = kept;
  return manager = ForkPooledImageCacheManager(
    kept: kept,
    other: other,
    stills: batcher,
    trimDelay: trimDelay,
  );
}

/// Two cache managers behind one: [kept] for the small images
/// ([isForkKeptImageUrl]), [other] for everything else.
///
/// The limit on their size is one for both. While there is room, either may
/// use all of it; once it is reached, only a pool that holds more than half
/// gives something up, so neither can push the other out
/// ([forkPoolShare]).
class ForkPooledImageCacheManager extends BaseCacheManager
    with ImageCacheManager
    implements DiskImageCache {
  ForkPooledImageCacheManager({
    required this.kept,
    required this.other,
    this.stills,
    this.trimDelay = kForkPoolTrimDelay,
  });

  final ForkImagePool kept;
  final ForkImagePool other;

  /// The hook of [kept] that fetches emoji stills many at a time, for
  /// fetching them ahead of their use (tyne-chat/tyne#1095).
  final ForkEmojiStillBatcher? stills;

  final Duration trimDelay;

  /// How long a small image that is not used stays. The other images follow
  /// upstream's setting ([limits]).
  Duration keptMaxIdle = kForkKeptImagesStalePeriod;

  /// Upstream's cache, which says what its settings mean. Nothing is ever
  /// stored in it, so it opens no files.
  final DiskImageCache _upstream = DiskImageCache();

  Timer? _trim;
  bool _measured = false;
  bool _cleaningUp = false;

  @override
  DiskImageCacheLimits get limits => _upstream.limits;

  @override
  set limits(DiskImageCacheLimits value) {
    _upstream.limits = value;
    if (!value.isAutomatic) {
      _trimSoon();
    }
  }

  @override
  int get maxNrOfCacheObjects => _upstream.maxNrOfCacheObjects;

  @override
  int get maxCacheSizeInBytes => _upstream.maxCacheSizeInBytes;

  @override
  Duration get maxIdleDuration => _upstream.maxIdleDuration;

  @override
  bool get cleanupOnInitialize => other.cleanupOnInitialize;

  // The next two are in the class the app gets and not in the analyzer's stub.
  Duration get stalePeriod => other.stalePeriod;

  ConnectionParameters? get connectionParameters => other.connectionParameters;

  /// What a pool may hold beside [rest].
  ///
  /// No limit while [startCleanup] removes what was not used: a pool would
  /// give up files for others that are about to go.
  int _shareBeside(ForkImagePool rest) => forkPoolShare(
    all: maxCacheSizeInBytes,
    otherHolds: _cleaningUp ? 0 : rest.heldBytes,
  );

  /// The pool that stored a file keeps to its own share by itself. The other
  /// one only looks at its share when it stores something, so it is asked.
  void _onStored() {
    if (kept.heldBytes + other.heldBytes > maxCacheSizeInBytes) {
      _trimSoon();
    }
  }

  void _trimSoon() {
    _trim ??= Timer(trimDelay, () async {
      _trim = null;
      try {
        await _keepToTheirShares();
      } on Object catch (error, stackTrace) {
        talker.warning('[MediaCache] Failed to make room', error, stackTrace);
      }
    });
  }

  Future<void> _keepToTheirShares() async {
    if (!_measured) {
      await _measure();
    }
    for (final ForkImagePool pool in <ForkImagePool>[kept, other]) {
      if (pool.isOverItsShare) {
        await pool.startCleanup();
        // The count can be too high, and then nothing was removed: a file
        // stored twice, or one the clean-up at the start removed while it was
        // being counted.
        await pool.measure();
      }
    }
  }

  Future<void> _measure() async {
    await kept.measure();
    await other.measure();
    _measured = true;
  }

  /// Whether small images may be fetched ahead of their use.
  ///
  /// Not once their pool is full. Each one would push out the one used longest
  /// ago, which is the one a walk through the whole list comes to next: with
  /// more emoji than fit, every walk would download all of them again.
  Future<bool> hasRoomAhead() async {
    if (limits.isAutomatic) {
      return true;
    }
    if (!_measured) {
      await _measure();
    }
    return !kept.isFull;
  }

  /// Removes what was not used for long enough, then whatever is over the
  /// limit.
  @override
  Future<void> startCleanup() async {
    _trim?.cancel();
    _trim = null;
    _cleaningUp = true;
    try {
      await kept.startCleanup();
      await other.startCleanup();
    } finally {
      _cleaningUp = false;
    }
    if (!limits.isAutomatic) {
      await _measure();
      await _keepToTheirShares();
    }
  }

  // The package's own tests use the next two. They are in the class the app
  // gets and not in the analyzer's stub, so only a build or a test misses them.
  Future<void> debugRunCleanup() => startCleanup();

  int get debugRecentlyServedCount =>
      // ignore: invalid_use_of_visible_for_testing_member -- it is the same number, of both pools
      kept.debugRecentlyServedCount + other.debugRecentlyServedCount;

  @override
  Future<int> getCacheSize() async =>
      await kept.getCacheSize() + await other.getCacheSize();

  BaseCacheManager _poolFor(String url) =>
      isForkKeptImageUrl(url) ? kept : other;

  @override
  Stream<FileResponse> getFileStream(
    String url, {
    String? key,
    Map<String, String>? headers,
    bool withProgress = false,
  }) => _poolFor(
    url,
  ).getFileStream(url, key: key, headers: headers, withProgress: withProgress);

  @override
  Stream<FileResponse> getImageFile(
    String url, {
    String? key,
    Map<String, String>? headers,
    bool withProgress = false,
    int? maxHeight,
    int? maxWidth,
  }) {
    final BaseCacheManager pool = _poolFor(url);
    if (pool is ImageCacheManager) {
      return pool.getImageFile(
        url,
        key: key,
        headers: headers,
        withProgress: withProgress,
        maxHeight: maxHeight,
        maxWidth: maxWidth,
      );
    }
    return pool.getFileStream(
      url,
      key: key,
      headers: headers,
      withProgress: withProgress,
    );
  }

  // A key does not say which pool it is in.
  @override
  Future<FileInfo?> getFileFromCache(
    String key, {
    bool ignoreMemCache = false,
  }) async =>
      await kept.getFileFromCache(key, ignoreMemCache: ignoreMemCache) ??
      await other.getFileFromCache(key, ignoreMemCache: ignoreMemCache);

  @override
  Future<void> removeFile(String key) async {
    await kept.removeFile(key);
    await other.removeFile(key);
  }

  @override
  Future<void> emptyCache() async {
    await kept.emptyCache();
    await other.emptyCache();
  }

  @override
  Future<void> dispose() async {
    _trim?.cancel();
    _trim = null;
    await kept.dispose();
    await other.dispose();
  }

  @override
  // The return type is `package:file`'s `File`, a package the app does not
  // depend on by name; it is taken from the interface.
  // ignore: always_declare_return_types
  putFile(
    String url,
    List<int> fileBytes, {
    String? key,
    String? eTag,
    Duration maxAge = const Duration(days: 30),
    String fileExtension = 'file',
  }) => _poolFor(url).putFile(
    url,
    fileBytes,
    key: key,
    eTag: eTag,
    maxAge: maxAge,
    fileExtension: fileExtension,
  );
}

/// On a miss, looks in [_other] before downloading.
class _UseTheOtherPool extends CacheInterceptor {
  const _UseTheOtherPool(this._other);

  final BaseCacheManager _other;

  @override
  void onMiss(CacheMissData data, CacheMissHandler handler) {
    unawaited(
      _other
          .getFileFromCache(data.key)
          .then(
            (FileInfo? found) =>
                found == null ? handler.next(data) : handler.resolve(found),
            onError: (Object _) => handler.next(data),
          ),
    );
  }
}

/// Whether an answer with [headers] to a request for [url] is shown once and
/// not kept: the server marked it `no-store`, and the request asked for an
/// image of a given size.
///
/// The media proxy marks the stored original that way when it sends it in
/// place of a rendition it had no room to make. The package keeps every
/// answer for its full lifetime whatever the headers say, so the app held a
/// full-size original under the small rendition's key for 30 days.
bool isForkUnkeptAnswer(String url, Map<String, String> headers) {
  final String cacheControl = headers['cache-control'] ?? '';
  if (!cacheControl.toLowerCase().contains('no-store')) {
    return false;
  }
  final Uri? uri = Uri.tryParse(url);
  return uri != null && uri.queryParameters.containsKey('size');
}

/// Remembers the answers that are not to be kept between the moment their
/// headers arrive and the moment the cache manager would store them.
class ForkUnkeptAnswers {
  ForkUnkeptAnswers(this._lifetime);

  final Duration _lifetime;
  final Map<String, int> _pending = <String, int>{};

  late final HttpInterceptor answers = _UnkeptAnswerHeaders(this);
  late final CacheInterceptor storing = _UnkeptAnswerStore(this);

  void _mark(String url) => _pending[url] = (_pending[url] ?? 0) + 1;

  bool _take(String url) {
    final int count = _pending[url] ?? 0;
    if (count == 0) {
      return false;
    }
    if (count == 1) {
      _pending.remove(url);
    } else {
      _pending[url] = count - 1;
    }
    return true;
  }

  // The package hands the reader a copy named
  // `<cache file>_<time>_<count>.<extension>`, in a folder under the system's
  // temporary files named after the cache's own folder, and deletes it only
  // once it hands out another copy minutes later. It writes the copy after
  // asking whether to keep the answer, so a copy not there yet is looked for
  // again.
  void _deleteCopyLater(File cacheFile) {
    final int rejectedAt = DateTime.now().microsecondsSinceEpoch;
    final String name = cacheFile.uri.pathSegments.last;
    final int dot = name.lastIndexOf('.');
    final String stem = dot < 0 ? name : name.substring(0, dot);
    final String extension = dot < 0 ? '' : name.substring(dot);
    final RegExp copy = RegExp(
      '^${RegExp.escape(stem)}_(\\d+)_\\d+${RegExp.escape(extension)}\$',
    );
    Future<void> delete(int triesLeft) async {
      bool deletedThisCopy = false;
      try {
        final Directory copies = await _unkeptCopies(cacheFile.parent);
        await for (final FileSystemEntity entity in copies.list()) {
          final RegExpMatch? match = copy.firstMatch(
            entity.uri.pathSegments.last,
          );
          if (entity is File && match != null) {
            await entity.delete();
            deletedThisCopy |= int.parse(match.group(1)!) >= rejectedAt;
          }
        }
      } on FileSystemException {
        // The folder is not there yet, or a copy went while it was listed.
      }
      if (!deletedThisCopy && triesLeft > 0) {
        Timer(_kUnkeptCopyRetry, () => delete(triesLeft - 1));
      }
    }

    Timer(_lifetime, () => delete(_kUnkeptCopyTries));
  }

  static Future<Directory> _unkeptCopies(Directory cacheFolder) async {
    final Hash digest = await _kUnkeptCopiesSha256.hash(
      utf8.encode(cacheFolder.path),
    );
    final String folder = digest.bytes
        .take(8)
        .map((int byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    return Directory(
      '${Directory.systemTemp.path}/$_kUnkeptCopiesFolder/$folder',
    );
  }
}

class _UnkeptAnswerHeaders extends HttpInterceptor {
  const _UnkeptAnswerHeaders(this._owner);

  final ForkUnkeptAnswers _owner;

  @override
  void onResponse(HttpResponseData response, HttpResponseHandler handler) {
    if (response.response.statusCode == HttpStatus.ok &&
        isForkUnkeptAnswer(response.originalUrl, response.response.headers)) {
      _owner._mark(response.originalUrl);
    }
    handler.next(response);
  }
}

class _UnkeptAnswerStore extends CacheInterceptor {
  const _UnkeptAnswerStore(this._owner);

  final ForkUnkeptAnswers _owner;

  @override
  void onStore(CacheStoreData data, CacheStoreHandler handler) {
    if (_owner._take(data.url)) {
      _owner._deleteCopyLater(data.file);
      handler.reject();
      return;
    }
    handler.next(data);
  }
}
