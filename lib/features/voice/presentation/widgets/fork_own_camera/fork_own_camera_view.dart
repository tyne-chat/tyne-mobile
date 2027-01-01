import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show NotifierProviderFamily;
import 'package:fluxer_app/features/voice/presentation/widgets/participant_grid/grid_call_data.dart';
import 'package:fluxer_app/features/voice/presentation/widgets/participant_grid/participant_card_data.dart';
import 'package:fluxer_app/features/voice/presentation/widgets/touch_grid/touch_layout.dart';
import 'package:fluxer_app/features/voice/providers/call_display_preferences_provider.dart';
import 'package:fluxer_app/features/voice/providers/channel_participants_provider.dart';
import 'package:fluxer_app/features/voice/utils/grid_layout/grid_tile.dart';
import 'package:fluxer_app/features/voice/utils/grid_layout/grid_tile_builder.dart';
import 'package:fluxer_app/material_ui.dart';

// Fork: one's own picture in a call can be minimized from the picture itself.
// It shrinks into a corner of the call, and a tap there brings it back
// (tyne-chat/tyne#1398). Upstream's setting "Show my own camera", further down
// in the call's panel, is the same switch.

bool _isOwnCamera(VoiceGridTile tile, String? currentUserId) =>
    !tile.isScreenShare && tile.data.userId == currentUserId;

/// Whether the grid has one's own camera tile: with the setting on, or with
/// nobody else's tile to show, as the call would be empty without it.
bool forkShowsOwnCamera({
  required VoiceCallDisplayPreferencesState preferences,
  required VoiceGridCallData call,
  required List<VoiceChannelParticipantData> participants,
}) =>
    preferences.showOwnCamera ||
    buildVoiceGridTiles(
      participants: participants,
      media: call.media,
      currentUserId: call.currentUserId,
      localConnectionId: call.localConnectionId,
      onlyShowVideos: call.embedded || preferences.onlyShowVideos,
      showOwnCamera: false,
      showOwnScreenShare: preferences.showOwnScreenShare,
      expandedUserIds: const <String>{},
    ).isEmpty;

/// The call grid around a tile or around the corner picture.
///
/// Looked up without a subscription: the grid builds every tile anew whenever
/// it changes itself.
class ForkOwnCameraGrid {
  const ForkOwnCameraGrid(this.element, this._layout);

  static ForkOwnCameraGrid? of(BuildContext context) {
    ForkOwnCameraGrid? grid;
    context.visitAncestorElements((Element element) {
      if (element.widget case final VoiceTouchLayout layout) {
        grid = ForkOwnCameraGrid(element, layout);
      }
      return grid == null;
    });
    return grid;
  }

  final Element element;
  final VoiceTouchLayout _layout;

  VoiceGridCallData get call => _layout.call;

  bool isOwnCamera(VoiceParticipantCardData data) =>
      _isOwnCamera(data.tile, call.currentUserId);

  /// Whether the picture is in the corner, given the setting. A stage's
  /// full-screen grid, the embedded one, has no corner.
  bool isMinimized({required bool showOwnCamera}) =>
      !showOwnCamera &&
      !call.embedded &&
      call.localConnectionId != null &&
      !_layout.tiles.any(
        (VoiceGridTile tile) => _isOwnCamera(tile, call.currentUserId),
      );

  /// Whether minimizing would leave somebody's tile, or a shared screen.
  bool get hasOtherTiles => _layout.tiles.any(
    (VoiceGridTile tile) => !_isOwnCamera(tile, call.currentUserId),
  );
}

/// Whether the corner picture of a grid, named by its element, is on its way
/// back to its tile. The corner picture listens all the time and keeps it.
final NotifierProviderFamily<ForkOwnCameraReturning, bool, Element>
forkOwnCameraReturningProvider = NotifierProvider.autoDispose
    .family<ForkOwnCameraReturning, bool, Element>(ForkOwnCameraReturning.new);

class ForkOwnCameraReturning extends Notifier<bool> {
  ForkOwnCameraReturning(this.grid);

  final Element grid;

  @override
  bool build() => false;

  bool get isReturning => state;

  void begin() => state = true;

  void end() => state = false;
}

/// Whether a tile is one's own camera while the corner picture stands for it:
/// it has just been minimized and the grid would fade it out in its old place,
/// or the picture is still flying back to it. It is left empty meanwhile, so
/// that the picture is never there twice.
bool watchForkOwnCameraIsInCorner(
  BuildContext context,
  WidgetRef ref,
  VoiceParticipantCardData data,
) {
  final ForkOwnCameraGrid? grid = ForkOwnCameraGrid.of(context);
  if (grid == null || !grid.isOwnCamera(data)) {
    return false;
  }
  final bool showOwnCamera = ref.watch(
    voiceCallDisplayPreferencesProvider.select(
      (VoiceCallDisplayPreferencesState s) => s.showOwnCamera,
    ),
  );
  return ref.watch(forkOwnCameraReturningProvider(grid.element)) ||
      grid.isMinimized(showOwnCamera: showOwnCamera);
}
