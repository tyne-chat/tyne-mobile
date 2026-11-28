import 'dart:async';

import 'package:cross_file/cross_file.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/platform/fluxer_platform.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/providers/slowmode/slowmode_blocked_provider.dart';
import 'package:fluxer_app/features/chat/providers/upload/cloud_upload_controller.dart';
import 'package:fluxer_app/features/chat/providers/upload/user_upload_limits_provider.dart';
// ignore: unused_import // Fork: upstream's import, unused since the fork's changes.
import 'package:fluxer_app/features/chat/utils/attachments/file_upload_constants.dart';
import 'package:fluxer_app/features/chat/utils/attachments/file_upload_validation_l10n.dart';
import 'package:fluxer_app/features/chat/utils/attachments/file_upload_validator.dart';
import 'package:fluxer_app/features/chat/utils/composer/composer_upload_file.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/utils/api_error_presentation.dart';

// Fork imports.
// ignore: directives_ordering // Fork: keep fork imports below upstream imports.
import 'package:fluxer_app/core/api/fork_session_request_guard.dart';
import 'package:fluxer_app/core/limits/instance_limit_provider.dart';
import 'package:fluxer_app/core/limits/limit_key.dart';
import 'package:fluxer_app/features/chat/domain/pending_attachment.dart';
import 'package:fluxer_app/features/chat/utils/composer/composer_persona_resolution.dart';

bool _isDesktopFileDropSupported() {
  return isFluxerDesktopOs;
}

class UploadDropOverlay extends ConsumerStatefulWidget {
  const UploadDropOverlay({
    required this.channelId,
    required this.child,
    super.key,
  });

  final String channelId;
  final Widget child;

  @override
  ConsumerState<UploadDropOverlay> createState() => _UploadDropOverlayState();
}

class _UploadDropOverlayState extends ConsumerState<UploadDropOverlay> {
  bool _isDragging = false;

