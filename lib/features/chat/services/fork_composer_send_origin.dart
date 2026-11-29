import 'package:fluxer_app/core/api/fork_session_request_guard.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/domain/pending_attachment.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/providers/pickers/pending_composer_sticker_provider.dart';
import 'package:fluxer_app/features/chat/providers/upload/cloud_upload_controller.dart';
import 'package:fluxer_app/features/chat/services/composer_context.dart';

/// A send started in the composer belongs to the account, session, channel and
/// reply it was started from: a send held for the personas, or waiting on a
/// confirmation, goes out only if the composer still shows that draft, and the
/// view model gets the origin with the send ([forkRunWithCapturedSendOrigin],
/// tyne-chat/tyne#955).
extension ForkComposerSendOrigin on ComposerContext {
  ForkCapturedComposerSendOrigin forkCaptureComposerSendOrigin(
    String channelId,
  ) {
    final ChatViewState chatState = ref.read(chatViewModelProvider);
    final Message? replyingTo = chatState.channelId == channelId
        ? chatState.replyingTo
        : null;
    final bool replyMentioning =
        chatState.channelId != channelId || chatState.replyMentioning;
    return (
      channelId: channelId,
      userId: accountUserIdOrNull(ref),
      sessionEpoch: ref.read(forkAuthSessionEpochProvider),
      replyingTo: replyingTo,
      replyMentioning: replyMentioning,
    );
  }

  bool forkMatchesComposerSendOrigin(ForkCapturedComposerSendOrigin origin) =>
      mounted &&
      accountUserIdOrNull(ref) == origin.userId &&
      ref.read(forkAuthSessionEpochProvider) == origin.sessionEpoch &&
      ref.read(chatViewModelProvider).channelId == origin.channelId;

  List<int> forkStagedAttachmentIds(ForkCapturedComposerSendOrigin origin) {
    final String? userKey = origin.userId;
    if (userKey == null || userKey.isEmpty) {
      return const <int>[];
    }
    return ref
        .read(cloudUploadControllerProvider(userKey, origin.channelId))
        .items
        .map((PendingAttachment a) => a.id)
        .toList();
  }

  bool forkMatchesHeldComposerSend(
    ForkCapturedComposerSendOrigin origin, {
    required String expectedWireText,
    required bool expectedSlashActive,
    List<int>? expectedAttachmentIds,
    bool checkPendingSticker = false,
    String? expectedPendingStickerId,
  }) {
    if (!forkMatchesComposerSendOrigin(origin)) {
      return false;
    }
    final ChatViewState chatState = ref.read(chatViewModelProvider);
    final Object? originReplyRaw = origin.replyingTo;
    final String? originReplyId = originReplyRaw is Message
        ? originReplyRaw.id
        : null;
    if (chatState.editingMessage != null ||
        chatState.replyingTo?.id != originReplyId) {
      return false;
    }
    if (origin.replyingTo != null &&
        chatState.replyMentioning != origin.replyMentioning) {
      return false;
    }
    if (slashSession.isActive != expectedSlashActive) {
      return false;
    }
    final String currentWireText = slashSession.isActive
        ? slashSession.toWireText()
        : send.sendableWireText();
    if (currentWireText != expectedWireText) {
      return false;
    }
    if (expectedAttachmentIds != null &&
        !_forkIntListsEqual(
          forkStagedAttachmentIds(origin),
          expectedAttachmentIds,
        )) {
      return false;
    }
    if (checkPendingSticker &&
        ref.read(pendingComposerStickerProvider)[origin.channelId]?.id !=
            expectedPendingStickerId) {
      return false;
    }
    return true;
  }
}

bool _forkIntListsEqual(List<int> a, List<int> b) {
  if (a.length != b.length) {
    return false;
  }
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) {
      return false;
    }
  }
  return true;
}
