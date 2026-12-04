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
// next time the picker hands over its list. A server without the batch route
// is not asked again.

import 'dart:async';
import 'dart:collection';

import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:fluxer_app/core/media/fork_emoji_still_batcher.dart';
import 'package:fluxer_app/core/media/fork_image_cache_manager.dart';

/// The stills one request fetches ahead.
const int kForkEmojiPreloadChunk = kForkEmojiBatchMaxIds;

/// The requests fetching ahead at one time, of the image client's six per
/// host: the images on screen keep the others.
const int kForkEmojiPreloadRequests = 2;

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
        outcome = missing.isEmpty
            ? ForkEmojiAheadOutcome.answered
            : await batcher.fetchAhead(missing);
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
