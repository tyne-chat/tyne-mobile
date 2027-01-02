import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/chat/utils/composer/inline_expression_panel_layout.dart';
import 'package:fluxer_app/features/shell/presentation/responsive_layout.dart';
import 'package:fluxer_app/features/voice/presentation/widgets/fork_own_camera/fork_own_camera_view.dart';
import 'package:fluxer_app/features/voice/presentation/widgets/participant_grid/grid_motion.dart';
import 'package:fluxer_app/features/voice/providers/call_overlay_provider.dart';
import 'package:fluxer_app/material_ui.dart';

/// Fork: keeps the small tiles at the side of a call below its header
/// (tyne-chat/tyne#1398).
///
/// In a community's voice channel the header lies over the top of the call for
/// as long as the tiles show their buttons. On a phone on its side it covered
/// the first small tile, usually one's own, and with it the button that
/// minimizes it. A direct call's page keeps its header's room free by itself.
class ForkOwnCameraHeaderRoom extends ConsumerWidget {
  const ForkOwnCameraHeaderRoom({
    required this.axis,
    required this.child,
    super.key,
  });

  /// The direction of the row of small tiles: vertical at the side.
  final Axis axis;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ForkOwnCameraGrid? grid = axis == Axis.vertical
        ? ForkOwnCameraGrid.of(context)
        : null;
    if (grid == null ||
        grid.call.embedded ||
        grid.call.guildId == null ||
        !isHandheldVoiceOverlay(context)) {
      return child;
    }
    final bool headerShown = ref.watch(
      voiceCallOverlayProvider.select(
        (VoiceCallOverlayState state) => state.showsOverlay,
      ),
    );
    return AnimatedPadding(
      padding: EdgeInsets.only(top: headerShown ? headerHeight(context) : 0),
      duration: voiceGridMoveDuration(context),
      curve: kVoiceGridMoveCurve,
      child: child,
    );
  }

  /// The height of the header over a call, below the status bar.
  static double headerHeight(BuildContext context) => isMobileLayout(context)
      ? kMobileChannelHeaderHeight
      : context.layout.headerHeight;
}
