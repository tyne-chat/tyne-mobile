// Fork: the emoji picker hands what it lists to the stills' preloader once
// per list (tyne-chat/tyne#1095).

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/media/fluxer_media_url.dart';
import 'package:fluxer_app/core/media/fork_emoji_still_batcher.dart';
import 'package:fluxer_app/core/media/fork_emoji_still_preloader.dart';
import 'package:fluxer_app/features/chat/providers/pickers/emoji_picker_provider.dart';
import 'package:fluxer_app/features/chat/utils/composer/emoji_picker_rendering_policy.dart';
import 'package:fluxer_app/features/chat/utils/composer/fork_emoji_picker_preload.dart';

class _Recorder extends ForkEmojiStillPreloader {
  _Recorder() : super(cache: () => null);

  final List<List<ForkEmojiStillAhead>> handedOver =
      <List<ForkEmojiStillAhead>>[];

  @override
  Future<void> preload(Iterable<ForkEmojiStillAhead> stills) async {
    handedOver.add(stills.toList());
  }
}

GuildEmojiEntry _emoji(String id, {bool animated = false}) =>
    GuildEmojiEntry(id: id, name: 'e$id', animated: animated, guildId: '1');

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
}
