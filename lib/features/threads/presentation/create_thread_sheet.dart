import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/api/dio_error_message.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' as db;
import 'package:fluxer_app/core/permissions/permission.dart';
import 'package:fluxer_app/core/permissions/thread_permissions.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/channels/domain/channel.dart';
import 'package:fluxer_app/features/channels/providers/channel_providers.dart';
import 'package:fluxer_app/features/channels/providers/read_state_repository_provider.dart';
import 'package:fluxer_app/features/channels/utils/navigation/navigate_to_channel_content.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_providers.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/providers/messages/references_provider.dart';
import 'package:fluxer_app/features/chat/providers/panes/open_chats_provider.dart';
import 'package:fluxer_app/features/mature_content/providers/agreements_provider.dart';
import 'package:fluxer_app/features/threads/data/threads_repository.dart';
import 'package:fluxer_app/features/threads/domain/thread_channel.dart';
import 'package:fluxer_app/features/threads/providers/entered_from_parent_provider.dart';
import 'package:fluxer_app/features/threads/providers/thread_ui_providers.dart';
import 'package:fluxer_app/features/threads/utils/thread_actions.dart';
import 'package:fluxer_app/features/ui/ui.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/icons/phosphor.dart';
import 'package:fluxer_app/shared/utils/sdk_converters.dart';
import 'package:fluxer_dart/export.dart' hide ChannelType;

// Fork imports.
// ignore: directives_ordering
import 'package:fluxer_app/core/api/fork_session_request_guard.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/composer/persona_sending_as_row.dart';
import 'package:fluxer_app/features/chat/utils/composer/composer_persona_resolution.dart';
import 'package:fluxer_app/features/profile/providers/persona_providers.dart';
import 'package:fluxer_app/features/threads/fork_dm_threads/dm_thread_providers.dart';
import 'package:fluxer_app/features/threads/fork_dm_threads/dm_threads.dart';
import 'package:fluxer_app/features/threads/utils/thread_name_from_message.dart';

bool canStartThreadIn(Channel parent, ThreadActor? actor) {
  // Fork: threads in DMs, public only (tyne-chat/tyne#699).
  if (forkIsDmThreadParent(parent)) {
    return actor != null &&
        canCreateThread(actor, ThreadCreateKind.public) == null;
  }
  if (!isTextThreadParentType(parent.type) || actor == null) {
    return false;
  }
  return canCreateThread(actor, ThreadCreateKind.public) == null ||
      (allowsPrivateThreads(parent) &&
          canCreateThread(actor, ThreadCreateKind.private) == null);
}

bool allowsPrivateThreads(Channel parent) =>
    parent.type == ChannelType.guildText;

bool canStartThreadFromMessage({
  required Channel parent,
  required Message message,
  required ThreadActor? actor,
}) {
  return (isTextThreadParentType(parent.type) ||
          forkIsDmThreadParent(parent)) &&
      actor != null &&
      message.isUserMessage &&
      message.deliveryState == MessageDeliveryState.sent &&
      message.threadJson == null &&
      message.flags & messageFlagHasThread == 0 &&
      canCreateThread(actor, ThreadCreateKind.fromMessage) == null;
}

bool watchCanCreateThreadFromMessage(WidgetRef ref, Message message) {
  // Fork: a message in a DM starts a thread in the DM, when READY's switch
  // allows it (tyne-chat/tyne#699).
  final Channel? forkDmParent = ref.watch(forkDmThreadsEnabledProvider)
      ? ref.watch(forkDmThreadParentProvider(message.channelId))
      : null;
  if (forkDmParent != null) {
    return canStartThreadFromMessage(
      parent: forkDmParent,
      message: message,
      actor: ref.watch(
        parentThreadActorProvider(forkDmParent.guildId, forkDmParent.id),
      ),
    );
  }
  final Channel? parent = ref
      .watch(channelByIdProvider(message.channelId))
      .value;
  if (parent == null) {
    return false;
  }
  return canStartThreadFromMessage(
    parent: parent,
    message: message,
    actor: ref.watch(parentThreadActorProvider(parent.guildId, parent.id)),
  );
}

