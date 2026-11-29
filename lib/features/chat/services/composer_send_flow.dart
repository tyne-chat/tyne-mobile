import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' as db;
import 'package:fluxer_app/core/limits/instance_limit_provider.dart';
import 'package:fluxer_app/core/permissions/channel_permission_cache_provider.dart';
import 'package:fluxer_app/core/permissions/channel_permission_reads.dart';
import 'package:fluxer_app/core/permissions/permission.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/providers/gateway/connection_provider.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/core/router/route_state_providers.dart';
import 'package:fluxer_app/features/channels/domain/channel.dart';
import 'package:fluxer_app/features/channels/providers/channel_providers.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/composer/channel_textarea.dart';
import 'package:fluxer_app/features/chat/providers/channel/message_permissions_provider.dart';
import 'package:fluxer_app/features/chat/providers/channel/poll_access_provider.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/providers/messages/length_limits_provider.dart';
import 'package:fluxer_app/features/chat/providers/pickers/emoji_picker_provider.dart';
import 'package:fluxer_app/features/chat/providers/pickers/pending_composer_sticker_provider.dart';
import 'package:fluxer_app/features/chat/providers/pickers/sticker_picker_provider.dart';
import 'package:fluxer_app/features/chat/providers/slowmode/indicator_shake_provider.dart';
import 'package:fluxer_app/features/chat/providers/slowmode/rate_limited_alert_provider.dart';
import 'package:fluxer_app/features/chat/providers/slowmode/slowmode_tracker.dart';
import 'package:fluxer_app/features/chat/providers/upload/cloud_upload_controller.dart';
import 'package:fluxer_app/features/chat/services/composer_context.dart';
import 'package:fluxer_app/features/chat/utils/attachments/file_upload_validator.dart';
import 'package:fluxer_app/features/chat/utils/attachments/paste_text_attachment.dart';
import 'package:fluxer_app/features/chat/utils/composer/command_execute.dart';
import 'package:fluxer_app/features/chat/utils/composer/composer_command.dart';
import 'package:fluxer_app/features/chat/utils/composer/emoji_resolution.dart';
import 'package:fluxer_app/features/chat/utils/composer/limit_toast.dart';
import 'package:fluxer_app/features/chat/utils/composer/sendable_content.dart';
import 'package:fluxer_app/features/dm/domain/channel_types.dart';
import 'package:fluxer_app/features/dm/providers/dm_view_model.dart';
import 'package:fluxer_app/features/guilds/domain/guild.dart';
import 'package:fluxer_app/features/guilds/providers/channel_member_count_cache_provider.dart';
import 'package:fluxer_app/features/guilds/providers/guild_list_view_model.dart';
import 'package:fluxer_app/features/settings/providers/preferences/appearance_preferences_provider.dart';
import 'package:fluxer_app/features/shell/presentation/responsive_layout.dart';
import 'package:fluxer_app/features/ui/bottom_sheet/fluxer_confirm_sheet.dart';
import 'package:fluxer_app/features/ui/input/inline_token_clipboard.dart';
import 'package:fluxer_app/features/ui/ui.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/utils/chat_context_utils.dart';
import 'package:fluxer_app/shared/utils/emoji/emoji_registry.dart';
import 'package:fluxer_app/shared/utils/fluxer_haptics.dart';
import 'package:fluxer_dart/constants.dart';

// Fork imports.
// ignore: directives_ordering
import 'package:fluxer_app/core/api/fork_session_request_guard.dart';
import 'package:fluxer_app/features/chat/services/fork_composer_send_origin.dart';
import 'package:fluxer_app/features/chat/services/fork_persona_send.dart';
import 'package:fluxer_app/features/chat/utils/composer/composer_persona_resolution.dart';
import 'package:fluxer_app/features/guild_commands/providers/guild_command_runner.dart';
import 'package:fluxer_app/l10n_fork/fork_localizations_x.dart';

class ComposerSendFlow {
  ComposerSendFlow(this._ctx);

