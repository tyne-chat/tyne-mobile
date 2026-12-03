// Fork: the image cache manager with the fork's HTTP client, which does not
// keep an answer the server said not to keep (tyne-chat/tyne#1090).

import 'dart:async';
import 'dart:io';

import 'package:cached_network_image_ce/cached_network_image.dart';
// The package exports its cache manager through a conditional export. Its
// default, which the analyzer reads, is a stub without `httpClientFactory`;
// this is the class every platform of this app gets (all have `dart:io`).
// ignore: implementation_imports
import 'package:cached_network_image_ce/src/cache/default_cache_manager.dart'
    as io_cache;
import 'package:fluxer_app/core/media/fork_image_http_client.dart';
import 'package:http/http.dart' as http;

/// How long the copy of an answer that is not kept stays for its reader.
const Duration kForkUnkeptAnswerLifetime = Duration(minutes: 1);

/// The cache manager upstream configures, downloading through
/// [createForkImageHttpClient]. Tests give their own client and folder.
BaseCacheManager createForkImageCacheManager({
  required Duration stalePeriod,
  required int maxNrOfCacheObjects,
  http.Client Function() httpClientFactory = createForkImageHttpClient,
  io_cache.CacheDirectoryProvider? cacheDirectoryProvider,
  Duration unkeptAnswerLifetime = kForkUnkeptAnswerLifetime,
}) {
  final ForkUnkeptAnswers unkept = ForkUnkeptAnswers(unkeptAnswerLifetime);
  return io_cache.DefaultCacheManager(
    stalePeriod: stalePeriod,
    maxNrOfCacheObjects: maxNrOfCacheObjects,
    httpClientFactory: httpClientFactory,
    cacheDirectoryProvider: cacheDirectoryProvider,
    httpInterceptors: <HttpInterceptor>[unkept.answers],
    cacheInterceptors: <CacheInterceptor>[unkept.storing],
  );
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

  // The package hands the reader a copy next to the system's temporary files,
  // named after the cache file, and never deletes it.
  void _deleteCopyLater(File cacheFile) {
    final String prefix = '${cacheFile.uri.pathSegments.last}.';
    Timer(_lifetime, () async {
      try {
        await for (final FileSystemEntity entity
            in Directory.systemTemp.list()) {
          final String name = entity.uri.pathSegments.last;
          if (entity is File &&
              name.startsWith(prefix) &&
              name.endsWith('.nocache')) {
            await entity.delete();
          }
        }
      } on FileSystemException {
        return;
      }
    });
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
