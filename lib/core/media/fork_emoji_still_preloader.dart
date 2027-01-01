// Fork: the stills of emoji, fetched before they are scrolled to
// (tyne-chat/tyne#1095).
//
// The emoji picker asked for a still when its row came near the screen, so on
// a device that had not seen them every page of a large server filled while
// the user looked at it. With the batch route (tyne-chat/tyne#1093) the stills
// of a whole server are a few requests, so the picker hands over everything it
// lists when it opens, and this fetches what the device lacks, top to bottom,
// into the image cache on disk. Nothing is decoded or held in memory.
//
// Requests: one per [kForkEmojiPreloadChunk] stills the device lacks,
// [kForkEmojiPreloadRequests] at a time, each letting every image somebody
// waits for go first. A still is looked after once per run of the app. A
// request that fails ends the run of requests; what is left is asked for the
// next time the picker hands over its list. So does a cache with no room for
// more small images (`hasRoomAhead`, tyne-chat/tyne#1508). A server without the
// batch route is not asked again.
//
// The app also hands the list over shortly after it starts
// (tyne-chat/tyne#1103, `preloadOnce`). So that a later start does not look
// on disk for every still again, the image cache then holds a note of the set
// that was fetched completely; the note goes when the cache is cleared.

import 'dart:async';
import 'dart:collection';
import 'dart:convert';

import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:fluxer_app/core/media/fork_emoji_still_batcher.dart';
import 'package:fluxer_app/core/media/fork_image_cache_manager.dart';

/// The stills one request fetches ahead.
const int kForkEmojiPreloadChunk = kForkEmojiBatchMaxIds;

/// The requests fetching ahead at one time, of the image client's six per
/// host: the images on screen keep the others.
const int kForkEmojiPreloadRequests = 2;

/// The cache key of the note that a set of stills was fetched completely.
const String kForkEmojiPreloadMarkKey = 'fork_emoji_preload_mark';

/// A mark of the set of [stills]: the same for the same cache keys in any
/// order, another when a still is added or taken away.
String forkEmojiPreloadMark(Iterable<ForkEmojiStillAhead> stills) {
  final List<String> keys = <String>{
    for (final ForkEmojiStillAhead still in stills) still.key,
  }.toList()..sort();
  // FNV-1a, 32 bits.
  int hash = 0x811c9dc5;
  for (final String key in keys) {
    for (final int unit in key.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0xffffffff;
    }
    hash = ((hash ^ 0x0a) * 0x01000193) & 0xffffffff;
  }
  return '${keys.length}:${hash.toRadixString(16)}';
}

ForkPooledImageCacheManager? _appImageCache() {
  final BaseCacheManager manager =
      CachedNetworkImageProvider.defaultCacheManager;
  return manager is ForkPooledImageCacheManager ? manager : null;
}

/// The app's preloader, on the image cache the app shows images from.
final ForkEmojiStillPreloader forkEmojiStillPreloader =
    ForkEmojiStillPreloader();

class ForkEmojiStillPreloader {
  ForkEmojiStillPreloader({
    this._cache = _appImageCache,
    this.chunk = kForkEmojiPreloadChunk,
    this.requests = kForkEmojiPreloadRequests,
  });

  final ForkPooledImageCacheManager? Function() _cache;
  final int chunk;
  final int requests;

  // By cache key, in the order asked for.
  final LinkedHashMap<String, ForkEmojiStillAhead> _waiting =
      LinkedHashMap<String, ForkEmojiStillAhead>();
  // The keys looked after in this run of the app: on the device, fetched, or
  // left out by the server's answer.
  final Set<String> _done = <String>{};
  final Set<String> _inHand = <String>{};
  final List<Future<void>> _workers = <Future<void>>[];
  bool _noRoute = false;
  // The mark this run of the app has read or written.
  String? _marked;

