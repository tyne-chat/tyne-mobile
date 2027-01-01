import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' as database;
import 'package:fluxer_app/core/gateway/providers/event_providers.dart';
import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/profile/providers/user_presence_provider.dart';
import 'package:fluxer_app/features/settings/providers/preferences/voice_settings_provider.dart';
import 'package:fluxer_app/features/ui/voice/participant_media_tile.dart';
import 'package:fluxer_app/features/voice/domain/participant_tile_source.dart';
import 'package:fluxer_app/features/voice/domain/voice_settings_state.dart';
import 'package:fluxer_app/features/voice/presentation/widgets/fork_own_camera/fork_own_camera_view.dart';
import 'package:fluxer_app/features/voice/presentation/widgets/participant_grid/grid_call_data.dart';
import 'package:fluxer_app/features/voice/presentation/widgets/participant_grid/grid_motion.dart';
import 'package:fluxer_app/features/voice/presentation/widgets/touch_grid/touch_layout.dart';
import 'package:fluxer_app/features/voice/presentation/widgets/touch_grid/touch_tile.dart';
import 'package:fluxer_app/features/voice/providers/call_display_preferences_provider.dart';
import 'package:fluxer_app/features/voice/providers/call_overlay_provider.dart';
import 'package:fluxer_app/features/voice/utils/grid_layout/call_grid_stage_insets.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/l10n_fork/fork_localizations_x.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/providers/guild_user_display_provider.dart';
import 'package:fluxer_app/shared/utils/guild_user_display.dart';
import 'package:fluxer_dart/gateway.dart';

/// Fork: one's own picture, tiny and live, in the bottom corner of the call
/// while it is minimized (tyne-chat/tyne#1398). It flies there from its tile
/// and back, in step with the other tiles, so that people see where it goes.
/// It stays when the call's controls fade.
///
/// It never covers a tile's buttons, which show and fade with the controls. It
/// is beside the controls, where no tile reaches. On a phone held upright they
/// leave no room there: it is above them, and the tiles end above it
/// ([insetsWithRoom]).
class ForkOwnCameraCorner extends ConsumerStatefulWidget {
  const ForkOwnCameraCorner({required this.size, super.key});

  /// The whole grid's size, which this fills.
  final Size size;

  /// The side of the picture in the corner, and of its touch target.
  static const double extent = 48;
  static const double radius = 12;
  static const double _kMargin = 8;

  /// The widest controls, with a soundboard, take 336.
  static const double _kRoomBesideControls = 336 + (extent + _kMargin * 2) * 2;

  static bool isBesideControls(Size call) => call.width >= _kRoomBesideControls;

  /// The space around the tiles of the grid [layout], built by [context].
  static EdgeInsets insetsWithRoom(
    BuildContext context,
    WidgetRef ref,
    VoiceTouchLayout layout,
    EdgeInsets insets,
  ) {
    final bool needed =
        !isBesideControls(layout.size) &&
        !layout.call.screenShareExpanded &&
        ForkOwnCameraGrid(context as Element, layout).isMinimized(
          showOwnCamera: ref.watch(
            voiceCallDisplayPreferencesProvider.select(
              (VoiceCallDisplayPreferencesState s) => s.showOwnCamera,
            ),
          ),
        ) &&
        ref.watch(
          voiceCallOverlayProvider.select(
            (VoiceCallOverlayState state) => state.showsOverlay,
          ),
        );
    return needed ? insets + const EdgeInsets.only(bottom: extent) : insets;
  }

  /// Its place beside the controls, in a box that ends where the call ends.
  static Rect rectBesideControls(BuildContext context, Size box) =>
      _rectAbove(context, box, MediaQuery.viewPaddingOf(context).bottom);

  static Rect _rectAbove(BuildContext context, Size box, double bottom) {
    final EdgeInsets insets = voiceStageSystemInsets(context);
    final double left = switch (Directionality.of(context)) {
      TextDirection.ltr => box.width - insets.right - _kMargin - extent,
      TextDirection.rtl => insets.left + _kMargin,
    };
    final double top = box.height - bottom - _kMargin - extent;
    return Rect.fromLTWH(math.max(left, 0), math.max(top, 0), extent, extent);
  }

