// Fork: the image cache manager downloads through the client the fork gives
// it, and does not keep an answer the server marked `no-store`
// (tyne-chat/tyne#1090).

import 'dart:io';

import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/media/fork_emoji_still_batcher.dart';
import 'package:fluxer_app/core/media/fork_image_cache_manager.dart';
import 'package:http/http.dart' as http;

import '../../fork_support/wait_until.dart';

class _RecordingClient extends http.BaseClient {
  _RecordingClient({this.cacheControl = 'public, max-age=31536000'});

  final String cacheControl;
  final List<Uri> urls = <Uri>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    // A server without the route for many emoji stills at once
    // (fork_emoji_still_batcher_test.dart covers one that has it).
    if (request.url.pathSegments.last == kForkEmojiBatchSegment) {
      return http.StreamedResponse(const Stream<List<int>>.empty(), 404);
    }
    urls.add(request.url);
    return http.StreamedResponse(
      Stream<List<int>>.value(<int>[7, 8, 9]),
      200,
      headers: <String, String>{
        'content-type': 'image/webp',
        'cache-control': cacheControl,
      },
    );
  }
}

void main() {
  test('a download goes through the given client, once, and is kept', () async {
    final Directory folder = await Directory.systemTemp.createTemp(
      'fork_image_cache_manager_test',
    );
    final _RecordingClient client = _RecordingClient();
    final BaseCacheManager manager = createForkImageCacheManager(
      stalePeriod: const Duration(days: 1),
      maxNrOfCacheObjects: 10,
      httpClientFactory: () => client,
      cacheDirectoryProvider: () async => folder,
    );
    addTearDown(() async {
      await manager.dispose();
      await folder.delete(recursive: true);
    });
    const String url = 'https://media.example/emojis/1.webp?size=48';

    Future<FileInfo> load() async =>
        await manager
                .getFileStream(url, key: 'emoji_1_s_48')
                .firstWhere((FileResponse response) => response is FileInfo)
            as FileInfo;

    final FileInfo first = await load();
    expect(await first.file.readAsBytes(), <int>[7, 8, 9]);
    expect(first.source, FileSource.Online);

    final FileInfo second = await load();
    expect(second.source, FileSource.Cache);
    expect(client.urls, <Uri>[Uri.parse(url)], reason: 'one request');
  });

  test('which answers are not kept', () {
    const Map<String, String> noStore = <String, String>{
      'cache-control': 'no-store',
    };
    const String sized = 'https://media.example/emojis/1.webp?size=48';
    expect(isForkUnkeptAnswer(sized, noStore), isTrue);
    expect(
      isForkUnkeptAnswer(sized, const <String, String>{
        'cache-control': 'private, No-Store',
      }),
      isTrue,
    );
    expect(
      isForkUnkeptAnswer(sized, const <String, String>{
        'cache-control': 'public, max-age=31536000',
      }),
      isFalse,
    );
    expect(isForkUnkeptAnswer(sized, const <String, String>{}), isFalse);
    expect(
      isForkUnkeptAnswer('https://gifs.example/cat.gif', noStore),
      isFalse,
      reason: 'only a request for a size: another host may mark everything',
    );
  });

  // tyne-chat/tyne#768: the media proxy sends the stored original, marked
  // no-store, when it has no room to make a rendition. The app kept it under
  // the 48 px key for 30 days.
  test('an answer marked no-store is shown, not kept, and asked for again '
      'next time', () async {
    final Directory folder = await Directory.systemTemp.createTemp(
      'fork_image_cache_manager_test',
    );
    final _RecordingClient client = _RecordingClient(cacheControl: 'no-store');
    final BaseCacheManager manager = createForkImageCacheManager(
      stalePeriod: const Duration(days: 1),
      maxNrOfCacheObjects: 10,
      httpClientFactory: () => client,
      cacheDirectoryProvider: () async => folder,
      // Longer than the test: the copies stay to be read here.
      unkeptAnswerLifetime: const Duration(hours: 1),
    );
    final List<FileInfo> loaded = <FileInfo>[];
    addTearDown(() async {
      await manager.dispose();
      await folder.delete(recursive: true);
      for (final FileInfo info in loaded) {
        await info.file.delete();
      }
    });
    const String url = 'https://media.example/emojis/2.webp?size=48';

    Future<FileInfo> load() async {
      final FileInfo info =
          await manager
                  .getFileStream(url, key: 'emoji_2_s_48')
                  .firstWhere((FileResponse response) => response is FileInfo)
              as FileInfo;
      loaded.add(info);
      return info;
    }

    final FileInfo first = await load();
    expect(await first.file.readAsBytes(), <int>[7, 8, 9]);
    expect(await manager.getFileFromCache('emoji_2_s_48'), isNull);

    final FileInfo second = await load();
    expect(second.source, FileSource.Online);
    expect(await second.file.readAsBytes(), <int>[7, 8, 9]);
    expect(client.urls, hasLength(2), reason: 'asked for again');
  });

  test('the copy of an answer that is not kept is deleted after its '
      'lifetime', () async {
    final Directory folder = await Directory.systemTemp.createTemp(
      'fork_image_cache_manager_test',
    );
    final BaseCacheManager manager = createForkImageCacheManager(
      stalePeriod: const Duration(days: 1),
      maxNrOfCacheObjects: 10,
      httpClientFactory: () => _RecordingClient(cacheControl: 'no-store'),
      cacheDirectoryProvider: () async => folder,
      unkeptAnswerLifetime: Duration.zero,
    );
    addTearDown(() async {
      await manager.dispose();
      await folder.delete(recursive: true);
    });

    final FileInfo info =
        await manager
                .getFileStream(
                  'https://media.example/emojis/3.webp?size=48',
                  key: 'emoji_3_s_48',
                )
                .firstWhere((FileResponse response) => response is FileInfo)
            as FileInfo;
    expect(info.file.path, contains('/cached_network_image_ce_nocache/'));
    await waitUntil(
      () => !info.file.existsSync(),
      'the copy of the answer that was not kept to be deleted',
    );
  });

  group('pools', () {
    test('small images are emoji, avatars and icons up to 256', () {
      const String media = 'https://media.example';
      for (final String url in <String>[
        '$media/emojis/1.webp?quality=lossless&size=48',
        '$media/emojis/1.webp?animated=true&quality=lossless&size=96',
        '$media/avatars/2/abc.webp?size=128',
        '$media/guilds/3/users/2/avatars/abc.webp?size=64',
        '$media/icons/3/abc.webp?size=256',
        '$media/avatars/0.png',
      ]) {
        expect(isForkKeptImageUrl(url), isTrue, reason: url);
      }
      for (final String url in <String>[
        '$media/avatars/2/abc.webp?size=1024',
        '$media/banners/2/abc.webp?size=480',
        '$media/attachments/4/5/emojis.png',
        '$media/stickers/6.webp?size=160',
        '$media/external/abc/https/example.com/cat.gif',
      ]) {
        expect(isForkKeptImageUrl(url), isFalse, reason: url);
      }
    });

    late Directory folder;
    late _RecordingClient client;

    BaseCacheManager open({int keptImagesMaxObjects = 100}) =>
        createForkImageCacheManager(
          stalePeriod: const Duration(days: 1),
          maxNrOfCacheObjects: 2,
          httpClientFactory: () => client,
          cacheDirectoryProvider: () async => folder,
          keptImagesMaxObjects: keptImagesMaxObjects,
        );

    Future<FileInfo> load(BaseCacheManager manager, String url) async =>
        await manager
                .getFileStream(url, key: url)
                .firstWhere((FileResponse response) => response is FileInfo)
            as FileInfo;

    setUp(() async {
      folder = await Directory.systemTemp.createTemp('fork_image_pools_test');
      client = _RecordingClient();
    });

    tearDown(() async {
      await folder.delete(recursive: true);
    });

    const String emoji = 'https://media.example/emojis/1.webp?size=48';
    const String photo = 'https://media.example/attachments/4/5/photo.jpg';

    test('a small image is kept in a folder of its own; both pools go through '
        'one client and answer for their keys', () async {
      final BaseCacheManager manager = open();
      addTearDown(manager.dispose);

      final FileInfo small = await load(manager, emoji);
      final FileInfo large = await load(manager, photo);
      expect(small.file.path, contains('/$kForkKeptImagesFolder/'));
      expect(large.file.path, isNot(contains('/$kForkKeptImagesFolder/')));
      expect(client.urls, hasLength(2));

      expect(
        (await manager.getFileFromCache(emoji))?.file.path,
        small.file.path,
      );
      expect(
        (await manager.getFileFromCache(photo))?.file.path,
        large.file.path,
      );
      expect((await load(manager, emoji)).source, FileSource.Cache);
      expect(client.urls, hasLength(2), reason: 'no request for a kept image');

      await manager.emptyCache();
      expect(await manager.getFileFromCache(emoji), isNull);
      expect(await manager.getFileFromCache(photo), isNull);
    });

    // tyne-chat/tyne#1092: upstream's one pool held 5,000 files of any kind,
    // and at each start deleted those downloaded longest ago.
    test(
      'attachments do not push small images out, across a restart',
      () async {
        BaseCacheManager manager = open();
        await load(manager, emoji);
        for (int i = 0; i < 5; i += 1) {
          await load(manager, 'https://media.example/attachments/4/5/$i.jpg');
        }
        await manager.dispose();

        // The limit is enforced when the cache is opened.
        manager = open();
        addTearDown(manager.dispose);
        final int before = client.urls.length;
        expect((await load(manager, emoji)).source, FileSource.Cache);
        expect(client.urls, hasLength(before));
      },
    );

    test(
      'a small image downloaded into the other pool is used from there',
      () async {
        // As an app version before the pools left it.
        final BaseCacheManager old = createForkImageCacheManager(
          stalePeriod: const Duration(days: 1),
          maxNrOfCacheObjects: 100,
          httpClientFactory: () => client,
          cacheDirectoryProvider: () async => folder,
        );
        await (old as ForkPooledImageCacheManager).other
            .getFileStream(emoji, key: emoji)
            .firstWhere((FileResponse response) => response is FileInfo);
        await old.dispose();
        expect(client.urls, hasLength(1));

        final BaseCacheManager manager = open();
        addTearDown(manager.dispose);
        final FileInfo found = await load(manager, emoji);
        expect(await found.file.readAsBytes(), <int>[7, 8, 9]);
        expect(found.file.path, isNot(contains('/$kForkKeptImagesFolder/')));
        expect(client.urls, hasLength(1), reason: 'not downloaded again');
      },
    );

    test('with more small images than the pool holds, the one used longest '
        'ago goes, not the one downloaded longest ago', () async {
      BaseCacheManager manager = open(keptImagesMaxObjects: 2);
      String url(int id) => 'https://media.example/emojis/$id.webp?size=48';
      await load(manager, url(1));
      await load(manager, url(2));
      await load(manager, url(3));
      // Use the first again, at a later moment than the others were stored.
      final DateTime stored = DateTime.now();
      await waitUntil(
        () =>
            DateTime.now().difference(stored) > const Duration(milliseconds: 5),
        'the clock to move on',
      );
      await load(manager, url(1));
      await manager.dispose();

      manager = open(keptImagesMaxObjects: 2);
      addTearDown(manager.dispose);
      // Opening starts the clean-up; a first load waits for the cache to open.
      await load(manager, url(3));
      await waitUntil(
        () => !File(_pathOf(folder, 2)).existsSync(),
        'the image used longest ago to be deleted',
      );
      expect(await manager.getFileFromCache(url(1)), isNotNull);
      expect(await manager.getFileFromCache(url(3)), isNotNull);
      expect(await manager.getFileFromCache(url(2)), isNull);
    });
  });
}

/// The file the kept pool stores emoji [id] in, under [folder].
String _pathOf(Directory folder, int id) {
  final String key = 'https://media.example/emojis/$id.webp?size=48';
  final String name = key.hashCode.toUnsigned(32).toRadixString(16);
  return '${folder.path}/$kForkKeptImagesFolder/cached_network_image_ce/$name.webp';
}