  final ComposerContext _ctx;

  BuildContext get context => _ctx.context;

  WidgetRef get ref => _ctx.ref;

  ChannelTextarea get widget => _ctx.widget;

  bool get mounted => _ctx.mounted;

  void setState(VoidCallback fn) => _ctx.setState(fn);

  String sendableWireText() {
    if (_ctx.slashSession.isActive) {
      return _ctx.slashSession.toWireText();
    }
    return stripPrivateUseCharacters(_ctx.controller.toAcceptedWireText());
  }

  Duration? _activeSlowmodeRemainingForSend(String channelId) {
    final Channel? channel = ref.read(channelByIdProvider(channelId)).value;
    final int rateLimit = channel?.rateLimitPerUser ?? 0;
    if (rateLimit <= 0) {
      return null;
    }
    final int? cachedBits = ref.read(
      channelPermissionCacheProvider(readAccountUserId(ref)),
    )[channelId];
    if (cachedBits != null && bypassesSlowmode(cachedBits)) {
      return null;
    }
    final Duration remaining = ref
        .read(slowmodeTrackerProvider.notifier)
        .remainingFor(channelId, rateLimit);
    return remaining > Duration.zero ? remaining : null;
  }

  void showCorruptedCustomEmojiToast() {
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    ref
        .read(toastProvider.notifier)
        .show(
          FluxerToast(
            message: l10n.composerEmojiUnavailable,
            variant: FluxerToastVariant.warning,
          ),
        );
  }

  int composerContentLength(String sendableWire) => sendableWire.trim().length;

  bool isOverCharacterLimit(WidgetRef ref) {
    final int maxMessageLength = ref.read(maxMessageLengthProvider);
    return composerContentLength(sendableWireText()) > maxMessageLength;
  }

  Future<void> handlePasteExceedsLimit(
    String pastedText,
    String channelId,
  ) async {
    final FileUploadValidationResult result = await addPastedTextAsAttachment(
      ref: ref,
      channelId: channelId,
      text: pastedText,
    );
    if (mounted) {
      _ctx.attachments.toastUploadValidation(result);
    }
  }

  void showNoSendPermissionToast() {
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    ref
        .read(toastProvider.notifier)
        .show(
          FluxerToast(
            message: l10n.channelNoSendPermissionHint,
            variant: FluxerToastVariant.warning,
          ),
        );
  }

  void _showOverCharacterLimitToast() =>
      showComposerTooLongToast(ref, FluxerLocalizations.of(context));