  @override
  ConsumerState<ForkOwnCameraCorner> createState() =>
      _ForkOwnCameraCornerState();
}

class _ForkOwnCameraCornerState extends ConsumerState<ForkOwnCameraCorner>
    with SingleTickerProviderStateMixin {
  static const double _kAvatarShare = 0.6;

  /// 0 at the tile, 1 in the corner.
  late final AnimationController _flight = AnimationController(
    vsync: this,
    duration: kVoiceGridMoveDuration,
    value: 1,
  );
  late final CurvedAnimation _path = CurvedAnimation(
    parent: _flight,
    curve: kVoiceGridMoveCurve,
    reverseCurve: kVoiceGridMoveCurve.flipped,
  );

  /// The tile's place, in this widget's coordinates.
  Rect? _tile;

  @override
  void dispose() {
    _path.dispose();
    _flight.dispose();
    super.dispose();
  }

  /// Runs on the change itself, before the grid is built without the tile.
  void _onShownChanged(ForkOwnCameraGrid grid, {required bool shown}) {
    final ForkOwnCameraReturning returning = ref.read(
      forkOwnCameraReturningProvider(grid.element).notifier,
    );
    final bool animated = voiceGridMoveDuration(context) != Duration.zero;
    if (shown) {
      if (animated && grid.isMinimized(showOwnCamera: false)) {
        returning.begin();
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => unawaited(_flyBack(returning)),
        );
      }
      return;
    }
    final Rect? tile = animated ? _findTile() : null;
    final double from = returning.isReturning ? _flight.value : 0;
    returning.end();
    if (tile == null) {
      _flight.value = 1;
      return;
    }
    _tile = tile;
    _flight.forward(from: from);
  }

  Future<void> _flyBack(ForkOwnCameraReturning returning) async {
    if (!mounted || !returning.isReturning) {
      return;
    }
    final Rect? tile = _findTile();
    if (tile != null) {
      _tile = tile;
      try {
        await _flight.reverse().orCancel;
      } on TickerCanceled {
        // Minimized again on the way, or the call is gone.
        return;
      }
    }
    if (mounted) {
      returning.end();
    }
  }

  /// Where one's own tile is now, or null when it is not on the screen, as in
  /// a row that is scrolled away from it.
  Rect? _findTile() {
    final ForkOwnCameraGrid? grid = ForkOwnCameraGrid.of(context);
    final RenderObject? here = context.findRenderObject();
    if (grid == null || here is! RenderBox || !here.hasSize) {
      return null;
    }
    RenderBox? found;
    void visit(Element element) {
      if (found != null) {
        return;
      }
      if (element.widget case VoiceTouchTile(
        :final data,
      ) when grid.isOwnCamera(data)) {
        final RenderObject? box = element.findRenderObject();
        if (box is RenderBox && box.hasSize) {
          found = box;
        }
        return;
      }
      element.visitChildren(visit);
    }

    grid.element.visitChildren(visit);
    final RenderBox? box = found;
    if (box == null) {
      return null;
    }
    final Rect tile =
        here.globalToLocal(box.localToGlobal(Offset.zero)) & box.size;
    return tile.overlaps(Offset.zero & here.size) ? tile : null;
  }

  Rect _corner() {
    final bool controlsShown = ref.watch(
      voiceCallOverlayProvider.select(
        (VoiceCallOverlayState state) => state.showsOverlay,
      ),
    );
    return ForkOwnCameraCorner.isBesideControls(widget.size)
        ? ForkOwnCameraCorner.rectBesideControls(context, widget.size)
        : ForkOwnCameraCorner._rectAbove(
            context,
            widget.size,
            voiceCallGridStageInsets(
              context,
              screenShareExpanded: false,
              reserveHandheldControls: controlsShown,
            ).bottom,
          );
  }

  @override
  Widget build(BuildContext context) {
    final bool showOwnCamera = ref.watch(
      voiceCallDisplayPreferencesProvider.select(
        (VoiceCallDisplayPreferencesState s) => s.showOwnCamera,
      ),
    );
    final ForkOwnCameraGrid? grid = ForkOwnCameraGrid.of(context);
    final String? userId = grid?.call.currentUserId;
    if (grid == null || userId == null) {
      return const SizedBox.expand();
    }
    ref.listen<bool>(
      voiceCallDisplayPreferencesProvider.select(
        (VoiceCallDisplayPreferencesState s) => s.showOwnCamera,
      ),
      (bool? _, bool shown) => _onShownChanged(grid, shown: shown),
    );
    final bool returning = ref.watch(
      forkOwnCameraReturningProvider(grid.element),
    );
    if (!returning && !grid.isMinimized(showOwnCamera: showOwnCamera)) {
      return const SizedBox.expand();
    }
    final Widget picture = IgnorePointer(
      ignoring: returning,
      child: _buildPicture(grid.call, userId),
    );
    return TweenAnimationBuilder<Rect?>(
      tween: RectTween(end: _corner()),
      duration: voiceGridMoveDuration(context),
      curve: kVoiceGridMoveCurve,
      builder: (BuildContext _, Rect? corner, Widget? child) => AnimatedBuilder(
        animation: _path,
        builder: (BuildContext _, Widget? child) => Stack(
          children: <Widget>[
            Positioned.fromRect(
              rect: Rect.lerp(_tile ?? corner, corner, _path.value)!,
              child: child!,
            ),
          ],
        ),
        child: child,
      ),
      child: picture,
    );
  }

  Widget _buildPicture(VoiceGridCallData call, String userId) {
    final String label = FluxerLocalizations.of(
      context,
    ).fork.voiceShowOwnPicture;
    void restore() => ref
        .read(voiceCallDisplayPreferencesProvider.notifier)
        .setShowOwnCamera(value: true);
    final BorderRadius radius = BorderRadius.circular(
      ForkOwnCameraCorner.radius,
    );
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Semantics(
        container: true,
        button: true,
        label: label,
        onTap: restore,
        excludeSemantics: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: const <BoxShadow>[
              BoxShadow(color: Color(0x66000000), blurRadius: 8),
            ],
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                _buildMedia(call, userId),
                Material(
                  color: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: radius,
                    side: BorderSide(color: context.colors.borderColor),
                  ),
                  child: InkWell(onTap: restore, borderRadius: radius),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMedia(VoiceGridCallData call, String userId) {
    final String connectionId = call.localConnectionId!;
    final database.User? user = ref.watch(userRowProvider(userId)).value;
    final GuildUserDisplay? display = watchGuildScopedUserDisplay(
      ref: ref,
      userId: userId,
      guildId: call.guildId,
      currentUserId: userId,
    );
    final int? accent = display?.avatarColor ?? user?.avatarColor;
    return VoiceParticipantMediaTile(
      media: call.media,
      userId: userId,
      currentUserId: userId,
      localConnectionId: connectionId,
      voice:
          ref.watch(voiceStateForConnectionProvider(connectionId)) ??
          VoiceState(
            userId: userId,
            guildId: call.guildId,
            channelId: call.channelId,
            connectionId: connectionId,
          ),
      display:
          display?.displayName ?? user?.globalName ?? user?.username ?? userId,
      backgroundColor: accent == null
          ? context.colors.brandPrimary
          : Color(0xFF000000 | accent),
      user: user,
      userDisplay: display,
      tileSource: VoiceParticipantTileSource.camera,
      isActiveScreenShare: false,
      streamPreviewUrl: null,
      videoCornerRadius: 0,
      avatarSizeOf: (Size size) => size.shortestSide * _kAvatarShare,
      mirrorCamera: ref.watch(
        voiceSettingsProvider.select(
          (VoiceSettingsState s) => s.shouldMirrorOwnCamera,
        ),
      ),
      omitVideoTrack: !call.isConnected,
    );
  }
}
