import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/ui/ui.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/icons/phosphor.dart';

/// Tyne: what `QuickSwitcherFriendRow` shows before its arrow: the DM
/// shortcut when [onOpenDm] is set, otherwise only a gap.
List<Widget> forkFriendRowTrailing(VoidCallback? onOpenDm) => <Widget>[
  const SizedBox(width: 8),
  if (onOpenDm != null) ...<Widget>[
    ForkFriendDmButton(onTap: onOpenDm),
    const SizedBox(width: 14),
  ],
];

/// Tyne: the round "Message" button on a friend's row in the quick switcher's
/// friends tab.
class ForkFriendDmButton extends StatelessWidget {
  const ForkFriendDmButton({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = FluxerLocalizations.of(context);
    final String label = l10n.friendsMessageFriend;

    return Tooltip(
      message: label,
      child: FluxerTappable(
        onTap: onTap,
        semanticLabel: label,
        button: true,
        builder: (context, states) {
          final bool isHovered = states.contains(WidgetState.hovered);
          final bool isPressed = states.contains(WidgetState.pressed);
          final Color iconColor = (isHovered || isPressed)
              ? colors.textPrimary
              : colors.textPrimaryMuted;
          final Color backgroundColor = isPressed
              ? colors.backgroundModifierSelected
              : isHovered
              ? colors.backgroundModifierHover
              : Colors.transparent;

          return AnimatedContainer(
            duration: context.motion.fast,
            curve: context.motion.curve,
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: backgroundColor,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: PhosphorIcon(
                PhosphorIconsFill.chatCircle,
                size: 18,
                color: iconColor,
              ),
            ),
          );
        },
      ),
    );
  }
}
