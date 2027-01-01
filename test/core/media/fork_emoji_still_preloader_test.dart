// Fork: the stills of emoji are fetched ahead of their use, a few requests at
// a time, and a failure is not retried until asked again
// (tyne-chat/tyne#1095).

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/media/disk_image_cache_limits.dart';
import 'package:fluxer_app/core/media/fork_emoji_still_batcher.dart';
import 'package:fluxer_app/core/media/fork_emoji_still_preloader.dart';
import 'package:fluxer_app/core/media/fork_image_cache_manager.dart';
import 'package:fluxer_app/core/media/fork_image_http_client.dart';
import 'package:http/http.dart' as http;

import '../../fork_support/wait_until.dart';

/// A media proxy with the batch route that counts what it is asked for.
class _Proxy extends http.BaseClient {
  bool hasBatchRoute = true;
  bool fails = false;
  final Set<String> leftOut = <String>{};

  /// The ids of each batch request, in the order they arrived.
  final List<List<String>> batches = <List<String>>[];
  int singles = 0;
  int notAhead = 0;
  int inFlight = 0;
  int mostInFlight = 0;

  /// While set, no request is answered.
  Completer<void>? gate;

  Set<String> get asked => <String>{
    for (final List<String> ids in batches) ...ids,
  };

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final Uri url = request.url;
    if (url.pathSegments.last != kForkEmojiBatchSegment) {
      singles += 1;
      return http.StreamedResponse(Stream<List<int>>.value(<int>[1]), 200);
    }
    final List<String> ids = url.queryParameters['ids']!.split(',');
    batches.add(ids);
    if (request is! ForkImageRequestAhead) {
      notAhead += 1;
    }
    inFlight += 1;
    mostInFlight = inFlight > mostInFlight ? inFlight : mostInFlight;
    try {
      await gate?.future;
    } finally {
      inFlight -= 1;
    }
    if (fails) {
      throw http.ClientException('Connection failed', url);
    }
    if (!hasBatchRoute) {
      return http.StreamedResponse(
        Stream<List<int>>.value('Not Found'.codeUnits),
        404,
      );
    }
    final BytesBuilder body = BytesBuilder()
      ..add(<int>[0x54, 0x59, 0x45, 0x42, 0x01])
      ..add((ByteData(2)..setUint16(0, ids.length)).buffer.asUint8List());
    for (final String id in ids) {
      final bool sent = !leftOut.contains(id);
      body
        ..add(
          (ByteData(13)
                ..setUint64(0, int.parse(id))
                ..setUint8(8, sent ? 0 : 2)
                ..setUint32(9, sent ? 4 : 0))
              .buffer
              .asUint8List(),
        )
        ..add(sent ? <int>[0x52, 0x49, 0x46, 0x46] : const <int>[]);
    }
    return http.StreamedResponse(Stream<List<int>>.value(body.toBytes()), 200);
  }
}

ForkEmojiStillAhead _still(int id) => (
  url: 'https://media.example/media/emojis/$id.webp?quality=lossless&size=48',
  key: 'emoji_${id}_s_48',
);

