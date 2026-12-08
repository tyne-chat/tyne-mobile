// Fork: the emoji picker hands the emoji it lists to the stills' preloader
// (tyne-chat/tyne#1095; `fork_emoji_still_preloader.dart` says what is
// requested and when), and so does the app shortly after it starts, on the
// assumption that the picker will be opened (tyne-chat/tyne#1103).
//
// Requests at the start: the preloader's, once per set of emoji: one per 200
// stills the device lacks, two at a time, behind every image somebody waits
// for. Nothing is looked at for the first two seconds of the signed-in shell. A set fetched completely before is not looked for again (the note in
// the image cache), so a later start asks for nothing. A failure is not
// retried until the emoji list or the community on screen changes, the picker
// opens, or the app starts again.

import 'dart:async';

import 'package:fluxer_app/core/limits/instance_limit_provider.dart';
import 'package:fluxer_app/core/media/fluxer_media_url.dart';
import 'package:fluxer_app/core/media/fork_emoji_still_batcher.dart';
import 'package:fluxer_app/core/media/fork_emoji_still_preloader.dart';
import 'package:fluxer_app/core/router/route_state_providers.dart';
import 'package:fluxer_app/features/chat/providers/pickers/emoji_picker_provider.dart';
import 'package:fluxer_app/features/chat/providers/pickers/expression_picker_preferences_provider.dart';
import 'package:fluxer_app/features/chat/providers/pickers/expression_usage_provider.dart';
import 'package:fluxer_app/features/chat/utils/composer/emoji_picker_rendering_policy.dart';
import 'package:fluxer_app/features/chat/utils/composer/fork_emoji_picker_still_memory.dart';
import 'package:fluxer_dart/constants.dart';
import 'package:riverpod/riverpod.dart' as rp;

// The list each picker last handed over: the picker calls from `build`, and a
// rebuild with the same list asks for nothing.
final Expando<Object> _handedOver = Expando<Object>();

/// The still of [emoji] as the picker shows it: the url and cache key of
/// `FluxerCustomEmojiImage` at the picker's size.
ForkEmojiStillAhead forkEmojiPickerStill(GuildEmojiEntry emoji) => (
  url: FluxerMediaUrl.customEmoji(
    id: emoji.id,
    size: kCustomEmojiPickerFetchSize,
  ),
  key: 'emoji_${emoji.id}_s_$kCustomEmojiPickerFetchSize',
);

/// Fetches the stills of every emoji [picker] lists, section by section, that
/// the device lacks. Once per list a picker shows.
void forkPreloadEmojiPickerStills(
  Object picker,
  Map<Object, List<GuildEmojiEntry>> sections, {
  ForkEmojiStillPreloader? preloader,
}) {
  if (identical(_handedOver[picker], sections)) {
    return;
  }
  _handedOver[picker] = sections;
  unawaited(
    (preloader ?? forkEmojiStillPreloader).preload(<ForkEmojiStillAhead>[
      for (final List<GuildEmojiEntry> section in sections.values)
        for (final GuildEmojiEntry emoji in section)
          forkEmojiPickerStill(emoji),
    ]),
  );
}

/// How long after the signed-in shell is up the emoji list is first looked
/// at, and how long after the list is known, or last changed, its stills are
/// fetched: the app's first screens load first, and a list that arrives in
/// parts is handed over once.
const Duration kForkEmojiStartupPreloadDelay = Duration(seconds: 2);

