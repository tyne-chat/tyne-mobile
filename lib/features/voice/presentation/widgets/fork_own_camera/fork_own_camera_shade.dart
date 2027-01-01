import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/features/voice/presentation/widgets/fork_own_camera/fork_own_camera_corner.dart';
import 'package:fluxer_app/features/voice/providers/call_display_preferences_provider.dart';
import 'package:fluxer_app/material_ui.dart';

/// Fork: the shade behind the call's controls, without the place of one's own
/// minimized picture beside them (tyne-chat/tyne#1398).
///
/// The shade is drawn over the call and made that picture half as bright. It
/// takes the place of upstream's [IgnorePointer] around the shade.
class ForkOwnCameraShade extends ConsumerWidget {
  const ForkOwnCameraShade({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool minimized = ref.watch(
      voiceCallDisplayPreferencesProvider.select(
        (VoiceCallDisplayPreferencesState s) => !s.showOwnCamera,
      ),
    );
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final Size size = constraints.biggest;
          return ClipPath(
            clipper: minimized && ForkOwnCameraCorner.isBesideControls(size)
                ? _WithoutPicture(
                    ForkOwnCameraCorner.rectBesideControls(context, size),
                  )
                : null,
            clipBehavior: minimized ? Clip.antiAlias : Clip.none,
            child: child,
          );
        },
      ),
    );
  }
}

class _WithoutPicture extends CustomClipper<Path> {
  const _WithoutPicture(this.picture);

  final Rect picture;

  @override
  Path getClip(Size size) => Path()
    ..fillType = PathFillType.evenOdd
    ..addRect(Offset.zero & size)
    ..addRRect(
      RRect.fromRectAndRadius(
        picture,
        const Radius.circular(ForkOwnCameraCorner.radius),
      ),
    );

  @override
  bool shouldReclip(_WithoutPicture oldClipper) =>
      picture != oldClipper.picture;
}
