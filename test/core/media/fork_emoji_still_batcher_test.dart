// Fork: the image cache asks for the stills of many emoji in one request
// (tyne-chat/tyne#1093), also ahead of their use (tyne-chat/tyne#1095).

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/media/fork_emoji_still_batcher.dart';
import 'package:fluxer_app/core/media/fork_image_cache_manager.dart';
import 'package:fluxer_app/core/media/fork_image_http_client.dart';
import 'package:http/http.dart' as http;

import '../../fork_support/wait_until.dart';

/// An answer of the batch route: each id with its still, or null if left out.
Uint8List _batch(Map<String, List<int>?> stills) {
  final BytesBuilder body = BytesBuilder()
    ..add(<int>[0x54, 0x59, 0x45, 0x42, 0x01])
    ..add((ByteData(2)..setUint16(0, stills.length)).buffer.asUint8List());
  stills.forEach((String id, List<int>? still) {
    final ByteData head = ByteData(13)
      ..setUint64(0, int.parse(id))
      ..setUint8(8, still == null ? 2 : 0)
      ..setUint32(9, still?.length ?? 0);
    body
      ..add(head.buffer.asUint8List())
      ..add(still ?? const <int>[]);
  });
  return body.toBytes();
}

/// The still the fake media proxy has for emoji [id].
List<int> _still(String id) => <int>[
  0x52,
  0x49,
  0x46,
  0x46,
  int.parse(id) % 251,
];

/// A media proxy with the batch route, or without it.
class _Proxy extends http.BaseClient {
  bool hasBatchRoute = true;

  /// Whether the batch route answers animated renditions too.
  bool hasAnimated = true;
  bool fails = false;
  final Set<String> leftOut = <String>{};
  final List<Uri> requests = <Uri>[];

  /// The batch requests sent as ones nobody waits for.
  final List<Uri> ahead = <Uri>[];

  /// While set, no request is answered.
  Completer<void>? gate;

  List<Uri> get batches => <Uri>[
    for (final Uri url in requests)
      if (url.pathSegments.last == kForkEmojiBatchSegment) url,
  ];

  List<String> get singles => <String>[
    for (final Uri url in requests)
      if (url.pathSegments.last != kForkEmojiBatchSegment)
        url.pathSegments.last,
  ];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final Uri url = request.url;
    requests.add(url);
    if (request is ForkImageRequestAhead) {
      ahead.add(url);
    }
    await gate?.future;
    if (fails) {
      throw http.ClientException('Connection failed', url);
    }
    http.StreamedResponse answer(int status, List<int> body) =>
        http.StreamedResponse(
          Stream<List<int>>.value(body),
          status,
          headers: <String, String>{
            'cache-control': 'public, max-age=31536000',
          },
        );
    if (url.pathSegments.last != kForkEmojiBatchSegment) {
      return answer(200, _still(url.pathSegments.last.split('.').first));
    }
    if (!hasBatchRoute) {
      return answer(404, 'Not Found'.codeUnits);
    }
    if (!hasAnimated && url.queryParameters['animated'] == 'true') {
      return answer(400, 'Bad Request'.codeUnits);
    }
    return answer(
      200,
      _batch(<String, List<int>?>{
        for (final String id in url.queryParameters['ids']!.split(','))
          id: leftOut.contains(id) ? null : _still(id),
      }),
    );
  }
}

/// What the hook answers for one miss, heard as the cache manager hears it.
class _Heard {
  FileInfo? resolved;
  bool passedOn = false;

  // The package makes these handlers itself; a test that stands in for the
  // cache manager has to.
  // ignore: invalid_use_of_internal_member
  late final CacheMissHandler handler = CacheMissHandler.create(
    (CacheMissData _) => passedOn = true,
    (FileInfo info) => resolved = info,
  );
}

String _url(String id) =>
    'https://media.example/media/emojis/$id.webp?quality=lossless&size=48';

