import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/permissions/thread_permissions.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/channels/domain/channel.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/providers/pickers/sent_expression_usage_provider.dart';
import 'package:fluxer_app/features/chat/utils/attachments/attachment_native_pickers.dart';
// ignore: unused_import // Fork: upstream's import, unused since the fork's changes.
import 'package:fluxer_app/features/chat/utils/attachments/file_upload_constants.dart';
import 'package:fluxer_app/features/chat/utils/composer/composer_upload_file.dart';
import 'package:fluxer_app/features/forum/data/forum_repository.dart';
import 'package:fluxer_app/features/forum/domain/forum_channel.dart';
import 'package:fluxer_app/features/forum/presentation/widgets/forum_tag_chip.dart';
import 'package:fluxer_app/features/forum/providers/forum_first_messages_provider.dart';
import 'package:fluxer_app/features/threads/presentation/create_thread_sheet.dart';
import 'package:fluxer_app/features/threads/presentation/thread_messages.dart';
import 'package:fluxer_app/features/threads/providers/thread_ui_providers.dart';
import 'package:fluxer_app/features/threads/utils/thread_actions.dart';
import 'package:fluxer_app/features/ui/bottom_sheet/fluxer_bottom_sheet.dart';
import 'package:fluxer_app/features/ui/button/fluxer_button.dart';
import 'package:fluxer_app/features/ui/input/fluxer_input.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/icons/phosphor.dart';
import 'package:fluxer_dart/export.dart' hide ChannelType;

// Fork imports.
// ignore: directives_ordering
import 'package:dio/dio.dart';
import 'package:fluxer_app/core/api/fork_session_request_guard.dart';
import 'package:fluxer_app/core/limits/instance_limit_provider.dart';
import 'package:fluxer_app/features/chat/data/persona_sent_emoji_usage.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/composer/persona_sending_as_row.dart';
import 'package:fluxer_app/features/chat/utils/composer/composer_persona_resolution.dart';
import 'package:fluxer_app/features/profile/providers/persona_providers.dart';
import 'package:fluxer_dart/constants.dart';

Future<void> showForumPostComposerSheet(
  BuildContext context,
  WidgetRef hostRef, {
  required Channel forum,
}) => FluxerBottomSheet.show<void>(
  context,
  title: isMediaChannel(forum)
      ? FluxerLocalizations.of(context).forumNewMediaPost
      : FluxerLocalizations.of(context).forumNewPost,
  builder: (BuildContext sheetContext, VoidCallback close) =>
      _ForumPostComposer(
        hostContext: context,
        hostRef: hostRef,
        forum: forum,
        close: close,
      ),
);

String? forumPostDraftError({
  required Channel forum,
  required String title,
  required String content,
  required List<String> tags,
  required int attachmentCount,
  required bool moderator,
  required FluxerLocalizations l10n,
}) {
  if (title.trim().isEmpty) {
    return l10n.forumPostTitleRequired;
  }
  final List<ForumTagResponse> available = forumAvailableTags(forum);
  if (forumRequiresTag(forum) && available.isNotEmpty && tags.isEmpty) {
    return moderator || available.any((ForumTagResponse tag) => !tag.moderated)
        ? l10n.threadErrorTagRequired
        : l10n.threadErrorNoTagsForEveryone;
  }
  if (isMediaChannel(forum) && attachmentCount == 0) {
    return l10n.forumPostMediaRequired;
  }
  if (content.trim().isEmpty && attachmentCount == 0) {
    return l10n.forumPostContentRequired;
  }
  return null;
}

class _ForumPostComposer extends ConsumerStatefulWidget {
  const _ForumPostComposer({
    required this.hostContext,
    required this.hostRef,
    required this.forum,
    required this.close,
  });

  final BuildContext hostContext;
  final WidgetRef hostRef;
  final Channel forum;
  final VoidCallback close;

  @override
  ConsumerState<_ForumPostComposer> createState() => _ForumPostComposerState();
}

class _ForumPostComposerState extends ConsumerState<_ForumPostComposer> {
  final TextEditingController _title = TextEditingController();
  final TextEditingController _content = TextEditingController();
  List<String> _tags = const <String>[];
  List<ComposerUploadFile> _files = const <ComposerUploadFile>[];
  String? _error;
  bool _submitting = false;
  Timer? _cooldownTicker;

