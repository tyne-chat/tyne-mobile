// Fork: the stills of the emoji the picker lists are held decoded and painted
// as they are, so a cell has its image in the frame it is built, also while
// the list scrolls fast (tyne-chat/tyne#1104).

import 'dart:async';
import 'dart:io' as io;

import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:file/local.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/media/fork_emoji_still_batcher.dart';
import 'package:fluxer_app/features/chat/providers/pickers/emoji_picker_provider.dart';
import 'package:fluxer_app/features/chat/utils/composer/emoji_picker_precache.dart';
import 'package:fluxer_app/features/chat/utils/composer/fork_emoji_picker_preload.dart';
import 'package:fluxer_app/features/chat/utils/composer/fork_emoji_picker_still_memory.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/utils/emoji/emoji_image_cache.dart';
import 'package:fluxer_app/shared/utils/emoji/fork_emoji_still_memory.dart';

import '../../../fork_support/wait_until.dart';
import '../../../helpers/core_test_provider_overrides.dart';

/// A PNG of four by four red pixels.
const List<int> _kPng = <int>[
  0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 0x00, 0x00, 0x00, 0x0d, //
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x04, 0x00, 0x00, 0x00, 0x04, //
  0x08, 0x06, 0x00, 0x00, 0x00, 0xa9, 0xf1, 0x9e, 0x7e, 0x00, 0x00, 0x00, //
  0x12, 0x49, 0x44, 0x41, 0x54, 0x78, 0xda, 0x63, 0x38, 0x61, 0x63, 0xf3, //
  0x1f, 0x19, 0x33, 0x90, 0x2e, 0x00, 0x00, 0xc1, 0x38, 0x23, 0xf1, 0x82, //
  0xe9, 0xa2, 0xe1, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4e, 0x44, 0xae, //
  0x42, 0x60, 0x82, //
];

/// A disk cache that has every still but those in [missing], each the same
/// real file, that counts what is looked up and never downloads.
class _DiskCache implements BaseCacheManager {
  _DiskCache(this._path);

  final String _path;
  final Set<String> missing = <String>{};
  final List<String> lookedUp = <String>[];
  final List<String> streamed = <String>[];

  @override
  Future<FileInfo?> getFileFromCache(
    String key, {
    bool ignoreMemCache = false,
  }) async {
    lookedUp.add(key);
    if (missing.contains(key)) {
      return null;
    }
    return FileInfo(
      const LocalFileSystem().file(_path),
      FileSource.Cache,
      DateTime.now().add(const Duration(days: 1)),
      key,
    );
  }