void main() {
  late Directory folder;
  late _Proxy proxy;
  late ForkPooledImageCacheManager manager;
  late ForkEmojiStillPreloader preloader;

  final List<ForkEmojiStillAhead> server = <ForkEmojiStillAhead>[
    for (int id = 1; id <= 450; id += 1) _still(id),
  ];

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('fork_emoji_preload_test');
    proxy = _Proxy();
    manager = createForkImageCacheManager(
      otherImagesMaxObjects: 100,
      httpClientFactory: () => proxy,
      cacheDirectoryProvider: () async => folder,
    );
    preloader = ForkEmojiStillPreloader(cache: () => manager);
  });

  tearDown(() async {
    await manager.dispose();
    await folder.delete(recursive: true);
  });

  test('a server of 450 emoji is three requests for what the device lacks, '
      'two at a time, and none the second time', () async {
    // The device has thirty of them already.
    for (int id = 101; id <= 130; id += 1) {
      await manager.putFile(
        _still(id).url,
        <int>[1],
        key: _still(id).key,
        fileExtension: 'webp',
      );
    }

    proxy.gate = Completer<void>();
    final Future<void> preloaded = preloader.preload(server);
    await waitUntil(() => proxy.inFlight == 2, 'two requests');
    expect(proxy.batches, hasLength(2), reason: 'the third waits its turn');
    proxy.gate!.complete();
    await preloaded;

    expect(proxy.batches, hasLength(3));
    expect(
      proxy.batches.map((List<String> ids) => ids.length),
      unorderedEquals(<int>[170, 200, 50]),
    );
    expect(proxy.asked, hasLength(420));
    expect(proxy.asked, isNot(contains('115')));
    expect(proxy.mostInFlight, kForkEmojiPreloadRequests);
    expect(proxy.notAhead, 0, reason: 'each lets the images on screen first');
    expect(proxy.singles, 0);
    expect(await manager.getFileFromCache(_still(450).key), isNotNull);

    await preloader.preload(server);
    expect(proxy.batches, hasLength(3), reason: 'nothing is asked for twice');
  });

  // tyne-chat/tyne#1508: a walk through more emoji than the cache may hold
  // would push out the ones it comes to next, and download all of them each
  // time.
  test('a cache with no room for more is not filled ahead', () async {
    for (int id = 1; id <= 10; id += 1) {
      await manager.putFile(_still(id).url, <int>[1], key: _still(id).key);
    }
    manager.limits = const DiskImageCacheLimits(maxBytes: 10);
    await preloader.preload(server);
    expect(proxy.batches, isEmpty);

    manager.limits = const DiskImageCacheLimits();
    await preloader.preload(server);
    expect(proxy.asked, hasLength(440), reason: 'asked for once it has room');
  });

  test('the list is fetched from the top', () async {
    preloader = ForkEmojiStillPreloader(cache: () => manager, requests: 1);
    await preloader.preload(server);
    expect(proxy.batches[0].first, '1');
    expect(proxy.batches[1].first, '201');
    expect(proxy.batches[2].first, '401');
  });

  test('a list handed over while another is fetched adds only what is '
      'new', () async {
    proxy.gate = Completer<void>();
    final Future<void> first = preloader.preload(server.take(250));
    await waitUntil(() => proxy.inFlight == 2, 'two requests');
    final Future<void> second = preloader.preload(server);
    proxy.gate!.complete();
    await Future.wait(<Future<void>>[first, second]);

    expect(proxy.asked, hasLength(450));
    expect(
      proxy.batches.fold<int>(
        0,
        (int sum, List<String> ids) => sum + ids.length,
      ),
      450,
      reason: 'no still in two requests',
    );
    expect(proxy.mostInFlight, kForkEmojiPreloadRequests);
  });

  test('when requests fail, at most two are made, and none until the list '
      'is handed over again', () async {
    proxy.fails = true;
    await preloader.preload(server);
    expect(proxy.batches.length, lessThanOrEqualTo(kForkEmojiPreloadRequests));
    expect(proxy.singles, 0);
    final int failed = proxy.batches.length;

    // Handed over again, with the server back: everything is fetched.
    proxy.fails = false;
    await preloader.preload(server);
    expect(proxy.batches, hasLength(failed + 3));
    expect(await manager.getFileFromCache(_still(1).key), isNotNull);
    expect(await manager.getFileFromCache(_still(450).key), isNotNull);
  });

  test('a still the server leaves out is not asked for again in this run, '
      'nor on its own', () async {
    proxy.leftOut.addAll(<String>['7', '300']);
    await preloader.preload(server);
    expect(proxy.batches, hasLength(3));
    expect(await manager.getFileFromCache(_still(7).key), isNull);

    await preloader.preload(server);
    expect(proxy.batches, hasLength(3));
    expect(proxy.singles, 0);
  });

  test('a server without the batch route is asked at most twice, then never '
      'again', () async {
    proxy.hasBatchRoute = false;
    await preloader.preload(server);
    expect(proxy.batches.length, lessThanOrEqualTo(kForkEmojiPreloadRequests));
    final int asked = proxy.batches.length;

    await preloader.preload(server);
    expect(proxy.batches, hasLength(asked));
    expect(proxy.singles, 0);
  });

  test('without the fork image cache nothing is fetched', () async {
    await ForkEmojiStillPreloader(cache: () => null).preload(server);
    expect(proxy.batches, isEmpty);
  });

  // tyne-chat/tyne#1103: the list is also handed over at every start.
  group('once per set', () {
    test('the mark of a set is the same in any order and changes with one '
        'still', () {
      final String mark = forkEmojiPreloadMark(server);
      expect(forkEmojiPreloadMark(server.reversed), mark);
      expect(
        forkEmojiPreloadMark(<ForkEmojiStillAhead>[...server, _still(1)]),
        mark,
      );
      expect(forkEmojiPreloadMark(server.skip(1)), isNot(mark));
      expect(
        forkEmojiPreloadMark(<ForkEmojiStillAhead>[...server, _still(451)]),
        isNot(mark),
      );
    });

    test('a set fetched completely is not looked for at the next start, '
        'until the cache is cleared', () async {
      await preloader.preloadOnce(server);
      expect(proxy.batches, hasLength(3));
      await preloader.preloadOnce(server);
      expect(proxy.batches, hasLength(3));

      // The next start of the app. A still that has gone from the disk since
      // shows that nothing is looked for: it is not fetched again.
      await manager.removeFile(_still(5).key);
      final ForkEmojiStillPreloader nextStart = ForkEmojiStillPreloader(
        cache: () => manager,
      );
      await nextStart.preloadOnce(server);
      await nextStart.preloadOnce(server.reversed.toList());
      expect(proxy.batches, hasLength(3), reason: 'no request at all');

      // The picker's own hand-over still looks, and fetches what is gone.
      await nextStart.preload(server);
      expect(proxy.batches, hasLength(4));
      expect(proxy.batches.last, <String>['5']);

      // The cache is cleared: the note goes with it.
      await manager.emptyCache();
      await ForkEmojiStillPreloader(cache: () => manager).preloadOnce(server);
      expect(proxy.batches, hasLength(7));
    });

    test('stills fetched ahead, and the note, are there when the app has '
        'started again', () async {
      await preloader.preloadOnce(server);
      expect(proxy.batches, hasLength(3));
      await manager.dispose();

      // The app starts again: the caches are opened anew on the same folder,
      // which is when they tidy up.
      manager = createForkImageCacheManager(
        otherImagesMaxObjects: 100,
        httpClientFactory: () => proxy,
        cacheDirectoryProvider: () async => folder,
      );
      final FileInfo? first = await manager.getFileFromCache(_still(1).key);
      final FileInfo? last = await manager.getFileFromCache(_still(450).key);
      expect(first, isNotNull);
      expect(last, isNotNull);
      expect(await last!.file.readAsBytes(), <int>[0x52, 0x49, 0x46, 0x46]);

      final ForkEmojiStillPreloader nextStart = ForkEmojiStillPreloader(
        cache: () => manager,
      );
      await nextStart.preloadOnce(server);
      await nextStart.preload(server);
      expect(proxy.batches, hasLength(3), reason: 'nothing is fetched again');
    });

    test('a set with a new emoji is looked for again, and only the new one '
        'is fetched', () async {
      await preloader.preloadOnce(server);
      final ForkEmojiStillPreloader nextStart = ForkEmojiStillPreloader(
        cache: () => manager,
      );
      await nextStart.preloadOnce(<ForkEmojiStillAhead>[
        ...server,
        _still(451),
      ]);
      expect(proxy.batches, hasLength(4));
      expect(proxy.batches.last, <String>['451']);
    });

    test('a run that failed leaves no note: the next start asks '
        'again', () async {
      proxy.fails = true;
      await preloader.preloadOnce(server);
      final int failed = proxy.batches.length;
      expect(failed, lessThanOrEqualTo(kForkEmojiPreloadRequests));

      proxy.fails = false;
      await ForkEmojiStillPreloader(cache: () => manager).preloadOnce(server);
      expect(proxy.batches, hasLength(failed + 3));
    });
  });
}