  @override
  void initState() {
    super.initState();
    _cooldownTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _cooldownTicker?.cancel();
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  Future<void> _pick(Future<List<ComposerUploadFile>> Function() picker) async {
    final List<ComposerUploadFile> picked = await picker();
    if (!mounted || picked.isEmpty) {
      return;
    }
    final int maxAttachments = ref.read(
      instanceLimitProvider(LimitKeys.maxAttachmentsPerMessage),
    );
    setState(() {
      _files = <ComposerUploadFile>[
        ..._files,
        ...picked,
      ].take(maxAttachments).toList(growable: false);
      _error = null;
    });
  }

  // Fork: upstream's picker allows a fixed 10 files.
  Future<List<ComposerUploadFile>> _forkPickGalleryUploads() =>
      pickNativeGalleryUploads(
        limit: ref.read(
          instanceLimitProvider(LimitKeys.maxAttachmentsPerMessage),
        ),
      );

  Future<void> _submit() async {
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
    final ThreadActor? actor = ref.read(
      parentThreadActorProvider(widget.forum.guildId, widget.forum.id),
    );
    final String? error = forumPostDraftError(
      forum: widget.forum,
      title: _title.text,
      content: _content.text,
      tags: _tags,
      attachmentCount: _files.length,
      moderator: actor != null && isThreadModeratorFor(actor),
      l10n: l10n,
    );
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    final String originForumId = widget.forum.id;
    final String originTitle = _title.text;
    final String originContent = _content.text;
    final List<String> originTags = List<String>.of(_tags);
    final List<ComposerUploadFile> originFiles = List<ComposerUploadFile>.of(
      _files,
    );
    bool matchesSubmittedForumFields() =>
        mounted &&
        !_submitting &&
        sameSession(originContainer) &&
        widget.forum.id == originForumId &&
        _title.text == originTitle &&
        _content.text == originContent &&
        _forkSameStrings(_tags, originTags) &&
        _forkSameUploadFiles(_files, originFiles);
    String? heldPersonaChoice = ref
        .read(activePersonaProvider)
        .latchedIdFor(originForumId);
    bool canRetryHeldForumPost() =>
        matchesSubmittedForumFields() &&
        ref.read(activePersonaProvider).latchedIdFor(originForumId) ==
            heldPersonaChoice;
    // Fork: the post is made as the persona the picker shows, as a message from
    // the channel composer would be. The tag comes out of the text first, so a
    // tag with nothing after it is not a message.
    final OutgoingMessageResolution? outgoing = await resolveOutgoingPersona(
      ref: ref,
      rawText: originContent,
      channelId: '',
      allowEmptyContent: originFiles.isNotEmpty,
      hasAttachments: originFiles.isNotEmpty,
      personaChannelId: originForumId,
      canProceed: matchesSubmittedForumFields,
      canRetryAsAccount: canRetryHeldForumPost,
      onSendAsAccount: () {
        if (mounted && canRetryHeldForumPost()) {
          return _submit();
        }
        return Future<void>.value();
      },
    );
    if (outgoing == null) {
      if (mounted) {
        heldPersonaChoice = ref
            .read(activePersonaProvider)
            .latchedIdFor(originForumId);
      }
      return;
    }
    if (!mounted || !matchesSubmittedForumFields()) {
      return;
    }
    final String? strippedError = forumPostDraftError(
      forum: widget.forum,
      title: originTitle,
      content: outgoing.text,
      tags: originTags,
      attachmentCount: originFiles.length,
      moderator: actor != null && isThreadModeratorFor(actor),
      l10n: l10n,
    );
    if (strippedError != null) {
      setState(() => _error = strippedError);
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    final Channel forum = widget.forum;
    // Fork: pre-capture container and account user id before awaiting post
    // creation in case the sheet closes mid-flight (tyne-chat/tyne#946).
    final ProviderContainer container = originContainer;
    final String accountUserId = originUserId;
    final ActivePersonaNotifier activePersonas = ref.read(
      activePersonaProvider.notifier,
    );
    final String postId;
    try {
      final ({String postId, Message? firstMessage}) result =
          await forkRunWithExpectedSession(
            userId: originUserId,
            sessionEpoch: originEpoch,
            canPersistResponse: () => sameSession(container),
            action: () => container
                .read(forumRepositoryProvider)
                .createPost(
                  guildId: forum.guildId,
                  forumId: forum.id,
                  draft: ForumPostDraft(
                    name: originTitle,
                    content: outgoing.text,
                    personaData: outgoing.personaData,
                    appliedTags: originTags,
                    files: originFiles,
                    autoArchiveDuration: forum.defaultAutoArchiveDuration,
                  ),
                ),
          );
      if (!sameSession(container)) {
        if (mounted) {
          setState(() => _submitting = false);
        }
        return;
      }
      postId = result.postId;
      // Fork: the sheet may be gone by now; read through the captured container.
      unawaited(
        container
            .read(sentExpressionUsageProvider)
            .recordMessage(content: _content.text),
      );
      // Fork: with a persona remembered per channel, the new post starts as
      // whoever opened it.
      activePersonas.startChannelAs(
        postId,
        outgoing.personaData?['id'] as String?,
      );
      // Fork: and its emojis count for the persona it was posted as, as upstream
      // counts them for the account just above (tyne-chat/tyne#1178).
      unawaited(
        container
            .read(forkPersonaSentEmojiUsageProvider)
            .recordMessage(
              content: _content.text,
              personaId: outgoing.personaData?['id'] as String?,
            ),
      );
      final Message? firstMessage = result.firstMessage;
      if (firstMessage != null) {
        container
            .read(forumFirstMessagesProvider(accountUserId).notifier)
            .put(firstMessage);
      }
    } on Object catch (failure) {
      if (!sameSession(container) &&
          failure is DioException &&
          failure.type == DioExceptionType.cancel) {
        if (mounted) {
          setState(() => _submitting = false);
        }
        return;
      }
      if (!mounted) {
        return;
      }
      setState(() {
        _submitting = false;
        _error = threadErrorText(l10n, failure);
      });
      return;
    }
    if (!sameSession(container)) {
      return;
    }
    container
        .read(threadCreateCooldownsProvider.notifier)
        .start(forum.id, forum.rateLimitPerUser);
    if (!mounted ||
        !widget.hostContext.mounted ||
        !widget.hostRef.context.mounted ||
        !sameSession(container)) {
      return;
    }
    final BuildContext hostContext = widget.hostContext;
    final WidgetRef hostRef = widget.hostRef;
    widget.close();
    if (!hostContext.mounted || !hostRef.context.mounted) {
      return;
    }
    await openThreadById(
      hostContext,
      hostRef,
      guildId: forum.guildId,
      threadId: postId,
      fromParent: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final Channel forum = widget.forum;
    final ThreadActor? actor = ref.watch(
      parentThreadActorProvider(forum.guildId, forum.id),
    );
    ref.watch(threadCreateCooldownsProvider);
    final int cooldown = actor == null || bypassesThreadCreateCooldown(actor)
        ? 0
        : ref
              .read(threadCreateCooldownsProvider.notifier)
              .remainingSeconds(forum.id);
    final bool moderator = actor != null && isThreadModeratorFor(actor);
    final List<ForumTagResponse> tags = <ForumTagResponse>[
      for (final ForumTagResponse tag in forumAvailableTags(forum))
        if (moderator || !tag.moderated) tag,
    ];
    final String guidelines = forum.topic?.trim() ?? '';
    final layout = context.layout;
    final colors = context.colors;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: layout.s4),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (guidelines.isNotEmpty) ...<Widget>[
              Container(
                padding: EdgeInsets.all(layout.s3),
                decoration: BoxDecoration(
                  color: FluxerBottomSheet.cardColorOf(context),
                  borderRadius: layout.radiusXl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.forumPostGuidelines,
                      style: context.textStyles.label.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: layout.s1),
                    Text(
                      guidelines,
                      style: context.textStyles.bodySmall.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: layout.s3),
            ],
            FluxerInput(
              label: l10n.forumPostTitle,
              hint: l10n.forumPostTitle,
              controller: _title,
              maxLength: forumPostNameMaxLength,
              autofocus: true,
              onChanged: (_) => setState(() => _error = null),
            ),
            SizedBox(height: layout.s3),
            PersonaSendingAsRow(
              text: _content.text,
              hasAttachments: _files.isNotEmpty,
              posting: true,
              personaChannelId: widget.forum.id,
            ),
            FluxerInput.multiline(
              label: l10n.forumPostMessage,
              hint: isMediaChannel(forum)
                  ? l10n.forumPostMediaPlaceholder
                  : l10n.forumPostMessagePlaceholder,
              controller: _content,
              onChanged: (_) => setState(() => _error = null),
            ),
            if (tags.isNotEmpty) ...<Widget>[
              SizedBox(height: layout.s3),
              Text(
                forumRequiresTag(forum)
                    ? l10n.forumPostTagsRequired
                    : l10n.forumPostTags,
                style: context.textStyles.label.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: layout.s2),
              ForumTagSelector(
                tags: tags,
                selected: _tags,
                maxSelected: maxAppliedTagsPerPost,
                onToggle: (String id) => setState(() {
                  _error = null;
                  _tags = _tags.contains(id)
                      ? <String>[
                          for (final String tag in _tags)
                            if (tag != id) tag,
                        ]
                      : <String>[..._tags, id];
                }),
              ),
            ],
            SizedBox(height: layout.s3),
            Wrap(
              spacing: layout.s2,
              runSpacing: layout.s2,
              children: <Widget>[
                FluxerButton.secondary(
                  onPressed: _submitting
                      ? null
                      : () => unawaited(_pick(_forkPickGalleryUploads)),
                  icon: PhosphorIconsBold.image,
                  label: l10n.forumPostAddMedia,
                  fitContent: true,
                ),
                if (!isMediaChannel(forum))
                  FluxerButton.secondary(
                    onPressed: _submitting
                        ? null
                        : () => unawaited(_pick(pickNativeFileUploads)),
                    icon: PhosphorIconsBold.paperclip,
                    label: l10n.forumPostAddFile,
                    fitContent: true,
                  ),
              ],
            ),
            for (int i = 0; i < _files.length; i++)
              Padding(
                padding: EdgeInsets.only(top: layout.s2),
                child: Row(
                  children: <Widget>[
                    PhosphorIcon(
                      PhosphorIconsBold.file,
                      size: 16,
                      color: colors.textTertiary,
                    ),
                    SizedBox(width: layout.s2),
                    Expanded(
                      child: Text(
                        _files[i].displayFilename ?? _files[i].file.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.bodySmall,
                      ),
                    ),
                    FluxerButton.ghost(
                      onPressed: _submitting
                          ? null
                          : () => setState(() {
                              _files = <ComposerUploadFile>[
                                for (int j = 0; j < _files.length; j++)
                                  if (j != i) _files[j],
                              ];
                            }),
                      icon: PhosphorIconsBold.x,
                      isSquare: true,
                      semanticLabel: l10n.forumPostRemoveAttachment,
                    ),
                  ],
                ),
              ),
            if (_error != null) ...<Widget>[
              SizedBox(height: layout.s3),
              Text(
                _error!,
                style: context.textStyles.bodySmall.copyWith(
                  color: colors.textDanger,
                ),
              ),
            ],
            if (cooldown > 0) ...<Widget>[
              SizedBox(height: layout.s3),
              Text(
                l10n.forumPostCooldown(cooldown),
                style: context.textStyles.bodySmall.copyWith(
                  color: colors.textWarning,
                ),
              ),
            ],
            SizedBox(height: layout.s4),
            FluxerButton.primary(
              onPressed: _submitting || cooldown > 0
                  ? null
                  : () => unawaited(_submit()),
              isLoading: _submitting,
              label: l10n.forumPostSubmit,
            ),
          ],
        ),
      ),
    );
  }
}

bool _forkSameStrings(List<String> a, List<String> b) {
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

bool _forkSameUploadFiles(
  List<ComposerUploadFile> a,
  List<ComposerUploadFile> b,
) {
  if (a.length != b.length) {
    return false;
  }
  for (int i = 0; i < a.length; i++) {
    if (!identical(a[i].file, b[i].file) ||
        a[i].file.path != b[i].file.path ||
        a[i].displayFilename != b[i].displayFilename ||
        a[i].galleryAssetId != b[i].galleryAssetId) {
      return false;
    }
  }
  return true;
}