/// The emoji whose stills are fetched at the start, in the order they are
/// fetched: favourites, the often used, the community on screen, the rest.
/// Without [everyCommunity] the picker lists the community on screen only, so
/// nothing else is fetched.
List<GuildEmojiEntry> forkEmojiPreloadOrder({
  required List<GuildEmojiEntry> all,
  required List<String> favoriteKeys,
  required List<String> rankedUsageKeys,
  required String? activeGuildId,
  required bool everyCommunity,
}) {
  final List<GuildEmojiEntry> listed = everyCommunity
      ? all
      : <GuildEmojiEntry>[
          for (final GuildEmojiEntry emoji in all)
            if (emoji.guildId == activeGuildId) emoji,
        ];
  final Map<String, GuildEmojiEntry> byId = <String, GuildEmojiEntry>{
    for (final GuildEmojiEntry emoji in listed) emoji.id: emoji,
  };
  final Set<String> favorites = favoriteKeys.toSet();
  final Map<String, GuildEmojiEntry> ordered = <String, GuildEmojiEntry>{};
  void add(Iterable<GuildEmojiEntry> emojis) {
    for (final GuildEmojiEntry emoji in emojis) {
      ordered[emoji.id] ??= emoji;
    }
  }

  add(listed.where((GuildEmojiEntry e) => favorites.contains(e.favoriteKey)));
  add(
    buildPickerFrecentEmojis(
      rankedUsageKeys: rankedUsageKeys,
      availableCustomEmojisById: byId,
    ).whereType<FrecentCustomEmoji>().map(
      (FrecentCustomEmoji item) => item.emoji,
    ),
  );
  add(listed.where((GuildEmojiEntry e) => e.guildId == activeGuildId));
  add(listed);
  return ordered.values.toList();
}

/// The preloader the start hands the list to; a test gives its own.
final rp.Provider<ForkEmojiStillPreloader> forkEmojiStillPreloaderProvider =
    rp.Provider<ForkEmojiStillPreloader>((_) => forkEmojiStillPreloader);

/// Kept alive by the signed-in shell: [kForkEmojiStartupPreloadDelay] after
/// the shell is up it starts to follow the emoji list, and hands the emoji
/// the picker would list to the preloader that long after the list is known,
/// and again after the list or the community on screen changes.
///
/// It does not listen from the first moment: listening starts the providers
/// behind the list (the database's emoji, the mature-content check with its
/// request), which belong after the app's first screens.
final rp.Provider<void> forkEmojiStartupPreloadProvider = rp.Provider<void>((
  rp.Ref ref,
) {
  Timer? timer;
  void handOver() {
    final List<GuildEmojiEntry> all =
        ref.read(allGuildEmojisForPickerProvider).value ??
        const <GuildEmojiEntry>[];
    if (all.isEmpty) {
      return;
    }
    final List<GuildEmojiEntry> ordered = forkEmojiPreloadOrder(
      all: all,
      favoriteKeys:
          ref.read(favoriteEmojiKeysProvider).value ?? const <String>[],
      rankedUsageKeys:
          ref
              .read(rankedEmojiUsageKeysProvider(EmojiUsageHistory.general))
              .value ??
          const <String>[],
      activeGuildId: ref.read(contextualGuildIdProvider),
      everyCommunity: ref.read(
        instanceFeatureEnabledProvider(LimitKeys.featureGlobalExpressions),
      ),
    );
    final List<ForkEmojiStillAhead> stills = <ForkEmojiStillAhead>[
      for (final GuildEmojiEntry emoji in ordered) forkEmojiPickerStill(emoji),
    ];
    // Once they are on the device they are held decoded, so that the picker
    // opens with them there (tyne-chat/tyne#1104).
    final void Function(List<ForkEmojiStillAhead> stills) hold = ref.read(
      forkEmojiStillHolderProvider,
    );
    unawaited(
      ref
          .read(forkEmojiStillPreloaderProvider)
          .preloadOnce(stills)
          .then((_) => hold(stills)),
    );
  }

  void later() {
    timer?.cancel();
    timer = Timer(kForkEmojiStartupPreloadDelay, handOver);
  }

  timer = Timer(kForkEmojiStartupPreloadDelay, () {
    ref
      ..listen(
        allGuildEmojisForPickerProvider,
        (_, _) => later(),
        fireImmediately: true,
      )
      ..listen(contextualGuildIdProvider, (_, _) => later())
      // Read when the list is handed over; listened to so that they are
      // loaded by then.
      ..listen(favoriteEmojiKeysProvider, (_, _) {})
      ..listen(
        rankedEmojiUsageKeysProvider(EmojiUsageHistory.general),
        (_, _) {},
      );
  });
  ref.onDispose(() => timer?.cancel());
});