void main() {
  test('which images a batch can fetch', () {
    expect(forkBatchableEmojiId(Uri.parse(_url('123'))), '123');
    expect(
      forkBatchableEmojiId(
        Uri.parse(
          'https://media.example/media/emojis/123.webp?animated=true&size=48',
        ),
      ),
      '123',
    );
    for (final String url in <String>[
      'https://media.example/media/emojis/123.webp?animated=false&size=48',
      'https://media.example/media/emojis/123.webp',
      'https://media.example/media/emojis/abc.webp?size=48',
      'https://media.example/media/avatars/1/abc.webp?size=48',
      'https://media.example/media/emojis/fork_batch?ids=1&size=48',
    ]) {
      expect(forkBatchableEmojiId(Uri.parse(url)), isNull, reason: url);
    }
  });

  test('an answer is read entry by entry; anything else is not an answer', () {
    final Uint8List body = _batch(<String, List<int>?>{
      '1553996962712256513': <int>[1, 2, 3],
      '7': null,
      '8': <int>[9],
    });
    expect(parseForkEmojiBatch(body), <String, List<int>>{
      '1553996962712256513': <int>[1, 2, 3],
      '8': <int>[9],
    });
    expect(parseForkEmojiBatch(Uint8List.sublistView(body, 0, 20)), isNull);
    expect(
      parseForkEmojiBatch(Uint8List.fromList(<int>[...body, 0])),
      isNull,
      reason: 'bytes after the last entry',
    );
    expect(
      parseForkEmojiBatch(Uint8List.fromList('Not Found'.codeUnits)),
      isNull,
    );
  });

  group('through the cache manager', () {
    late Directory folder;
    late _Proxy proxy;
    late BaseCacheManager manager;

    ForkEmojiStillBatcher batcher() =>
        (manager as ForkPooledImageCacheManager).stills!;

    ForkEmojiStillAhead ahead(String id) =>
        (url: _url(id), key: 'emoji_${id}_s_48');

    Future<FileInfo> load(String id) async =>
        await manager
                .getFileStream(_url(id), key: 'emoji_${id}_s_48')
                .firstWhere((FileResponse response) => response is FileInfo)
            as FileInfo;

    setUp(() async {
      folder = await Directory.systemTemp.createTemp('fork_emoji_batch_test');
      proxy = _Proxy();
      manager = createForkImageCacheManager(
        stalePeriod: const Duration(days: 1),
        maxNrOfCacheObjects: 100,
        httpClientFactory: () => proxy,
        cacheDirectoryProvider: () async => folder,
      );
    });

    tearDown(() async {
      await manager.dispose();
      await folder.delete(recursive: true);
    });

    test('the missing stills of one moment are one request, and each is '
        'filed under its own key', () async {
      final List<FileInfo> loaded = await Future.wait(<Future<FileInfo>>[
        load('11'),
        load('22'),
        load('33'),
      ]);

      expect(proxy.requests, hasLength(1), reason: 'one request, not three');
      final Uri batch = proxy.batches.single;
      expect(batch.path, '/media/emojis/$kForkEmojiBatchSegment');
      expect(batch.queryParameters, <String, String>{
        'quality': 'lossless',
        'size': '48',
        'ids': '11,22,33',
      });
      expect(await loaded[0].file.readAsBytes(), _still('11'));
      expect(await loaded[2].file.readAsBytes(), _still('33'));
      expect(loaded[1].file.path, contains('/$kForkKeptImagesFolder/'));

      // They are in the cache as if each had been fetched on its own.
      expect(await manager.getFileFromCache('emoji_22_s_48'), isNotNull);
      expect((await load('22')).source, FileSource.Cache);
      expect(proxy.requests, hasLength(1));
    });

    test('two callers missing the same still share one entry', () async {
      final List<FileInfo> loaded = await Future.wait(<Future<FileInfo>>[
        load('11'),
        load('11'),
        load('22'),
      ]);
      expect(proxy.batches.single.queryParameters['ids'], '11,22');
      expect(proxy.requests, hasLength(1));
      expect(await loaded[0].file.readAsBytes(), _still('11'));
      expect(await loaded[1].file.readAsBytes(), _still('11'));
    });

    test('a still the answer leaves out is asked for on its own', () async {
      proxy.leftOut.add('22');
      final List<FileInfo> loaded = await Future.wait(<Future<FileInfo>>[
        load('11'),
        load('22'),
        load('33'),
      ]);
      expect(proxy.batches, hasLength(1));
      expect(proxy.singles, <String>['22.webp']);
      expect(await loaded[1].file.readAsBytes(), _still('22'));
    });

    test('a server without the route is asked for it once; stills then come '
        'one by one, as before', () async {
      proxy.hasBatchRoute = false;
      await Future.wait(<Future<FileInfo>>[load('11'), load('22')]);
      expect(proxy.batches, hasLength(1));
      expect(proxy.singles, unorderedEquals(<String>['11.webp', '22.webp']));

      await Future.wait(<Future<FileInfo>>[load('33'), load('44')]);
      expect(proxy.batches, hasLength(1), reason: 'not asked again');
      expect(proxy.singles, hasLength(4));
      expect(proxy.requests, hasLength(5));
    });

    // tyne-chat/tyne#1097.
    group('animated renditions', () {
      String animatedUrl(String id) =>
          'https://media.example/media/emojis/$id.webp?animated=true&quality=lossless&size=48';

      Future<FileInfo> loadAnimated(String id) async =>
          await manager
                  .getFileStream(animatedUrl(id), key: 'emoji_${id}_a2_48')
                  .firstWhere((FileResponse response) => response is FileInfo)
              as FileInfo;

      test('a screen of them is a few requests of their own, apart from the '
          'stills, each filed under its own key', () async {
        final List<String> ids = <String>[
          for (int id = 1; id <= 40; id += 1) '$id',
        ];
        final List<FileInfo> loaded = await Future.wait(<Future<FileInfo>>[
          ...ids.map(loadAnimated),
          load('7'),
        ]);

        final List<Uri> animated = <Uri>[
          for (final Uri url in proxy.batches)
            if (url.queryParameters['animated'] == 'true') url,
        ];
        expect(proxy.requests, hasLength(3), reason: '24 + 16, and the still');
        expect(
          animated.map(
            (Uri url) => url.queryParameters['ids']!.split(',').length,
          ),
          unorderedEquals(<int>[kForkEmojiAnimatedBatchMaxIds, 16]),
        );
        expect(proxy.singles, isEmpty);
        expect(await loaded[4].file.readAsBytes(), _still('5'));
        expect(await manager.getFileFromCache('emoji_5_a2_48'), isNotNull);
        expect(await manager.getFileFromCache('emoji_7_s_48'), isNotNull);
        expect((await loadAnimated('5')).source, FileSource.Cache);
        expect(proxy.requests, hasLength(3));
      });

      test('a server whose route is for stills only is asked for them once; '
          'they then come one by one, and stills still in one', () async {
        proxy.hasAnimated = false;
        await Future.wait(<Future<FileInfo>>[
          loadAnimated('11'),
          loadAnimated('22'),
        ]);
        expect(proxy.batches, hasLength(1));
        expect(proxy.singles, unorderedEquals(<String>['11.webp', '22.webp']));

        await Future.wait(<Future<FileInfo>>[
          loadAnimated('33'),
          load('44'),
          load('55'),
        ]);
        expect(proxy.batches, hasLength(2), reason: 'only the stills');
        expect(proxy.batches.last.queryParameters['ids'], '44,55');
        expect(proxy.singles, hasLength(3));
      });
    });

    test('other images go on their own', () async {
      final FileInfo avatar =
          await manager
                  .getFileStream(
                    'https://media.example/media/avatars/1/777.webp?size=48',
                    key: 'avatar_1_48',
                  )
                  .firstWhere((FileResponse response) => response is FileInfo)
              as FileInfo;
      expect(avatar.source, FileSource.Online);
      expect(proxy.batches, isEmpty);
      expect(proxy.requests, hasLength(1));
    });

    test('stills fetched ahead are one request, sent as one nobody waits '
        'for, and are then in the cache', () async {
      expect(
        await batcher().fetchAhead(<ForkEmojiStillAhead>[
          ahead('11'),
          ahead('22'),
          // Not an image a batch can fetch.
          (
            url: 'https://media.example/media/avatars/1/33.webp?size=48',
            key: 'avatar_1_48',
          ),
        ]),
        ForkEmojiAheadOutcome.answered,
      );
      expect(proxy.requests, hasLength(1));
      expect(proxy.ahead.single.queryParameters['ids'], '11,22');

      final FileInfo loaded = await load('22');
      expect(loaded.source, FileSource.Cache);
      expect(await loaded.file.readAsBytes(), _still('22'));
      expect(loaded.file.path, contains('/$kForkKeptImagesFolder/'));
      expect(proxy.requests, hasLength(1));
    });

    test('a still an answer leaves out is not asked for on its own when it '
        'was fetched ahead', () async {
      proxy.leftOut.add('22');
      expect(
        await batcher().fetchAhead(<ForkEmojiStillAhead>[
          ahead('11'),
          ahead('22'),
        ]),
        ForkEmojiAheadOutcome.answered,
      );
      expect(proxy.requests, hasLength(1));
      expect(await manager.getFileFromCache('emoji_11_s_48'), isNotNull);
      expect(await manager.getFileFromCache('emoji_22_s_48'), isNull);
    });

    test('a caller who misses a still that is being fetched ahead waits for '
        'it and asks for nothing', () async {
      proxy.gate = Completer<void>();
      final Future<ForkEmojiAheadOutcome> fetched = batcher().fetchAhead(
        <ForkEmojiStillAhead>[ahead('11'), ahead('22')],
      );
      final Future<FileInfo> shown = load('11');
      await waitUntil(() => batcher().sharing == 1, 'the caller to wait');
      expect(proxy.requests, hasLength(1));

      proxy.gate!.complete();
      expect(await (await shown).file.readAsBytes(), _still('11'));
      expect(await fetched, ForkEmojiAheadOutcome.answered);
      expect(proxy.requests, hasLength(1), reason: 'one request for both');
    });

    test('a caller who waited for a still the answer left out asks for it '
        'on its own', () async {
      proxy
        ..leftOut.add('11')
        ..gate = Completer<void>();
      final Future<ForkEmojiAheadOutcome> fetched = batcher().fetchAhead(
        <ForkEmojiStillAhead>[ahead('11'), ahead('22')],
      );
      final Future<FileInfo> shown = load('11');
      await waitUntil(() => batcher().sharing == 1, 'the caller to wait');
      proxy.gate!.complete();

      expect(await (await shown).file.readAsBytes(), _still('11'));
      await fetched;
      expect(proxy.batches, hasLength(1));
      expect(proxy.singles, <String>['11.webp']);
    });

    test('fetching ahead passes over a still a caller already asked '
        'for', () async {
      proxy.gate = Completer<void>();
      final Future<FileInfo> shown = load('11');
      await waitUntil(() => proxy.batches.isNotEmpty, "the caller's request");
      expect(proxy.batches.single.queryParameters['ids'], '11');
      final Future<ForkEmojiAheadOutcome> fetched = batcher().fetchAhead(
        <ForkEmojiStillAhead>[ahead('11'), ahead('22')],
      );
      await waitUntil(() => proxy.ahead.isNotEmpty, 'the request ahead');
      proxy.gate!.complete();
      await shown;
      await fetched;

      expect(proxy.batches, hasLength(2));
      expect(proxy.ahead.single.queryParameters['ids'], '22');
      expect(proxy.singles, isEmpty);
    });

    test("a still filed between the cache's look for it and the request "
        'for it is used, not fetched again', () async {
      // The caller's miss is held until the still has come by another way.
      final ForkEmojiStillBatcher hook = batcher();
      final CacheMissData miss = CacheMissData(
        url: _url('11'),
        key: 'emoji_11_s_48',
      );
      final _Heard heard = _Heard();
      await hook.fetchAhead(<ForkEmojiStillAhead>[ahead('11')]);
      hook.onMiss(miss, heard.handler);
      await waitUntil(() => heard.resolved != null, 'the still');

      expect(await heard.resolved!.file.readAsBytes(), _still('11'));
      expect(heard.passedOn, isFalse);
      expect(proxy.requests, hasLength(1));
    });

    test('fetching ahead from a server without the route is one request, '
        'and none after it', () async {
      proxy.hasBatchRoute = false;
      final List<ForkEmojiStillAhead> stills = <ForkEmojiStillAhead>[
        ahead('11'),
        ahead('22'),
      ];
      expect(await batcher().fetchAhead(stills), ForkEmojiAheadOutcome.noRoute);
      expect(await batcher().fetchAhead(stills), ForkEmojiAheadOutcome.noRoute);
      expect(proxy.requests, hasLength(1));
    });

    test('a request ahead that fails is one request; its stills can be asked '
        'for again', () async {
      proxy.fails = true;
      final List<ForkEmojiStillAhead> stills = <ForkEmojiStillAhead>[
        ahead('11'),
        ahead('22'),
      ];
      expect(await batcher().fetchAhead(stills), ForkEmojiAheadOutcome.failed);
      expect(proxy.requests, hasLength(1));

      proxy.fails = false;
      expect(
        await batcher().fetchAhead(stills),
        ForkEmojiAheadOutcome.answered,
      );
      expect((await load('11')).source, FileSource.Cache);
      expect(proxy.requests, hasLength(2));
    });
  });
}
