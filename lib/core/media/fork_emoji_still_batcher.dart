// Fork: the stills of many emoji in one request (tyne-chat/tyne#1093).
//
// The emoji picker asks the image cache for a screen of stills at once. Each
// one the cache does not have was a request of its own, about 170 for a page
// with what the picker fetches ahead, and the time went on their round trips.
// The media proxy has a route that answers with many stills at once
// (`GET /emojis/fork_batch`, `fluxer_media_proxy` in tyne).
//
// This is a hook of the small images' cache manager for what it does not have.
// It collects the missing stills of the same moment, asks for them in one
// request, and files each still under the key a request of its own would have
// used, so nothing above the cache changes. A still the answer leaves out, and
// every still when the server has no such route (another instance, an older
// server), goes on to a request of its own, as before.
//
// It also fetches stills ahead of their use (`fetchAhead`,
// tyne-chat/tyne#1095): the same request, for stills nobody is waiting for.
// A still such a request leaves out is not asked for on its own, and a caller
// who misses a still that is on its way, by either path, waits for it instead
// of asking again.
//
// The animated renditions of emoji go the same way, in requests of their own
// with fewer emoji each (tyne-chat/tyne#1097): a screen of the picker turns
// its animations on together.
//
// Requests: one per moment's worth of missing stills, in place of one per
// still, and one per [kForkEmojiAnimatedBatchMaxIds] missing animated
// renditions. A server without the route, or whose route refuses animated
// renditions, is asked once per run of the app.

import 'dart:async';
import 'dart:typed_data';

import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:fluxer_app/core/media/fork_image_http_client.dart';
import 'package:http/http.dart' as http;

/// How long misses are collected before they are asked for together: about a
/// frame, in which a screen of images is built.
const Duration kForkEmojiBatchWindow = Duration(milliseconds: 16);

/// The emoji one batch request names; the media proxy takes 256.
const int kForkEmojiBatchMaxIds = 200;

/// The same for animated renditions (tyne-chat/tyne#1097): each is tens of
/// times a still's size, and a screen of them in two or three answers shows
/// the first ones sooner than in one.
const int kForkEmojiAnimatedBatchMaxIds = 24;

/// The last path segment of the batch route, next to the emoji's own files.
const String kForkEmojiBatchSegment = 'fork_batch';

const List<int> _kMagic = <int>[0x54, 0x59, 0x45, 0x42, 0x01]; // "TYEB", 1
const int _kStatusOk = 0;

/// The id of the emoji whose still or animated rendition [url] asks for, if a
/// batch can fetch it: `.../emojis/<id>.<ext>` with a size, and with
/// `animated=true` or no word about it.
String? forkBatchableEmojiId(Uri url) {
  final List<String> segments = url.pathSegments;
  if (segments.length < 2 || segments[segments.length - 2] != 'emojis') {
    return null;
  }
  final Map<String, String> query = url.queryParameters;
  if (!query.containsKey('size') ||
      (query.containsKey('animated') && !isForkAnimatedImageUrl(url)) ||
      query.containsKey('original') ||
      query.containsKey('ids')) {
    return null;
  }
  final String file = segments.last;
  final int dot = file.indexOf('.');
  final String id = dot < 0 ? file : file.substring(0, dot);
  if (id.isEmpty ||
      id.length > 20 ||
      id.codeUnits.any((int unit) => unit < 0x30 || unit > 0x39)) {
    return null;
  }
  return id;
}