  // What upstream's image widget asks; it gets no answer in these tests.
  @override
  Stream<FileResponse> getFileStream(
    String url, {
    String? key,
    Map<String, String>? headers,
    bool withProgress = false,
  }) {
    streamed.add(key ?? url);
    return const Stream<FileResponse>.empty();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

GuildEmojiEntry _emoji(String id) =>
    GuildEmojiEntry(id: id, name: 'e$id', animated: false, guildId: '1');

String _key(String id) => 'emoji_${id}_s_48';

/// Cells of the picker's grid on a phone, in a list that can be scrolled.
Widget _cells(List<String> ids) => ProviderScope(
  overrides: coreTestProviderOverrides(),
  child: MaterialApp(
    home: Scaffold(
      body: Wrap(
        children: <Widget>[
          for (final String id in ids)
            CachedEmojiImage(
              key: ValueKey<String>(id),
              emojiId: id,
              animated: false,
              requestSize: 48,
              size: 33,
            ),
        ],
      ),
    ),
  ),
);

/// The picker's side: hands [sections] over from a `build`, as the picker
/// does.
Widget _picker(Object picker, Map<Object, List<GuildEmojiEntry>> sections) =>
    MaterialApp(
      home: Builder(
        builder: (BuildContext context) {
          forkHoldEmojiPickerStills(picker, sections);
          return const SizedBox.shrink();
        },
      ),
    );

/// The cells on screen that have their image, by emoji id.
List<String> _painted(WidgetTester tester) => <String>[
  for (final Element cell in find.byType(CachedEmojiImage).evaluate())
    if (tester
        .widgetList<RawImage>(
          find.descendant(
            of: find.byWidget(cell.widget),
            matching: find.byType(RawImage),
          ),
        )
        .any((RawImage image) => image.image != null))
      (cell.widget as CachedEmojiImage).emojiId,
];

void main() {
  late io.Directory folder;
  late _DiskCache cache;
  late BaseCacheManager previous;
  // The app's own memory: the cells ask it.
  final ForkEmojiStillMemory memory = forkEmojiStillMemory;

  setUpAll(() {
    folder = io.Directory.systemTemp.createTempSync('fork_still_memory_test');
    io.File('${folder.path}/still.png').writeAsBytesSync(_kPng);
  });

  tearDownAll(() => folder.deleteSync(recursive: true));

  setUp(() {
    // The app's memory outlives a test: it starts each one on screen.
    TestWidgetsFlutterBinding.instance.handleAppLifecycleStateChanged(
      AppLifecycleState.resumed,
    );
    previous = CachedNetworkImageProvider.defaultCacheManager;
    cache = _DiskCache('${folder.path}/still.png');
    CachedNetworkImageProvider.defaultCacheManager = cache;
    PaintingBinding.instance.imageCache
      ..clear()
      ..clearLiveImages();
  });

  tearDown(() {
    memory.drop();
    CachedNetworkImageProvider.defaultCacheManager = previous;
    PaintingBinding.instance.imageCache
      ..clear()
      ..clearLiveImages();
  });

  /// Hands [ids] over as a picker does and waits until the reading has ended.
  Future<void> handedOver(WidgetTester tester, List<String> ids) async {
    final Map<Object, List<GuildEmojiEntry>> sections =
        <Object, List<GuildEmojiEntry>>{'here': ids.map(_emoji).toList()};
    await tester.pumpWidget(_picker(Object(), sections));
    // Reading the files takes real time, decoding them the test's frames.
    await pumpUntil(
      tester,
      () => memory.settled && cache.lookedUp.toSet().containsAll(ids.map(_key)),
      'the stills to be read',
    );
  }

  testWidgets("a still that is not held goes through upstream's image "
      'loading and is missing from the frame its cell is built in', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_cells(<String>['11', '12']));
    expect(_painted(tester), isEmpty);
    expect(find.byType(CachedNetworkImage), findsNWidgets(2));
    expect(cache.streamed, <String>[_key('11'), _key('12')]);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a still that is held is painted in the frame its cell is '
      'built in, without any image loading', (WidgetTester tester) async {
    await handedOver(tester, <String>['11', '12', '13']);
    expect(memory.held, 3);
    expect(cache.lookedUp, <String>[_key('11'), _key('12'), _key('13')]);

    await tester.pumpWidget(_cells(<String>['11', '12', '13']));
    expect(_painted(tester), <String>['11', '12', '13']);
    expect(find.byType(CachedNetworkImage), findsNothing);
    expect(cache.streamed, isEmpty, reason: 'nothing for Flutter to put off');
    final RawImage painted = tester.widget<RawImage>(
      find.byType(RawImage).first,
    );
    expect(
      (painted.width, painted.height, painted.fit),
      (33, 33, BoxFit.contain),
    );
    expect(painted.filterQuality, FilterQuality.low);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('held stills do not depend on the image cache: with room for '
      'none they are painted all the same', (WidgetTester tester) async {
    final int room = PaintingBinding.instance.imageCache.maximumSize;
    PaintingBinding.instance.imageCache.maximumSize = 0;
    addTearDown(() => PaintingBinding.instance.imageCache.maximumSize = room);
    await handedOver(tester, <String>['21', '22', '23', '24']);

    await tester.pumpWidget(_cells(<String>['21', '22', '23', '24']));
    expect(_painted(tester), <String>['21', '22', '23', '24']);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a still the disk cache does not have is not held, and its '
      'cell loads it as before', (WidgetTester tester) async {
    cache.missing.add(_key('32'));
    await handedOver(tester, <String>['31', '32', '33']);
    expect(memory.held, 2);

    await tester.pumpWidget(_cells(<String>['31', '32', '33']));
    expect(_painted(tester), <String>['31', '33']);
    expect(cache.streamed, <String>[_key('32')]);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a rebuild with the same list reads nothing, and a picker '
      'opened later reads only what is new', (WidgetTester tester) async {
    final Object picker = Object();
    final Map<Object, List<GuildEmojiEntry>> sections =
        <Object, List<GuildEmojiEntry>>{
          'here': <GuildEmojiEntry>[_emoji('41'), _emoji('42')],
        };
    await tester.pumpWidget(_picker(picker, sections));
    await pumpUntil(tester, () => memory.held == 2, 'the stills to be held');
    for (int build = 0; build < 3; build += 1) {
      await tester.pumpWidget(_picker(picker, sections));
    }
    expect(cache.lookedUp, hasLength(2));

    await handedOver(tester, <String>['41', '42', '43']);
    expect(cache.lookedUp, <String>[_key('41'), _key('42'), _key('43')]);
    expect(memory.held, 3);
  });

  testWidgets('a still the list no longer has is let go of', (
    WidgetTester tester,
  ) async {
    await handedOver(tester, <String>['51', '52', '53']);
    await handedOver(tester, <String>['51', '53']);
    expect(memory.held, 2);
    expect(memory.imageOf(_key('52')), isNull);
    expect(memory.imageOf(_key('51')), isNotNull);
  });

  testWidgets('when memory is short while the app is on screen every still '
      'is let go of, cells on screen come to no harm, and a picker opened '
      'later has them read again from their files', (
    WidgetTester tester,
  ) async {
    await handedOver(tester, <String>['61', '62']);
    await tester.pumpWidget(_cells(<String>['61', '62']));
    expect(_painted(tester), <String>['61', '62']);

    tester.binding.handleMemoryPressure();
    expect(memory.held, 0);
    // A frame with the cells that painted them still in the tree.
    await tester.pump();
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());

    cache.lookedUp.clear();
    final Map<Object, List<GuildEmojiEntry>> sections =
        <Object, List<GuildEmojiEntry>>{
          'here': <GuildEmojiEntry>[_emoji('61'), _emoji('62')],
        };
    await tester.pumpWidget(_picker(Object(), sections));
    await pumpUntil(tester, () => memory.held == 2, 'the stills to be held');
    expect(
      cache.lookedUp,
      isEmpty,
      reason: 'the cache is asked where a file is once per run',
    );
  });

  testWidgets('leaving the screen, which Android reports as memory being '
      'short, lets go of nothing for half a minute', (
    WidgetTester tester,
  ) async {
    await handedOver(tester, <String>['71', '72']);
    cache.lookedUp.clear();

    // As Android does it: inactive, the word about memory, hidden, paused.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleMemoryPressure();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    expect(memory.held, 2);
    await tester.pump(
      kForkEmojiStillMemoryBackgroundHold - const Duration(seconds: 1),
    );
    expect(memory.held, 2);

    // Back within that time: nothing was let go of, nothing is read.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(minutes: 5));
    expect(memory.held, 2);
    expect(cache.lookedUp, isEmpty);
  });

  testWidgets('off the screen for half a minute, the stills are let go of, '
      'and read again when the app comes back', (WidgetTester tester) async {
    await handedOver(tester, <String>['73', '74']);
    cache.lookedUp.clear();

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(kForkEmojiStillMemoryBackgroundHold);
    expect(memory.held, 0);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await pumpUntil(tester, () => memory.held == 2, 'the stills to be held');
    expect(cache.lookedUp, isEmpty, reason: 'read from their files');
  });

  testWidgets('a file that is larger than a still is not held', (
    WidgetTester tester,
  ) async {
    // The test's still is four pixels wide.
    final ForkEmojiStillMemory strict = ForkEmojiStillMemory(maxSide: 3)
      ..hold(<ForkEmojiStillAhead>[forkEmojiPickerStill(_emoji('75'))]);
    await pumpUntil(
      tester,
      () => strict.settled && cache.lookedUp.contains(_key('75')),
      'the file to be read',
    );
    expect(strict.held, 0);
    strict.drop();
  });

  testWidgets("upstream's prefetch decodes no still that is held", (
    WidgetTester tester,
  ) async {
    await handedOver(tester, <String>['76']);
    late BuildContext context;
    await tester.pumpWidget(
      Builder(
        builder: (BuildContext built) {
          context = built;
          return const SizedBox.shrink();
        },
      ),
    );
    // The still that is not held never arrives from this test's cache, so
    // the prefetch is not waited for.
    unawaited(
      prefetchEmojiPickerCustomEmojis(
        context: context,
        emojis: <GuildEmojiEntry>[_emoji('76'), _emoji('77')],
        prefetchAnimated: false,
        concurrency: 1,
      ),
    );
    await tester.pump();
    expect(cache.streamed, <String>[_key('77')]);
  });

  testWidgets('no more stills are held than the limit, from the top of the '
      'list, a few at a time', (WidgetTester tester) async {
    memory.hold(
      <ForkEmojiStillAhead>[
        for (final String id in <String>['81', '82', '83', '84', '85'])
          forkEmojiPickerStill(_emoji(id)),
      ],
      most: 3,
      atOnce: 2,
    );
    await pumpUntil(tester, () => memory.settled, 'the reading to end');
    expect(memory.held, 3);
    expect(cache.lookedUp, <String>[_key('81'), _key('82'), _key('83')]);
    memory.drop();
    expect(memory.held, 0);
  });
}
