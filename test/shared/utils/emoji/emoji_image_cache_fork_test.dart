// Fork: an animated emoji in the picker keeps its still on screen while the
// animated image loads, also when the animated file is already on disk
// (tyne-chat/tyne#1088).

import 'dart:async';

import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:file/memory.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/utils/emoji/emoji_image_cache.dart';

import '../../../helpers/core_test_provider_overrides.dart';

/// A disk cache that has every file, and takes for ever to hand one over: the
/// state of an emoji whose frames are still being decoded.
class _CachedButSlowCacheManager implements BaseCacheManager {
  final MemoryFileSystem _fs = MemoryFileSystem();
  final List<StreamController<FileResponse>> _streams =
      <StreamController<FileResponse>>[];

  @override
  Stream<FileResponse> getFileStream(
    String url, {
    String? key,
    Map<String, String>? headers,
    bool withProgress = false,
  }) {
    final StreamController<FileResponse> stream =
        StreamController<FileResponse>();
    _streams.add(stream);
    return stream.stream;
  }

  @override
  Future<FileInfo?> getFileFromCache(
    String key, {
    bool ignoreMemCache = false,
  }) async => FileInfo(
    _fs.file('/$key'),
    FileSource.Cache,
    DateTime.now().add(const Duration(days: 1)),
    key,
  );

  Future<void> close() async {
    for (final StreamController<FileResponse> stream in _streams) {
      await stream.close();
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('the still stays while a cached animated emoji loads', (
    WidgetTester tester,
  ) async {
    final BaseCacheManager previous =
        CachedNetworkImageProvider.defaultCacheManager;
    final _CachedButSlowCacheManager manager = _CachedButSlowCacheManager();
    CachedNetworkImageProvider.defaultCacheManager = manager;
    addTearDown(() async {
      CachedNetworkImageProvider.defaultCacheManager = previous;
      PaintingBinding.instance.imageCache
        ..clear()
        ..clearLiveImages();
      await manager.close();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: coreTestProviderOverrides(),
        child: const MaterialApp(
          home: Scaffold(
            body: CachedEmojiImage(
              emojiId: '456',
              animated: true,
              isInView: true,
              requestSize: 48,
              size: 33,
            ),
          ),
        ),
      ),
    );
    // The package asks the disk cache whether the file is there; give the
    // answer time to arrive and the widget a frame to act on it.
    await tester.pump();
    await tester.pump();

    final List<String> urls = tester
        .widgetList<CachedNetworkImage>(find.byType(CachedNetworkImage))
        .map((CachedNetworkImage image) => image.imageUrl)
        .toList();
    expect(
      urls.where((String url) => url.contains('animated=true')),
      hasLength(1),
    );
    expect(
      urls.where((String url) => !url.contains('animated=true')),
      hasLength(1),
      reason: 'the still is the placeholder of the animated image',
    );

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
