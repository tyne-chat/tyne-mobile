// Fork: the emoji picker hands what it lists to the stills' preloader once
// per list (tyne-chat/tyne#1095), and the app does shortly after it starts
// (tyne-chat/tyne#1103).

import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/limits/instance_limit_provider.dart';
import 'package:fluxer_app/core/media/fluxer_media_url.dart';
import 'package:fluxer_app/core/media/fork_emoji_still_batcher.dart';
import 'package:fluxer_app/core/media/fork_emoji_still_preloader.dart';
import 'package:fluxer_app/core/router/route_state_providers.dart';
import 'package:fluxer_app/features/chat/providers/pickers/emoji_picker_provider.dart';
import 'package:fluxer_app/features/chat/providers/pickers/expression_picker_preferences_provider.dart';
import 'package:fluxer_app/features/chat/providers/pickers/expression_usage_provider.dart';
import 'package:fluxer_app/features/chat/utils/composer/emoji_picker_rendering_policy.dart';
import 'package:fluxer_app/features/chat/utils/composer/fork_emoji_picker_preload.dart';
import 'package:fluxer_app/features/chat/utils/composer/fork_emoji_picker_still_memory.dart';
import 'package:fluxer_dart/constants.dart';

class _Recorder extends ForkEmojiStillPreloader {
  _Recorder() : super(cache: () => null);

  final List<List<ForkEmojiStillAhead>> handedOver =
      <List<ForkEmojiStillAhead>>[];

  /// The lists handed over at the start, as cache keys.
  final List<List<String>> atStart = <List<String>>[];

  @override
  Future<void> preload(Iterable<ForkEmojiStillAhead> stills) async {
    handedOver.add(stills.toList());
  }

  @override
  Future<void> preloadOnce(List<ForkEmojiStillAhead> stills) async {
    atStart.add(<String>[
      for (final ForkEmojiStillAhead still in stills) still.key,
    ]);
  }
}

class _Favorites extends FavoriteEmojiKeys {
  @override
  Future<List<String>> build() async => const <String>['custom:2:23'];
}

GuildEmojiEntry _emoji(
  String id, {
  bool animated = false,
  String guildId = '1',
}) =>
    GuildEmojiEntry(id: id, name: 'e$id', animated: animated, guildId: guildId);

String _key(String id) => 'emoji_${id}_s_$kCustomEmojiPickerFetchSize';