Future<void> showCreateThreadSheetForMessage(
  BuildContext context,
  WidgetRef ref, {
  required Message message,
}) async {
  final Future<db.Channel?> parentRow = ref
      .read(fluxerDatabaseProvider)
      .channelDao
      .getChannelById(message.channelId);
  await handOffFluxerSheet(context);
  final db.Channel? row = await parentRow;
  // Fork: a message in a DM starts a thread in the DM (tyne-chat/tyne#699).
  final Channel? forkDmParent = row == null && context.mounted
      ? ref.read(forkDmThreadParentProvider(message.channelId))
      : null;
  if (forkDmParent != null && context.mounted) {
    await showCreateThreadSheet(
      context,
      ref,
      parent: forkDmParent,
      sourceMessage: message,
    );
    return;
  }
  if (row == null || !context.mounted) {
    return;
  }
  await showCreateThreadSheet(
    context,
    ref,
    parent: Channel.fromRow(row),
    sourceMessage: message,
  );
}

Message localThreadStarter({
  required String threadId,
  required Channel parent,
  required Message source,
}) => Message(
  id: threadId,
  channelId: threadId,
  authorId: source.authorId,
  authorName: source.authorName,
  authorAvatar: source.authorAvatar,
  content: '',
  timestamp: source.timestamp,
  type: messageTypeThreadStarterMessage,
  messageReference: MessageReference(
    channelId: parent.id,
    messageId: source.id,
    guildId: parent.guildId,
    type: MessageReferenceType.valueDefault,
  ),
);

bool bypassesThreadCreateCooldown(ThreadActor actor) =>
    actor.isOwner || bypassesSlowmode(actor.permissions);

Future<void> showCreateThreadSheet(
  BuildContext context,
  WidgetRef hostRef, {
  required Channel parent,
  Message? sourceMessage,
}) {
  return FluxerBottomSheet.show<void>(
    context,
    title: FluxerLocalizations.of(context).threadCreate,
    builder: (sheetContext, close) => _CreateThreadBody(
      parent: parent,
      sourceMessage: sourceMessage,
      hostContext: context,
      hostRef: hostRef,
      close: close,
    ),
  );
}

class _CreateThreadBody extends ConsumerStatefulWidget {
  const _CreateThreadBody({
    required this.parent,
    required this.sourceMessage,
    required this.hostContext,
    required this.hostRef,
    required this.close,
  });

  final Channel parent;
  final Message? sourceMessage;
  final BuildContext hostContext;
  final WidgetRef hostRef;
  final VoidCallback close;

  @override
  ConsumerState<_CreateThreadBody> createState() => _CreateThreadBodyState();
}

