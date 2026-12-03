// Fork: the image cache manager downloads through the client the fork gives
// it, and does not keep an answer the server marked `no-store`
// (tyne-chat/tyne#1090).

import 'dart:io';

import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/media/fork_image_cache_manager.dart';
import 'package:http/http.dart' as http;

import '../../fork_support/wait_until.dart';

class _RecordingClient extends http.BaseClient {
  _RecordingClient({this.cacheControl = 'public, max-age=31536000'});

  final String cacheControl;
  final List<Uri> urls = <Uri>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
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
    expect(info.file.path, endsWith('.nocache'));
    await waitUntil(
      () => !info.file.existsSync(),
      'the copy of the answer that was not kept to be deleted',
    );
  });
}
