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
// Requests: one per moment's worth of missing stills, in place of one per
// still. A server without the route is asked once per run of the app.

import 'dart:async';
import 'dart:typed_data';

import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:http/http.dart' as http;

/// How long misses are collected before they are asked for together: about a
/// frame, in which a screen of images is built.
const Duration kForkEmojiBatchWindow = Duration(milliseconds: 16);

/// The emoji one batch request names; the media proxy takes 256.
const int kForkEmojiBatchMaxIds = 200;

/// The last path segment of the batch route, next to the emoji's own files.
const String kForkEmojiBatchSegment = 'fork_batch';

const List<int> _kMagic = <int>[0x54, 0x59, 0x45, 0x42, 0x01]; // "TYEB", 1
const int _kStatusOk = 0;

/// The id of the emoji whose still [url] asks for, if a batch can fetch it:
/// `.../emojis/<id>.<ext>` with a size and without `animated=true`.
String? forkBatchableEmojiId(Uri url) {
  final List<String> segments = url.pathSegments;
  if (segments.length < 2 || segments[segments.length - 2] != 'emojis') {
    return null;
  }
  final Map<String, String> query = url.queryParameters;
  if (!query.containsKey('size') ||
      query.containsKey('animated') ||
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

  @override
  void onMiss(CacheMissData data, CacheMissHandler handler) {
    final Uri? url = Uri.tryParse(data.url);
    final String? id = url == null ? null : forkBatchableEmojiId(url);
    if (url == null || id == null || _withoutRoute.contains(url.origin)) {
      handler.next(data);
      return;
    }
    final List<String> segments = List<String>.of(url.pathSegments)
      ..removeLast()
      ..add(kForkEmojiBatchSegment);
    final Uri batch = url.replace(pathSegments: segments);
    (_waiting[batch] ??= <_Miss>[]).add(_Miss(id, data, handler));
    _timer ??= Timer(_window, _send);
  }

  void _send() {
    _timer = null;
    final Map<Uri, List<_Miss>> waiting = Map<Uri, List<_Miss>>.of(_waiting);
    _waiting.clear();
    waiting.forEach((Uri batch, List<_Miss> misses) {
      // Two callers may miss the same still in the same moment.
      final List<String> ids = <String>{
        for (final _Miss miss in misses) miss.id,
      }.toList();
      for (int from = 0; from < ids.length; from += kForkEmojiBatchMaxIds) {
        final Set<String> part = ids
            .skip(from)
            .take(kForkEmojiBatchMaxIds)
            .toSet();
        unawaited(
          _fetch(
            batch,
            part.toList(),
            misses.where((_Miss miss) => part.contains(miss.id)).toList(),
          ),
        );
      }
    });
  }

  Future<void> _fetch(Uri batch, List<String> ids, List<_Miss> misses) async {
    Map<String, Uint8List> stills = const <String, Uint8List>{};
    try {
      final Uri url = batch.replace(
        queryParameters: <String, String>{
          ...batch.queryParameters,
          'ids': ids.join(','),
        },
      );
      final http.Response response = await http.Response.fromStream(
        await _client().send(http.Request('GET', url)),
      );
      if (response.statusCode == 200) {
        stills =
            parseForkEmojiBatch(response.bodyBytes) ??
            const <String, Uint8List>{};
      } else if (response.statusCode == 404 || response.statusCode == 405) {
        _withoutRoute.add(batch.origin);
      }
    } on Object {
      // Each still goes on to a request of its own, which reports the error.
    }
    final Map<String, Future<FileInfo?>> filed = <String, Future<FileInfo?>>{};
    for (final _Miss miss in misses) {
      final Uint8List? still = stills[miss.id];
      if (still == null) {
        miss.handler.next(miss.data);
        continue;
      }
      // A key is filed once, also when two callers missed it.
      final FileInfo? info = await (filed[miss.data.key] ??= _file(
        miss,
        still,
      ));
      if (info == null) {
        miss.handler.next(miss.data);
      } else {
        miss.handler.resolve(info);
      }
    }
  }

  Future<FileInfo?> _file(_Miss miss, Uint8List still) async {
    try {
      final DateTime validTill = DateTime.now().add(_lifetime);
      return FileInfo(
        await cache.putFile(
          miss.data.url,
          still,
          key: miss.data.key,
          maxAge: _lifetime,
          fileExtension: 'webp',
        ),
        FileSource.Online,
        validTill,
        miss.data.url,
      );
    } on Object {
      return null;
    }
  }
}