  Future<void> onSendPressed() async {
    final BuildContext context = this.context;
    final String channelId = ref.read(
      chatViewModelProvider.select((s) => s.channelId),
    );
    final String rawWireText = _ctx.slashSession.isActive
        ? _ctx.slashSession.toWireText()
        : _ctx.controller.toAcceptedWireText();
    final String wireText = _ctx.slashSession.isActive
        ? rawWireText
        : sendableWireText();
    if (_ctx.slashSession.isActive && !_ctx.slashSession.isSubmitValid) {
      _ctx.slashSession.markRequiredError();
      return;
    }
    if (!_ctx.slashSession.isActive &&
        wireTextLostContentAfterSanitize(
          rawWireText: rawWireText,
          sanitizedWireText: wireText,
        )) {
      showCorruptedCustomEmojiToast();
      return;
    }
    if (!composerHasSendableContent(ref, channelId, wireText)) {
      return;
    }
    if (isOverCharacterLimit(ref)) {
      _showOverCharacterLimitToast();
      return;
    }
    final ChatViewModel vm = ref.read(chatViewModelProvider.notifier);
    final bool isEditing = ref.read(
      chatViewModelProvider.select((s) => s.editingMessage != null),
    );
    if (isEditing) {
      final CustomEmojiSendContext emojiContext = _readCustomEmojiSendContext(
        channelId,
      );
      final String resolved = resolveTypedCustomEmojiShortcodes(
        wireText,
        emojiContext.lookupMarkdown,
      );
      FluxerHaptics.send();
      if (_forkSendEditWithFiles(channelId, vm, resolved.trim())) {
        return;
      }
      _ctx.resetComposerInputAfterSend();
      unawaited(
        forkRunWithCapturedSendOrigin(
          _ctx.forkCaptureComposerSendOrigin(channelId),
          () => vm.sendMessage(text: resolved.trim()),
        ),
      );
      return;
    }

    final ComposerCommand command = parseComposerCommand(wireText);

    if (composerCommandDispatchKind(command) ==
        ComposerCommandDispatch.blocked) {
      return;
    }

    // Fork: the send belongs to the account, session, channel, reply and
    // draft it started from; one held or awaited goes on only if the composer
    // still shows them (tyne-chat/tyne#955).
    final ForkCapturedComposerSendOrigin forkOrigin = _ctx
        .forkCaptureComposerSendOrigin(channelId);
    final bool expectedSlashActive = _ctx.slashSession.isActive;
    final List<int> expectedAttachmentIds = _ctx.forkStagedAttachmentIds(
      forkOrigin,
    );
    final String? expectedPendingStickerId = ref
        .read(pendingComposerStickerProvider)[channelId]
        ?.id;
    final bool hasPendingSticker = expectedPendingStickerId != null;
    bool canRetryHeldTextSend() => _ctx.forkMatchesHeldComposerSend(
      forkOrigin,
      expectedWireText: wireText,
      expectedSlashActive: expectedSlashActive,
      expectedAttachmentIds: expectedAttachmentIds,
      checkPendingSticker: true,
      expectedPendingStickerId: expectedPendingStickerId,
    );
    bool matchesSubmittedWireDraft({bool allowEpochBump = false}) {
      if (!mounted) {
        return false;
      }
      if (allowEpochBump) {
        if (accountUserIdOrNull(ref) != forkOrigin.userId ||
            ref.read(chatViewModelProvider).channelId != forkOrigin.channelId) {
          return false;
        }
      } else if (!_ctx.forkMatchesComposerSendOrigin(forkOrigin)) {
        return false;
      }
      if (_ctx.slashSession.isActive != expectedSlashActive) {
        return false;
      }
      final String currentWireText = _ctx.slashSession.isActive
          ? _ctx.slashSession.toWireText()
          : sendableWireText();
      return currentWireText == wireText;
    }

    if (command is ComposerReactionShorthand) {
      if (await _tryReactionShorthand(channelId, command) ||
          !context.mounted ||
          !_ctx.forkMatchesComposerSendOrigin(forkOrigin)) {
        return;
      }
    }

    if (command is! ComposerReplaceCommand) {
      final Duration? slowmodeRemaining = _activeSlowmodeRemainingForSend(
        channelId,
      );
      if (slowmodeRemaining != null) {
        ref.read(slowmodeIndicatorShakeProvider.notifier).requestShake();
        ref
            .read(slowmodeRateLimitedAlertProvider.notifier)
            .show(slowmodeRemaining);
        return;
      }
    }

    // Fork: `/name input` runs a community's command instead of posting the text.
    if (command is ComposerContentSend) {
      if (await _forkRunGuildCommand(
            channelId,
            wireText,
            forkOrigin: forkOrigin,
            shouldClearPostedDraft: () =>
                matchesSubmittedWireDraft(allowEpochBump: true),
          ) ||
          !context.mounted ||
          !_ctx.forkMatchesComposerSendOrigin(forkOrigin)) {
        return;
      }
    }

    if (command is ComposerReplaceCommand) {
      // Fork: tyne-chat/tyne#955.
      if (!canRetryHeldTextSend()) {
        return;
      }
      _ctx.insert.clearSlashSession();
      _ctx.controller.clear();
      vm.updateMessageText('');
      await vm.applyComposerReplace(
        source: command.source,
        replacement: command.replacement,
        global: command.global,
      );
      return;
    }

    if (composerCommandDispatchKind(command) ==
        ComposerCommandDispatch.executed) {
      FluxerHaptics.send();
      _ctx.insert.clearSlashSession();
      _ctx.controller.clear();
      vm.updateMessageText('');
      final String? guildId = ref.read(contextualGuildIdProvider);
      await executeComposerSideEffect(
        ref: ref,
        command: command,
        channelId: channelId,
        guildId: guildId,
        l10n: FluxerLocalizations.of(context),
      );
      return;
    }

    final CustomEmojiSendContext emojiContext = _readCustomEmojiSendContext(
      channelId,
    );
    final String innerContent = switch (command) {
      ComposerMeCommand(:final content) => content,
      ComposerSpoilerCommand(:final content) => content,
      ComposerTtsCommand(:final content) => content,
      ComposerContentSend(:final content) => content,
      ComposerReactionShorthand() => wireText,
      ComposerReplaceCommand() => wireText,
      ComposerNickCommand() ||
      ComposerKickCommand() ||
      ComposerBanCommand() ||
      ComposerMsgCommand() ||
      ComposerMediaSearchCommand() => wireText,
    };
    final String resolved = resolveTypedCustomEmojiShortcodes(
      innerContent,
      emojiContext.lookupMarkdown,
    );
    final String baseContent = switch (command) {
      ComposerMeCommand() => wrapMe(resolved),
      ComposerSpoilerCommand() => wrapSpoiler(resolved),
      ComposerTtsCommand() => resolved,
      ComposerContentSend() => resolved,
      ComposerReactionShorthand() => resolved,
      ComposerReplaceCommand() => resolved,
      ComposerNickCommand() ||
      ComposerKickCommand() ||
      ComposerBanCommand() ||
      ComposerMsgCommand() ||
      ComposerMediaSearchCommand() => resolved,
    };
    final bool tts =
        command is ComposerTtsCommand &&
        ref.read(appearancePreferencesProvider).enableTtsCommand;

    if (emojiContext.blocksContent(baseContent)) {
      final FluxerLocalizations l10n = FluxerLocalizations.of(context);
      ref
          .read(toastProvider.notifier)
          .show(
            FluxerToast(
              message: l10n.composerEmojiUnavailable,
              variant: FluxerToastVariant.warning,
            ),
          );
      return;
    }
    // Fork: the persona step reads ref after the awaits above.
    if (!ref.context.mounted) {
      return;
    }
    // Fork: persona tags and the latched persona pick the outgoing text and
    // the persona data it is sent as.
    final ForkPersonaSend? persona = await forkResolvePersonaSend(
      ref,
      channelId: channelId,
      baseContent: baseContent,
      hasStagedAttachments: expectedAttachmentIds.isNotEmpty,
      hasPendingSticker: hasPendingSticker,
      canProceed: canRetryHeldTextSend,
      shouldClearDraft: matchesSubmittedWireDraft,
      canRetryAsAccount: canRetryHeldTextSend,
      onSendAsAccount: () {
        if (ref.context.mounted && canRetryHeldTextSend()) {
          final PersonaSendAsAccountOnce sendAsOnce = ref.read(
            personaSendAsAccountOnceProvider.notifier,
          );
          unawaited(
            onSendPressed().whenComplete(() {
              try {
                sendAsOnce.forkClear(channelId);
              } on Object catch (_) {}
            }),
          );
        }
        return null;
      },
    );
    if (persona == null || !mounted) {
      return;
    }
    if (persona.composerOnly) {
      _ctx.insert.clearSlashSession();
      _ctx.controller.clear();
      vm.updateMessageText('');
      return;
    }
    if (!canRetryHeldTextSend()) {
      return;
    }
    FluxerHaptics.send();
    final bool proceed = await _confirmMentionsIfNeeded(
      channelId,
      persona.text,
    );
    if (!proceed || !mounted || !canRetryHeldTextSend()) {
      return;
    }

    final StickerEntry? pendingSticker = ref
        .read(pendingComposerStickerProvider.notifier)
        .take(channelId);
    _ctx.resetComposerInputAfterSend();
    unawaited(
      forkRunWithCapturedSendOrigin(
        forkOrigin,
        () => vm.sendMessage(
          personaData: persona.personaData,
          text: persona.text.trim(),
          tts: tts,
          stickerIds: <String>[?pendingSticker?.id],
        ),
      ),
    );
  }

