import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/features/chat/domain/favorite_meme.dart';
import 'package:fluxer_app/features/chat/domain/gif_selection.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/composer/channel_textarea.dart';
import 'package:fluxer_app/features/chat/providers/channel/message_permissions_provider.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/providers/pickers/expression_panel_provider.dart';
import 'package:fluxer_app/features/chat/providers/pickers/expression_usage_provider.dart';
import 'package:fluxer_app/features/chat/providers/pickers/pending_composer_sticker_provider.dart';
import 'package:fluxer_app/features/chat/providers/pickers/sticker_picker_provider.dart';
import 'package:fluxer_app/features/chat/providers/upload/cloud_upload_controller.dart';
import 'package:fluxer_app/features/chat/services/composer_context.dart';
import 'package:fluxer_app/features/chat/utils/composer/composer_scroll.dart';
import 'package:fluxer_app/features/favorites/domain/favorite_item.dart';
import 'package:fluxer_app/features/favorites/domain/favorite_target.dart';
import 'package:fluxer_app/features/favorites/domain/selection.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_dart/export.dart' as sdk;
import 'package:fluxer_markdown/fluxer_markdown.dart' show hasVisibleContent;

// Fork imports.
// ignore: directives_ordering
import 'package:fluxer_app/core/api/fork_session_request_guard.dart';
import 'package:fluxer_app/features/chat/services/fork_composer_send_origin.dart';
import 'package:fluxer_app/features/chat/utils/composer/composer_persona_resolution.dart';
import 'package:fluxer_app/features/chat/utils/composer/fork_sticker_staging.dart';
import 'package:fluxer_app/features/profile/providers/persona_providers.dart';

class ComposerExpressionInsert {
  ComposerExpressionInsert(this._ctx);

  final ComposerContext _ctx;

  BuildContext get context => _ctx.context;

  WidgetRef get ref => _ctx.ref;

  ChannelTextarea get widget => _ctx.widget;

  bool get mounted => _ctx.mounted;

  void setState(VoidCallback fn) => _ctx.setState(fn);

  void handleGifSelection(FluxerSelectedGif selection) {
    // Fork: the persona is resolved before an auto-sent GIF goes out, which is asynchronous.
    unawaited(_forkHandleGifSelection(selection));
  }

  Future<void> _forkHandleGifSelection(FluxerSelectedGif selection) async {
    if (selection.autoSend) {
      // Fork: a held send goes out only for the draft it started from
      // (tyne-chat/tyne#955).
      final ForkCapturedComposerSendOrigin forkOrigin = _ctx
          .forkCaptureComposerSendOrigin(
            ref.read(chatViewModelProvider).channelId,
          );
      final String expectedWireText = _ctx.send.sendableWireText();
      final bool expectedSlashActive = _ctx.slashSession.isActive;
      final List<int> expectedAttachmentIds = _ctx.forkStagedAttachmentIds(
        forkOrigin,
      );
      bool canRetryHeldGifSend() => _ctx.forkMatchesHeldComposerSend(
        forkOrigin,
        expectedWireText: expectedWireText,
        expectedSlashActive: expectedSlashActive,
        expectedAttachmentIds: expectedAttachmentIds,
      );
      final resolution = await resolveOutgoingPersona(
        ref: ref,
        rawText: expectedWireText,
        channelId: forkOrigin.channelId,
        allowEmptyContent: true,
        canProceed: canRetryHeldGifSend,
        canRetryAsAccount: canRetryHeldGifSend,
        onSendAsAccount: () {
          if (mounted && canRetryHeldGifSend()) {
            final PersonaSendAsAccountOnce sendAsOnce = ref.read(
              personaSendAsAccountOnceProvider.notifier,
            );
            unawaited(
              _forkHandleGifSelection(selection).whenComplete(() {
                try {
                  sendAsOnce.forkClear(forkOrigin.channelId);
                } on Object catch (_) {}
              }),
            );
          }
          return null;
        },
      );
      if (!ref.context.mounted ||
          resolution == null ||
          !canRetryHeldGifSend()) {
        return;
      }
      clearSlashSession();
      _ctx.controller.clear();
      final ChatViewModel vm = ref.read(chatViewModelProvider.notifier)
        ..updateMessageText('');
      unawaited(
        forkRunWithCapturedSendOrigin(
          forkOrigin,
          () => vm.sendStandaloneMessage(
            selection.url,
            personaData: resolution.personaData,
          ),
        ),
      );
      return;
    }

    _insertGifUrl(selection.url);
    _ctx.focusNode.requestFocus();
  }

