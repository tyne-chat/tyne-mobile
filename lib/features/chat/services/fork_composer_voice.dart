import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/services/composer_context.dart';

/// Starts a hands-free voice message from the attachment menu or panel.
extension ForkComposerVoice on ComposerContext {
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
