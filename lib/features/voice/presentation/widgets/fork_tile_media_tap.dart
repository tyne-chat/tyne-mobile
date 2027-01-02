import 'package:flutter/gestures.dart';
import 'package:fluxer_app/features/voice/presentation/widgets/participant_grid/grid_tile_actions.dart';
import 'package:fluxer_app/features/voice/presentation/widgets/participant_grid/participant_card_data.dart';
import 'package:fluxer_app/material_ui.dart';

/// Fork: a tap on the picture of a call's tile always reaches the tile
/// (tyne-chat/tyne#1512).
///
/// On phones LiveKit's `VideoTrackRenderer` has gestures of its own on what
/// this device sends, one's own camera and screen share: a tap focuses, a pinch
/// zooms. They are inside the tile's, and of two that want a tap the inner one
/// gets it, so the tile never heard of it. Here the tap is taken as the finger
/// lifts, before that is decided. Pinches, swipes and long presses are left to
/// whoever had them.
class ForkTileMediaTap extends StatelessWidget {
  const ForkTileMediaTap({
    required this.data,
    required this.actions,
    required this.child,
    super.key,
  });

  final VoiceParticipantCardData data;
  final VoiceGridTileActions actions;
  final Widget child;

  /// What the tile itself does with a tap beside the picture.
  void _tap() {
    if (data.embedded && !data.isFullscreen) {
      actions.toggleOverlay();
    } else {
      actions.tap(data.tile, data.slot);
    }
  }

  @override
  Widget build(BuildContext context) {
    final DeviceGestureSettings? settings = MediaQuery.maybeGestureSettingsOf(
      context,
    );
    return RawGestureDetector(
      excludeFromSemantics: true,
      gestures: <Type, GestureRecognizerFactory>{
        _TapTakenOnLift: GestureRecognizerFactoryWithHandlers<_TapTakenOnLift>(
          () => _TapTakenOnLift(debugOwner: this),
          (_TapTakenOnLift recognizer) => recognizer
            ..onTap = _tap
            ..gestureSettings = settings,
        ),
      },
      child: child,
    );
  }
}

class _TapTakenOnLift extends TapGestureRecognizer {
  _TapTakenOnLift({super.debugOwner});

  @override
  void handlePrimaryPointer(PointerEvent event) {
    super.handlePrimaryPointer(event);
    if (event is PointerUpEvent) {
      resolve(GestureDisposition.accepted);
    }
  }
}
