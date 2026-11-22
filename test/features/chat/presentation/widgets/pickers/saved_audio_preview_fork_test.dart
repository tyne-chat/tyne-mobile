// Fork: what a saved audio file's tile asks for and shows (tyne-chat/tyne#879). The tile itself is
// tested in `audio_thumbnail_fork_test.dart`.

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/pickers/saved_audio_preview_fork.dart';

const String _url =
    'https://media.example/attachments/7/8/Chime.wav?ex=1&is=2&hm=abc';

void main() {
  tearDown(forkForgetMissingSavedAudioCovers);

  test(
    'asks for the cover from the saved file, resized, keeping its signature',
    () {
      final Uri cover = Uri.parse(forkSavedAudioCoverUrl(_url));
      expect(cover.path, '/attachments/7/8/Chime.wav');
      expect(cover.queryParameters['cover'], '1');
      expect(cover.queryParameters['format'], 'webp');
      expect(cover.queryParameters['hm'], 'abc');
      expect(forkSavedAudioCoverUrl(''), isEmpty);
    },
  );

  test('shows the format from the file name, or else the content type', () {
    expect(forkAudioFormatLabel('Chime.wav', 'audio/wav'), 'WAV');
    expect(forkAudioFormatLabel('recording', 'audio/wav'), 'WAV');
  });

  test('remembers a missing cover for the file, whatever its signature', () {
    expect(forkSavedAudioCoverMissing(_url), isFalse);
    forkMarkSavedAudioCoverMissing(_url);
    expect(
      forkSavedAudioCoverMissing(_url.replaceFirst('hm=abc', 'hm=def')),
      isTrue,
    );
  });
}
