import 'package:fluxer_app/core/theme/fluxer_motion_theme.dart';
import 'package:fluxer_app/material_ui.dart';

/// [AnimatedSize] that never runs for [Duration.zero] (tyne-chat/tyne#944).
///
/// Under Reduced Motion `context.motion` hands out `Duration.zero`. A
/// zero-length [AnimatedSize] whose child changes size finishes its controller
/// at once inside `RenderAnimatedSize.performLayout`, and the controller's
/// listener marks the render object dirty again there: debug builds and widget
/// tests throw "A RenderAnimatedSize was mutated in its own performLayout
/// implementation" and lose that layout (release builds skip the assert). The
/// shortest real duration, the one `FluxerMotionTheme.suppressed()` uses, shows
/// the new size on the next frame instead, and keeps the same widget tree
/// whichever the setting, so the child keeps its state when it changes.
class ForkAnimatedSize extends StatelessWidget {
  const ForkAnimatedSize({
    required this.duration,
    this.child,
    this.alignment = Alignment.center,
    this.curve = Curves.linear,
    this.reverseDuration,
    this.clipBehavior = Clip.hardEdge,
    this.onEnd,
    super.key,
  });

  final Widget? child;
  final AlignmentGeometry alignment;
  final Curve curve;
  final Duration duration;
  final Duration? reverseDuration;
  final Clip clipBehavior;
  final VoidCallback? onEnd;

  static Duration _atLeastOneTick(Duration duration) {
    return duration == Duration.zero
        ? FluxerMotionTheme.suppressedDuration
        : duration;
  }

  @override
  Widget build(BuildContext context) {
    final Duration? reverse = reverseDuration;
    return AnimatedSize(
      alignment: alignment,
      curve: curve,
      duration: _atLeastOneTick(duration),
      reverseDuration: reverse == null ? null : _atLeastOneTick(reverse),
      clipBehavior: clipBehavior,
      onEnd: onEnd,
      child: child,
    );
  }
}
