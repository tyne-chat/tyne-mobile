// Fork: what screen readers say and offer for a message's persona and server
// command. Upstream's message semantics (3c4ed00658) make each message one
// screen reader stop and hide the author header, where the persona badge and
// the command chip sit, so the fork adds them to the message's label and
// actions instead (tyne-chat/tyne#1117).

import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/permissions/channel_permission_cache_provider.dart';
import 'package:fluxer_app/core/permissions/permission.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/guild_commands/presentation/guild_command_chip.dart';
import 'package:fluxer_app/features/guild_commands/providers/guild_commands_providers.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/l10n_fork/fork_localizations_x.dart';

/// The author as the message's label says it: the persona's tag after the
/// name, then the server command that made the message, as the header shows
/// them ("Ash, The Moonbells, Made with /roll").
String forkMessageSemanticAuthor(
  Message message,
  String author,
  FluxerLocalizations l10n,
) {
  final String? tag = message.isPersona ? message.personaTag?.trim() : null;
  final String? command = message.commandName;
  return <String>[
    author,
    if (tag != null && tag.isNotEmpty) tag,
    if (command != null && command.isNotEmpty)
      l10n.fork.guildCommandMadeWith(command),
  ].join(', ');
}

/// "Account: Moonbells" on a persona message: opens the profile of the
/// account the persona belongs to, as a tap on the persona badge does. It goes
/// right after upstream's "View Ash's profile", which opens the persona's.
Map<CustomSemanticsAction, VoidCallback> forkMessageAccountAction(
  Message message,
  FluxerLocalizations l10n, {
  required VoidCallback openAccountProfile,
}) {
  if (!message.isPersona || message.authorName.isEmpty) {
    return const <CustomSemanticsAction, VoidCallback>{};
  }
  return <CustomSemanticsAction, VoidCallback>{
    CustomSemanticsAction(
      label: l10n.fork.messageA11yAccount(message.authorName),
    ): openAccountProfile,
  };
}

/// "Edit /roll" on a message made by a server command, for people who may
/// edit the command, as the command chip's long press offers. It goes right
/// after upstream's "Edit".
///
/// Whether to offer it is decided from what is already loaded, so building the
/// actions makes no request: the permissions in the message's channel, and the
/// command's creator once the community's commands are loaded. Activating it
/// checks again from the server's data, as the chip does.
Map<CustomSemanticsAction, VoidCallback> forkMessageCommandActions(
  BuildContext context,
  WidgetRef ref,
  Message message,
  FluxerLocalizations l10n,
) {
  final String? commandId = message.commandId;
  final String? name = message.commandName;
  if (commandId == null ||
      message.commandGuildId == null ||
      name == null ||
      name.isEmpty ||
      !_mayEditCommand(ref, message, commandId)) {
    return const <CustomSemanticsAction, VoidCallback>{};
  }
  return <CustomSemanticsAction, VoidCallback>{
    CustomSemanticsAction(label: l10n.fork.guildCommandEdit(name)): () =>
        unawaited(openEditableGuildCommandOf(context, ref, message)),
  };
}

bool _mayEditCommand(WidgetRef ref, Message message, String commandId) {
  final String? accountUserId = accountUserIdOrNull(ref);
  if (accountUserId == null) {
    return false;
  }
  final int permissions =
      ref.read(
        channelPermissionCacheProvider(accountUserId),
      )[message.channelId] ??
      0;
  if (permissions & Permission.manageCommands.value != 0) {
    return true;
  }
  if (permissions & Permission.createCommands.value == 0) {
    return false;
  }
  final String? creatorId = ref
      .read(guildCommandsProvider.notifier)
      .findById(commandId)
      ?.creatorId;
  // Commands not loaded yet: offer it, and let the check on activation decide.
  return creatorId == null || creatorId == ref.read(currentUserIdProvider);
}
