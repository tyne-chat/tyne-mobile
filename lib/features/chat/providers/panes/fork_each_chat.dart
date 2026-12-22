// Fork: upstream's split view gives the side pane a chat view model of its own, and a provider's `ref`
// reads the main pane's. An event that changes messages on screen goes to every pane through this, as
// upstream's `gateway_provider.dart` does for its own events.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/providers/panes/open_chats_provider.dart';

/// Calls [action] with the chat view model of each open pane.
void forkForEachChat(Ref ref, void Function(ChatViewModel chat) action) {
  for (final ProviderContainer chat
      in ref.read(chatPanesProvider.notifier).all) {
    action(chat.read(chatViewModelProvider.notifier));
  }
}