  /// [preload], unless the image cache holds the note that this very set of
  /// stills was fetched completely before: then nothing is looked for. Writes
  /// the note once every still of the set has been looked after.
  Future<void> preloadOnce(List<ForkEmojiStillAhead> stills) async {
    final ForkPooledImageCacheManager? cache = _cache();
    if (cache == null || stills.isEmpty) {
      return;
    }
    final String mark = forkEmojiPreloadMark(stills);
    if (_marked == mark) {
      return;
    }
    if (await _readMark(cache) == mark) {
      _marked = mark;
      return;
    }
    await preload(stills);
    if (stills.every(
      (ForkEmojiStillAhead still) => _done.contains(still.key),
    )) {
      _marked = mark;
      await _writeMark(cache, mark);
    }
  }

  static Future<String?> _readMark(ForkPooledImageCacheManager cache) async {
    try {
      final FileInfo? note = await cache.kept.getFileFromCache(
        kForkEmojiPreloadMarkKey,
      );
      return note == null ? null : await note.file.readAsString();
    } on Object {
      return null;
    }
  }

  static Future<void> _writeMark(
    ForkPooledImageCacheManager cache,
    String mark,
  ) async {
    try {
      await cache.kept.putFile(
        'fork://emoji-preload-mark',
        utf8.encode(mark),
        key: kForkEmojiPreloadMarkKey,
        maxAge: kForkKeptImagesStalePeriod,
        fileExtension: 'txt',
      );
    } on Object {
      // Without the note the next start looks on disk again.
    }
  }

  /// Fetches the [stills] the device lacks, in their order. Completes when
  /// nothing asked for so far is waiting or being fetched.
  Future<void> preload(Iterable<ForkEmojiStillAhead> stills) {
    final ForkPooledImageCacheManager? cache = _cache();
    final ForkEmojiStillBatcher? batcher = cache?.stills;
    if (cache == null || batcher == null || _noRoute) {
      return Future<void>.value();
    }
    for (final ForkEmojiStillAhead still in stills) {
      if (!_done.contains(still.key) && !_inHand.contains(still.key)) {
        _waiting[still.key] ??= still;
      }
    }
    while (_workers.length < requests && _waiting.isNotEmpty) {
      late final Future<void> worker;
      worker = _work(
        cache,
        batcher,
      ).whenComplete(() => _workers.remove(worker));
      _workers.add(worker);
    }
    return Future.wait(List<Future<void>>.of(_workers));
  }

  Future<void> _work(
    ForkPooledImageCacheManager cache,
    ForkEmojiStillBatcher batcher,
  ) async {
    while (_waiting.isNotEmpty) {
      final List<ForkEmojiStillAhead> part = _waiting.values
          .take(chunk)
          .toList();
      for (final ForkEmojiStillAhead still in part) {
        _waiting.remove(still.key);
        _inHand.add(still.key);
      }
      ForkEmojiAheadOutcome outcome = ForkEmojiAheadOutcome.failed;
      try {
        final List<ForkEmojiStillAhead> missing = <ForkEmojiStillAhead>[];
        for (final ForkEmojiStillAhead still in part) {
          if (await cache.getFileFromCache(still.key) == null) {
            missing.add(still);
          }
        }
        if (missing.isEmpty) {
          outcome = ForkEmojiAheadOutcome.answered;
        } else if (await cache.hasRoomAhead()) {
          outcome = await batcher.fetchAhead(missing);
        }
      } on Object {
        // As a request that failed.
      } finally {
        for (final ForkEmojiStillAhead still in part) {
          _inHand.remove(still.key);
        }
      }
      switch (outcome) {
        case ForkEmojiAheadOutcome.answered:
          for (final ForkEmojiStillAhead still in part) {
            _done.add(still.key);
          }
        case ForkEmojiAheadOutcome.noRoute:
          _noRoute = true;
          _waiting.clear();
        case ForkEmojiAheadOutcome.failed:
          _waiting.clear();
      }
      // The next part's look at the disk waits for the frame in between.
      await Future<void>.delayed(Duration.zero);
    }
  }
}