  void handleStickerSelection(StickerEntry sticker) {
    final ChatViewState chatState = ref.read(chatViewModelProvider);
    final String channelId = chatState.channelId;
    final bool hasDraft =
        _ctx.slashSession.isActive ||
        chatState.editingMessage != null ||
        hasVisibleContent(_ctx.send.sendableWireText());
    final bool hasAttachments = ref
        .read(cloudUploadControllerProvider(readAccountUserId(ref), channelId))
        .items
        .isNotEmpty;
    // Fork: a draft of only a persona's tags does not hold the sticker back;
    // it goes out as that persona.
    if ((hasDraft || hasAttachments) &&
        _forkStagesSelectedSticker(chatState, hasAttachments)) {
      ref
          .read(pendingComposerStickerProvider.notifier)
          .stage(channelId, sticker);
    } else {
      ref.read(pendingComposerStickerProvider.notifier).clear(channelId);
      // Fork: the persona is resolved before the sticker goes out, which is asynchronous.
      unawaited(_forkHandleStickerSelection(sticker));
    }
    ref.read(expressionPanelProvider.notifier).close();
    _ctx.focusNode.requestFocus();
  }

  Future<void> _forkHandleStickerSelection(StickerEntry sticker) async {
    // Fork: a held send goes out only for the draft it started from
    // (tyne-chat/tyne#955).
    final ForkCapturedComposerSendOrigin forkOrigin = _ctx
        .forkCaptureComposerSendOrigin(
          ref.read(chatViewModelProvider).channelId,
        );
    final String expectedWireText = _ctx.send.sendableWireText();
    final bool expectedSlashActive = _ctx.slashSession.isActive;
    final List<int> expectedAttachmentIds = _ctx.forkStagedAttachmentIds(
      forkOrigin,
    );
    bool canRetryHeldStickerSend() => _ctx.forkMatchesHeldComposerSend(
      forkOrigin,
      expectedWireText: expectedWireText,
      expectedSlashActive: expectedSlashActive,
      expectedAttachmentIds: expectedAttachmentIds,
      checkPendingSticker: true,
    );
    final resolution = await resolveOutgoingPersona(
      ref: ref,
      rawText: expectedWireText,
      channelId: forkOrigin.channelId,
      allowEmptyContent: true,
      canProceed: canRetryHeldStickerSend,
      canRetryAsAccount: canRetryHeldStickerSend,
      onSendAsAccount: () {
        if (mounted && canRetryHeldStickerSend()) {
          final PersonaSendAsAccountOnce sendAsOnce = ref.read(
            personaSendAsAccountOnceProvider.notifier,
          );
          unawaited(
            _forkHandleStickerSelection(sticker).whenComplete(() {
              try {
                sendAsOnce.forkClear(forkOrigin.channelId);
              } on Object catch (_) {}
            }),
          );
        }
        return null;
      },
    );
    if (!ref.context.mounted ||
        resolution == null ||
        !canRetryHeldStickerSend()) {
      return;
    }
    clearSlashSession();
    _ctx.controller.clear();
    final ChatViewModel vm = ref.read(chatViewModelProvider.notifier)
      ..updateMessageText('');
    unawaited(
      forkRunWithCapturedSendOrigin(
        forkOrigin,
        () =>
            vm.sendStickerMessage(sticker, personaData: resolution.personaData),
      ),
    );
  }

