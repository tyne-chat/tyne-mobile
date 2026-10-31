import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/services/composer_context.dart';
import 'package:fluxer_app/features/guild_commands/providers/guild_command_editing.dart';
import 'package:fluxer_app/features/ui/ui.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/l10n_fork/fork_localizations_x.dart';

/// Server commands in the composer (lib/features/guild_commands/AGENTS.md).
extension ForkComposerGuildCommand on ComposerContext {
  /// A chip was tapped: `/name ` goes in the message box, if that is empty.
  void forkInsertGuildCommand(GuildCommandInsert pending) {
    ref.read(pendingGuildCommandInsertProvider.notifier).consume();
    final String channelId = ref.read(
      chatViewModelProvider.select((s) => s.channelId),
    );
    if (pending.channelId != channelId) {
      return;
    }
    if (controller.toWireText().isNotEmpty || slashSession.isActive) {
      ref
          .read(toastProvider.notifier)
          .show(
            FluxerToast(
              message: FluxerLocalizations.of(
                context,
              ).fork.guildCommandClearBox(pending.name),
            ),
          );
      return;
    }
    final String text = '/${pending.name} ';
    controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    ref.read(chatViewModelProvider.notifier).updateMessageText(text);
    focusNode.requestFocus();
  }
}
