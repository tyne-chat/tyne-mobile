import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/services/composer_context.dart';

/// Starts a hands-free voice message from the attachment menu or panel.
extension ForkComposerVoice on ComposerContext {
  /// Whether this composer is the one on screen, for the attachment panel's
  /// voice button: a page fading out or kept underneath is not
  /// (tyne-chat/tyne#1047).
  bool forkIsVoiceTargetOnScreen() {
    if (!mounted) {
      return false;
    }
    return ModalRoute.isCurrentOf(context) ?? true;
  }

  Future<void> forkStartLockedVoiceRecording() async {
    if (!mounted) {
      return;
    }
    final String targetChannelId = ref.read(
      chatViewModelProvider.select((s) => s.channelId),
    );
    await voiceRecording.startLocked(
      context: context,
      channelId: targetChannelId,
    );
  }
}