/// The stills of an answer of the batch route, by emoji id, or null if [body]
/// is not such an answer. An emoji the answer left out is not in the map.
Map<String, Uint8List>? parseForkEmojiBatch(Uint8List body) {
  if (body.length < _kMagic.length + 2) {
    return null;
  }
  for (int i = 0; i < _kMagic.length; i += 1) {
    if (body[i] != _kMagic[i]) {
      return null;
    }
  }
  final ByteData data = ByteData.sublistView(body);
  int at = _kMagic.length;
  final int count = data.getUint16(at);
  at += 2;
  final Map<String, Uint8List> stills = <String, Uint8List>{};
  for (int entry = 0; entry < count; entry += 1) {
    if (at + 13 > body.length) {
      return null;
    }
    final BigInt id =
        (BigInt.from(data.getUint32(at)) << 32) |
        BigInt.from(data.getUint32(at + 4));
    final int status = data.getUint8(at + 8);
    final int length = data.getUint32(at + 9);
    at += 13;
    if (at + length > body.length) {
      return null;
    }
    if (status == _kStatusOk && length > 0) {
      stills[id.toString()] = Uint8List.sublistView(body, at, at + length);
    }
    at += length;
  }
  return at == body.length ? stills : null;
}

class _Miss {
  _Miss(this.id, this.data, this.handler);

  final String id;
  final CacheMissData data;
  final CacheMissHandler handler;
}

/// A still to fetch ahead of its use: the url and the cache key a request of
/// its own would have.
typedef ForkEmojiStillAhead = ({String url, String key});

typedef _Ahead = ({String id, ForkEmojiStillAhead still});

/// What became of the stills given to [ForkEmojiStillBatcher.fetchAhead].
enum ForkEmojiAheadOutcome {
  /// The server answered; the stills it sent are filed.
  answered,

  /// The request failed. Another time may do better.
  failed,

  /// The server has no batch route: there is nothing to fetch ahead with.
  noRoute,
}

/// The cache manager's hook: see the top of this file.
class ForkEmojiStillBatcher extends CacheInterceptor {
  ForkEmojiStillBatcher({
    required this._client,
    required this._lifetime,
    this._window = kForkEmojiBatchWindow,
  });

  final http.Client Function() _client;
  final Duration _lifetime;
  final Duration _window;

  /// The cache manager this is a hook of: where the stills are filed. Set
  /// once it exists.
  late final BaseCacheManager cache;

  // By the batch url without its ids: one group per server, size and quality.
  final Map<Uri, List<_Miss>> _waiting = <Uri, List<_Miss>>{};
  Timer? _timer;
  // The servers (scheme, host and port) that answered that they have no such
  // route, for this run of the app.
  final Set<String> _withoutRoute = <String>{};
  // The servers whose route refused animated renditions, likewise.
  final Set<String> _withoutAnimated = <String>{};
  // The stills a request is fetching now, by cache key: the file, or null if
  // the request did not bring it.
  final Map<String, Completer<FileInfo?>> _arriving =
      <String, Completer<FileInfo?>>{};

  /// The callers waiting for a still that a request under way is fetching.
  int sharing = 0;

  // The keys of the misses collected and not yet asked for.
  final Set<String> _collected = <String>{};

  @override
  void onMiss(CacheMissData data, CacheMissHandler handler) {
    final Uri? url = Uri.tryParse(data.url);
    final String? id = url == null ? null : forkBatchableEmojiId(url);
    if (url == null || id == null || !_hasRouteFor(url)) {
      handler.next(data);
      return;
    }
    final Future<FileInfo?>? arriving = _arriving[data.key]?.future;
    if (arriving != null) {
      sharing += 1;
      unawaited(
        arriving.then((FileInfo? info) {
          sharing -= 1;
          if (info == null) {
            handler.next(data);
          } else {
            handler.resolve(info);
          }
        }),
      );
      return;
    }
    (_waiting[_batchUrl(url)] ??= <_Miss>[]).add(_Miss(id, data, handler));
    _collected.add(data.key);
    _timer ??= Timer(_window, _send);
  }

