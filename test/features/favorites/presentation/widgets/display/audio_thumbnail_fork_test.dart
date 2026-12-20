// Fork: an audio favourite shows its cover, or its waveform, loading each at most once per file
// (tyne-chat/tyne#1279; the network rules in the server's AGENTS.md).

import 'dart:convert';
import 'dart:typed_data';

import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:file/file.dart';
import 'package:file/memory.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/pickers/saved_audio_preview_fork.dart';
import 'package:fluxer_app/features/chat/utils/attachments/attachment_linked_waveform_fork.dart';
import 'package:fluxer_app/features/favorites/domain/favorite_item.dart';
import 'package:fluxer_app/features/favorites/presentation/widgets/display/audio_thumbnail_fork.dart';
import 'package:fluxer_app/features/favorites/presentation/widgets/picker/tab.dart';
import 'package:fluxer_app/material_ui.dart';

import '../../../../../fork_support/wait_until.dart';
import '../../../support/favorite_fixtures.dart';
import '../../../support/picker_harness.dart';

const String _url =
    'https://media.example/attachments/7/8/Chime.flac?ex=1&is=2&hm=abc';

class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter(this.answer);

  final ResponseBody Function() answer;
  final List<Uri> requested = <Uri>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requested.add(options.uri);
    return answer();
  }

  @override
  void close({bool force = false}) {}
}

final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

/// The image cache's downloads: the cover as a PNG, a 403 for a link [forbidden] picks (an expired
/// one), or a 404 when [found] is false.
class _CoverCacheManager implements BaseCacheManager {
  _CoverCacheManager({required this.found, this.forbidden});

  final bool found;
  final bool Function(String url)? forbidden;
  final MemoryFileSystem _fs = MemoryFileSystem();
  final List<String> requests = <String>[];

  @override
  Stream<FileResponse> getFileStream(
    String url, {
    String? key,
    Map<String, String>? headers,
    bool withProgress = false,
  }) async* {
    requests.add(url);
    if (forbidden?.call(url) ?? false) {
      throw HttpExceptionWithStatus(403, 'Forbidden', uri: Uri.parse(url));
    }
    if (!found) {
      throw HttpExceptionWithStatus(404, 'Not Found', uri: Uri.parse(url));
    }
    final File file = _fs.file('/cover_${requests.length}')
      ..writeAsBytesSync(_png);
    yield FileInfo(
      file,
      FileSource.Online,
      DateTime.now().add(const Duration(days: 1)),
      url,
    );
  }

  @override
  Future<FileInfo?> getFileFromCache(
    String key, {
    bool ignoreMemCache = false,
  }) async => null;

  @override
  Future<void> removeFile(String key) async {}

  @override
  Future<void> emptyCache() async {}

  @override
  Future<void> dispose() async {}

  @override
  Future<File> putFile(
    String url,
    List<int> fileBytes, {
    String? key,
    String? eTag,
    Duration maxAge = const Duration(days: 30),
    String fileExtension = 'file',
  }) => throw UnimplementedError();
}

/// Has the image cache download covers through [manager] for the rest of the test.
void _useCoverCacheManager(_CoverCacheManager manager) {
  final BaseCacheManager previous =
      CachedNetworkImageProvider.defaultCacheManager;
  CachedNetworkImageProvider.defaultCacheManager = manager;
  PaintingBinding.instance.imageCache.clear();
  addTearDown(() {
    CachedNetworkImageProvider.defaultCacheManager = previous;
    PaintingBinding.instance.imageCache.clear();
  });
}

bool _coverPainted(WidgetTester tester) => tester
    .widgetList<RawImage>(find.byType(RawImage))
    .any((RawImage image) => image.image != null);

/// Whether the text [label] had to be cut short to fit.
bool _cutShort(WidgetTester tester, String label) =>
    tester.renderObject<RenderParagraph>(find.text(label)).didExceedMaxLines;

