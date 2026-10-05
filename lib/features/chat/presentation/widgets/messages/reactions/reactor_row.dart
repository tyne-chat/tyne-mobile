import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/media/fluxer_media_url.dart';
import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/friends/providers/friend_providers.dart';
import 'package:fluxer_app/features/profile/presentation/user_profile_sheet.dart';
import 'package:fluxer_app/features/ui/avatar/fluxer_avatar.dart';
import 'package:fluxer_app/features/ui/tappable/fluxer_gesture_detector.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/providers/guild_user_display_provider.dart';
import 'package:fluxer_app/shared/utils/display_name.dart';
import 'package:fluxer_app/shared/utils/guild_user_display.dart';
import 'package:fluxer_dart/export.dart';

// Fork imports.
// ignore: directives_ordering
import 'package:fluxer_app/features/ui/badge/fluxer_user_tag.dart';

class MessageReactorRow extends ConsumerWidget {
  const MessageReactorRow({
    required this.user,
    required this.guildId,
    super.key,
  });

  static const double _kAvatarSize = 36;

  final ReactionUserItemResponse user;
  final String? guildId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subprofile = user.subprofile;
    final hasGlobalName = user.globalName?.isNotEmpty ?? false;
    final String? resolvedGuildId = guildId;
    final GuildUserDisplay? resolved =
        resolvedGuildId == null || resolvedGuildId.isEmpty
        ? null
        : ref
              .watch(guildUserDisplayFromDbProvider((user.id, resolvedGuildId)))
              .value;
    final displayName =
        subprofile?.name ??
        resolved?.displayName ??
        resolveDisplayName(
          friendNickname: ref.watch(friendNicknameProvider(user.id)).value,
          globalName: user.globalName,
          username: user.username,
        );

    final avatarUrl = subprofile?.avatar != null
        ? FluxerMediaUrl.userAvatar(
            userId: user.id,
            hash: subprofile!.avatar,
            animated: true,
          )
        : FluxerMediaUrl.userAvatar(
            userId: user.id,
            hash: user.avatar,
            animated: true,
          );
    final avatarColor = subprofile?.avatarColor ?? user.avatarColor;
    final tagText =
        (subprofile?.displayTagText != null &&
            subprofile!.displayTagText!.trim().isNotEmpty)
        ? subprofile.displayTagText!.trim()
        : null;
    final rawTagIcon =
        (subprofile?.displayTagIcon != null &&
            subprofile!.displayTagIcon!.trim().isNotEmpty)
        ? subprofile.displayTagIcon!.trim()
        : null;
    final tagIcon = rawTagIcon == null
        ? null
        : (rawTagIcon.startsWith('http://') ||
              rawTagIcon.startsWith('https://') ||
              rawTagIcon.startsWith('data:'))
        ? rawTagIcon
        : FluxerMediaUrl.userAvatar(
            userId: user.id,
            hash: rawTagIcon,
            animated: true,
          );
    final hasTag = tagText != null || tagIcon != null;

    return FluxerGestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => unawaited(
        FluxerUserProfileSheet.show(context, userId: user.id, guildId: guildId),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            FluxerAvatar.user(
              userId: user.id,
              fallbackText: displayName,
              imageUrl: avatarUrl,
              avatarColor: avatarColor,
              showStatus: false,
              size: _kAvatarSize,
            ),
            SizedBox(width: context.layout.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          displayName,
                          style: context.textStyles.label.copyWith(
                            color: context.colors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (hasTag) ...[
                        const SizedBox(width: 6),
                        FluxerUserTag(label: tagText, iconUrl: tagIcon),
                      ],
                    ],
                  ),
                  if (subprofile != null || hasGlobalName)
                    Text(
                      user.username,
                      style: context.textStyles.bodySmall.copyWith(
                        color: context.colors.textTertiary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
