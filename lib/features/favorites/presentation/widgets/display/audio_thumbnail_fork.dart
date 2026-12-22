// Fork (tyne-chat/tyne#1279): an audio favourite shows its cover art, or else its waveform, in place
// of upstream's music note (one hand-over in `thumbnail.dart`'s `_buildMedia`). The web does the same
// (`ForkFavoriteAudioTile.tsx`, tyne-chat/tyne#1276), as the
// app's Media tab did until upstream removed it (tyne-chat/tyne#879); the helpers left from that are in
// `saved_audio_preview_fork.dart`.
//
// - With a cover: the cover fills the tile, with the format and length on top and the name along the
//   bottom.
// - Without one: upstream's card, with the waveform where the music note was, then the length, the
//   format and the name.
//
// A favourite does not say whether it has either, so the tile asks the media proxy, from the
// favourite's file URL: the cover with `cover=1`, and only when there is none, the waveform with
// `waveform=1` (`attachment_linked_waveform_fork.dart`). The server keeps both next to the file the
// favourite points at: its stored copy, or the attachment it was favourited from. A missing cover is
// remembered while the app runs, and a waveform is asked for once per file, whether or not it loads,
// so each file costs at most one request of each. They go to the media proxy, not the API, and the
// picker builds only the tiles on or near the screen.
//
// A cover that answers 403 has an expired link, not a missing cover: the tile asks for fresh links
// through `onForbidden` (upstream's `refreshForbiddenUrls`, once per favourite while the app runs),
// shows the blank tile meanwhile without asking for the waveform, and asks that link nothing more.
// The fresh link differs only in its signature, so the cover is asked for again from it.

import 'dart:async';

import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/api/attachment_request_auth.dart';
import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/attachments/attachment_audio_card_fork.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/pickers/saved_audio_preview_fork.dart';
import 'package:fluxer_app/features/chat/utils/attachments/attachment_linked_waveform_fork.dart';
import 'package:fluxer_app/features/chat/utils/attachments/voice_message_waveform.dart';
import 'package:fluxer_app/features/favorites/domain/favorite_item.dart';
import 'package:fluxer_app/material_ui.dart';

const int _kWaveformBars = 32;
const double _kWaveformHeight = 32;

/// The widths a cover is fetched at, so tiles of about the same size share one cached copy.
const List<int> _kCoverWidths = <int>[160, 320, 640];

/// The width to fetch the cover at for a tile [cssWidth] wide on a screen of [devicePixelRatio]:
/// the smallest of [_kCoverWidths] that covers it, or the largest.
@visibleForTesting
int forkFavoriteAudioCoverWidth(double cssWidth, double devicePixelRatio) {
  if (!cssWidth.isFinite || cssWidth <= 0) {
    return _kCoverWidths[1];
  }
  final double pixels = cssWidth * devicePixelRatio;
  for (final int width in _kCoverWidths) {
    if (width >= pixels) {
      return width;
    }
  }
  return _kCoverWidths.last;
}

/// The favourites' file URLs whose cover answered 403 while the app runs, whole: a fresh link
/// differs in its signature, so it is not among them.
final Set<String> _forbiddenCoverLinks = <String>{};

/// For tests: forgets the expired cover links.
@visibleForTesting
void forkForgetForbiddenFavoriteAudioCovers() => _forbiddenCoverLinks.clear();

/// An audio favourite's tile: its cover, or else its waveform (see the file's comment).
class ForkFavoriteAudioThumbnail extends StatelessWidget {
  const ForkFavoriteAudioThumbnail({
    required this.item,
    required this.box,
    this.onForbidden,
    super.key,
  });

  /// Asks for fresh links to the favourite's files, called once when its cover answers 403.
  final VoidCallback? onForbidden;

  final FavoriteItem item;

  /// The tile's size, to fetch the cover at about the size it is shown.
  final Size box;