  /// Fetches [stills] into the cache in one request per
  /// [kForkEmojiBatchMaxIds], for a caller who has checked that the cache
  /// lacks them. Stills that are not batchable, or already asked for, are
  /// passed over. Nothing is asked for one by one, whatever the answer.
  Future<ForkEmojiAheadOutcome> fetchAhead(
    List<ForkEmojiStillAhead> stills,
  ) async {
    final Map<Uri, List<_Ahead>> groups = <Uri, List<_Ahead>>{};
    final Map<String, Completer<FileInfo?>> mine =
        <String, Completer<FileInfo?>>{};
    for (final ForkEmojiStillAhead still in stills) {
      final Uri? url = Uri.tryParse(still.url);
      final String? id = url == null ? null : forkBatchableEmojiId(url);
      if (url == null ||
          id == null ||
          _arriving.containsKey(still.key) ||
          _collected.contains(still.key)) {
        continue;
      }
      if (!_hasRouteFor(url)) {
        _settle(mine);
        return ForkEmojiAheadOutcome.noRoute;
      }
      (groups[_batchUrl(url)] ??= <_Ahead>[]).add((id: id, still: still));
      final Completer<FileInfo?> arriving = Completer<FileInfo?>();
      mine[still.key] = arriving;
      _arriving[still.key] = arriving;
    }
    try {
      for (final MapEntry<Uri, List<_Ahead>> group in groups.entries) {
        final List<_Ahead> wanted = group.value;
        final int most = _mostIds(group.key);
        for (int from = 0; from < wanted.length; from += most) {
          final List<_Ahead> part = wanted.skip(from).take(most).toList();
          final Map<String, Uint8List>? answer = await _request(
            group.key,
            <String>{for (final _Ahead entry in part) entry.id}.toList(),
            // A request nobody waits for lets the others go first.
            ahead: true,
          );
          if (answer == null) {
            return _hasRouteFor(group.key)
                ? ForkEmojiAheadOutcome.failed
                : ForkEmojiAheadOutcome.noRoute;
          }
          for (final _Ahead entry in part) {
            final Uint8List? bytes = answer[entry.id];
            final Completer<FileInfo?> arriving = mine[entry.still.key]!;
            if (bytes != null && !arriving.isCompleted) {
              arriving.complete(
                await _file(entry.still.url, entry.still.key, bytes),
              );
              _arriving.remove(entry.still.key);
            }
          }
        }
      }
    } finally {
      _settle(mine);
    }
    return ForkEmojiAheadOutcome.answered;
  }

  static int _mostIds(Uri batch) => isForkAnimatedImageUrl(batch)
      ? kForkEmojiAnimatedBatchMaxIds
      : kForkEmojiBatchMaxIds;

  // Whether the server of [url] is still thought to have the batch route for
  // what [url] asks for.
  bool _hasRouteFor(Uri url) =>
      !_withoutRoute.contains(url.origin) &&
      !(isForkAnimatedImageUrl(url) && _withoutAnimated.contains(url.origin));

  static Uri _batchUrl(Uri still) => still.replace(
    pathSegments: List<String>.of(still.pathSegments)
      ..removeLast()
      ..add(kForkEmojiBatchSegment),
  );

  void _send() {
    _timer = null;
    final Map<Uri, List<_Miss>> waiting = Map<Uri, List<_Miss>>.of(_waiting);
    _waiting.clear();
    waiting.forEach(
      (Uri batch, List<_Miss> misses) => unawaited(_fetchAll(batch, misses)),
    );
  }

  Future<void> _fetchAll(Uri batch, List<_Miss> misses) async {
    // A still may have been filed between the cache's look for it and now:
    // it was being fetched ahead, and that request has ended since.
    final List<_Miss> lacking = <_Miss>[];
    for (final _Miss miss in misses) {
      FileInfo? filed;
      try {
        filed = await cache.getFileFromCache(miss.data.key);
      } on Object {
        filed = null;
      }
      if (filed == null) {
        lacking.add(miss);
      } else {
        _collected.remove(miss.data.key);
        miss.handler.resolve(filed);
      }
    }
    // Two callers may miss the same still in the same moment.
    final List<String> ids = <String>{
      for (final _Miss miss in lacking) miss.id,
    }.toList();
    final int most = _mostIds(batch);
    for (int from = 0; from < ids.length; from += most) {
      final Set<String> part = ids.skip(from).take(most).toSet();
      unawaited(
        _fetch(
          batch,
          part.toList(),
          lacking.where((_Miss miss) => part.contains(miss.id)).toList(),
        ),
      );
    }
  }

