import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/features/chat/domain/fullscreen_video_launch_context.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/presentation/sheets/delete_message_confirm_sheet.dart';
import 'package:fluxer_app/features/chat/presentation/sheets/message_debug_sheet.dart';
import 'package:fluxer_app/features/chat/presentation/sheets/message_reactions_sheet.dart';
import 'package:fluxer_app/features/chat/presentation/sheets/remove_all_reactions_confirm_sheet.dart';
import 'package:fluxer_app/features/chat/presentation/sheets/remove_reactions_sheet.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/message_actions/message_bottom_sheet.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/message_actions/quick_reaction_row.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/pickers/expression_picker.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/providers/pickers/expression_usage_provider.dart';
import 'package:fluxer_app/features/chat/utils/messages/message_link.dart';
import 'package:fluxer_app/features/chat/utils/messages/system_message_text.dart';
import 'package:fluxer_app/features/settings/providers/view_models/user_settings_view_model.dart';
import 'package:fluxer_app/features/ui/emoji_picker/fluxer_emoji_picker_sheet.dart';
import 'package:fluxer_app/features/ui/emoji_picker/fluxer_selected_emoji.dart';
import 'package:fluxer_app/features/ui/tappable/fluxer_key_modifiers.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/providers/guild_user_display_provider.dart';
import 'package:fluxer_app/shared/utils/clipboard_utils.dart';

// Fork imports.
// ignore: directives_ordering
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/messages/message_confirm_preview.dart';
import 'package:fluxer_app/features/ui/bottom_sheet/fluxer_confirm_sheet.dart';

Future<void> showSystemMessageActionsSheet(
  BuildContext context,
  WidgetRef ref, {
  required Message message,
  required String? guildId,
  required bool isDmChannel,
  required bool canDelete,
  required bool canAddReactions,
  required bool canManageMessages,
  required String? currentUserId,
}) async {
  final developerMode = ref.read(
    userSettingsViewModelProvider.select((s) => s.developerMode),
  );
  // Fork: pre-capture notifier before awaiting the sheet so quick reactions and
  // deletions succeed even if the originating chat host unmounts (tyne#946).
  final ChatViewModel chatNotifier = ref.read(chatViewModelProvider.notifier);
  final action = await showMessageBottomSheet(
    context,
    message: message,
    isOwnMessage: currentUserId != null && message.authorId == currentUserId,
    isDmChannel: isDmChannel,
    canDelete: canDelete,
    canReport: false,
    canAddReactions: canAddReactions,
    canPinMessage: false,
    canManageMessages: canManageMessages,
    canSendMessages: false,
    developerMode: developerMode,
    quickReactionChannelId: message.channelId,
    quickReactionGuildId: guildId,
    onQuickReaction: (item) =>
        _forkToggleQuickReaction(chatNotifier, message, item),
  );
  if (action == null) {
    return;
  }
  if (action == MessageAction.delete) {
    unawaited(
      _forkConfirmDeleteSystemMessage(
        chatNotifier,
        message: message,
        guildId: guildId,
      ),
    );
    return;
  }
  if (!context.mounted || !ref.context.mounted) {
    return;
  }
  handleSystemMessageAction(
    context,
    ref,
    action: action,
    message: message,
    guildId: guildId,
    currentUserId: currentUserId,
    forkChatNotifier: chatNotifier,
  );
}