  // Fork: whether a picked sticker waits for the draft; not when the draft is
  // only a persona's tags.
  bool _forkStagesSelectedSticker(
    ChatViewState chatState,
    bool hasAttachments,
  ) {
    final MyPersonasNotifier personasNotifier = ref.read(
      myPersonasProvider.notifier,
    );
    return forkShouldStageStickerSelection(
      slashSessionActive: _ctx.slashSession.isActive,
      isEditing: chatState.editingMessage != null,
      hasAttachments: hasAttachments,
      wireText: _ctx.send.sendableWireText(),
      loadedPersonas: ref.read(myPersonasProvider).asData?.value,
      knownTags: personasNotifier.knownTags,
      latchedPersonaId: ref
          .read(activePersonaProvider)
          .latchedIdFor(chatState.channelId),
    );
  }

  void handleFavoriteMemeSelection(FavoriteMemeSelection selection) {
    unawaited(_processFavoriteMemeSelection(selection));
  }

  Future<void> _processFavoriteMemeSelection(
    FavoriteMemeSelection selection,
  ) async {
    final meme = selection.meme;
    // Fork: a held send goes out only for the draft it started from
    // (tyne-chat/tyne#955).
    final ForkCapturedComposerSendOrigin? forkOrigin = selection.autoSend
        ? _ctx.forkCaptureComposerSendOrigin(
            ref.read(chatViewModelProvider).channelId,
          )
        : null;
    OutgoingMessageResolution? resolution;
    bool Function()? canRetryHeldMemeSend;
    if (selection.autoSend) {
      final String expectedWireText = _ctx.send.sendableWireText();
      final bool expectedSlashActive = _ctx.slashSession.isActive;
      final List<int> expectedAttachmentIds = _ctx.forkStagedAttachmentIds(
        forkOrigin!,
      );
      bool checkHeldMemeSend() => _ctx.forkMatchesHeldComposerSend(
        forkOrigin,
        expectedWireText: expectedWireText,
        expectedSlashActive: expectedSlashActive,
        expectedAttachmentIds: expectedAttachmentIds,
      );
      canRetryHeldMemeSend = checkHeldMemeSend;
      resolution = await resolveOutgoingPersona(
        ref: ref,
        rawText: expectedWireText,
        channelId: forkOrigin.channelId,
        allowEmptyContent: true,
        canProceed: checkHeldMemeSend,
        canRetryAsAccount: checkHeldMemeSend,
        onSendAsAccount: () {
          if (mounted && checkHeldMemeSend()) {
            final PersonaSendAsAccountOnce sendAsOnce = ref.read(
              personaSendAsAccountOnceProvider.notifier,
            );
            final String targetChannelId = forkOrigin.channelId;
            unawaited(
              _processFavoriteMemeSelection(selection).whenComplete(() {
                try {
                  sendAsOnce.forkClear(targetChannelId);
                } on Object catch (_) {}
              }),
            );
          }
          return null;
        },
      );
      if (!ref.context.mounted || resolution == null || !checkHeldMemeSend()) {
        return;
      }
    }
    if (!selection.autoSend) {
      _insertGifUrl(meme.shareUrl);
      _ctx.focusNode.requestFocus();
      return;
    }

    final expressionPanel = ref.read(expressionPanelProvider.notifier);
    final perms = await _currentPermissions();
    if (!ref.context.mounted || !(canRetryHeldMemeSend?.call() ?? false)) {
      return;
    }
    clearSlashSession();
    _ctx.controller.clear();
    ref.read(chatViewModelProvider.notifier).updateMessageText('');
    final ChatViewModel vm = ref.read(chatViewModelProvider.notifier);
    if (_hasProviderShareUrl(meme)) {
      await forkRunWithCapturedSendOrigin(
        forkOrigin!,
        () => vm.sendStandaloneMessage(
          meme.shareUrl,
          personaData: resolution?.personaData,
        ),
      );
    } else if (perms.canShowAttachControls && perms.canShowEmbedControls) {
      await forkRunWithCapturedSendOrigin(
        forkOrigin!,
        () => vm.sendFavoriteMemeMessage(
          meme,
          personaData: resolution?.personaData,
        ),
      );
    } else {
      _insertGifUrl(meme.url);
    }

    expressionPanel.close();
    if (mounted) {
      _ctx.focusNode.requestFocus();
    }
  }