void main() {
  test('every emoji of every section is handed over, section by section, as '
      'the still the picker shows', () {
    final _Recorder recorder = _Recorder();
    forkPreloadEmojiPickerStills(Object(), <Object, List<GuildEmojiEntry>>{
      'here': <GuildEmojiEntry>[_emoji('11'), _emoji('22', animated: true)],
      'there': <GuildEmojiEntry>[_emoji('33')],
    }, preloader: recorder);

    final List<ForkEmojiStillAhead> stills = recorder.handedOver.single;
    expect(stills.map((ForkEmojiStillAhead still) => still.key), <String>[
      'emoji_11_s_$kCustomEmojiPickerFetchSize',
      'emoji_22_s_$kCustomEmojiPickerFetchSize',
      'emoji_33_s_$kCustomEmojiPickerFetchSize',
    ]);
    // The url of the still also for an animated emoji, and one a batch can
    // fetch.
    expect(
      stills[1].url,
      FluxerMediaUrl.customEmoji(id: '22', size: kCustomEmojiPickerFetchSize),
    );
    expect(forkBatchableEmojiId(Uri.parse(stills[1].url)), '22');
  });

  test('a rebuild with the same list hands nothing over; a new list, or '
      'another picker, does', () {
    final _Recorder recorder = _Recorder();
    final Object picker = Object();
    final Map<Object, List<GuildEmojiEntry>> sections =
        <Object, List<GuildEmojiEntry>>{
          'here': <GuildEmojiEntry>[_emoji('11')],
        };
    for (int build = 0; build < 5; build += 1) {
      forkPreloadEmojiPickerStills(picker, sections, preloader: recorder);
    }
    expect(recorder.handedOver, hasLength(1));

    forkPreloadEmojiPickerStills(picker, <Object, List<GuildEmojiEntry>>{
      'here': <GuildEmojiEntry>[_emoji('11'), _emoji('44')],
    }, preloader: recorder);
    expect(recorder.handedOver, hasLength(2));

    // The picker opened again: what failed the last time is asked for anew.
    forkPreloadEmojiPickerStills(Object(), sections, preloader: recorder);
    expect(recorder.handedOver, hasLength(3));
  });

  // tyne-chat/tyne#1103.
  group('at the start', () {
    final List<GuildEmojiEntry> all = <GuildEmojiEntry>[
      _emoji('11'),
      _emoji('12'),
      _emoji('21', guildId: '2'),
      _emoji('22', guildId: '2'),
      _emoji('23', guildId: '2'),
      _emoji('31', guildId: '3'),
    ];

    test('favourites go first, then the often used, the community on screen '
        'and the rest, each once', () {
      final List<GuildEmojiEntry> ordered = forkEmojiPreloadOrder(
        all: all,
        favoriteKeys: const <String>['custom:3:31', 'unicode:smile'],
        rankedUsageKeys: const <String>[
          'unicode:smile',
          'custom:2:22',
          'custom:3:31',
          'custom:9:99',
        ],
        activeGuildId: '2',
        everyCommunity: true,
      );
      expect(ordered.map((GuildEmojiEntry emoji) => emoji.id), <String>[
        '31',
        '22',
        '21',
        '23',
        '11',
        '12',
      ]);
    });

    test('where the picker lists the community on screen only, nothing else '
        'is fetched', () {
      List<String> ids(String? activeGuildId) => <String>[
        for (final GuildEmojiEntry emoji in forkEmojiPreloadOrder(
          all: all,
          favoriteKeys: const <String>['custom:3:31'],
          rankedUsageKeys: const <String>['custom:1:12', 'custom:2:22'],
          activeGuildId: activeGuildId,
          everyCommunity: false,
        ))
          emoji.id,
      ];
      expect(ids('2'), <String>['22', '21', '23']);
      expect(ids(null), isEmpty, reason: 'a DM');
    });

    test('nothing behind the emoji list is started while the shell comes '
        'up', () {
      fakeAsync((FakeAsync async) {
        int started = 0;
        final ProviderContainer container = ProviderContainer(
          overrides: [
            allGuildEmojisForPickerProvider.overrideWith((_) {
              started += 1;
              return const Stream<List<GuildEmojiEntry>>.empty();
            }),
            contextualGuildIdProvider.overrideWith((_) => null),
            favoriteEmojiKeysProvider.overrideWith(_Favorites.new),
            rankedEmojiUsageKeysProvider(
              EmojiUsageHistory.general,
            ).overrideWithValue(const AsyncData<List<String>>(<String>[])),
            forkEmojiStillPreloaderProvider.overrideWithValue(_Recorder()),
          ],
        )..listen(forkEmojiStartupPreloadProvider, (_, _) {});
        async.elapse(
          kForkEmojiStartupPreloadDelay - const Duration(milliseconds: 1),
        );
        expect(started, 0);
        async.elapse(const Duration(milliseconds: 1));
        expect(started, 1);

        // A shell that goes away first leaves nothing behind.
        final ProviderContainer shortLived = ProviderContainer(
          overrides: [
            allGuildEmojisForPickerProvider.overrideWith((_) {
              started += 1;
              return const Stream<List<GuildEmojiEntry>>.empty();
            }),
          ],
        )..listen(forkEmojiStartupPreloadProvider, (_, _) {});
        async.elapse(const Duration(seconds: 1));
        shortLived.dispose();
        async.elapse(const Duration(minutes: 1));
        expect(started, 1);
        expect(async.pendingTimers, isEmpty);
        container.dispose();
      });
    });

    test('the list is handed over once, two seconds after it is known, '
        'and again only after it changes', () {
      fakeAsync((FakeAsync async) {
        final _Recorder recorder = _Recorder();
        // tyne-chat/tyne#1104: what is on the device is then held decoded.
        final List<List<String>> heldAtStart = <List<String>>[];
        final StreamController<List<GuildEmojiEntry>> emojis =
            StreamController<List<GuildEmojiEntry>>();
        String? onScreen = '1';
        final ProviderContainer container = ProviderContainer(
          overrides: [
            allGuildEmojisForPickerProvider.overrideWith((_) => emojis.stream),
            contextualGuildIdProvider.overrideWith((_) => onScreen),
            favoriteEmojiKeysProvider.overrideWith(_Favorites.new),
            rankedEmojiUsageKeysProvider(
              EmojiUsageHistory.general,
            ).overrideWithValue(
              const AsyncData<List<String>>(<String>['custom:2:22']),
            ),
            instanceFeatureEnabledProvider(
              LimitKeys.featureGlobalExpressions,
            ).overrideWithValue(true),
            forkEmojiStillPreloaderProvider.overrideWithValue(recorder),
            forkEmojiStillHolderProvider.overrideWithValue(
              (List<ForkEmojiStillAhead> stills) => heldAtStart.add(<String>[
                for (final ForkEmojiStillAhead still in stills) still.key,
              ]),
            ),
          ],
        );
        addTearDown(container.dispose);
        container.listen(forkEmojiStartupPreloadProvider, (_, _) {});

        // Nothing is known yet: nothing is handed over.
        async.elapse(const Duration(seconds: 10));
        expect(recorder.atStart, isEmpty);
        expect(recorder.handedOver, isEmpty);

        // The list arrives in two parts, a second apart.
        emojis.add(all.sublist(0, 2));
        async.elapse(const Duration(seconds: 1));
        emojis.add(all);
        async.elapse(
          kForkEmojiStartupPreloadDelay - const Duration(milliseconds: 1),
        );
        expect(recorder.atStart, isEmpty, reason: 'the app starts first');
        async.elapse(const Duration(milliseconds: 1));
        expect(recorder.atStart, <List<String>>[
          <String>['23', '22', '11', '12', '21', '31'].map(_key).toList(),
        ]);
        expect(recorder.handedOver, isEmpty, reason: 'only through the note');
        expect(heldAtStart, recorder.atStart, reason: 'held, in that order');

        // Time alone hands nothing over again.
        async.elapse(const Duration(minutes: 10));
        expect(recorder.atStart, hasLength(1));

        // Another community comes on screen: the list goes again, in its
        // order (the preloader's note keeps that from costing anything).
        onScreen = '3';
        container.invalidate(contextualGuildIdProvider);
        async.elapse(kForkEmojiStartupPreloadDelay);
        expect(recorder.atStart, hasLength(2));
        expect(
          recorder.atStart.last.take(3),
          <String>['23', '22', '31'].map(_key),
        );

        // A new emoji: handed over once more.
        emojis.add(<GuildEmojiEntry>[...all, _emoji('13')]);
        async.elapse(kForkEmojiStartupPreloadDelay);
        expect(recorder.atStart, hasLength(3));
        expect(recorder.atStart.last, contains(_key('13')));
        expect(heldAtStart, recorder.atStart);
        unawaited(emojis.close());
      });
    });
  });
}
