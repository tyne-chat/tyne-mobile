// Fork: the image cache asks for the stills of many emoji in one request
// (tyne-chat/tyne#1093).

import 'dart:io';
import 'dart:typed_data';

import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/media/fork_emoji_still_batcher.dart';
import 'package:fluxer_app/core/media/fork_image_cache_manager.dart';
import 'package:http/http.dart' as http;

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
  final Set<String> leftOut = <String>{};
  final List<Uri> requests = <Uri>[];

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
    return answer(
      200,
      _batch(<String, List<int>?>{
        for (final String id in url.queryParameters['ids']!.split(','))
          id: leftOut.contains(id) ? null : _still(id),
      }),
    );
  }
}

String _url(String id) =>
    'https://media.example/media/emojis/$id.webp?quality=lossless&size=48';

void main() {
  test('which images a batch can fetch', () {
    expect(forkBatchableEmojiId(Uri.parse(_url('123'))), '123');
    for (final String url in <String>[
      'https://media.example/media/emojis/123.webp?animated=true&size=48',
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

    test('animated emoji and other images go on their own', () async {
      final FileInfo animated =
          await manager
                  .getFileStream(
                    'https://media.example/media/emojis/11.webp?animated=true&quality=lossless&size=48',
                    key: 'emoji_11_a2_48',
                  )
                  .firstWhere((FileResponse response) => response is FileInfo)
              as FileInfo;
      expect(animated.source, FileSource.Online);
      expect(proxy.batches, isEmpty);
      expect(proxy.requests, hasLength(1));
    });
  });
}
