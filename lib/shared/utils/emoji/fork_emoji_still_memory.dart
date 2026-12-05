// Fork: the stills of the emoji the picker lists, held decoded while the app
// runs and painted as they are (tyne-chat/tyne#1104).
//
// A still on disk went through Flutter's image loading when its cell was
// built, and scrolling to a new page of the picker showed empty cells for a
// moment, while the Unicode emoji beside them, drawn from a decoded sprite
// sheet, were there at once. Two things in Flutter make that so, whatever is
// done ahead of time through its image cache:
//
// - `Image` puts off loading while its list scrolls fast
//   (`ScrollAwareImageProvider`), unless the image is in the image cache's own
//   list, and that list holds 2,000 images on a phone
//   (`kMobileImageCacheMaxEntries`), fewer than a large account's emoji.
// - Upstream's prefetch ahead of the scroll decodes under another key than
//   the cells use (`ResizeImage`).
//
// So this holds the decoded images itself, read straight from the files of the
// disk cache, and `CachedEmojiImage` paints a held still with `RawImage`: no
// image provider, nothing put off, in the frame the cell is built. A still
// that is not held (not on the device yet, or over the limit) is shown as
// before.
//
// They are held from shortly after the app starts. They are let go of when
// the system says memory is short while the app is on screen, and once the
// app has been off the screen for [kForkEmojiStillMemoryBackgroundHold]
// (upstream trims its own caches after as long). Android also says memory is
// short each time the app leaves the screen, whatever the memory; that word
// alone only starts the same wait, or a quick look at another app would cost
// reading everything again. They are read again when the app comes back.
//
// Memory: a still of 48 px is about 9 KB decoded, so the 2,790 emoji of a
// large account are about 26 MB; a device with little memory holds fewer. A
// file that is not a small still (wider or taller than
// [kForkEmojiStillMemoryMaxSide]) is not held.
//
// Requests: none. Only files the disk cache has are read. The cache is asked
// where a still's file is once per run of the app (each asking makes it write
// to its index); reading it again later goes to the file.

import 'dart:async';
import 'dart:collection';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter/widgets.dart';
import 'package:fluxer_app/core/media/fork_emoji_still_batcher.dart';

/// The stills held at most.
const int kForkEmojiStillMemoryMost = 4000;

/// The same on a device with little memory.
const int kForkEmojiStillMemoryMostLowMemory = 800;

/// The stills being read and decoded at one time while nobody waits for
/// them: after the start of the app.
const int kForkEmojiStillMemoryAtOnce = 6;

/// The same while a picker is open and waits for them.
const int kForkEmojiStillMemoryAtOnceOpen = 16;

/// How long the stills stay held after the app has left the screen.
const Duration kForkEmojiStillMemoryBackgroundHold = Duration(seconds: 30);

/// The widest and tallest image that is held: a still is asked for at 48 px.
const int kForkEmojiStillMemoryMaxSide = 128;

BaseCacheManager _appImageCache() =>
    CachedNetworkImageProvider.defaultCacheManager;

/// The app's memory of stills.
final ForkEmojiStillMemory forkEmojiStillMemory = ForkEmojiStillMemory();

/// What `CachedEmojiImage` shows for the still of [emojiId] at [requestSize]
/// when it is held: the decoded image, painted as upstream's image widget
/// paints it ([size] logical pixels square, contained). Null when it is not
/// held, and the cell loads it as before.
Widget? forkHeldEmojiStill(
  String emojiId, {
  required int requestSize,
  required double size,
}) {
  final ui.Image? image = forkEmojiStillMemory.imageOf(
    'emoji_${emojiId}_s_$requestSize',
  );
  if (image == null) {
    return null;
  }
  // `RawImage` keeps a handle of its own for as long as it is on screen.
  return RawImage(
    image: image,
    width: size,
    height: size,
    fit: BoxFit.contain,
    // As `CachedNetworkImage`, which the cell uses otherwise.
    filterQuality: FilterQuality.low,
  );
}

class ForkEmojiStillMemory with WidgetsBindingObserver {
  ForkEmojiStillMemory({
    this._cache = _appImageCache,
    this.atOnce = kForkEmojiStillMemoryAtOnce,
    this.maxSide = kForkEmojiStillMemoryMaxSide,
  });

  final BaseCacheManager Function() _cache;

  /// The widest and tallest image that is held.
  final int maxSide;

  /// How many stills are read and decoded at one time; the last [hold] says.
  int atOnce;

  final Map<String, ui.Image> _held = <String, ui.Image>{};
  // Where the disk cache keeps each still it was asked for, by cache key.
  final Map<String, String> _paths = <String, String>{};
  final Queue<ForkEmojiStillAhead> _waiting = Queue<ForkEmojiStillAhead>();
  final Set<String> _loading = <String>{};
  // What was last asked for, to read it again after it was let go of.
  List<ForkEmojiStillAhead> _wanted = const <ForkEmojiStillAhead>[];
  int _most = 0;
  // Counts the times everything was let go of: what was being read then is
  // not kept when it arrives.
  int _dropped = 0;
  bool _letGoForMemory = false;
  bool _observing = false;
  bool _onScreen = true;
  Timer? _letGoLater;