void handleSystemMessageAction(
  BuildContext context,
  WidgetRef ref, {
  required MessageAction action,
  required Message message,
  required String? guildId,
  required String? currentUserId,
  // Fork: read before the sheet was awaited, for when its host has unmounted (tyne#946).
  ChatViewModel? forkChatNotifier,
  FluxerKeyModifiers modifiers = FluxerKeyModifiers.none,
}) {
  if (action == MessageAction.delete) {
    if (modifiers.shift) {
      unawaited(
        ref.read(chatViewModelProvider.notifier).deleteMessage(message.id),
      );
      return;
    }
    // Fork: confirm without reading ref, which may belong to an unmounted host (tyne#946).
    if (forkChatNotifier != null) {
      unawaited(
        _forkConfirmDeleteSystemMessage(
          forkChatNotifier,
          message: message,
          guildId: guildId,
        ),
      );
      return;
    }
    unawaited(
      showDeleteMessageConfirmSheet(
        null,
        ref,
        message: message,
        guildId: guildId,
      ),
    );
    return;
  }
  switch (action) {
    case MessageAction.addReaction:
      final ChatViewModel reactionNotifier =
          forkChatNotifier ?? ref.read(chatViewModelProvider.notifier);
      unawaited(
        FluxerEmojiPickerSheet.show(
          context,
          channelId: message.channelId,
          visibleTabs: const [ExpressionPickerTab.emojis],
          usageHistory: EmojiUsageHistory.reaction,
          onEmojiSelected: (emoji) =>
              _forkToggleReactionFromEmoji(reactionNotifier, message, emoji),
        ),
      );
    case MessageAction.viewReactions:
      unawaited(showMessageReactionsSheet(context, message: message));
    case MessageAction.removeReactions:
      unawaited(showRemoveReactionsSheet(context, ref, message: message));
    case MessageAction.removeAllReactions:
      unawaited(
        showRemoveAllReactionsConfirmSheet(context, ref, messageId: message.id),
      );
    case MessageAction.markAsUnread:
      unawaited(
        ref.read(chatViewModelProvider.notifier).markMessageUnread(message.id),
      );
    case MessageAction.copyMessageLink:
      unawaited(
        copyToClipboard(
          context: context,
          value: messageLink(
            channelId: message.channelId,
            messageId: message.id,
            guildId: guildId,
          ),
        ),
      );
    case MessageAction.copyText:
      final String? mentionedUserName = message.mentionedUserIds.isEmpty
          ? null
          : watchMentionUserDisplayName(
              ref: ref,
              userId: message.mentionedUserIds.first,
              channelId: message.channelId,
            );
      final String authorName = watchMessageAuthorDisplay(
        ref: ref,
        message: message,
        guildId: guildId,
        currentUserId: currentUserId,
      ).displayName;
      final String? systemText = stringifySystemMessage(
        l10n: FluxerLocalizations.of(context),
        message: message,
        authorName: authorName,
        mentionedUserName: mentionedUserName,
        currentUserId: currentUserId,
      );
      unawaited(
        copyToClipboard(context: context, value: systemText ?? message.content),
      );
    case MessageAction.copyMessageId:
      unawaited(copyToClipboard(context: context, value: message.id));
    case MessageAction.debugMessage:
      unawaited(showMessageDebugSheet(context, message: message));
    case MessageAction.speak:
    case MessageAction.translate:
      unawaited(
        dispatchMessageAction(
          ref: ref,
          context: context,
          message: message,
          action: action,
          callbacks: const MessageActionCallbacks(),
        ),
      );
    case MessageAction.delete:
      break;
    case MessageAction.reply:
    case MessageAction.forward:
    case MessageAction.edit:
    case MessageAction.changePersona:
    case MessageAction.pin:
    case MessageAction.publish:
    case MessageAction.bookmark:
    case MessageAction.suppressEmbeds:
    case MessageAction.copyEmbedText:
    case MessageAction.report:
    case MessageAction.retry:
    case MessageAction.deleteFailed:
    case MessageAction.createThread:
    case MessageAction.endPoll:
      break;
  }
}

void toggleSystemMessageQuickReaction(
  WidgetRef ref,
  Message message,
  QuickReactionItem item,
) {
  final notifier = ref.read(chatViewModelProvider.notifier);
  switch (item) {
    case UnicodeQuickReaction(:final emoji):
      unawaited(notifier.toggleReaction(message.id, emoji));
    case CustomQuickReaction(:final emoji):
      unawaited(
        notifier.toggleReaction(
          message.id,
          emoji.name,
          emojiId: emoji.id,
          animated: emoji.animated,
        ),
      );
  }
}

void toggleSystemMessageReactionFromEmoji(
  WidgetRef ref,
  Message message,
  FluxerSelectedEmoji emoji,
) {
  final notifier = ref.read(chatViewModelProvider.notifier);
  if (emoji.isCustom) {
    unawaited(
      notifier.toggleReaction(
        message.id,
        emoji.name,
        emojiId: emoji.emojiId,
        animated: emoji.animated,
      ),
    );
    return;
  }
  unawaited(notifier.toggleReaction(message.id, emoji.surrogates));
}

// Fork: tyne-chat/tyne#946 — pre-captured ChatViewModel helpers so system
// message quick reactions and delete confirmations survive caller unmount.

void _forkToggleQuickReaction(
  ChatViewModel notifier,
  Message message,
  QuickReactionItem item,
) {
  switch (item) {
    case UnicodeQuickReaction(:final emoji):
      unawaited(notifier.toggleReaction(message.id, emoji));
    case CustomQuickReaction(:final emoji):
      unawaited(
        notifier.toggleReaction(
          message.id,
          emoji.name,
          emojiId: emoji.id,
          animated: emoji.animated,
        ),
      );
  }
}

Future<void> _forkConfirmDeleteSystemMessage(
  ChatViewModel chatNotifier, {
  required Message message,
  String? guildId,
}) async {
  final BuildContext? root = rootNavigatorKey.currentContext;
  if (root == null || !root.mounted) {
    return;
  }
  final FluxerLocalizations l10n = FluxerLocalizations.of(root);
  final bool? confirmed = await FluxerConfirmSheet.show(
    root,
    title: l10n.chatMessageDeleteConfirmTitle,
    description: message.isCrossposted
        ? l10n.chatMessageDeletePublished
        : l10n.chatMessageDeleteConfirmDescription,
    body: MessageConfirmPreview(message: message, guildId: guildId),
    confirmLabel: l10n.chatMessageDelete,
    isDanger: true,
  );
  if (confirmed ?? false) {
    unawaited(chatNotifier.deleteMessage(message.id));
  }
}

void _forkToggleReactionFromEmoji(
  ChatViewModel notifier,
  Message message,
  FluxerSelectedEmoji emoji,
) {
  if (emoji.isCustom) {
    unawaited(
      notifier.toggleReaction(
        message.id,
        emoji.name,
        emojiId: emoji.emojiId,
        animated: emoji.animated,
      ),
    );
    return;
  }
  unawaited(notifier.toggleReaction(message.id, emoji.surrogates));
}