  Future<bool> _tryReactionShorthand(
    String channelId,
    ComposerReactionShorthand command,
  ) async {
    if (ref
        .read(cloudUploadControllerProvider(readAccountUserId(ref), channelId))
        .items
        .isNotEmpty) {
      return false;
    }
    final CustomEmojiSendContext emojiContext = _readCustomEmojiSendContext(
      channelId,
    );
    final ReactionShorthandEmoji? reaction = resolveReactionShorthand(
      command.token,
      unicodeByName: EmojiRegistry.resolveSync,
      unicodeBySurrogates: (String surrogates) =>
          EmojiRegistry.entryBySurrogates(surrogates) == null
          ? null
          : surrogates,
      customEmojiMarkdown: emojiContext.lookupMarkdown,
    );
    if (reaction == null) {
      return false;
    }
    final bool reacted = await ref
        .read(chatViewModelProvider.notifier)
        .reactWithShorthand(reaction);
    if (!reacted || !mounted) {
      return reacted;
    }
    _ctx.insert.clearSlashSession();
    _ctx.controller.clear();
    ref.read(chatViewModelProvider.notifier).updateMessageText('');
    return true;
  }

  CustomEmojiSendContext _readCustomEmojiSendContext(String channelId) {
    final List<GuildEmojiEntry> allEmojis =
        ref.read(allGuildEmojisForPickerProvider).value ?? const [];
    if (allEmojis.isEmpty) {
      return const CustomEmojiSendContext.empty();
    }
    final String? currentUserId = ref.read(currentUserIdProvider);
    final bool isDirectChat =
        isPersonalNotesChannelRoute(
          channelId: channelId,
          currentUserId: currentUserId,
        ) ||
        findDmById(ref.read(dmViewModelProvider).conversations, channelId) !=
            null;
    final bool hasGlobalEmojiAccess =
        ref.read(
          instanceFeatureEnabledProvider(LimitKeys.featureGlobalExpressions),
        ) &&
        readChannelMessagePermissionsForComposer(
          ref,
          channelId,
        ).canUseExternalEmojis;
    final String? activeGuildId = ref.read(contextualGuildIdProvider);
    final Map<String, String> displayNames = buildCustomEmojiDisplayNames(
      emojis: allEmojis,
      guildIds: [
        for (final Guild guild in ref.read(guildListViewModelProvider).guilds)
          guild.id,
      ],
      activeGuildId: activeGuildId,
      reservedNamesLower: EmojiRegistry.reservedNamesLower,
    );
    final Map<String, String> markdownByName = <String, String>{};
    final Set<String> knownIds = <String>{};
    final Set<String> usableIds = <String>{};
    for (final GuildEmojiEntry emoji in allEmojis) {
      knownIds.add(emoji.id);
      if (composerCanUseGuildEmoji(
        emoji: emoji,
        hasGlobalEmojiAccess: hasGlobalEmojiAccess,
        isDirectChat: isDirectChat,
        activeGuildId: activeGuildId,
      )) {
        usableIds.add(emoji.id);
        markdownByName.putIfAbsent(
          customEmojiDisplayName(emoji, displayNames).toLowerCase(),
          () => emoji.markdown,
        );
      }
    }
    return CustomEmojiSendContext(
      markdownByName: markdownByName,
      knownIds: knownIds,
      usableIds: usableIds,
    );
  }

