// Fork (tyne-chat/tyne#879, tyne-chat/tyne#1279): what a saved audio file's tile in Favorites
// (`audio_thumbnail_fork.dart`) needs to show its cover art, or else its waveform, instead of
// upstream's music note.
//
// A saved item does not say whether it has a cover, so its tile asks the media proxy for one, from the
// saved file's own URL with `cover=1`. A cover that is not there is remembered for as long as the app
// runs, so each file costs at most one cover request. They go to the media proxy, not the API.

import 'package:fluxer_app/features/chat/utils/attachments/attachment_cover_fork.dart';
import 'package:fluxer_app/features/chat/utils/media/media_proxy_url.dart';
import 'package:fluxer_app/material_ui.dart';

/// The cover is fetched this wide unless the tile asks for another width.
const int _kCoverWidth = 320;

final Set<String> _missingCovers = <String>{};

String _fileKey(String url) {
  final Uri? parsed = Uri.tryParse(url);
  return parsed == null ? url : parsed.replace(query: '').toString();
}

/// Whether the saved file at [url] was found to have no cover while the app runs.
bool forkSavedAudioCoverMissing(String url) =>
    _missingCovers.contains(_fileKey(url));

/// Remembers that the saved file at [url] has no cover, so it is not asked for again.
void forkMarkSavedAudioCoverMissing(String url) =>
    _missingCovers.add(_fileKey(url));

/// For tests: forgets the covers found missing.
@visibleForTesting
void forkForgetMissingSavedAudioCovers() => _missingCovers.clear();

/// The URL of the cover of the saved file at [url], [width] pixels wide as a WebP.
String forkSavedAudioCoverUrl(String url, {int width = _kCoverWidth}) {
  final Uri? parsed = Uri.tryParse(url);
  if (parsed == null || !parsed.hasScheme) {
    return '';
  }
  final Map<String, String> query = Map<String, String>.from(
    parsed.queryParameters,
  )..[kForkAttachmentCoverParameter] = '1';
  return buildMediaProxyUrl(
    parsed.replace(queryParameters: query).toString(),
    width: width,
    format: 'webp',
  );
}

/// The format of the file [filename] of [contentType] as a badge shows it: the file's extension,
/// upper case, or else the content type's subtype.
String forkAudioFormatLabel(String filename, String contentType) {
  final int dot = filename.lastIndexOf('.');
  if (dot > 0 && dot < filename.length - 1) {
    return filename.substring(dot + 1).toUpperCase();
  }
  final int slash = contentType.indexOf('/');
  return (slash >= 0 ? contentType.substring(slash + 1) : contentType)
      .toUpperCase();
}

/// A length in seconds as `m:ss`.
String forkFormatAudioLength(double seconds) {
  final int total = seconds.round();
  return '${total ~/ 60}:${(total % 60).toString().padLeft(2, '0')}';
}

/// The waveform's bars, or a flat line until it is loaded or when there is none.
class ForkAudioWaveformBars extends StatelessWidget {
  const ForkAudioWaveformBars({
    required this.points,
    required this.color,
    super.key,
  });

  final List<int> points;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return Center(
        child: Container(
          height: 2,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(1),
          ),
        ),
      );
    }
    return Row(
      children: [
        for (final int point in points)
          Expanded(
            child: Center(
              child: FractionallySizedBox(
                widthFactor: 0.55,
                heightFactor: (point / 255).clamp(0.08, 1.0),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
