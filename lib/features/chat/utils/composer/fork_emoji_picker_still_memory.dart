// Fork: the stills of the emoji the picker lists are held decoded, from
// shortly after the app starts, and the picker hands its list over again when
// it opens (tyne-chat/tyne#1104; `fork_emoji_still_memory.dart` says why and
// what it costs).

import 'package:flutter/widgets.dart';
import 'package:fluxer_app/core/bootstrap/image_cache_config.dart';
import 'package:fluxer_app/core/media/fork_emoji_still_batcher.dart';
import 'package:fluxer_app/features/chat/providers/pickers/emoji_picker_provider.dart';
import 'package:fluxer_app/features/chat/utils/composer/fork_emoji_picker_preload.dart';
import 'package:fluxer_app/shared/utils/emoji/fork_emoji_still_memory.dart';
import 'package:riverpod/riverpod.dart' as rp;

// The list each picker last handed over: the picker calls from `build`.
final Expando<Object> _handedOver = Expando<Object>();

int _most() => isFluxerLowMemoryDevice()
    ? kForkEmojiStillMemoryMostLowMemory
    : kForkEmojiStillMemoryMost;

/// Has the stills of every emoji [picker] lists held decoded, from the top of
/// the list. Once per list a picker shows; the reading starts after the
/// frame. What is held already stays, so a picker opened after the start of
/// the app reads nothing, or what was let go of since.
void forkHoldEmojiPickerStills(
  Object picker,
  Map<Object, List<GuildEmojiEntry>> sections, {
  ForkEmojiStillMemory? memory,
  int? most,
}) {
  if (identical(_handedOver[picker], sections)) {
    return;
  }
  _handedOver[picker] = sections;
  final List<ForkEmojiStillAhead> stills = <ForkEmojiStillAhead>[
    for (final List<GuildEmojiEntry> section in sections.values)
      for (final GuildEmojiEntry emoji in section) forkEmojiPickerStill(emoji),
  ];
  WidgetsBinding.instance.addPostFrameCallback((_) {
    (memory ?? forkEmojiStillMemory).hold(
      stills,
      most: most ?? _most(),
      atOnce: kForkEmojiStillMemoryAtOnceOpen,
    );
  });
}

/// Has [stills] held decoded shortly after the app starts.
void forkHoldEmojiStillsAtStart(List<ForkEmojiStillAhead> stills) =>
    forkEmojiStillMemory.hold(stills, most: _most());

/// What the start of the app has the stills held with; a test gives its own.
final rp.Provider<void Function(List<ForkEmojiStillAhead> stills)>
forkEmojiStillHolderProvider =
    rp.Provider<void Function(List<ForkEmojiStillAhead> stills)>(
      (_) => forkHoldEmojiStillsAtStart,
    );