  Future<bool> _confirmMentionsIfNeeded(
    String channelId,
    String content,
  ) async {
    final BuildContext context = this.context;
    final String? guildId = ref.read(contextualGuildIdProvider);
    if (guildId == null || guildId.isEmpty) {
      return true;
    }
    Guild? guild;
    for (final Guild candidate in ref.read(guildListViewModelProvider).guilds) {
      if (candidate.id == guildId) {
        guild = candidate;
        break;
      }
    }
    if (guild == null) {
      return true;
    }
    final bool mentionsEveryone = content.contains('@everyone');
    final bool mentionsHere = content.contains('@here');
    if (!mentionsEveryone &&
        !mentionsHere &&
        !kRoleMentionWirePattern.hasMatch(content)) {
      return true;
    }
    final db.FluxerDatabase database = ref.read(fluxerDatabaseProvider);
    final int bits = await readEffectiveGuildChannelPermissionBits(
      container: ref.container,
      channelId: channelId,
    );
    final bool canMentionEveryone = hasPermission(
      bits,
      PermissionBits.mentionEveryone,
    );
    final List<db.Member> members = await database.memberDao.getMembers(
      guildId,
    );
    final List<db.Role> roles = await database.roleDao.getRoles(guildId);
    final Map<String, db.Role> roleById = <String, db.Role>{
      for (final db.Role role in roles) role.id: role,
    };
    final LargeRoleMentionImpact? roleImpact = largestLargeRoleMentionImpact(
      members: members,
      roleById: roleById,
      guildId: guildId,
      content: content,
      canMentionEveryone: canMentionEveryone,
    );
    if (!mentionsEveryone && !mentionsHere && roleImpact == null) {
      return true;
    }
    if (!context.mounted) {
      return false;
    }
    if (mentionsEveryone || mentionsHere) {
      try {
        ref
            .read(gatewayConnectionProvider)
            .requestChannelMemberCounts(
              guildId: guildId,
              channelIds: <String>[channelId],
            );
      } on Object {
        // Fall back to stored guild counts.
      }
    }
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final ChannelMemberCounts? liveCounts = ref
        .read(channelMemberCountCacheProvider.notifier)
        .getCounts(guildId, channelId);
    final int memberCount = liveCounts?.memberCount ?? guild.memberCount;
    final int onlineCount = liveCounts?.onlineCount ?? guild.onlineCount;
    String? description;
    if (canMentionEveryone &&
        mentionsEveryone &&
        memberCount > kMentionConfirmThreshold) {
      description = l10n.mentionConfirmEveryoneBody(memberCount);
    } else if (canMentionEveryone &&
        mentionsHere &&
        onlineCount > kMentionConfirmThreshold) {
      description = l10n.mentionConfirmHereBody(onlineCount);
    } else if (roleImpact != null) {
      description = l10n.mentionConfirmRoleBody(
        roleImpact.memberCount,
        roleImpact.roleName,
      );
    }
    if (description == null) {
      return true;
    }
    final bool? confirmed = isMobileLayout(context)
        ? await FluxerConfirmSheet.show(
            context,
            title: l10n.mentionConfirmTitle,
            description: description,
            confirmLabel: l10n.mentionConfirmButton,
            isDanger: true,
            onConfirm: () {},
          )
        : await FluxerConfirmModal.show(
            context,
            title: l10n.mentionConfirmTitle,
            description: description,
            confirmLabel: l10n.mentionConfirmButton,
            isDanger: true,
            onConfirm: () {},
          );
    return confirmed ?? false;
  }