FavoriteItem _item({String url = _url, String id = '5', num? duration = 7}) {
  final Map<String, Object?> json = favoriteWireJsonFixture(
    id: id,
    kind: 'audio',
    name: 'Morning chime',
    url: url,
  );
  json['proxy_url'] = null;
  json['width'] = null;
  json['height'] = null;
  json['duration'] = duration;
  json['content_type'] = 'audio/flac';
  return FavoriteItem(favoriteWireFromJson(json));
}

final Map<_RecordingAdapter, ForkLinkedWaveformLoader> _loaders =
    <_RecordingAdapter, ForkLinkedWaveformLoader>{};

ForkLinkedWaveformLoader _loaderFor(_RecordingAdapter adapter) =>
    _loaders.putIfAbsent(
      adapter,
      () => ForkLinkedWaveformLoader(Dio()..httpClientAdapter = adapter),
    );

/// The app around [child], with one waveform loader per adapter, as the app has one for its life.
Widget _app(
  _RecordingAdapter adapter,
  Widget child, {
  Size size = const Size(120, 120),
}) {
  final colorTheme = buildDarkColorTheme();
  return ProviderScope(
    overrides: [
      forkLinkedWaveformLoaderProvider.overrideWithValue(_loaderFor(adapter)),
    ],
    child: MaterialApp(
      theme: buildFluxerTheme(
        colorTheme: colorTheme,
        textTheme: FluxerTextTheme.fromColors(colorTheme),
        layoutTheme: FluxerLayoutTheme.scaled(),
      ),
      home: Scaffold(
        body: Center(
          child: SizedBox(width: size.width, height: size.height, child: child),
        ),
      ),
    ),
  );
}

Widget _tile(FavoriteItem item, {Size box = const Size(120, 120)}) =>
    ForkFavoriteAudioThumbnail(item: item, box: box);