  void handleFavoriteItemSelection(FavoriteItemSelection selection) {
    unawaited(_processFavoriteItemSelection(selection));
  }

  Future<void> _processFavoriteItemSelection(
    FavoriteItemSelection selection,
  ) async {
    final FavoriteItem item = selection.item;
    // Fork: an auto-sent favorite goes out as the draft's persona, and only for
    // the draft it was picked from (tyne-chat/tyne#1239).
    final _ForkHeldFavoriteSend? forkSend = selection.autoSend
        ? await _forkHoldFavoriteItemSend(selection)
        : null;
    if (!ref.context.mounted || (selection.autoSend && forkSend == null)) {
      return;
    }
    if (selection.autoSend) {
      clearSlashSession();
      _ctx.controller.clear();
      ref.read(chatViewModelProvider.notifier).updateMessageText('');
    }
    final bool asAttachment =
        item.sendAs == sdk.FavoriteItemResponseSendAsSendAs.attachment &&
        !item.optimistic &&
        selection.autoSend &&
        (await _currentPermissions()).canShowAttachControls;
    if (!mounted) {
      return;
    }
    if (asAttachment) {
      await _forkSendHeldFavorite(
        forkSend,
        ref.read(chatViewModelProvider.notifier),
        (ChatViewModel vm, Map<String, dynamic>? personaData) =>
            vm.sendFavoriteItemMessage(item, personaData: personaData),
      );
    } else {
      final String link = favoriteItemLink(item);
      if (!item.optimistic) {
        unawaited(
          ref
              .read(expressionUsageProvider(ExpressionUsageKind.meme).notifier)
              .record(<String>[item.id]),
        );
      }
      if (selection.autoSend) {
        await _forkSendHeldFavorite(
          forkSend,
          ref.read(chatViewModelProvider.notifier),
          (ChatViewModel vm, Map<String, dynamic>? personaData) =>
              vm.sendStandaloneMessage(link, personaData: personaData),
        );
      } else {
        _insertGifUrl(link);
        _ctx.focusNode.requestFocus();
        return;
      }
    }
    if (!mounted) {
      return;
    }
    ref.read(expressionPanelProvider.notifier).close();
    _ctx.focusNode.requestFocus();
  }

  bool _hasProviderShareUrl(FavoriteMeme meme) =>
      (meme.klipySlug?.trim().isNotEmpty ?? false) ||
      (meme.tenorSlugId?.trim().isNotEmpty ?? false);

  Future<ChannelMessagePermissions> _currentPermissions() async {
    final channelId = ref.read(
      chatViewModelProvider.select((state) => state.channelId),
    );
    return readChannelMessagePermissionsForComposer(ref, channelId);
  }

