import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/ui/bottom_sheet/fluxer_confirm_sheet.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';

Future<bool?> showRemoveAllReactionsConfirmSheet(
  BuildContext context,
  WidgetRef ref, {
  required String messageId,
}) {
  final l10n = FluxerLocalizations.of(context);
  // Fork: read before the sheet opens: the caller (a message row or a search
  // result) can unmount while it is open, and its WidgetRef with it
  // (tyne-chat/tyne#946).
  final ChatViewModel chat = ref.read(chatViewModelProvider.notifier);
  return FluxerConfirmSheet.show(
    context,
    title: l10n.chatMessageRemoveAllReactionsConfirmTitle,
    description: l10n.chatMessageRemoveAllReactionsConfirmDescription,
    confirmLabel: l10n.chatMessageRemoveAllReactions,
    isDanger: true,
    onConfirm: () {
      unawaited(chat.removeAllReactionsOnMessage(messageId));
    },
  );
}
