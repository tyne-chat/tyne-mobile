import 'dart:async';

import 'package:cross_file/cross_file.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/platform/fluxer_platform.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/features/channels/providers/channel_providers.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/composer/upload_drop/drop_card.dart';
import 'package:fluxer_app/features/chat/providers/composer/watch_provider.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/providers/slowmode/blocked_provider.dart';
import 'package:fluxer_app/features/chat/providers/upload/cloud_upload_controller.dart';
import 'package:fluxer_app/features/chat/providers/upload/user_upload_limits_provider.dart';
// ignore: unused_import // Fork: upstream's import, unused since the fork's changes.
import 'package:fluxer_app/features/chat/utils/attachments/file_upload_constants.dart';
import 'package:fluxer_app/features/chat/utils/attachments/file_upload_validation_l10n.dart';
import 'package:fluxer_app/features/chat/utils/attachments/file_upload_validator.dart';
import 'package:fluxer_app/features/chat/utils/composer/upload_file.dart';
import 'package:fluxer_app/features/favorites/presentation/widgets/upload/drop_zone.dart';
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
  final OverlayPortalController _portal = OverlayPortalController();
  bool _isDragging = false;
  bool _shiftHeld = false;

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKey);
    super.dispose();
  }

  bool _handleKey(KeyEvent event) {
    _syncShift();
    return false;
  }

  void _syncShift() {
    final bool held = HardwareKeyboard.instance.isShiftPressed;
    if (held != _shiftHeld && mounted) {
      setState(() => _shiftHeld = held);
    }
  }

  void _setDragging(bool dragging) {
    if (dragging == _isDragging) {
      return;
    }
    if (dragging) {
      HardwareKeyboard.instance.addHandler(_handleKey);
      _portal.show();
    } else {
      HardwareKeyboard.instance.removeHandler(_handleKey);
      _portal.hide();
    }
    setState(() {
      _isDragging = dragging;
      _shiftHeld = HardwareKeyboard.instance.isShiftPressed;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isDesktopFileDropSupported()) {
      return widget.child;
    }
    return DropTarget(
      onDragEntered: (DropEventDetails details) =>
          _setDragging(!isOverFavoritesDropZone(details.globalPosition)),
      onDragUpdated: (DropEventDetails details) {
        _setDragging(!isOverFavoritesDropZone(details.globalPosition));
        _syncShift();
      },
      onDragExited: (_) => _setDragging(false),
      onDragDone: (DropDoneDetails details) async {
        _setDragging(false);
        if (details.files.isEmpty ||
            isOverFavoritesDropZone(details.globalPosition)) {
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
      child: OverlayPortal(
        controller: _portal,
        overlayLocation: OverlayChildLocation.rootOverlay,
        overlayChildBuilder: (BuildContext overlayContext) => Positioned.fill(
          child: _UploadDropScrim(
            channelId: widget.channelId,
            shiftHeld: _shiftHeld,
          ),
        ),
        child: widget.child,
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

class _UploadDropScrim extends ConsumerWidget {
  const _UploadDropScrim({required this.channelId, required this.shiftHeld});

  static const double _kScrimOpacity = 0.7;

  final String channelId;
  final bool shiftHeld;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool slowBlocked =
        ref.watch(isSlowmodeBlockedProvider(channelId)).value ?? false;
    return IgnorePointer(
      child: ColoredBox(
        color: Colors.black.withValues(alpha: _kScrimOpacity),
        child: Center(
          child: UploadDropCard(
            destination: _destination(context, ref),
            shiftHeld: shiftHeld && !slowBlocked,
            slowmodeBlocked: slowBlocked,
          ),
        ),
      ),
    );
  }

  String _destination(BuildContext context, WidgetRef ref) {
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final ComposerWatch? dm = ref.watch(composerWatchProvider(channelId));
    if (dm != null) {
      final String? groupName = dm.name?.trim();
      if (dm.isGroup && groupName != null && groupName.isNotEmpty) {
        return groupName;
      }
      return dm.recipientDisplayName;
    }
    final String? name = ref.watch(channelByIdProvider(channelId)).value?.name;
    if (name == null || name.isEmpty) {
      return l10n.guildSettingsUnknownChannel;
    }
    return '#$name';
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
