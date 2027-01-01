import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/features/ui/voice/voice_tile_metrics.dart';
import 'package:fluxer_app/features/voice/presentation/widgets/desktop_hud/hud_visibility.dart';
import 'package:fluxer_app/features/voice/presentation/widgets/fork_own_camera/fork_own_camera_view.dart';
import 'package:fluxer_app/features/voice/presentation/widgets/participant_grid/participant_card_data.dart';
import 'package:fluxer_app/features/voice/presentation/widgets/touch_grid/touch_tile_button.dart';
import 'package:fluxer_app/features/voice/presentation/widgets/touch_grid/touch_tile_controls.dart';
import 'package:fluxer_app/features/voice/providers/call_display_preferences_provider.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/l10n_fork/fork_localizations_x.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/icons/phosphor.dart';

/// Fork: minimizes one's own picture, from the picture itself
/// (tyne-chat/tyne#1398).
///
/// It is above upstream's buttons in the bottom corner of the picture, as a
/// third in their row would leave no room for the name on a narrow tile. A small
/// tile has no others, and there it is in the corner itself.
class ForkOwnCameraMinimizeButton extends ConsumerWidget {
  const ForkOwnCameraMinimizeButton({
    required this.data,
    required this.tile,
    super.key,
  });

  final VoiceParticipantCardData data;

  /// The whole tile, which this is a child of. It can be lower than the buttons
  /// are together.
  final Size tile;

  static const double _kGap = 8;

  /// Not while the picture is the only one. With the camera off it is the
  /// profile picture, which takes as much room.
  static bool isOn(BuildContext context, VoiceParticipantCardData data) {
    final ForkOwnCameraGrid? grid = ForkOwnCameraGrid.of(context);
    return grid != null &&
        grid.isOwnCamera(data) &&
        grid.hasOtherTiles &&
        data.voice.connectionId == grid.call.localConnectionId &&
        !data.isFullscreen &&
        !data.embedded;
  }

  static bool _isAlone(VoiceParticipantCardData data) =>
      VoiceTouchTileControls.widthFor(data) == 0;

  /// The width of the buttons beside the name.
  static double rowWidth(BuildContext context, VoiceParticipantCardData data) =>
      _isAlone(data) && isOn(context, data)
      ? VoiceTouchTileButton.extent
      : VoiceTouchTileControls.widthFor(data);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final double inset = voiceTileMetricsForSize(tile).inset;
    final double top =
        tile.height -
        inset -
        VoiceTouchTileButton.extent -
        (_isAlone(data) ? 0 : VoiceTouchTileButton.extent + _kGap);
    return PositionedDirectional(
      end: inset,
      top: math.max(top, 0),
      child: VoiceHudVisibility(
        child: VoiceTouchTileButton(
          tooltip: FluxerLocalizations.of(context).fork.voiceMinimizeOwnPicture,
          icon: PhosphorIconsBold.arrowsInSimple,
          onPressed: () => ref
              .read(voiceCallDisplayPreferencesProvider.notifier)
              .setShowOwnCamera(value: false),
        ),
      ),
    );
  }
}