  void _insertGifUrl(String url) {
    final text = _ctx.controller.text;
    final selection = _ctx.controller.selection;
    final start = selection.isValid
        ? clampOffset(selection.start, text.length)
        : text.length;
    final end = selection.isValid
        ? clampOffset(selection.end, text.length)
        : text.length;
    final selectionStart = start < end ? start : end;
    final selectionEnd = start < end ? end : start;
    final needsLeadingSpace =
        selectionStart > 0 &&
        !isWhitespace(text.substring(selectionStart - 1, selectionStart));
    final needsTrailingSpace =
        selectionEnd >= text.length ||
        !isWhitespace(text.substring(selectionEnd, selectionEnd + 1));
    final insertText =
        '${needsLeadingSpace ? ' ' : ''}$url'
        '${needsTrailingSpace ? ' ' : ''}';
    final newText = text.replaceRange(selectionStart, selectionEnd, insertText);
    _ctx.controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(
        offset: selectionStart + insertText.length,
      ),
    );
  }

  bool isWhitespace(String text) => text.trim().isEmpty;

  int clampOffset(int value, int max) {
    if (value < 0) {
      return 0;
    }
    if (value > max) {
      return max;
    }
    return value;
  }

  void insertEmoji(String name, String surrogates) {
    _ctx.controller.insertEmoji(name, surrogates);
    scheduleComposerScrollToEnd(
      _ctx.composerScrollController,
      isMounted: () => mounted,
    );
  }

  void clearSlashSession() {
    if (_ctx.slashSession.isActive) {
      _ctx.slashSession.clear();
    }
  }

  // Fork: favorites go out as a persona, like favorite memes
  // (tyne-chat/tyne#1239).

  /// Resolves the persona an auto-sent favorite goes out as, from the draft it
  /// was picked from, as a favorite meme does. Null when it must not go out:
  /// the draft changed while the personas loaded, or the user is asked first
  /// (Send as account picks the favorite again, once, as the account).
  Future<_ForkHeldFavoriteSend?> _forkHoldFavoriteItemSend(
    FavoriteItemSelection selection,
  ) async {
    final ForkCapturedComposerSendOrigin origin = _ctx
        .forkCaptureComposerSendOrigin(
          ref.read(chatViewModelProvider).channelId,
        );
    final String expectedWireText = _ctx.send.sendableWireText();
    final bool expectedSlashActive = _ctx.slashSession.isActive;
    final List<int> expectedAttachmentIds = _ctx.forkStagedAttachmentIds(
      origin,
    );
    bool stillHeld() => _ctx.forkMatchesHeldComposerSend(
      origin,
      expectedWireText: expectedWireText,
      expectedSlashActive: expectedSlashActive,
      expectedAttachmentIds: expectedAttachmentIds,
    );
    final OutgoingMessageResolution? resolution = await resolveOutgoingPersona(
      ref: ref,
      rawText: expectedWireText,
      channelId: origin.channelId,
      allowEmptyContent: true,
      canProceed: stillHeld,
      canRetryAsAccount: stillHeld,
      onSendAsAccount: () {
        if (mounted && stillHeld()) {
          final PersonaSendAsAccountOnce sendAsOnce = ref.read(
            personaSendAsAccountOnceProvider.notifier,
          );
          unawaited(
            _processFavoriteItemSelection(selection).whenComplete(() {
              try {
                sendAsOnce.forkClear(origin.channelId);
              } on Object catch (_) {}
            }),
          );
        }
        return null;
      },
    );
    if (!ref.context.mounted || resolution == null || !stillHeld()) {
      return null;
    }
    return (origin: origin, personaData: resolution.personaData);
  }

  /// Sends a favorite through [vm] as [held]'s persona, bound to the account,
  /// session, channel and reply it was picked in.
  Future<void> _forkSendHeldFavorite(
    _ForkHeldFavoriteSend? held,
    ChatViewModel vm,
    Future<void> Function(ChatViewModel vm, Map<String, dynamic>? personaData)
    send,
  ) {
    if (held == null) {
      return send(vm, null);
    }
    return forkRunWithCapturedSendOrigin(
      held.origin,
      () => send(vm, held.personaData),
    );
  }
}

// Fork: an auto-sent favorite held for its persona (tyne-chat/tyne#1239).
typedef _ForkHeldFavoriteSend = ({
  ForkCapturedComposerSendOrigin origin,
  Map<String, dynamic>? personaData,
});