  Future<void> _fetch(Uri batch, List<String> ids, List<_Miss> misses) async {
    // A key is filed once, also when two callers missed it, and a caller who
    // misses it from now on waits for this request.
    final Map<String, Completer<FileInfo?>> mine =
        <String, Completer<FileInfo?>>{};
    for (final _Miss miss in misses) {
      _collected.remove(miss.data.key);
      if (!mine.containsKey(miss.data.key)) {
        final Completer<FileInfo?> arriving = Completer<FileInfo?>();
        mine[miss.data.key] = arriving;
        _arriving[miss.data.key] = arriving;
      }
    }
    try {
      final Map<String, Uint8List> stills =
          await _request(batch, ids) ?? const <String, Uint8List>{};
      for (final _Miss miss in misses) {
        final Completer<FileInfo?> arriving = mine[miss.data.key]!;
        if (!arriving.isCompleted) {
          final Uint8List? still = stills[miss.id];
          arriving.complete(
            still == null
                ? null
                : await _file(miss.data.url, miss.data.key, still),
          );
          _arriving.remove(miss.data.key);
        }
        final FileInfo? info = await arriving.future;
        if (info == null) {
          // On to a request of its own, which reports the error if any.
          miss.handler.next(miss.data);
        } else {
          miss.handler.resolve(info);
        }
      }
    } finally {
      _settle(mine);
    }
  }

  // Whatever [mine] still holds did not come.
  void _settle(Map<String, Completer<FileInfo?>> mine) {
    mine.forEach((String key, Completer<FileInfo?> arriving) {
      if (!arriving.isCompleted) {
        arriving.complete(null);
        _arriving.remove(key);
      }
    });
  }

  /// The stills the batch route sends for [ids], or null if it sent none: the
  /// request failed, or the server has no such route (it is then in
  /// [_withoutRoute]).
  Future<Map<String, Uint8List>?> _request(
    Uri batch,
    List<String> ids, {
    bool ahead = false,
  }) async {
    try {
      final Uri url = batch.replace(
        queryParameters: <String, String>{
          ...batch.queryParameters,
          'ids': ids.join(','),
        },
      );
      final http.Response response = await http.Response.fromStream(
        await _client().send(
          ahead ? ForkImageRequestAhead('GET', url) : http.Request('GET', url),
        ),
      );
      if (response.statusCode == 200) {
        return parseForkEmojiBatch(response.bodyBytes);
      }
      if (response.statusCode == 404 || response.statusCode == 405) {
        _withoutRoute.add(batch.origin);
      } else if (response.statusCode == 400 && isForkAnimatedImageUrl(batch)) {
        // A server from before tyne-chat/tyne#1097: its route is for stills.
        _withoutAnimated.add(batch.origin);
      }
    } on Object {
      return null;
    }
    return null;
  }

  static bool _isGif(Uint8List bytes) =>
      bytes.length > 3 &&
      bytes[0] == 0x47 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46 &&
      bytes[3] == 0x38;

  Future<FileInfo?> _file(String url, String key, Uint8List still) async {
    try {
      final DateTime validTill = DateTime.now().add(_lifetime);
      return FileInfo(
        await cache.putFile(
          url,
          still,
          key: key,
          maxAge: _lifetime,
          // An animated rendition of a GIF is a GIF; everything else is WebP.
          fileExtension: _isGif(still) ? 'gif' : 'webp',
        ),
        FileSource.Online,
        validTill,
        url,
      );
    } on Object {
      return null;
    }
  }
}
