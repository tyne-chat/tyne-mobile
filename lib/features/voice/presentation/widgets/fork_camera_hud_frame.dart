import 'package:fluxer_app/features/voice/presentation/widgets/fork_own_camera/fork_own_camera_header_room.dart';
import 'package:fluxer_app/features/voice/presentation/widgets/participant_grid/participant_card_data.dart';
import 'package:fluxer_app/features/voice/utils/grid_layout/call_grid_stage_insets.dart';
import 'package:fluxer_app/material_ui.dart';

/// Fork: the part of a camera tile with its name and buttons at the edges.
///
/// Upstream takes a 16:9 picture in the middle of the tile, but a camera fills
/// the whole tile: on a square one, as on a phone held upright, they were in
/// the middle of the picture. In full screen it is the space between the header
/// and the controls, which are there whenever the buttons are.
Rect forkCameraHudFrame(
  BuildContext context,
  VoiceParticipantCardData data,
  Size tile,
) {
  final Rect whole = Offset.zero & tile;
  if (!data.isFullscreen || data.embedded) {
    return whole;
  }
  final EdgeInsets covered =
      voiceCallGridStageInsets(
        context,
        screenShareExpanded: false,
        reserveHandheldControls: true,
      ) +
      EdgeInsets.only(top: ForkOwnCameraHeaderRoom.headerHeight(context));
  return covered.deflateRect(whole);
}