  void closeComposerPanelsAndFocusComposer() {
    _ctx.keyboardSession.closePanelsAndFocusComposer();
  }

  void prepareComposerPanelFromKeyboard() {
    _ctx.keyboardSession.preparePanelFromKeyboard();
  }

  bool watchCanCreatePoll(String channelId, ChannelMessagePermissions perms) {
    final bool canCreatePoll = ref.watch(canCreatePollProvider(channelId));
    return canCreatePoll && perms.isComposerEnabled;
  }
}

// Fork: server commands in the composer (lib/features/guild_commands/AGENTS.md), and an edit's
// files (tyne-chat/tyne#293).
extension on ComposerSendFlow {
  // Fork: an edit with files keeps its text in the composer until they land, so a failure loses
  // nothing (tyne-chat/tyne#293). The server counts the message's own attachments too.
  bool _forkSendEditWithFiles(String channelId, ChatViewModel vm, String text) {
    final int fileCount = ref
        .read(cloudUploadControllerProvider(readAccountUserId(ref), channelId))
        .items
        .length;
    if (fileCount == 0) {
      return false;
    }
    final int existingCount =
        ref.read(chatViewModelProvider).editingMessage?.attachments.length ?? 0;
    final int limit = ref.read(
      instanceLimitProvider(LimitKeys.maxAttachmentsPerMessage),
    );
    if (existingCount + fileCount > limit) {
      _ctx.attachments.toastUploadValidation(
        const FileUploadValidationResult.failure(
          FileUploadValidationError.tooManyAttachments,
        ),
      );
      return true;
    }
    _ctx.closeAttachmentPanelAfterSend();
    unawaited(
      forkRunWithCapturedSendOrigin(
        _ctx.forkCaptureComposerSendOrigin(channelId),
        () => vm.sendMessage(text: text),
      ),
    );
    return true;
  }