  @override
  Widget build(BuildContext context) {
    if (!_isDesktopFileDropSupported()) {
      return widget.child;
    }
    return DropTarget(
      onDragEntered: (_) {
        setState(() => _isDragging = true);
      },
      onDragExited: (_) {
        setState(() => _isDragging = false);
      },
      onDragDone: (DropDoneDetails details) async {
        setState(() => _isDragging = false);
        if (details.files.isEmpty) {
          return;
        }
        final List<XFile> files = <XFile>[
          for (final DropItem d in details.files) d,
        ];
        final bool shiftHeldAtDrop = HardwareKeyboard.instance.isShiftPressed;
        final bool slowBlockedAtDrop =
            ref.read(isSlowmodeBlockedProvider(widget.channelId)).value ??
            false;
        final ChatViewState originChatState = ref.read(chatViewModelProvider);
        final String? draftTextAtDrop =
            originChatState.channelId == widget.channelId
            ? originChatState.messageText
            : null;
        final String? originReplyId =
            originChatState.channelId == widget.channelId
            ? originChatState.replyingTo?.id
            : null;
        final ForkCapturedComposerSendOrigin forkOrigin = (
          channelId: widget.channelId,
          userId: accountUserIdOrNull(ref),
          sessionEpoch: ref.read(forkAuthSessionEpochProvider),
          replyingTo: originChatState.channelId == widget.channelId
              ? originChatState.replyingTo
              : null,
          replyMentioning:
              originChatState.channelId != widget.channelId ||
              originChatState.replyMentioning,
        );
        final ProviderContainer container = ProviderScope.containerOf(
          context,
          listen: false,
        );
        final String? originUserId = forkOrigin.userId;
        if (originUserId == null || originUserId.isEmpty) {
          return;
        }
        final CloudUploadController uploadNotifier = ref.read(
          cloudUploadControllerProvider(
            originUserId,
            widget.channelId,
          ).notifier,
        );
        bool sessionMatches() {
          try {
            return accountUserIdOrNull(container) == forkOrigin.userId &&
                container.read(forkAuthSessionEpochProvider) ==
                    forkOrigin.sessionEpoch;
          } on Object catch (_) {
            return false;
          }
        }

        List<int> currentAttachmentIds() => <int>[
          for (final PendingAttachment item
              in ref
                  .read(
                    cloudUploadControllerProvider(
                      originUserId,
                      forkOrigin.channelId,
                    ),
                  )
                  .items)
            item.id,
        ];
        final List<int> initialAttachmentIds = currentAttachmentIds();
        final List<int> createdIds = <int>[];
        final (FileUploadValidationResult result, _) = await uploadNotifier
            .forkAddFilesReturningIds(
              composerUploadFiles(files),
              forkSessionEpoch: forkOrigin.sessionEpoch,
              liveCreatedIdsOut: createdIds,
            );
        if (!sessionMatches()) {
          uploadNotifier.forkCancelAttachmentsByIds(createdIds);
          return;
        }
        if (!mounted ||
            !context.mounted ||
            widget.channelId != forkOrigin.channelId) {
          return;
        }
        _maybeToastValidation(context, ref, result);
        final bool slowBlocked =
            slowBlockedAtDrop ||
            (ref.read(isSlowmodeBlockedProvider(widget.channelId)).value ??
                false);
        final bool directSend = shiftHeldAtDrop && !slowBlocked;
        final List<int> expectedAttachmentIds = <int>[
          ...initialAttachmentIds,
          ...createdIds,
        ];
        final ChatViewState chatStateAfterUpload = ref.read(
          chatViewModelProvider,
        );
        if (directSend &&
            draftTextAtDrop != null &&
            result.isValid &&
            files.isNotEmpty &&
            createdIds.isNotEmpty &&
            _forkIntListsEqual(currentAttachmentIds(), expectedAttachmentIds) &&
            context.mounted &&
            chatStateAfterUpload.channelId == forkOrigin.channelId &&
            chatStateAfterUpload.messageText == draftTextAtDrop &&
            chatStateAfterUpload.replyingTo?.id == originReplyId &&
            chatStateAfterUpload.editingMessage ==
                originChatState.editingMessage) {
          bool isDirectDropOriginValid() {
            if (!mounted ||
                !sessionMatches() ||
                widget.channelId != forkOrigin.channelId) {
              return false;
            }
            if (!_forkIntListsEqual(
              currentAttachmentIds(),
              expectedAttachmentIds,
            )) {
              return false;
            }
            final bool nowSlowBlocked =
                ref.read(isSlowmodeBlockedProvider(widget.channelId)).value ??
                false;
            final ChatViewState cur = ref.read(chatViewModelProvider);
            return !nowSlowBlocked &&
                cur.channelId == forkOrigin.channelId &&
                cur.messageText == draftTextAtDrop &&
                cur.replyingTo?.id == originReplyId &&
                cur.editingMessage == originChatState.editingMessage;
          }

          final resolution = await resolveOutgoingPersona(
            ref: ref,
            rawText: draftTextAtDrop,
            channelId: forkOrigin.channelId,
            allowEmptyContent: true,
            canProceed: isDirectDropOriginValid,
            canRetryAsAccount: isDirectDropOriginValid,
          );
          if (!sessionMatches()) {
            uploadNotifier.forkCancelAttachmentsByIds(createdIds);
            return;
          }
          // Held until the personas load or aborted by draft/channel change: files stay staged.
          if (!mounted || resolution == null || !isDirectDropOriginValid()) {
            return;
          }
          final ChatViewModel vm = ref.read(chatViewModelProvider.notifier);
          await forkRunWithCapturedSendOrigin(
            forkOrigin,
            () => vm.sendMessage(
              text: resolution.text.trim(),
              personaData: resolution.personaData,
            ),
          );
        }
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          if (_isDragging)
            Positioned.fill(
              child: _UploadDropHint(channelId: widget.channelId),
            ),
        ],
      ),
    );
  }

  void _maybeToastValidation(
    BuildContext context,
    WidgetRef ref,
    FileUploadValidationResult result,
  ) {
    final FileUploadValidationCopy? copy = fileUploadValidationCopy(
      FluxerLocalizations.of(context),
      result,
      maxAttachments: ref.read(
        instanceLimitProvider(LimitKeys.maxAttachmentsPerMessage),
      ),
      maxFileBytes: ref.read(maxAttachmentFileBytesProvider),
    );
    if (copy == null) {
      return;
    }
    unawaited(showErrorDialog(context, title: copy.title, body: copy.body));
  }
}

class _UploadDropHint extends ConsumerWidget {
  const _UploadDropHint({required this.channelId});

  final String channelId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final bool slowBlocked =
        ref.watch(isSlowmodeBlockedProvider(channelId)).value ?? false;
    final bool shiftHeld = HardwareKeyboard.instance.isShiftPressed;
    return Material(
      color: colors.backgroundPrimary.withValues(alpha: 0.72),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.upload_file, size: 56, color: colors.interactiveNormal),
            const SizedBox(height: 12),
            Text(
              slowBlocked && shiftHeld
                  ? l10n.chatAttachmentDropSlowmodeDisabled
                  : shiftHeld
                  ? l10n.chatAttachmentDropToSend
                  : l10n.chatAttachmentDropToUpload,
              style: context.textStyles.channelName.copyWith(
                color: colors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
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