void main() {
  tearDown(forkForgetMissingSavedAudioCovers);
  tearDown(forkForgetForbiddenFavoriteAudioCovers);

  test('fetches the cover at a shared width that covers the tile', () {
    expect(forkFavoriteAudioCoverWidth(120, 1), 160);
    expect(forkFavoriteAudioCoverWidth(120, 2), 320);
    expect(forkFavoriteAudioCoverWidth(120, 3), 640);
    expect(forkFavoriteAudioCoverWidth(400, 3), 640);
    expect(forkFavoriteAudioCoverWidth(double.infinity, 2), 320);
    expect(forkFavoriteAudioCoverWidth(0, 2), 320);
  });

  testWidgets(
    'asks for the cover from the file, keeping its signature, and no waveform',
    (tester) async {
      stubFavoritesImageCache();
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final manager = _CoverCacheManager(found: true);
      _useCoverCacheManager(manager);
      final adapter = _RecordingAdapter(
        () => ResponseBody.fromBytes(<int>[0, 128, 255], 200),
      );
      await tester.pumpWidget(_app(adapter, _tile(_item())));
      await pumpUntil(
        tester,
        () => _coverPainted(tester),
        'the cover to be painted',
      );

      final Uri cover = Uri.parse(
        tester
            .widget<CachedNetworkImage>(find.byType(CachedNetworkImage))
            .imageUrl,
      );
      expect(cover.path, '/attachments/7/8/Chime.flac');
      expect(cover.queryParameters['cover'], '1');
      expect(cover.queryParameters['format'], 'webp');
      expect(cover.queryParameters['width'], '160');
      expect(cover.queryParameters['hm'], 'abc');
      expect(adapter.requested, isEmpty);
      expect(find.text('Morning chime'), findsOneWidget);
      expect(find.text('FLAC'), findsOneWidget);
      expect(find.text('0:07'), findsOneWidget);
    },
  );

  testWidgets(
    'without a cover shows the waveform, asking once per file however often it is built',
    (tester) async {
      forkMarkSavedAudioCoverMissing(_url);
      final adapter = _RecordingAdapter(
        () => ResponseBody.fromBytes(<int>[0, 128, 255, 128], 200),
      );
      final Widget tiles = Column(
        children: [
          Expanded(child: _tile(_item())),
          Expanded(
            child: _tile(
              _item(id: '6', url: _url.replaceFirst('hm=abc', 'hm=def')),
            ),
          ),
        ],
      );
      await tester.pumpWidget(_app(adapter, tiles, size: const Size(120, 260)));
      await tester.pumpAndSettle();
      await tester.pumpWidget(_app(adapter, tiles, size: const Size(120, 260)));
      await tester.pumpAndSettle();

      expect(adapter.requested, hasLength(1));
      expect(adapter.requested.single.queryParameters['waveform'], '1');
      expect(find.byType(CachedNetworkImage), findsNothing);
      expect(find.byType(FractionallySizedBox), findsWidgets);
      expect(find.text('Morning chime'), findsNWidgets(2));
      expect(find.text('FLAC'), findsNWidgets(2));
    },
  );

  testWidgets(
    'shows a flat line when the waveform cannot be loaded, without asking again',
    (tester) async {
      forkMarkSavedAudioCoverMissing(_url);
      final adapter = _RecordingAdapter(() => ResponseBody.fromString('', 429));
      final Widget tile = _tile(_item());
      await tester.pumpWidget(_app(adapter, tile));
      await tester.pumpAndSettle();
      await tester.pumpWidget(_app(adapter, tile));
      await tester.pumpAndSettle();

      expect(adapter.requested, hasLength(1));
      expect(find.byType(FractionallySizedBox), findsNothing);
      expect(find.text('Morning chime'), findsOneWidget);
    },
  );

  testWidgets(
    'a cover that turns out to be missing takes its details with it, leaving the card alone',
    (tester) async {
      final manager = _CoverCacheManager(found: false);
      _useCoverCacheManager(manager);
      final adapter = _RecordingAdapter(
        () => ResponseBody.fromBytes(<int>[0, 128, 255, 128], 200),
      );
      await tester.pumpWidget(_app(adapter, _tile(_item())));
      await pumpUntil(
        tester,
        () =>
            forkSavedAudioCoverMissing(_url) &&
            find.byType(FractionallySizedBox).evaluate().isNotEmpty,
        'the missing cover to give way to the waveform',
      );

      // Only the card's own name, length and format: the cover's went with it.
      expect(find.text('Morning chime'), findsOneWidget);
      expect(find.text('FLAC'), findsOneWidget);
      expect(find.text('0:07'), findsOneWidget);
      expect(manager.requests, hasLength(1));
      expect(adapter.requested, hasLength(1));
      expect(adapter.requested.single.queryParameters['waveform'], '1');
    },
  );

  testWidgets(
    'a cover shows its format in full beside the length, and its details once',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final manager = _CoverCacheManager(found: true);
      _useCoverCacheManager(manager);
      final adapter = _RecordingAdapter(() => ResponseBody.fromString('', 500));
      const Size box = Size(140, 140);
      await tester.pumpWidget(
        _app(adapter, _tile(_item(duration: 272), box: box), size: box),
      );
      await pumpUntil(
        tester,
        () => _coverPainted(tester),
        'the cover to be painted',
      );

      expect(find.text('Morning chime'), findsOneWidget);
      expect(find.text('FLAC'), findsOneWidget);
      expect(find.text('4:32'), findsOneWidget);
      expect(_cutShort(tester, 'FLAC'), isFalse);
      expect(_cutShort(tester, '4:32'), isFalse);
      expect(manager.requests, hasLength(1));
      expect(adapter.requested, isEmpty);
    },
  );

  testWidgets('fits a small tile, without a length, with and without a cover', (
    tester,
  ) async {
    stubFavoritesImageCache();
    final adapter = _RecordingAdapter(
      () => ResponseBody.fromBytes(<int>[0, 128, 255], 200),
    );
    const Size small = Size(72, 72);
    await tester.pumpWidget(
      _app(adapter, _tile(_item(duration: null), box: small), size: small),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);

    forkMarkSavedAudioCoverMissing(_url);
    await tester.pumpWidget(
      _app(
        adapter,
        _tile(_item(id: '9', duration: null), box: small),
        size: small,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('0:00'), findsNothing);
  });

  testWidgets('the Favorites picker hands audio tiles to the fork', (
    tester,
  ) async {
    final adapter = _RecordingAdapter(() => ResponseBody.fromString('', 404));
    final Map<String, Object?> json = favoriteWireJsonFixture(
      id: '3',
      kind: 'audio',
      name: 'Morning chime',
      url: _url,
    );
    json['proxy_url'] = null;
    json['content_type'] = 'audio/flac';
    forkMarkSavedAudioCoverMissing(_url);
    await pumpFavoritesPicker(
      tester,
      touch: true,
      items: <FavoriteItemWire>[favoriteWireFromJson(json)],
      child: () => const FavoritesPickerTab(touch: true),
      overrides: [
        forkLinkedWaveformLoaderProvider.overrideWithValue(_loaderFor(adapter)),
      ],
    );
    await tester.pumpAndSettle();

    expect(find.byType(ForkFavoriteAudioThumbnail), findsOneWidget);
    expect(
      tester
          .widget<ForkFavoriteAudioThumbnail>(
            find.byType(ForkFavoriteAudioThumbnail),
          )
          .onForbidden,
      isNotNull,
      reason: "the picker's refresh of expired links reaches the audio tile",
    );
    expect(find.text('Morning chime'), findsWidgets);
    expect(adapter.requested, hasLength(1));
  });

  group('an expired cover link', () {
    const String freshUrl =
        'https://media.example/attachments/7/8/Chime.flac?ex=3&is=4&hm=def';

    testWidgets(
      'asks for fresh links once, without marking the cover missing or asking for the waveform',
      (tester) async {
        final manager = _CoverCacheManager(
          found: true,
          forbidden: (String url) => url.contains('hm=abc'),
        );
        _useCoverCacheManager(manager);
        final adapter = _RecordingAdapter(
          () => ResponseBody.fromBytes(<int>[0, 128, 255, 128], 200),
        );
        int refreshes = 0;
        Widget tile() => ForkFavoriteAudioThumbnail(
          item: _item(),
          box: const Size(120, 120),
          onForbidden: () => refreshes++,
        );

        await tester.pumpWidget(_app(adapter, tile()));
        await pumpUntil(
          tester,
          () => refreshes == 1,
          'the expired link to ask for fresh links',
        );
        await tester.pumpWidget(_app(adapter, tile()));
        await tester.pumpAndSettle();

        expect(refreshes, 1);
        expect(manager.requests, hasLength(1), reason: 'not asked again');
        expect(adapter.requested, isEmpty, reason: 'no waveform');
        expect(forkSavedAudioCoverMissing(_url), isFalse);
        expect(find.text('Morning chime'), findsOneWidget);
      },
    );

    testWidgets('loads the cover from the fresh link', (tester) async {
      final manager = _CoverCacheManager(
        found: true,
        forbidden: (String url) => url.contains('hm=abc'),
      );
      _useCoverCacheManager(manager);
      final adapter = _RecordingAdapter(
        () => ResponseBody.fromBytes(<int>[0, 128, 255, 128], 200),
      );
      int refreshes = 0;
      await tester.pumpWidget(
        _app(
          adapter,
          ForkFavoriteAudioThumbnail(
            item: _item(),
            box: const Size(120, 120),
            onForbidden: () => refreshes++,
          ),
        ),
      );
      await pumpUntil(
        tester,
        () => refreshes == 1,
        'the expired link to ask for fresh links',
      );

      await tester.pumpWidget(
        _app(
          adapter,
          ForkFavoriteAudioThumbnail(
            item: _item(url: freshUrl),
            box: const Size(120, 120),
            onForbidden: () => refreshes++,
          ),
        ),
      );
      await pumpUntil(
        tester,
        () => _coverPainted(tester),
        'the cover from the fresh link',
      );

      expect(manager.requests, hasLength(2));
      expect(manager.requests.last, contains('hm=def'));
      expect(refreshes, 1);
      expect(adapter.requested, isEmpty, reason: 'no waveform');
    });
  });
}