  /// The stills held decoded now.
  int get held => _held.length;

  /// Whether nothing is waiting to be read or being read.
  bool get settled => _waiting.isEmpty && _loading.isEmpty;

  /// The decoded still filed under the cache key [key], if it is held. The
  /// image is the memory's: a caller that keeps it takes a clone.
  ui.Image? imageOf(String key) => _held[key];

  /// Whether the still filed under the cache key [key] is held.
  bool holds(String key) => _held.containsKey(key);

  /// Reads the [stills] the disk cache has, in their order, [atOnce] at a
  /// time, and holds them decoded; at most [most] in all, from the top. Stills
  /// held already stay; a still held that [stills] no longer has is let go of.
  void hold(
    Iterable<ForkEmojiStillAhead> stills, {
    int most = kForkEmojiStillMemoryMost,
    int atOnce = kForkEmojiStillMemoryAtOnce,
  }) {
    if (!_observing) {
      _observing = true;
      WidgetsBinding.instance.addObserver(this);
    }
    _most = most;
    this.atOnce = atOnce;
    _letGoForMemory = false;
    _wanted = stills.take(most).toList();
    final Set<String> keys = <String>{
      for (final ForkEmojiStillAhead still in _wanted) still.key,
    };
    for (final String key in _held.keys.toList()) {
      if (!keys.contains(key)) {
        _held.remove(key)!.dispose();
      }
    }
    _waiting.clear();
    for (final ForkEmojiStillAhead still in _wanted) {
      if (!_held.containsKey(still.key) && !_loading.contains(still.key)) {
        _waiting.add(still);
      }
    }
    _next();
  }

  /// Lets go of every still. They are read again when [hold] is next called.
  void drop() {
    _letGoLater?.cancel();
    _letGoLater = null;
    _dropped += 1;
    _waiting.clear();
    _loading.clear();
    for (final ui.Image image in _held.values) {
      image.dispose();
    }
    _held.clear();
  }

  void _letGo() {
    drop();
    _letGoForMemory = true;
  }

  void _letGoAfterAWhile() =>
      _letGoLater ??= Timer(kForkEmojiStillMemoryBackgroundHold, _letGo);

  @override
  void didHaveMemoryPressure() {
    if (_onScreen) {
      _letGo();
    } else {
      // Android's word for "the app has left the screen".
      _letGoAfterAWhile();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _onScreen = state == AppLifecycleState.resumed;
    if (!_onScreen) {
      if (_held.isNotEmpty || !settled) {
        _letGoAfterAWhile();
      }
      return;
    }
    _letGoLater?.cancel();
    _letGoLater = null;
    if (_letGoForMemory) {
      hold(_wanted, most: _most);
    }
  }

  void _next() {
    while (_loading.length < atOnce && _waiting.isNotEmpty) {
      final ForkEmojiStillAhead still = _waiting.removeFirst();
      if (_held.containsKey(still.key) || _loading.contains(still.key)) {
        continue;
      }
      _loading.add(still.key);
      unawaited(_load(still, _dropped));
    }
  }

  Future<void> _load(ForkEmojiStillAhead still, int dropped) async {
    ui.Image? image;
    try {
      final Uint8List? bytes = await _read(still.key);
      if (bytes != null) {
        image = await _decode(bytes);
      }
    } on Object {
      // Not held: its cell loads it as before.
      image = null;
    }
    if (dropped != _dropped) {
      // Let go of while it was read.
      image?.dispose();
      return;
    }
    _loading.remove(still.key);
    if (image != null) {
      _held.remove(still.key)?.dispose();
      _held[still.key] = image;
    }
    _next();
  }

  /// The bytes of the still filed under [key], if the disk cache has it.
  Future<Uint8List?> _read(String key) async {
    final String? known = _paths[key];
    if (known != null) {
      try {
        return await File(known).readAsBytes();
      } on FileSystemException {
        // The cache has dropped or moved it since: ask again.
        _paths.remove(key);
      }
    }
    final FileInfo? file = await _cache().getFileFromCache(key);
    if (file == null) {
      return null;
    }
    _paths[key] = file.file.path;
    return await file.file.readAsBytes();
  }

  /// The image in [bytes], or null if it is larger than a still.
  Future<ui.Image?> _decode(Uint8List bytes) async {
    final ui.ImmutableBuffer buffer = await ui.ImmutableBuffer.fromUint8List(
      bytes,
    );
    final ui.ImageDescriptor described = await ui.ImageDescriptor.encoded(
      buffer,
    );
    try {
      if (described.width > maxSide || described.height > maxSide) {
        return null;
      }
      final ui.Codec codec = await described.instantiateCodec();
      try {
        return (await codec.getNextFrame()).image;
      } finally {
        codec.dispose();
      }
    } finally {
      described.dispose();
      buffer.dispose();
    }
  }
}