  @override
  Widget build(BuildContext context) {
    final String url = item.url;
    if (forkSavedAudioCoverMissing(url)) {
      return _ForkFavoriteAudioCard(item: item);
    }
    final String coverUrl = forkSavedAudioCoverUrl(
      url,
      width: forkFavoriteAudioCoverWidth(
        box.width,
        MediaQuery.devicePixelRatioOf(context),
      ),
    );
    if (coverUrl.isEmpty) {
      return _ForkFavoriteAudioCard(item: item);
    }
    if (_forbiddenCoverLinks.contains(url)) {
      return _ForkFavoriteAudioCover(item: item);
    }
    return CachedNetworkImage(
      imageUrl: coverUrl,
      httpHeaders: AttachmentRequestAuth.headersFor(coverUrl),
      fit: BoxFit.cover,
      fadeInDuration: Duration.zero,
      fadeOutDuration: Duration.zero,
      // The details sit on the cover, or on the blank tile while it loads; a cover that fails takes
      // them with it, so the card's own never show twice.
      imageBuilder: (_, ImageProvider image) =>
          _ForkFavoriteAudioCover(item: item, image: image),
      placeholder: (_, _) => _ForkFavoriteAudioCover(item: item),
      errorBuilder: (_, Object error, _) {
        if (error is HttpExceptionWithStatus && error.statusCode == 403) {
          if (_forbiddenCoverLinks.add(url)) {
            final VoidCallback? refresh = onForbidden;
            if (refresh != null) {
              scheduleMicrotask(refresh);
            }
          }
          return _ForkFavoriteAudioCover(item: item);
        }
        forkMarkSavedAudioCoverMissing(url);
        return _ForkFavoriteAudioCard(item: item);
      },
    );
  }
}

/// The cover, or the blank tile while it loads, with the format and length on top and the name
/// along the bottom.
class _ForkFavoriteAudioCover extends StatelessWidget {
  const _ForkFavoriteAudioCover({required this.item, this.image});

  final FavoriteItem item;
  final ImageProvider? image;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final layout = context.layout;
    final ImageProvider? image = this.image;
    final double? duration = item.duration;
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        if (image == null)
          ColoredBox(color: colors.backgroundTertiary)
        else
          Image(image: image, fit: BoxFit.cover, gaplessPlayback: true),
        PositionedDirectional(
          start: layout.s1,
          end: layout.s1,
          top: layout.s1,
          // The format takes the room the length leaves, not half of it.
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: layout.s1,
            children: <Widget>[
              Flexible(
                child: _ForkFavoriteAudioBadge(
                  label: forkAudioFormatLabel(item.filename, item.contentType),
                ),
              ),
              if (duration != null && duration > 0)
                _ForkFavoriteAudioBadge(label: forkFormatAudioLength(duration)),
            ],
          ),
        ),
        PositionedDirectional(
          start: 0,
          end: 0,
          bottom: 0,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  Colors.black.withValues(alpha: 0),
                  Colors.black.withValues(alpha: 0.72),
                ],
              ),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                layout.s2,
                layout.s4,
                layout.s2,
                layout.s2,
              ),
              child: Text(
                item.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.smallText.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  height: 16 / 12,
                  letterSpacing: 0,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Upstream's card for an audio favourite, with the waveform where its music note was, then the
/// length, the format and the name.
class _ForkFavoriteAudioCard extends ConsumerWidget {
  const _ForkFavoriteAudioCard({required this.item});

  final FavoriteItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final layout = context.layout;
    final AsyncValue<String?> loaded = ref.watch(
      forkLinkedWaveformProvider(item.url),
    );
    final String? waveform = loaded is AsyncData<String?> ? loaded.value : null;
    final List<int> points = waveform == null || waveform.isEmpty
        ? const <int>[]
        : forkResampleWaveform(
            decodeVoiceMessageWaveform(waveform),
            _kWaveformBars,
          );
    final double? duration = item.duration;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: layout.radiusMd,
        border: Border.all(color: colors.backgroundModifierAccent),
      ),
      child: ColoredBox(
        color: colors.backgroundTertiary,
        child: Padding(
          padding: EdgeInsets.all(layout.s2),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: layout.s1,
              children: <Widget>[
                Flexible(
                  child: SizedBox(
                    height: _kWaveformHeight,
                    child: ForkAudioWaveformBars(
                      points: points,
                      color: colors.textPrimaryMuted,
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: layout.s1,
                  children: <Widget>[
                    if (duration != null && duration > 0)
                      Flexible(
                        child: Text(
                          forkFormatAudioLength(duration),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textStyles.smallText.copyWith(
                            color: colors.textPrimaryMuted,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    Flexible(
                      child: _ForkFavoriteAudioBadge(
                        label: forkAudioFormatLabel(
                          item.filename,
                          item.contentType,
                        ),
                      ),
                    ),
                  ],
                ),
                Flexible(
                  child: Text(
                    item.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: context.textStyles.smallText.copyWith(
                      color: colors.textPrimary,
                      height: 16 / 12,
                      letterSpacing: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ForkFavoriteAudioBadge extends StatelessWidget {
  const _ForkFavoriteAudioBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.black.withValues(alpha: 0.62),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.textStyles.smallText.copyWith(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
  );
}