class _CreateThreadBodyState extends ConsumerState<_CreateThreadBody> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _message = TextEditingController();
  final FocusNode _nameFocus = FocusNode();
  Timer? _ticker;
  bool _private = false;
  bool _submitting = false;
  String? _nameError;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted &&
          ref
                  .read(threadCreateCooldownsProvider.notifier)
                  .remainingSeconds(widget.parent.id) >
              0) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _name.dispose();
    _message.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  // Fork: custom emoji as `:name:` (tyne-chat/tyne#100).
  String get _sourcePreview =>
      threadNameFromMessageContent(widget.sourceMessage?.content ?? '');

  String _resolveName() {
    final String typed = _name.text.trim();
    final String name = typed.isNotEmpty ? typed : _sourcePreview;
    return name.length > threadNameMaxLength
        ? name.substring(0, threadNameMaxLength)
        : name;
  }

  Future<Map<String, Object?>> _create({
    required ThreadsRepository repo,
    required String name,
    required bool private,
    String? personaId,
  }) async {
    final Channel parent = widget.parent;
    final Message? source = widget.sourceMessage;
    final int? duration = parent.defaultAutoArchiveDuration;
    final Object response = source != null
        ? await repo.startFromMessage(
            guildId: parent.guildId,
            channelId: parent.id,
            messageId: source.id,
            body: StartThreadFromMessageRequest(
              name: name,
              autoArchiveDuration: duration == null
                  ? null
                  : ThreadAutoArchiveDurationSchema.fromJson(duration),
              personaId: personaId == null
                  ? const JsonNullable<SnowflakeType>.undefined()
                  : JsonNullable<SnowflakeType>.of(personaId),
            ),
          )
        : await repo.start(
            guildId: parent.guildId,
            channelId: parent.id,
            body: StartThreadRequestBody(<String, dynamic>{
              'name': name,
              'type': private
                  ? ChannelType.privateThread.wireValue
                  : publicThreadTypeFor(parent.type).wireValue,
              'auto_archive_duration': ?duration,
              'persona_id': ?personaId,
            }),
          );
    final Object json = response is ThreadChannelResponse
        ? response.toJson()
        : (response as StartForumThreadResponse).toJson();
    return jsonDecode(jsonEncode(json)) as Map<String, Object?>;
  }

  Future<void> _submit({required bool private}) async {
    final String? originUserId = accountUserIdOrNull(ref);
    if (originUserId == null || originUserId.isEmpty) {
      return;
    }
    final ProviderContainer originContainer = ref.container;
    final int originEpoch = ref.read(forkAuthSessionEpochProvider);
    bool sameSession(ProviderContainer container) =>
        accountUserIdOrNull(container) == originUserId &&
        container.read(forkAuthSessionEpochProvider) == originEpoch;
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final String name = _resolveName();
    if (name.isEmpty) {
      setState(() => _nameError = l10n.threadNameRequired);
      return;
    }
    final Channel parent = widget.parent;
    final String originParentId = parent.id;
    final String originRawName = _name.text;
    final String originResolvedName = name;
    final String originRawMessage = _message.text;
    final bool originRawPrivateToggle = _private;
    bool matchesSubmittedThreadFields() =>
        mounted &&
        !_submitting &&
        sameSession(originContainer) &&
        widget.parent.id == originParentId &&
        _private == originRawPrivateToggle &&
        _forkEffectivePrivate() == private &&
        _name.text == originRawName &&
        _resolveName() == originResolvedName &&
        _message.text == originRawMessage;
    String? heldPersonaChoice = ref
        .read(activePersonaProvider)
        .latchedIdFor(originParentId);
    bool canRetryHeldThreadCreate() =>
        matchesSubmittedThreadFields() &&
        ref.read(activePersonaProvider).latchedIdFor(originParentId) ==
            heldPersonaChoice;
    // Fork: the thread is started, and its first message sent, as the persona
    // the picker shows, as a message from the channel composer would be.
    final OutgoingMessageResolution? outgoing = await resolveOutgoingPersona(
      ref: ref,
      rawText: originRawMessage.trim(),
      channelId: '',
      hasAttachments: false,
      personaChannelId: originParentId,
      canProceed: matchesSubmittedThreadFields,
      canRetryAsAccount: canRetryHeldThreadCreate,
      onSendAsAccount: () {
        if (mounted && canRetryHeldThreadCreate()) {
          return _submit(private: private);
        }
        return Future<void>.value();
      },
    );
    if (outgoing == null) {
      if (mounted) {
        heldPersonaChoice = ref
            .read(activePersonaProvider)
            .latchedIdFor(originParentId);
      }
      return;
    }
    if (!mounted || !matchesSubmittedThreadFields()) {
      return;
    }
    final String content = outgoing.text.trim();
    final Map<String, dynamic>? personaData = outgoing.personaData;
    // Fork: capture container before awaiting network creation so dismissing the
    // sheet mid-flight does not drop DB persistence or the starter message.
    final ProviderContainer container = originContainer;
    setState(() => _submitting = true);
    final Map<String, Object?> json;
    try {
      json = await forkRunWithExpectedSession(
        userId: originUserId,
        sessionEpoch: originEpoch,
        action: () => _create(
          repo: container.read(threadsRepositoryProvider),
          name: name,
          private: private,
          personaId: personaData?['id'] as String?,
        ),
      );
    } on Object catch (error) {
      if (!sameSession(container) &&
          error is DioException &&
          error.type == DioExceptionType.cancel) {
        if (mounted) {
          setState(() => _submitting = false);
        }
        return;
      }
      if (!mounted) {
        return;
      }
      setState(() => _submitting = false);
      final Message? source = widget.sourceMessage;
      if (source != null &&
          error is DioException &&
          apiErrorCodeFromDioException(error) ==
              'THREAD_ALREADY_CREATED_FOR_MESSAGE') {
        if (sameSession(container)) {
          await _openThreadThenClose(threadId: source.id);
        }
        return;
      }
      showThreadToast(
        ref,
        l10n.threadCreateFailed(threadErrorText(l10n, error)),
        variant: FluxerToastVariant.danger,
      );
      return;
    }
    if (!sameSession(container)) {
      if (mounted) {
        setState(() => _submitting = false);
      }
      return;
    }
    final ChannelResponse created = ChannelResponse.fromJson(json);
    // Fork: with a persona remembered per channel, the new thread starts as
    // whoever opened it.
    container
        .read(activePersonaProvider.notifier)
        .startChannelAs(created.id, personaData?['id'] as String?);
    // Fork: Back from a new DM thread leaves for its DM (tyne-chat/tyne#699).
    if (forkIsDmThreadParent(parent)) {
      forkNoteDmThread(created.id, parent.id);
    }
    final Message? source = widget.sourceMessage;
    final db.FluxerDatabase database = container.read(fluxerDatabaseProvider);
    await database.transaction(() async {
      await database.messageDao.deleteMessagesForChannel(created.id);
      await database.channelDao.upsertChannel(
        channelFromSdk(created, parent.guildId),
      );
      if (source != null) {
        await database.messageDao.upsertMessage(
          localThreadStarter(
            threadId: created.id,
            parent: parent,
            source: source,
          ).toCompanion(),
        );
        await database.channelDao.setLastMessageId(created.id, created.id);
        final int? starterId = int.tryParse(created.id);
        if (starterId != null) {
          await database.messageSegmentDao.addRange(
            created.id,
            starterId,
            starterId,
          );
        }
      }
    });
    if (!sameSession(container)) {
      if (mounted) {
        setState(() => _submitting = false);
      }
      return;
    }
    for (final ProviderContainer chat
        in container.read(chatPanesProvider.notifier).all) {
      chat.read(chatViewModelProvider.notifier).forgetChannel(created.id);
    }
    if (source != null) {
      container.read(messageReferencesProvider.notifier).seed(source);
      await container
          .read(readStateRepositoryProvider)
          .applyLocalAckUpTo(created.id, created.id);
      if (!sameSession(container)) {
        if (mounted) {
          setState(() => _submitting = false);
        }
        return;
      }
    }
    container
        .read(threadCreateCooldownsProvider.notifier)
        .start(parent.id, parent.rateLimitPerUser);
    if (content.isNotEmpty && sameSession(container)) {
      final Toast toasts = container.read(toastProvider.notifier);
      unawaited(
        forkRunWithExpectedSession(
          userId: originUserId,
          sessionEpoch: originEpoch,
          canPersistResponse: () => sameSession(container),
          action: () => container
              .read(messageRepositoryProvider)
              .sendMessage(
                channelId: created.id,
                content: content,
                personaData: personaData,
              ),
        ).then<void>(
          (_) {},
          onError: (Object error) {
            if (!sameSession(container) &&
                error is DioException &&
                error.type == DioExceptionType.cancel) {
              return;
            }
            toasts.show(
              FluxerToast(
                message: threadErrorText(l10n, error),
                variant: FluxerToastVariant.danger,
              ),
            );
          },
        ),
      );
    }
    if (!mounted || !sameSession(container)) {
      return;
    }
    await _openThreadThenClose(threadId: created.id);
  }

  bool _forkEffectivePrivate() {
    final Channel parent = widget.parent;
    final Message? source = widget.sourceMessage;
    final ThreadActor? actor = ref.read(
      parentThreadActorProvider(parent.guildId, parent.id),
    );
    final bool canPublic =
        actor != null &&
        canCreateThread(
              actor,
              source != null
                  ? ThreadCreateKind.fromMessage
                  : ThreadCreateKind.public,
            ) ==
            null;
    final bool canPrivate =
        source == null &&
        allowsPrivateThreads(parent) &&
        actor != null &&
        canCreateThread(actor, ThreadCreateKind.private) == null;
    return canPrivate && (_private || !canPublic);
  }

  Future<void> _openThreadThenClose({required String threadId}) async {
    final Channel parent = widget.parent;
    ref
      ..listenManual(channelByIdProvider(threadId), (_, _) {})
      ..listenManual(shouldShowMatureContentGateProvider(threadId), (_, _) {});
    Channel? thread;
    try {
      (thread, _) = await (
        ref.read(channelByIdProvider(threadId).future),
        ref.read(shouldShowMatureContentGateProvider(threadId).future),
      ).wait;
    } on Object {
      thread = null;
    }
    final BuildContext hostContext = widget.hostContext;
    if (!mounted || !hostContext.mounted) {
      return;
    }
    widget.hostRef
        .read(threadEnteredFromParentProvider.notifier)
        .enter(threadId, fromParent: true);
    await navigateToChannelContent(
      context: hostContext,
      ref: widget.hostRef,
      guildId: parent.guildId,
      channelId: threadId,
      channel: thread,
    );
    if (mounted) {
      widget.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final Channel parent = widget.parent;
    final Message? source = widget.sourceMessage;
    final ThreadActor? actor = ref.watch(
      parentThreadActorProvider(parent.guildId, parent.id),
    );
    ref.watch(threadCreateCooldownsProvider);
    final bool canPublic =
        actor != null &&
        canCreateThread(
              actor,
              source != null
                  ? ThreadCreateKind.fromMessage
                  : ThreadCreateKind.public,
            ) ==
            null;
    final bool canPrivate =
        source == null &&
        allowsPrivateThreads(parent) &&
        actor != null &&
        canCreateThread(actor, ThreadCreateKind.private) == null;
    final int cooldown = actor == null || bypassesThreadCreateCooldown(actor)
        ? 0
        : ref
              .read(threadCreateCooldownsProvider.notifier)
              .remainingSeconds(parent.id);
    final bool private = canPrivate && (_private || !canPublic);
    final bool disabled =
        _submitting || cooldown > 0 || (!canPublic && !canPrivate);
    return Padding(
      padding: EdgeInsets.fromLTRB(context.layout.s4, 0, context.layout.s4, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (source != null && _sourcePreview.isNotEmpty) ...<Widget>[
            Row(
              children: <Widget>[
                PhosphorIcon(
                  PhosphorIconsBold.chatsCircle,
                  size: 16,
                  color: context.colors.textPrimaryMuted,
                ),
                SizedBox(width: context.layout.s2),
                Expanded(
                  child: Text(
                    _sourcePreview,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.bodySmall.copyWith(
                      color: context.colors.textPrimaryMuted,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: context.layout.s3),
          ],
          FluxerFocusAfterEntrance(
            focusNode: _nameFocus,
            child: FluxerInput(
              controller: _name,
              focusNode: _nameFocus,
              label: l10n.threadName,
              hint: _sourcePreview.isNotEmpty
                  ? _sourcePreview
                  : l10n.threadNewThreadPlaceholder,
              maxLength: threadNameMaxLength,
              errorText: _nameError,
              onChanged: (_) {
                if (_nameError != null) {
                  setState(() => _nameError = null);
                }
              },
            ),
          ),
          if (canPrivate && canPublic) ...<Widget>[
            SizedBox(height: context.layout.s3),
            FluxerSwitchGroup(
              children: <Widget>[
                FluxerSwitchGroupItem(
                  label: l10n.threadPrivate,
                  description: l10n.threadPrivateDescription,
                  value: _private,
                  onChanged: (bool value) => setState(() => _private = value),
                ),
              ],
            ),
          ],
          SizedBox(height: context.layout.s3),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _message,
            builder: (_, TextEditingValue value, _) => PersonaSendingAsRow(
              text: value.text,
              personaChannelId: widget.parent.id,
            ),
          ),
          FluxerInput(
            controller: _message,
            label: l10n.threadStarterMessage,
            hint: l10n.threadStarterMessagePlaceholder,
            maxLines: 4,
            minLines: 1,
          ),
          if (cooldown > 0) ...<Widget>[
            SizedBox(height: context.layout.s2),
            Text(
              l10n.threadCreateCooldown(cooldown),
              style: context.textStyles.bodySmall.copyWith(
                color: context.colors.textPrimaryMuted,
              ),
            ),
          ],
          SizedBox(height: context.layout.s4),
          FluxerButton.primary(
            label: l10n.threadCreate,
            isLoading: _submitting,
            onPressedAsync: disabled ? null : () => _submit(private: private),
          ),
        ],
      ),
    );
  }
}
