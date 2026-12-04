// Fork: the emoji picker hands the emoji it lists to the stills' preloader
// (tyne-chat/tyne#1095; `fork_emoji_still_preloader.dart` says what is
// requested and when).

import 'dart:async';

import 'package:fluxer_app/core/media/fluxer_media_url.dart';
import 'package:fluxer_app/core/media/fork_emoji_still_batcher.dart';
import 'package:fluxer_app/core/media/fork_emoji_still_preloader.dart';
import 'package:fluxer_app/features/chat/providers/pickers/emoji_picker_provider.dart';
import 'package:fluxer_app/features/chat/utils/composer/emoji_picker_rendering_policy.dart';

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
