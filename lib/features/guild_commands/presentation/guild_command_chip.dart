import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/permissions/channel_permission_cache_provider.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/channels/providers/channel_providers.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/messages/message_double_tap_exemption.dart';
import 'package:fluxer_app/features/guild_commands/providers/guild_command_editing.dart';
import 'package:fluxer_app/features/guild_commands/providers/guild_commands_providers.dart';
import 'package:fluxer_app/features/guilds/providers/guild_permissions_provider.dart';
import 'package:fluxer_app/features/settings/domain/guild/guild_settings_tab.dart';
import 'package:fluxer_app/features/ui/action_menu/fluxer_action_menu.dart';
import 'package:fluxer_app/features/ui/tappable/fluxer_gesture_detector.dart';
import 'package:fluxer_app/features/ui/toast/fluxer_toast.dart';
import 'package:fluxer_app/features/ui/toast/toast_provider.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/l10n_fork/fork_localizations_x.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_dart/export.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Fork: the `/name` chip after the timestamp of a message made by a server
/// command. A tap puts `/name ` in an empty message box; a long press offers
/// the command's editor to those who may change it.
class GuildCommandChip extends ConsumerWidget {
  const GuildCommandChip({required this.message, super.key});

  final Message message;

  Future<GuildCommandResponseSchema?> _usable(WidgetRef ref) async {
    final GuildCommandsNotifier commands = ref.read(
      guildCommandsProvider.notifier,
    );
    await commands.ensureLoaded();
    if (!ref.context.mounted) {
      return null;
    }
    final GuildCommandResponseSchema? command = commands.resolve(
      message.commandName!,
      channelGuildId: ref
          .read(channelByIdProvider(message.channelId))
          .value
          ?.guildId,
      channelPermissionBits:
          ref.read(
            channelPermissionCacheProvider(readAccountUserId(ref)),
          )[message.channelId] ??
          0,
    );
    return command?.id == message.commandId ? command : null;
  }

  Future<void> _onTap(BuildContext context, WidgetRef ref) async {
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final GuildCommandResponseSchema? command = await _usable(ref);
    if (!context.mounted) {
      return;
    }
    if (command != null) {
      ref
          .read(pendingGuildCommandInsertProvider.notifier)
          .emit(message.channelId, command.name);
      return;
    }
    ref
        .read(toastProvider.notifier)
        .show(
          FluxerToast(
            message: l10n.fork.guildCommandMadeWith(message.commandName!),
          ),
        );
  }

  Future<void> _onLongPress(
    BuildContext context,
    WidgetRef ref,
    Offset position,
  ) async {
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final String guildId = message.commandGuildId!;
    final GuildCommandResponseSchema? command = await editableGuildCommandOf(
      context,
      ref,
      message,
    );
    if (command == null || !context.mounted) {
      return;
    }
    final GuildCommandEditRequest editRequest = ref.read(
      guildCommandEditRequestProvider.notifier,
    );
    final GoRouter router = GoRouter.of(context);
    await FluxerActionMenu.show(
      context,
      position: position,
      builder: (BuildContext menuContext, VoidCallback close) => <Widget>[
        FluxerMenuItem(
          label: l10n.fork.guildCommandEdit(command.name),
          icon: PhosphorIconsBold.pencilSimple,
          onPressed: () {
            close();
            editRequest.request(guildId, command.id);
            unawaited(
              router.push(
                guildSettingsTabPath(guildId, GuildSettingsTab.commands),
              ),
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MessageDoubleTapExempt(
      child: FluxerGestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => unawaited(_onTap(context, ref)),
        onLongPressStart: (LongPressStartDetails details) =>
            unawaited(_onLongPress(context, ref, details.globalPosition)),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
          decoration: BoxDecoration(
            color: context.colors.backgroundSecondary,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            '/${message.commandName}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textStyles.timestamp.copyWith(
              color: context.colors.textLink,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

/// The command [message] was made with, if the current user may edit it:
/// checked against the community's commands and the user's permissions there.
Future<GuildCommandResponseSchema?> editableGuildCommandOf(
  BuildContext context,
  WidgetRef ref,
  Message message,
) async {
  final GuildCommandsNotifier commands = ref.read(
    guildCommandsProvider.notifier,
  );
  final permissionsNotifier = ref.read(
    guildPermissionsProvider(readAccountUserId(ref)).notifier,
  );
  await commands.ensureLoaded();
  final int permissions = await permissionsNotifier.getPermissions(
    message.commandGuildId!,
  );
  if (!context.mounted) {
    return null;
  }
  final GuildCommandResponseSchema? command = commands.findById(
    message.commandId!,
  );
  if (command == null ||
      !canEditGuildCommand(
        permissions: permissions,
        creatorId: command.creatorId,
        currentUserId: ref.read(currentUserIdProvider),
      )) {
    return null;
  }
  return command;
}

/// Opens the command [message] was made with in its community's Commands
/// settings tab, if the current user may edit it; the screen reader action
/// "Edit /name" on the message (tyne-chat/tyne#1117).
Future<void> openEditableGuildCommandOf(
  BuildContext context,
  WidgetRef ref,
  Message message,
) async {
  final GuildCommandResponseSchema? command = await editableGuildCommandOf(
    context,
    ref,
    message,
  );
  if (command == null || !context.mounted) {
    return;
  }
  final String guildId = message.commandGuildId!;
  ref
      .read(guildCommandEditRequestProvider.notifier)
      .request(guildId, command.id);
  unawaited(
    GoRouter.of(
      context,
    ).push(guildSettingsTabPath(guildId, GuildSettingsTab.commands)),
  );
}