  /// Whether [wireText] was a command, and so needs no further sending. A
  /// command sends only text: staged attachments and an open reply stay.
  Future<bool> _forkRunGuildCommand(
    String channelId,
    String wireText, {
    ForkCapturedComposerSendOrigin? forkOrigin,
    bool Function()? shouldClearPostedDraft,
  }) async {
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final GuildCommandRunResult result = await ref
        .read(guildCommandRunnerProvider)
        .run(
          channelId: channelId,
          channelGuildId: ref
              .read(channelByIdProvider(channelId))
              .value
              ?.guildId,
          wireText: wireText,
          resolveEmoji: (String text) => resolveTypedCustomEmojiShortcodes(
            text,
            _readCustomEmojiSendContext(channelId).lookupMarkdown,
          ),
          forkOrigin: forkOrigin,
          isOriginValid: () =>
              mounted &&
              (forkOrigin == null ||
                  _ctx.forkMatchesComposerSendOrigin(forkOrigin)),
        );
    if (result is GuildCommandNotACommand) {
      return false;
    }
    if (!ref.context.mounted) {
      return true;
    }
    final ChatViewModel vm = ref.read(chatViewModelProvider.notifier);
    if (result is GuildCommandPosted) {
      final bool sameAccountChannel =
          forkOrigin == null ||
          (accountUserIdOrNull(ref) == forkOrigin.userId &&
              ref.read(chatViewModelProvider).channelId ==
                  forkOrigin.channelId);
      if (sameAccountChannel) {
        FluxerHaptics.send();
        if (shouldClearPostedDraft == null || shouldClearPostedDraft()) {
          _ctx.insert.clearSlashSession();
          _ctx.controller.clear();
          vm.updateMessageText('');
        }
      }
      return true;
    }
    if (forkOrigin != null && !_ctx.forkMatchesComposerSendOrigin(forkOrigin)) {
      return true;
    }
    switch (result) {
      case GuildCommandNotACommand() ||
          GuildCommandIgnored() ||
          GuildCommandPosted():
        break;
      case GuildCommandNeedsOneLine(:final String name):
        vm.insertClientSystemMessage(l10n.fork.guildCommandOneLine(name));
      case GuildCommandFailed(
        :final String name,
        :final bool broken,
        :final String? detail,
      ):
        vm.insertClientSystemMessage(
          l10n.fork.guildCommandFailed(
            name,
            broken
                ? l10n.fork.guildCommandBroken
                : detail ?? l10n.fork.guildCommandBroken,
          ),
        );
    }
    return true;
  }
}
