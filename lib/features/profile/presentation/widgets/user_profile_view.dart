import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/constants/media_proxy_sizes.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' as db;
import 'package:fluxer_app/core/gateway/member_presence_subscriptions.dart';
import 'package:fluxer_app/core/media/fluxer_media_url.dart';
import 'package:fluxer_app/core/permissions/permission.dart';
import 'package:fluxer_app/core/permissions/permission_resolver.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/core/providers/instance/runtime_config_provider.dart';
import 'package:fluxer_app/core/router/navigate_to_content.dart';
import 'package:fluxer_app/core/router/route_names.dart' show RoutePaths;
import 'package:fluxer_app/core/talker.dart';
import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/dm/domain/channel_types.dart';
import 'package:fluxer_app/features/dm/domain/dm_conversation.dart';
import 'package:fluxer_app/features/friends/domain/friend.dart';
import 'package:fluxer_app/features/friends/providers/friend_providers.dart';
import 'package:fluxer_app/features/members/domain/member.dart';
import 'package:fluxer_app/features/members/domain/role_management.dart';
import 'package:fluxer_app/features/members/presentation/widgets/user_profile_roles_section.dart';
import 'package:fluxer_app/features/members/providers/member_providers.dart';
import 'package:fluxer_app/features/profile/domain/custom_status_utils.dart';
import 'package:fluxer_app/features/profile/domain/user_profile_image_kind.dart';
import 'package:fluxer_app/features/profile/domain/user_profile_modal_callbacks.dart';
import 'package:fluxer_app/features/profile/domain/user_profile_modal_data.dart';
import 'package:fluxer_app/features/profile/presentation/menus/image_menu.dart';
import 'package:fluxer_app/features/profile/presentation/sheets/confirmation_sheet.dart';
import 'package:fluxer_app/features/profile/presentation/sheets/note_edit_sheet.dart';
import 'package:fluxer_app/features/profile/presentation/sheets/profile_tab_menu_sheet.dart';
import 'package:fluxer_app/features/profile/presentation/sheets/status_change_sheet.dart';
import 'package:fluxer_app/features/profile/presentation/sheets/user_profile_actions_sheet.dart';
import 'package:fluxer_app/features/profile/presentation/widgets/bio_card.dart';
import 'package:fluxer_app/features/profile/presentation/widgets/custom_status.dart';
import 'package:fluxer_app/features/profile/presentation/widgets/full_profile/content.dart';
import 'package:fluxer_app/features/profile/presentation/widgets/identity_avatar.dart';
import 'package:fluxer_app/features/profile/presentation/widgets/limited_notice.dart';
import 'package:fluxer_app/features/profile/presentation/widgets/loading_skeleton.dart';
import 'package:fluxer_app/features/profile/presentation/widgets/mutuals_section.dart';
import 'package:fluxer_app/features/profile/presentation/widgets/note_card.dart';
import 'package:fluxer_app/features/profile/presentation/widgets/popout/hover_actions.dart';
import 'package:fluxer_app/features/profile/presentation/widgets/popout_frame.dart';
import 'package:fluxer_app/features/profile/presentation/widgets/relationship_button.dart';
import 'package:fluxer_app/features/profile/presentation/widgets/self_card.dart';
import 'package:fluxer_app/features/profile/presentation/widgets/user_profile_action_card_row.dart';
import 'package:fluxer_app/features/profile/presentation/widgets/user_profile_banner.dart';
import 'package:fluxer_app/features/profile/presentation/widgets/user_profile_header.dart';
import 'package:fluxer_app/features/profile/presentation/widgets/voice_activity/section.dart';
import 'package:fluxer_app/features/profile/providers/mutual_groups_provider.dart';
import 'package:fluxer_app/features/profile/providers/own_badges_provider.dart';
import 'package:fluxer_app/features/profile/providers/user_note_view_model.dart';
import 'package:fluxer_app/features/profile/providers/user_presence_provider.dart';
import 'package:fluxer_app/features/profile/providers/user_profile_guild_provider.dart';
import 'package:fluxer_app/features/profile/providers/user_relationship_provider.dart';
import 'package:fluxer_app/features/profile/utils/hosted_layout.dart';
import 'package:fluxer_app/features/profile/utils/menu_capabilities.dart';
import 'package:fluxer_app/features/profile/utils/user_direct_actions.dart';
import 'package:fluxer_app/features/settings/presentation/user_settings_modal.dart';
import 'package:fluxer_app/features/settings/providers/view_models/user_settings_view_model.dart';
import 'package:fluxer_app/features/shell/hosted_ui/background_bleed.dart';
import 'package:fluxer_app/features/ui/ui.dart';
import 'package:fluxer_app/features/voice/presentation/widgets/verify_encryption/profile_button.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/icons/phosphor.dart';
import 'package:fluxer_app/shared/providers/input_modality_provider.dart';
import 'package:fluxer_app/shared/providers/user_profile.dart';
import 'package:fluxer_app/shared/utils/api_error_presentation.dart';
import 'package:fluxer_app/shared/utils/fluxer_haptics.dart';
import 'package:fluxer_app/shared/utils/guild_user_display.dart';
import 'package:fluxer_app/shared/utils/snowflake_time.dart';
import 'package:fluxer_app/shared/utils/user_tag.dart';
import 'package:fluxer_dart/constants.dart';
import 'package:fluxer_dart/export.dart';
import 'package:go_router/go_router.dart';

// Fork imports.
// ignore: directives_ordering
import 'package:fluxer_app/features/profile/domain/imported_placeholder.dart';
import 'package:fluxer_app/features/profile/domain/persona.dart';
import 'package:fluxer_app/features/profile/domain/persona_color.dart';
import 'package:fluxer_app/features/profile/domain/persona_image_urls.dart'
    as persona_images;
import 'package:fluxer_app/features/profile/domain/public_persona.dart';
import 'package:fluxer_app/features/profile/presentation/sheets/edit_persona_sheet.dart';
import 'package:fluxer_app/features/profile/presentation/user_profile_sheet.dart';
import 'package:fluxer_app/features/profile/presentation/widgets/imported_conversation_button.dart';
import 'package:fluxer_app/features/profile/presentation/widgets/imported_user_tag.dart';
import 'package:fluxer_app/features/profile/presentation/widgets/persona_block_actions.dart';
import 'package:fluxer_app/features/profile/presentation/widgets/persona_gallery_entry.dart';
import 'package:fluxer_app/features/profile/providers/persona_providers.dart';
import 'package:fluxer_app/features/profile/providers/public_persona_list_provider.dart';
import 'package:fluxer_app/features/profile/providers/public_persona_provider.dart';
import 'package:fluxer_app/l10n_fork/fork_localizations_x.dart';

const double _kBannerHeight = 184;
const double _kAvatarOverlap =
    kUserProfileAvatarSize / 2 + kUserProfileAvatarRingWidth;

class UserProfileView extends ConsumerStatefulWidget {
  const UserProfileView({
    required this.userId,
    required this.scrollController,
    required this.autoFocusNote,
    this.guildId,
    this.onCloseRequested,
    this.useCurrentUserCache = false,
    this.showTopHandle = false,
    this.isWebhook = false,
    this.personaId,
    this.personaProfile,
    this.message,
    this.popout = false,
    this.onOpenFullProfile,
    this.onOpenFullProfileNote,
    this.modal = false,
    this.onOpenUserProfile,
    super.key,
  });

  final String userId;
  final String? personaId;

  /// Fork: the persona's profile card, when the caller already holds it (the
  /// "Personas (N)" gallery's list), so that none is fetched
  /// (tyne-chat/tyne#640). Ignored for your own personas.
  final PublicPersona? personaProfile;
  final String? guildId;
  final bool autoFocusNote;
  final ScrollController scrollController;
  final VoidCallback? onCloseRequested;
  final bool useCurrentUserCache;
  final bool showTopHandle;
  final bool isWebhook;
  final Message? message;
  final bool popout;
  final VoidCallback? onOpenFullProfile;
  final VoidCallback? onOpenFullProfileNote;
  final bool modal;
  final ValueChanged<String>? onOpenUserProfile;

  @override
  ConsumerState<UserProfileView> createState() => _UserProfileViewState();
}

class _UserProfileViewState extends ConsumerState<UserProfileView> {
  bool _autoFocusTriggered = false;
  bool _showGlobalProfile = false;
  final ValueNotifier<bool> _popoutHovered = ValueNotifier<bool>(false);
  MemberPresenceSubscriptions? _presenceSubscriptions;
  ({String guildId, String userId})? _presenceTarget;

  @override
  void initState() {
    super.initState();
    _syncPresenceSubscription();
  }

  @override
  void dispose() {
    _releasePresenceSubscription();
    _popoutHovered.dispose();
    super.dispose();
  }

  void _syncPresenceSubscription() {
    final String? guildId = widget.guildId;
    final String? accountUserId = accountUserIdOrNull(ref);
    final ({String guildId, String userId})? next =
        guildId == null ||
            guildId.isEmpty ||
            widget.isWebhook ||
            accountUserId == null ||
            accountUserId == widget.userId
        ? null
        : (guildId: guildId, userId: widget.userId);
    if (next == _presenceTarget) {
      return;
    }
    _releasePresenceSubscription();
    if (next == null || accountUserId == null) {
      return;
    }
    final MemberPresenceSubscriptions subscriptions = ref.read(
      memberPresenceSubscriptionsProvider(accountUserId),
    )..subscribe(next.guildId, next.userId);
    _presenceSubscriptions = subscriptions;
    _presenceTarget = next;
  }

  void _releasePresenceSubscription() {
    final ({String guildId, String userId})? target = _presenceTarget;
    if (target != null) {
      _presenceSubscriptions?.unsubscribe(target.guildId, target.userId);
    }
    _presenceSubscriptions = null;
    _presenceTarget = null;
  }

  void _openNoteFromPopout(String userId, String? note) {
    final VoidCallback? openNote = widget.onOpenFullProfileNote;
    if (openNote != null) {
      openNote();
      return;
    }
    unawaited(
      UserProfileNoteEditSheet.show(context, userId: userId, initialNote: note),
    );
  }

  @override
  void didUpdateWidget(covariant UserProfileView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userId != widget.userId ||
        oldWidget.guildId != widget.guildId) {
      _showGlobalProfile = false;
    }
    _syncPresenceSubscription();
  }

  void _requestClose() {
    final VoidCallback? onCloseRequested = widget.onCloseRequested;
    if (onCloseRequested == null) {
      return;
    }
    onCloseRequested();
  }

  void _openProfileTabMenu() {
    FluxerHaptics.medium();
    unawaited(ProfileTabMenuSheet.show(context, ref));
  }

  void _openStatusSheet() {
    FluxerHaptics.medium();
    unawaited(StatusChangeSheet.show(context));
  }

  Future<void> _handleMessage(String userId, bool isBlocked, String username) =>
      openDirectMessageWithUser(
        context,
        ref,
        userId,
        blockedDisplayName: isBlocked ? username : null,
        onOpened: _requestClose,
      );

  Future<void> _handleOutboundDmCall({
    required String peerUserId,
    required bool isBlocked,
    required String username,
    required bool startWithVideo,
  }) => startDirectCallWithUser(
    context,
    ref,
    peerUserId,
    startWithVideo: startWithVideo,
    blockedDisplayName: isBlocked ? username : null,
  );

  Future<void> _showMutualFriendProfile(String userId) {
    return FluxerBottomSheet.showScrollable<void>(
      context,
      useRootNavigator: true,
      minChildSize: 0.5,
      showDragHandle: false,
      builder: (sheetContext, scrollController, close) => UserProfileView(
        userId: userId,
        guildId: widget.guildId,
        autoFocusNote: false,
        scrollController: scrollController,
        onCloseRequested: close,
        showTopHandle: !usesDesktopPointerUi(sheetContext),
      ),
    );
  }

  void _openMutualCommunity(String guildId) {
    _requestClose();
    context.go(RoutePaths.guild(guildId));
  }

  Future<void> _handleRelationshipAction({
    required Future<void> Function() repoCall,
    required ApiErrorAction errorAction,
    String? confirmTitle,
    String? confirmDescription,
    String? confirmPrimary,
    FluxerButtonVariant? confirmVariant,
  }) async {
    if (confirmTitle != null) {
      final bool ok = await UserProfileConfirmationSheet.show(
        context,
        title: confirmTitle,
        description: confirmDescription!,
        primaryLabel: confirmPrimary!,
        primaryVariant: confirmVariant!,
      );
      if (!ok) {
        return;
      }
    }
    try {
      await repoCall();
    } on Object catch (err, st) {
      talker.error(
        '[UserProfileSheet] Relationship action failed: $err',
        err,
        st,
      );
      if (!mounted) {
        return;
      }
      await showApiError(context, errorAction, err);
    }
  }

  void _maybeAutoFocusNote(AsyncValue<String?> noteAsync) {
    if (_autoFocusTriggered ||
        widget.modal ||
        !widget.autoFocusNote ||
        !noteAsync.hasValue) {
      return;
    }
    _autoFocusTriggered = true;
    final String? initial = noteAsync.value;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      unawaited(
        UserProfileNoteEditSheet.show(
          context,
          userId: widget.userId,
          initialNote: initial,
        ),
      );
    });
  }

  Widget _buildLoadedView({
    required String userId,
    required String username,
    required String discriminator,
    required String displayName,
    required String? avatarUrl,
    required int? avatarColor,
    required Color bannerColor,
    required String? bannerUrl,
    required String? bio,
    required DateTime? accountMemberSince,
    required DateTime? guildMemberSince,
    required String? guildName,
    required String? guildIconUrl,
    required List<MemberRole> memberRoles,
    required List<ProfileBadgeResponse> profileBadges,
    required List<UserPartialResponse> mutualFriends,
    required List<UserProfileFullResponseMutualGuilds> mutualCommunities,
    required UserPartialResponse? actionUser,
    required List<ConnectionResponse> connections,
    required Friend? relationship,
    required String? pronouns,
    required String? customStatus,
    required AsyncValue<db.User?> presenceAsync,
    required String? note,
    required bool isCurrentUser,
    required bool hasGuildProfile,
    required bool isShowingGlobalProfile,
    int? timezoneOffset,
    ProfileMenuCapabilities menuCaps = ProfileMenuCapabilities.none,
    String? guildMemberNick,
    DateTime? guildMemberTimeoutUntil,
    String? profileGuildId,
    Set<String> memberRoleIds = const <String>{},
    List<MemberRole> allGuildRoles = const <MemberRole>[],
    bool canManageRoles = false,
    bool isGuildOwner = false,
    MemberRole? viewerHighestRole,
    bool isWebhook = false,
    bool isBot = false,
    bool isSystem = false,
    bool canCall = true,
    // Fork: an imported placeholder account: no message, call or friend actions (tyne-chat/tyne#682),
    // only Open DM for its imported conversation (tyne-chat/tyne#696).
    bool forkImported = false,
    bool profileLimited = false,
  }) {
    final layout = context.layout;
    final colors = context.colors;
    final bool isBlocked = relationship?.friendStatus == FriendStatus.blocked;
    final EdgeInsets hostedSide = profileHostedSideContentInsets(context);
    final double contentPadLeft = layout.s4 + hostedSide.left;
    final double contentPadRight = layout.s4 + hostedSide.right;
    // Fork: whose personas the "Personas (N)" pill and row open (tyne-chat/tyne#189).
    final PersonaGalleryOwner? forkPersonas = personaGalleryOwnerFor(
      userId: userId,
      isSelf: isCurrentUser,
      name: displayName,
      avatarUrl: avatarUrl,
      avatarColor: avatarColor,
      guildId: widget.guildId,
      hidden: isWebhook || isBot || isSystem,
    );
    void openActions(Offset position) {
      unawaited(
        UserProfileActionsSheet.show(
          context,
          ref,
          relationship: relationship,
          user: actionUser!,
          isCurrentUser: isCurrentUser,
          position: position,
          hasGuildProfile: hasGuildProfile,
          isShowingGlobalProfile: isShowingGlobalProfile,
          onShowGlobalProfile: () {
            setState(() => _showGlobalProfile = true);
          },
          onShowCommunityProfile: () {
            setState(() => _showGlobalProfile = false);
          },
          displayName: displayName,
          guildId: widget.guildId,
          message: widget.message,
          avatarUrl: avatarUrl,
          avatarColor: avatarColor,
          capabilities: menuCaps,
          currentNick: guildMemberNick,
          currentTimeoutUntil: guildMemberTimeoutUntil,
          allGuildRoles: allGuildRoles,
          memberRoleIds: memberRoleIds,
          canManageRoles: canManageRoles,
          isGuildOwner: isGuildOwner,
          viewerHighestRole: viewerHighestRole,
          canReportUserProfile: true,
        ),
      );
    }

    if (widget.modal) {
      return UserProfileModalContent(
        data: UserProfileModalData(
          forkImported: forkImported,
          forkPersonas: forkPersonas,
          userId: userId,
          user: actionUser,
          username: username,
          discriminator: discriminator,
          displayName: displayName,
          avatarUrl: avatarUrl,
          avatarColor: avatarColor,
          accentColor: bannerColor,
          bannerUrl: bannerUrl,
          bio: bio,
          accountMemberSince: accountMemberSince,
          guildMemberSince: guildMemberSince,
          guildName: guildName,
          guildIconUrl: guildIconUrl,
          memberRoles: memberRoles,
          profileBadges: profileBadges,
          mutualFriends: mutualFriends,
          mutualCommunities: mutualCommunities,
          connections: connections,
          relationship: relationship,
          pronouns: pronouns,
          customStatus: customStatus,
          note: note,
          isCurrentUser: isCurrentUser,
          hasGuildProfile: hasGuildProfile,
          isShowingGlobalProfile: isShowingGlobalProfile,
          timezoneOffset: timezoneOffset,
          profileGuildId: profileGuildId,
          memberRoleIds: memberRoleIds,
          allGuildRoles: allGuildRoles,
          canManageRoles: canManageRoles,
          isGuildOwner: isGuildOwner,
          viewerHighestRole: viewerHighestRole,
          isBot: isBot,
          isSystem: isSystem,
          canCall: canCall,
          profileLimited: profileLimited,
        ),
        callbacks: UserProfileModalCallbacks(
          onClose: _requestClose,
          onMessage: () => _handleMessage(userId, isBlocked, username),
          onEditProfile: () {
            _requestClose();
            unawaited(
              UserSettingsModal.show(context, openProfileSection: true),
            );
          },
          onToggleGlobalProfile: () =>
              setState(() => _showGlobalProfile = !_showGlobalProfile),
          onOpenUser: (String id) {
            final ValueChanged<String>? openUser = widget.onOpenUserProfile;
            if (openUser != null) {
              openUser(id);
              return;
            }
            unawaited(_showMutualFriendProfile(id));
          },
          onOpenCommunity: _openMutualCommunity,
          onOpenGroup: (DmConversation dm) {
            _requestClose();
            navigateToContent(context, RoutePaths.dmChannel(dm.id));
          },
        ),
        autoFocusNote: widget.autoFocusNote,
      );
    }
    if (widget.popout) {
      return _buildPopoutCard(
        forkImported: forkImported,
        userId: userId,
        username: username,
        discriminator: discriminator,
        displayName: displayName,
        avatarUrl: avatarUrl,
        avatarColor: avatarColor,
        bannerColor: bannerColor,
        bannerUrl: bannerUrl,
        bio: bio,
        accountMemberSince: accountMemberSince,
        guildMemberSince: guildMemberSince,
        guildName: guildName,
        guildIconUrl: guildIconUrl,
        memberRoles: memberRoles,
        profileBadges: profileBadges,
        connections: connections,
        pronouns: pronouns,
        customStatus: customStatus,
        isCurrentUser: isCurrentUser,
        isBlocked: isBlocked,
        timezoneOffset: timezoneOffset,
        profileGuildId: profileGuildId,
        memberRoleIds: memberRoleIds,
        allGuildRoles: allGuildRoles,
        canManageRoles: canManageRoles,
        isGuildOwner: isGuildOwner,
        viewerHighestRole: viewerHighestRole,
        isWebhook: isWebhook,
        isBot: isBot,
        isSystem: isSystem,
        note: note,
        profileLimited: profileLimited,
      );
    }
    Widget scrollView = CustomScrollView(
      controller: widget.scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: <Widget>[
        SliverToBoxAdapter(
          child: SizedBox(
            height: _kBannerHeight + _kAvatarOverlap,
            child: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: _kBannerHeight,
                  child: ClipRRect(
                    borderRadius: BorderRadius.vertical(
                      top: layout.radiusXxl.topLeft,
                    ),
                    child: UserProfileBanner(
                      bannerUrl: bannerUrl,
                      bannerColor: bannerColor,
                    ),
                  ),
                ),
                if (widget.showTopHandle)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Center(
                        child: Container(
                          width: 36,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(9999),
                          ),
                        ),
                      ),
                    ),
                  ),
                PositionedDirectional(
                  start: contentPadLeft,
                  top: _kBannerHeight - _kAvatarOverlap,
                  child: UserProfileIdentityAvatar(
                    userId: userId,
                    displayName: displayName,
                    avatarUrl: avatarUrl,
                    avatarColor: avatarColor,
                    showStatus: !isWebhook,
                    onTap: widget.useCurrentUserCache ? _openStatusSheet : null,
                  ),
                ),
                if (!isWebhook)
                  PositionedDirectional(
                    end: contentPadRight,
                    top: _kBannerHeight + layout.s2,
                    child: Row(
                      children: <Widget>[
                        UserProfileRelationshipButton(
                          relationshipStatus: relationship?.friendStatus,
                          isCurrentUser: isCurrentUser,
                          allowFriendRequests:
                              !forkImported &&
                              !ref.watch(
                                instanceRuntimeConfigProvider.select(
                                  (config) => config.directMessagesDisabled,
                                ),
                              ),
                          onUnblock: () => _handleRelationshipAction(
                            repoCall: () => ref
                                .read(friendRepositoryProvider)
                                .removeRelationship(userId),
                            errorAction: ApiErrorAction.unblockUser,
                            confirmTitle: FluxerLocalizations.of(
                              context,
                            ).userProfileUnblockConfirmTitle,
                            confirmDescription: FluxerLocalizations.of(
                              context,
                            ).userProfileUnblockConfirmDescription(username),
                            confirmPrimary: FluxerLocalizations.of(
                              context,
                            ).userProfileUnblockUser,
                            confirmVariant: FluxerButtonVariant.primary,
                          ),
                          onRemoveFriend: () => _handleRelationshipAction(
                            repoCall: () => ref
                                .read(friendRepositoryProvider)
                                .removeRelationship(userId),
                            errorAction: ApiErrorAction.removeFriend,
                            confirmTitle: FluxerLocalizations.of(
                              context,
                            ).userProfileRemoveFriendConfirmTitle,
                            confirmDescription: FluxerLocalizations.of(context)
                                .userProfileRemoveFriendConfirmDescription(
                                  username,
                                ),
                            confirmPrimary: FluxerLocalizations.of(
                              context,
                            ).userProfileRemoveFriend,
                            confirmVariant: FluxerButtonVariant.dangerPrimary,
                          ),
                          onAcceptRequest: () => _handleRelationshipAction(
                            repoCall: () => ref
                                .read(friendRepositoryProvider)
                                .acceptFriendRequest(userId),
                            errorAction: ApiErrorAction.acceptFriendRequest,
                          ),
                          onCancelRequest: () => _handleRelationshipAction(
                            repoCall: () => ref
                                .read(friendRepositoryProvider)
                                .removeRelationship(userId),
                            errorAction: ApiErrorAction.cancelFriendRequest,
                          ),
                          onSendFriendRequest: () => _handleRelationshipAction(
                            repoCall: () => ref
                                .read(friendRepositoryProvider)
                                .sendFriendRequest(userId),
                            errorAction: ApiErrorAction.sendFriendRequest,
                          ),
                        ),
                        SizedBox(width: layout.s2),
                        if (actionUser == null)
                          FluxerButton.circleAlt(
                            icon: PhosphorIconsFill.gear,
                            semanticLabel: FluxerLocalizations.of(
                              context,
                            ).nagbarOpenSettings,
                            onPressed: () => UserSettingsModal.show(context),
                          )
                        else
                          _MoreButton(onTap: openActions),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsetsDirectional.fromSTEB(
            contentPadLeft,
            layout.s2,
            contentPadRight,
            (FluxerBottomSheet.isInSheet(context) ? 0 : layout.s4) +
                FluxerBottomSheet.scrollBottomPaddingOf(context),
          ),
          sliver: SliverList(
            delegate: SliverChildListDelegate.fixed(<Widget>[
              UserProfileHeader(
                forkNameTrailing: accountPersonaNameTrailing(
                  forkPersonas,
                  imported: forkImported,
                ),
                username: username,
                discriminator: discriminator,
                displayName: displayName,
                badges: profileBadges,
                customStatus: customStatus,
                pronouns: pronouns,
                showUsername: !isWebhook,
                isBot: isBot || isWebhook,
                isSystem: isSystem,
                isCurrentUser: isCurrentUser,
                onDisplayNameTap: widget.useCurrentUserCache
                    ? _openProfileTabMenu
                    : null,
              ),
              if (!isWebhook) ...[
                SizedBox(height: layout.s4),
                UserProfileActionCardRow(
                  isCurrentUser: isCurrentUser,
                  isFriend: relationship?.friendStatus == FriendStatus.accepted,
                  isBlocked: isBlocked,
                  canCall:
                      !forkImported &&
                      canCall &&
                      !ref.watch(
                        instanceRuntimeConfigProvider.select(
                          (config) =>
                              config.directMessagesDisabled ||
                              !config.voiceEnabled,
                        ),
                      ),
                  showMessage:
                      !forkImported &&
                      !ref.watch(
                        instanceRuntimeConfigProvider.select(
                          (config) => config.directMessagesDisabled,
                        ),
                      ),
                  onMessage: () => _handleMessage(userId, isBlocked, username),
                  onVoiceCall: () => _handleOutboundDmCall(
                    peerUserId: userId,
                    isBlocked: isBlocked,
                    username: username,
                    startWithVideo: false,
                  ),
                  onVideoCall: () => _handleOutboundDmCall(
                    peerUserId: userId,
                    isBlocked: isBlocked,
                    username: username,
                    startWithVideo: true,
                  ),
                  onEditProfile: () =>
                      UserSettingsModal.show(context, openProfileSection: true),
                ),
                ImportedConversationAction(
                  userId: userId,
                  imported: forkImported,
                  onOpen: () => _handleMessage(userId, isBlocked, username),
                ),
                if (!isCurrentUser)
                  VerifyEncryptionProfileButton(
                    userId: userId,
                    displayName: displayName,
                    onOpen: _requestClose,
                    padding: EdgeInsets.only(top: layout.s3),
                  ),
                if (widget.useCurrentUserCache) ...[
                  SizedBox(height: layout.s3),
                  const UserProfileSelfCard(),
                ],
                SizedBox(height: layout.s4),
                UserProfileBioCard(
                  bio: bio,
                  userId: userId,
                  guildId: profileGuildId,
                  accountMemberSince: accountMemberSince,
                  guildMemberSince: guildMemberSince,
                  guildName: guildName,
                  guildIconUrl: guildIconUrl,
                  connections: connections,
                  timezoneOffset: timezoneOffset,
                ),
                if (profileGuildId != null) ...<Widget>[
                  SizedBox(height: layout.s4),
                  UserProfileRolesSection(
                    guildId: profileGuildId,
                    userId: userId,
                    memberRoles: memberRoles,
                    memberRoleIds: memberRoleIds,
                    allGuildRoles: allGuildRoles,
                    canManageRoles: canManageRoles,
                    isGuildOwner: isGuildOwner,
                    viewerHighestRole: viewerHighestRole,
                  ),
                ],
                SizedBox(height: layout.s4),
                // Fork: your own "Personas (N)" row, where others' profiles show the mutuals.
                ...ownPersonaGallerySection(forkPersonas, gap: layout.s4),
                if (!isCurrentUser) ...[
                  UserProfileMutualsSection(
                    forkLeadingRows: personaGalleryLeadingRows(
                      ref,
                      forkPersonas,
                    ),
                    friends: mutualFriends,
                    communities: mutualCommunities,
                    groups: ref.watch(mutualGroupsProvider(userId)),
                    onGroupTap: (DmConversation group) {
                      _requestClose();
                      navigateToContent(
                        context,
                        RoutePaths.dmChannel(group.id),
                      );
                    },
                    onFriendTap: (UserPartialResponse friend) =>
                        _showMutualFriendProfile(friend.id),
                    onCommunityTap:
                        (UserProfileFullResponseMutualGuilds community) =>
                            _openMutualCommunity(community.id),
                  ),
                  SizedBox(height: layout.s4),
                ],
                UserProfileNoteCard(
                  note: note,
                  onTap: () => UserProfileNoteEditSheet.show(
                    context,
                    userId: userId,
                    initialNote: note,
                  ),
                ),
                SizedBox(height: layout.s4),
              ],
            ]),
          ),
        ),
      ],
    );
    if (profileHostedBannerBleedsIntoSideStrip(context)) {
      scrollView = Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          HostedUiSideStripFill(color: bannerColor, height: _kBannerHeight),
          scrollView,
        ],
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.backgroundPrimary,
        borderRadius: BorderRadius.vertical(top: layout.radiusXxl.topLeft),
      ),
      child: scrollView,
    );
  }

  Widget _buildPopoutCard({
    required String userId,
    required String username,
    required String discriminator,
    required String displayName,
    required String? avatarUrl,
    required int? avatarColor,
    required Color bannerColor,
    required String? bannerUrl,
    required String? bio,
    required DateTime? accountMemberSince,
    required DateTime? guildMemberSince,
    required String? guildName,
    required String? guildIconUrl,
    required List<MemberRole> memberRoles,
    required List<ProfileBadgeResponse> profileBadges,
    required List<ConnectionResponse> connections,
    required String? pronouns,
    required String? customStatus,
    required bool isCurrentUser,
    required bool isBlocked,
    required int? timezoneOffset,
    required String? profileGuildId,
    required Set<String> memberRoleIds,
    required List<MemberRole> allGuildRoles,
    required bool canManageRoles,
    required bool isGuildOwner,
    required MemberRole? viewerHighestRole,
    required bool isWebhook,
    required bool isBot,
    required bool isSystem,
    required String? note,
    required bool profileLimited,
    // Fork: an imported placeholder account: no message, call or friend actions (tyne-chat/tyne#682),
    // only Open DM for its imported conversation (tyne-chat/tyne#696).
    bool forkImported = false,
  }) {
    final colors = context.colors;
    final textStyles = context.textStyles;
    final layout = context.layout;
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final VoidCallback? openFull = isWebhook ? null : widget.onOpenFullProfile;
    final String? trimmedPronouns = pronouns?.trim();
    final bool dmsDisabled = ref.watch(
      instanceRuntimeConfigProvider.select(
        (config) => config.directMessagesDisabled,
      ),
    );
    final int nameLength = math.max(displayName.characters.length, 1);
    final Widget name = Text(
      displayName,
      style: textStyles.heading.copyWith(
        color: colors.textPrimary,
        fontSize: (480 / nameLength).clamp(17.0, 20.0),
        fontWeight: FontWeight.w500,
        height: 24 / (480 / nameLength).clamp(17.0, 20.0),
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    final Widget? footer = isWebhook
        ? null
        : isCurrentUser
        ? FluxerButton.primary(
            label: l10n.userProfileEditProfile,
            icon: PhosphorIconsFill.pencil,
            size: FluxerButtonSize.small,
            onPressed: () {
              _requestClose();
              unawaited(
                UserSettingsModal.show(context, openProfileSection: true),
              );
            },
          )
        : forkImported
        ? importedConversationFooter(
            context,
            ref,
            userId: userId,
            onOpen: () => _handleMessage(userId, isBlocked, username),
          )
        : dmsDisabled
        ? null
        : FluxerButton.primary(
            label: isBlocked ? l10n.userProfileOpenDm : l10n.userProfileMessage,
            icon: PhosphorIconsFill.chatTeardrop,
            size: FluxerButtonSize.small,
            onPressed: () => _handleMessage(userId, isBlocked, username),
          );

    // Fork: the display tag and "Personas (N)" on a line of their own under
    // the name, as on the web (tyne-chat/tyne#189, tyne-chat/tyne#613).
    final Widget? forkNameTrailing = accountPersonaNameTrailing(
      personaGalleryOwnerFor(
        userId: userId,
        isSelf: isCurrentUser,
        name: displayName,
        avatarUrl: avatarUrl,
        avatarColor: avatarColor,
        guildId: widget.guildId,
        hidden: isWebhook || isBot || isSystem,
      ),
      topGap: 4,
      imported: forkImported,
    );

    final Widget frame = UserProfilePopoutFrame(
      scrollController: widget.scrollController,
      accentColor: bannerColor,
      bannerUrl: bannerUrl,
      badges: profileBadges,
      footer: footer,
      onBannerSecondaryTap: isWebhook
          ? null
          : (Offset position) => unawaited(
              showUserProfileImageMenu(
                context,
                ref,
                position: position,
                url: bannerUrl,
                kind: UserProfileImageKind.banner,
              ),
            ),
      avatar: UserProfileIdentityAvatar(
        userId: userId,
        displayName: displayName,
        avatarUrl: avatarUrl,
        avatarColor: avatarColor,
        showStatus: !isWebhook,
        onTap: openFull,
        actionHint: FluxerLocalizations.of(context).navA11yViewFullProfile,
        onImageMenu: isWebhook
            ? null
            : (Offset position) => unawaited(
                showUserProfileImageMenu(
                  context,
                  ref,
                  position: position,
                  url: avatarUrl,
                  kind: UserProfileImageKind.avatar,
                ),
              ),
      ),
      children: <Widget>[
        if (!isWebhook && profileLimited) ...<Widget>[
          const UserProfileLimitedNotice(),
          SizedBox(height: layout.s2),
        ],
        Row(
          children: <Widget>[
            Flexible(
              child: openFull == null
                  ? name
                  : FluxerTappable(
                      onTap: openFull,
                      builder:
                          (BuildContext context, Set<WidgetState> states) =>
                              name,
                    ),
            ),
            if (isBot || isSystem || isWebhook) ...<Widget>[
              const SizedBox(width: 6),
              FluxerUserTag(isSystem: isSystem),
            ],
            if (!isWebhook) ...<Widget>[
              const SizedBox(width: 2),
              UserProfileHoverActions(
                visible: _popoutHovered,
                userId: userId,
                note: note,
                onNoteTap: () => _openNoteFromPopout(userId, note),
              ),
            ],
          ],
        ),
        ?forkNameTrailing,
        if (!isWebhook)
          Text(
            formatUserTag(
              username,
              discriminator,
              uniqueUsernames:
                  isCurrentUser || ref.watch(uniqueUsernamesProvider),
              bot: isBot,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textStyles.bodySmall.copyWith(
              color: colors.textTertiary,
              height: 18 / 14,
            ),
          ),
        if (trimmedPronouns != null && trimmedPronouns.isNotEmpty) ...<Widget>[
          SizedBox(height: layout.s1),
          Text(
            trimmedPronouns,
            style: textStyles.bodySmall.copyWith(
              color: colors.textTertiary,
              fontSize: 13,
            ),
          ),
        ],
        if (hasVisibleCustomStatus(customStatus)) ...<Widget>[
          SizedBox(height: layout.s2),
          UserProfileCustomStatus(text: customStatus, popout: true),
        ],
        if (!isWebhook)
          UserProfileVoiceActivitySection(
            userId: userId,
            onNavigate: _requestClose,
            padding: EdgeInsets.only(top: layout.s2),
          ),
        if (!isWebhook && !isCurrentUser)
          VerifyEncryptionProfileButton(
            userId: userId,
            displayName: displayName,
            onOpen: _requestClose,
            padding: EdgeInsets.only(top: layout.s2),
          ),
        if (!isWebhook) ...<Widget>[
          SizedBox(height: layout.s2),
          UserProfileBioCard(
            compact: true,
            bio: bio,
            userId: userId,
            guildId: profileGuildId,
            accountMemberSince: accountMemberSince,
            guildMemberSince: guildMemberSince,
            guildName: guildName,
            guildIconUrl: guildIconUrl,
            connections: connections,
            timezoneOffset: timezoneOffset,
          ),
        ],
        if (!isWebhook && profileGuildId != null) ...<Widget>[
          SizedBox(height: layout.s2),
          UserProfileRolesSection(
            guildId: profileGuildId,
            userId: userId,
            memberRoles: memberRoles,
            memberRoleIds: memberRoleIds,
            allGuildRoles: allGuildRoles,
            canManageRoles: canManageRoles,
            isGuildOwner: isGuildOwner,
            viewerHighestRole: viewerHighestRole,
            compact: true,
          ),
        ],
      ],
    );
    return MouseRegion(
      onEnter: (_) => _popoutHovered.value = true,
      onExit: (_) => _popoutHovered.value = false,
      child: frame,
    );
  }

  Widget _buildWebhookProfile(BuildContext context) {
    final Message? message = widget.message;
    if (message == null) {
      return const SizedBox.shrink();
    }
    final GuildUserDisplay display = resolveMessageAuthorDisplay(
      message: message,
    );
    const AsyncValue<db.User?> emptyPresence = AsyncValue<db.User?>.data(null);
    return _buildLoadedView(
      isWebhook: true,
      userId: message.authorId,
      username: message.authorName,
      discriminator: '',
      displayName: display.displayName,
      avatarUrl: display.avatarUrl,
      avatarColor: display.avatarColor,
      bannerColor:
          display.bannerColor ??
          resolveGuildProfileBannerColor(
            bannerColor: null,
            accentColor: null,
            avatarColor: display.avatarColor,
          ),
      bannerUrl: display.bannerUrl,
      bio: display.bio,
      accountMemberSince: dateTimeFromUserSnowflakeOrNull(message.authorId),
      guildMemberSince: null,
      guildName: null,
      guildIconUrl: null,
      memberRoles: const <MemberRole>[],
      profileBadges: const <ProfileBadgeResponse>[],
      mutualFriends: const <UserPartialResponse>[],
      mutualCommunities: const <UserProfileFullResponseMutualGuilds>[],
      actionUser: null,
      connections: const <ConnectionResponse>[],
      relationship: null,
      pronouns: display.pronouns,
      customStatus: null,
      presenceAsync: emptyPresence,
      note: null,
      isCurrentUser: false,
      hasGuildProfile: false,
      isShowingGlobalProfile: false,
    );
  }

  Widget _buildPersonaProfile(BuildContext context, Message? message) {
    final colors = context.colors;
    final layout = context.layout;
    final textStyles = context.textStyles;
    final l10n = FluxerLocalizations.of(context);

    final String effectivePersonaId =
        widget.personaId ?? message?.personaId ?? '';
    final String effectiveUserId = message?.authorId ?? widget.userId;

    final String ownUserId = ref.watch(userSettingsViewModelProvider).userId;
    final bool isCurrentUser =
        ownUserId.isNotEmpty && ownUserId == effectiveUserId;

    final AsyncValue<List<Persona>>? myPersonasAsync = isCurrentUser
        ? ref.watch(myPersonasProvider)
        : null;
    final Persona? ownPersona = myPersonasAsync?.value
        ?.cast<Persona?>()
        .firstWhere(
          (Persona? p) => p?.id == effectivePersonaId,
          orElse: () => null,
        );

    final bool personasLoading = myPersonasAsync?.isLoading ?? false;

    // A profile card the caller already holds needs no request, and neither
    // does the private check, which waits for that request
    // (tyne-chat/tyne#640).
    final PublicPersona? givenPersona = isCurrentUser
        ? null
        : widget.personaProfile;
    final bool fetchesProfile =
        !isCurrentUser && effectivePersonaId.isNotEmpty && givenPersona == null;
    final AsyncValue<PublicPersona?> publicPersonaAsync = fetchesProfile
        ? ref.watch(
            publicPersonaProvider((
              userId: effectiveUserId,
              personaId: effectivePersonaId,
            )),
          )
        : const AsyncValue<PublicPersona?>.data(null);
    final PublicPersona? publicPersona =
        ownPersona?.toPublicPersona() ??
        givenPersona ??
        publicPersonaAsync.value;
    // Fork: the owner keeps this persona's profile to themselves.
    final bool personaProfileIsPrivate =
        fetchesProfile &&
        (ref
                .watch(
                  personaProfilePrivateProvider((
                    userId: effectiveUserId,
                    personaId: effectivePersonaId,
                  )),
                )
                .value ??
            false);

    final AsyncValue<UserProfileFullResponse?> rootProfileAsync = ref.watch(
      userProfileProvider(userId: effectiveUserId, guildId: widget.guildId),
    );
    final UserProfileFullResponse? rootProfile = rootProfileAsync.value;

    final String displayName = publicPersona != null
        ? publicPersona.name
        : (message?.personaName ??
              rootProfile?.user.globalName ??
              rootProfile?.user.username ??
              message?.authorName ??
              '');
    final String? rawPersonaAvatar = publicPersona != null
        ? publicPersona.avatarHash
        : message?.personaAvatar;
    // Fork: the banner and the bio are the profile's, and the profile is only
    // ever what the server gives this viewer.
    final String? rawPersonaBanner = publicPersona?.bannerHash;
    final String? personaTag =
        publicPersona?.displayTagText ?? message?.personaTag;
    final String? rawPersonaTagIcon =
        publicPersona?.displayTagIcon ?? message?.personaTagIcon;
    final String? personaBio = publicPersona?.bio;
    final String? pronouns = publicPersona?.pronouns;
    final int? personaColor = publicPersona?.color;

    final String rootDisplayName =
        rootProfile?.guildMember?.nick ??
        rootProfile?.user.globalName ??
        rootProfile?.user.username ??
        message?.authorName ??
        '';
    final String rootUsername =
        rootProfile?.user.username ?? message?.authorName ?? '';
    final String? avatarHash = rootProfile?.user.avatar;
    final String? rootAvatarUrl = avatarHash != null
        ? FluxerMediaUrl.userAvatar(
            userId: effectiveUserId,
            hash: avatarHash,
            size: MediaProxySizes.avatarProfile,
            animated: true,
          )
        : message?.authorAvatar;
    final int? rootAvatarColor =
        rootProfile?.user.avatarColor ?? message?.authorAvatarColor;

    final String? personaAvatarUrl = persona_images.personaAvatarUrl(
      ownerUserId: effectiveUserId,
      hash: rawPersonaAvatar,
      size: MediaProxySizes.avatarProfile,
    );
    final String? personaBannerUrl = persona_images.personaBannerUrl(
      ownerUserId: effectiveUserId,
      hash: rawPersonaBanner,
    );
    final String? personaTagIcon = persona_images.personaTagIconUrl(
      ownerUserId: effectiveUserId,
      icon: rawPersonaTagIcon,
    );

    final bool hasCustomAvatar =
        personaAvatarUrl != null && personaAvatarUrl.isNotEmpty;
    final int? personaAvatarColor = hasCustomAvatar
        ? publicPersona?.avatarColor
        : (rootAvatarColor ?? publicPersona?.avatarColor);

    final String? effectiveAvatarUrl = hasCustomAvatar
        ? personaAvatarUrl
        : rootAvatarUrl;

    // The persona's colour, else, for a persona showing the account's
    // avatar, that avatar's colour.
    final int? bannerColorInt =
        resolvePersonaColor(
          color: personaColor,
          avatarColor: publicPersona?.avatarColor,
          avatarHash: hasCustomAvatar ? rawPersonaAvatar : null,
        ) ??
        (hasCustomAvatar ? null : rootAvatarColor);
    final Color bannerColor = bannerColorInt != null
        ? Color(bannerColorInt | 0xFF000000)
        : colors.backgroundSecondary;
    // An imported placeholder's persona: the "Imported" tag and no Message
    // (tyne-chat/tyne#682).
    final bool imported = isImportedPlaceholder(rootProfile?.user.flags);
    // A blocked account's personas ask before opening its DM, and say Open DM,
    // as its own profile does (tyne-chat/tyne#422).
    final bool isBlocked =
        ref
            .watch(userRelationshipProvider(userId: effectiveUserId))
            .value
            ?.friendStatus ==
        FriendStatus.blocked;
    // Block persona sits in a "…" at the top right, as Block user does on the
    // account's profile, with a round Unblock while blocked (tyne-chat/tyne#1234).
    final PersonaBlockTarget blockTarget = PersonaBlockTarget(
      userId: effectiveUserId,
      personaId: effectivePersonaId,
      personaName: displayName,
      ownerName: rootDisplayName,
    );
    final PersonaGalleryOwner? galleryOwner = personaGalleryOwnerFor(
      userId: effectiveUserId,
      isSelf: isCurrentUser,
      name: rootDisplayName,
      avatarUrl: rootAvatarUrl,
      avatarColor: rootAvatarColor,
      guildId: widget.guildId,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.backgroundPrimary,
        borderRadius: BorderRadius.vertical(top: layout.radiusXxl.topLeft),
      ),
      child: CustomScrollView(
        controller: widget.scrollController,
        physics: const ClampingScrollPhysics(),
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: SizedBox(
              height: _kBannerHeight + _kAvatarOverlap,
              child: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: _kBannerHeight,
                    child: ClipRRect(
                      borderRadius: BorderRadius.vertical(
                        top: layout.radiusXxl.topLeft,
                      ),
                      child: UserProfileBanner(
                        key: ValueKey(personaBannerUrl),
                        bannerUrl: personaBannerUrl,
                        userId: effectiveUserId,
                        bannerColor: bannerColor,
                      ),
                    ),
                  ),
                  if (widget.showTopHandle)
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: Padding(
                        padding: EdgeInsets.only(top: layout.s3),
                        child: Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(9999),
                            ),
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    left: layout.s4,
                    top: _kBannerHeight - _kAvatarOverlap,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colors.backgroundPrimary,
                          width: 4,
                        ),
                      ),
                      child: FluxerAvatar.user(
                        userId: effectiveUserId,
                        imageUrl: effectiveAvatarUrl,
                        fallbackText: displayName,
                        avatarColor: personaAvatarColor,
                        size: kUserProfileAvatarSize,
                      ),
                    ),
                  ),
                  if (!isCurrentUser && !imported)
                    PositionedDirectional(
                      end: layout.s4,
                      top: _kBannerHeight + layout.s2,
                      child: Row(
                        children: <Widget>[
                          PersonaUnblockButton(target: blockTarget),
                          SizedBox(width: layout.s2),
                          _MoreButton(
                            onTap: (Offset position) => unawaited(
                              showPersonaActionsMenu(
                                context,
                                ref,
                                position: position,
                                target: blockTarget,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              layout.s4,
              layout.s3,
              layout.s4,
              layout.s4 + FluxerBottomSheet.scrollBottomPaddingOf(context),
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate.fixed(<Widget>[
                Wrap(
                  spacing: layout.s2,
                  runSpacing: layout.s1,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      displayName,
                      style: textStyles.heading.copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    if (imported) const ImportedUserTag(),
                    if (personaTag != null && personaTag.trim().isNotEmpty)
                      FluxerUserTag(
                        label: personaTag.trim(),
                        iconUrl: personaTagIcon,
                      ),
                    // The account's "Personas (N)" (tyne-chat/tyne#189).
                    if (galleryOwner != null)
                      PersonaGalleryPill(owner: galleryOwner),
                  ],
                ),
                if (pronouns != null &&
                    pronouns.trim().isNotEmpty &&
                    pronouns.trim() != personaTag?.trim()) ...[
                  SizedBox(height: layout.s1),
                  Text(
                    pronouns.trim(),
                    style: textStyles.bodySmall.copyWith(
                      color: colors.textPrimaryMuted,
                    ),
                  ),
                ],
                SizedBox(height: layout.s4),
                if (isCurrentUser)
                  SizedBox(
                    width: double.infinity,
                    child: FluxerButton.primary(
                      label: l10n.fork.personaEditPersona,
                      icon: PhosphorIconsFill.pencil,
                      // The editor saves every field, so it only ever opens on
                      // the real persona: a stand-in would wipe its tags and
                      // emojis. Until it loads this waits, and after a failed
                      // load a press tries again (tyne-chat/tyne#418).
                      isLoading: ownPersona == null && personasLoading,
                      onPressed: ownPersona == null
                          ? () => ref.invalidate(myPersonasProvider)
                          : () async {
                              final PublicPersona? updated =
                                  await EditPersonaSheet.show(
                                    context,
                                    persona: ownPersona.toPublicPersona(),
                                  );
                              if (updated != null && mounted) {
                                ref.invalidate(
                                  publicPersonaProvider((
                                    userId: effectiveUserId,
                                    personaId: effectivePersonaId,
                                  )),
                                );
                              }
                            },
                    ),
                  )
                // Fork: the account card's Message tile, as it shows for
                // someone who is not a friend (tyne-chat/tyne#1234). No call
                // tiles: a call goes to the account and carries no persona.
                else if (!imported)
                  UserProfileActionCardRow(
                    isCurrentUser: false,
                    isFriend: false,
                    isBlocked: isBlocked,
                    canCall: false,
                    onMessage: () => _handleMessage(
                      effectiveUserId,
                      isBlocked,
                      rootDisplayName,
                    ),
                    onVoiceCall: () async {},
                    onVideoCall: () async {},
                    onEditProfile: () {},
                  )
                // Fork: a placeholder's imported DM (tyne-chat/tyne#696).
                else
                  ImportedConversationPersonaButton(
                    userId: effectiveUserId,
                    onOpen: () => _handleMessage(
                      effectiveUserId,
                      isBlocked,
                      rootDisplayName,
                    ),
                  ),
                if (publicPersonaAsync.isLoading && personaBio == null) ...[
                  SizedBox(height: layout.s4),
                  Container(
                    height: 14,
                    width: 180,
                    decoration: BoxDecoration(
                      color: colors.backgroundSecondary,
                      borderRadius: layout.radiusSm,
                    ),
                  ),
                ] else if (personaProfileIsPrivate) ...[
                  SizedBox(height: layout.s4),
                  Text(
                    l10n.fork.personaProfilePrivate,
                    key: const ValueKey<String>('persona-profile-private'),
                    style: textStyles.bodySmall.copyWith(
                      color: colors.textPrimaryMuted,
                    ),
                  ),
                ] else if (personaBio != null &&
                    personaBio.trim().isNotEmpty) ...[
                  SizedBox(height: layout.s4),
                  // The account card's About me (tyne-chat/tyne#1234). No user
                  // id: the card would add the account's Member since.
                  UserProfileBioCard(
                    bio: personaBio,
                    userId: '',
                    guildId: widget.guildId,
                    sectionGap: 0,
                  ),
                ],
                SizedBox(height: layout.s4),
                Text(
                  l10n.fork.personaMainAccount,
                  style: textStyles.label.copyWith(
                    color: colors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: layout.s2),
                FluxerGestureDetector(
                  onTap: () {
                    _requestClose();
                    unawaited(
                      FluxerUserProfileSheet.show(
                        context,
                        userId: effectiveUserId,
                        guildId: widget.guildId,
                      ),
                    );
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: layout.s3,
                      vertical: layout.s3,
                    ),
                    decoration: BoxDecoration(
                      color: colors.backgroundSecondary,
                      borderRadius: layout.radiusLg,
                    ),
                    child: Row(
                      children: [
                        FluxerAvatar.user(
                          userId: effectiveUserId,
                          imageUrl: rootAvatarUrl,
                          fallbackText: rootDisplayName,
                          avatarColor: rootAvatarColor,
                          size: 36,
                        ),
                        SizedBox(width: layout.s3),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                rootDisplayName,
                                style: textStyles.bodyMedium.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: colors.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '@$rootUsername',
                                style: textStyles.bodySmall.copyWith(
                                  color: colors.textPrimaryMuted,
                                  fontSize: 13,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        PhosphorIcon(
                          PhosphorIconsBold.caretRight,
                          size: 16,
                          color: colors.textPrimaryMuted,
                        ),
                      ],
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isWebhook) {
      return _buildWebhookProfile(context);
    }
    if ((widget.personaId != null && widget.personaId!.isNotEmpty) ||
        (widget.message?.isPersona ?? false)) {
      return _buildPersonaProfile(context, widget.message);
    }
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final AsyncValue<Friend?> relationshipAsync = ref.watch(
      userRelationshipProvider(userId: widget.userId),
    );
    final AsyncValue<db.User?> presenceAsync = ref.watch(
      userRowProvider(widget.userId),
    );
    final String? presenceCustomStatus = ref.watch(
      userPresenceProvider(
        widget.userId,
      ).select((UserPresence? presence) => presence?.customStatus),
    );
    final AsyncValue<String?> noteAsync = ref.watch(
      userNoteViewModelProvider(userId: widget.userId),
    );
    final String ownUserId = ref.watch(userSettingsViewModelProvider).userId;
    _maybeAutoFocusNote(noteAsync);
    if (widget.useCurrentUserCache) {
      final UserProfileFullResponse? ownFullProfile = ref.watch(
        currentUserFullProfileProvider,
      );
      final CurrentUserCachedProfile? profile = ref.watch(
        currentUserCachedProfileProvider,
      );
      if (profile == null) {
        if (widget.modal) {
          return const Center(child: FluxerLoadingSpinner());
        }
        if (widget.popout) {
          return const _PopoutLoadingCard();
        }
        return UserProfileLoadingSkeleton(
          scrollController: widget.scrollController,
          showTopHandle: widget.showTopHandle,
        );
      }
      final List<ProfileBadgeResponse> profileBadges = ref.watch(
        ownProfileBadgesProvider,
      );
      return _buildLoadedView(
        userId: profile.id,
        username: profile.username,
        discriminator: profile.discriminator,
        displayName: profile.globalName ?? profile.username,
        avatarUrl: FluxerMediaUrl.userAvatar(
          userId: profile.id,
          hash: profile.avatar,
          size: MediaProxySizes.avatarProfile,
          animated: true,
        ),
        avatarColor: profile.avatarColor,
        bannerColor: resolveGuildProfileBannerColor(
          bannerColor: null,
          accentColor: profile.accentColor,
          avatarColor: profile.avatarColor,
        ),
        bannerUrl: FluxerMediaUrl.userBanner(
          userId: profile.id,
          hash: profile.banner,
          animated: true,
        ),
        bio: profile.bio,
        accountMemberSince: dateTimeFromUserSnowflakeOrNull(profile.id),
        guildMemberSince: null,
        guildName: null,
        guildIconUrl: null,
        memberRoles: const <MemberRole>[],
        profileBadges: profileBadges,
        mutualFriends: const <UserPartialResponse>[],
        mutualCommunities: const <UserProfileFullResponseMutualGuilds>[],
        actionUser: null,
        connections:
            ownFullProfile?.connectedAccounts ?? const <ConnectionResponse>[],
        relationship: relationshipAsync.value,
        pronouns: profile.pronouns,
        customStatus: presenceCustomStatus,
        presenceAsync: presenceAsync,
        note: noteAsync.value,
        isCurrentUser: ownUserId == profile.id,
        hasGuildProfile: false,
        isShowingGlobalProfile: false,
        timezoneOffset: ownFullProfile?.timezoneOffset,
      );
    }
    final String? cachedGuildId = widget.guildId;
    final AsyncValue<db.Member?> cachedMemberAsync = cachedGuildId == null
        ? const AsyncValue<db.Member?>.data(null)
        : ref.watch(memberRowByGuildProvider((widget.userId, cachedGuildId)));
    final db.User? cachedUser = presenceAsync.value;
    final AsyncValue<UserProfileFullResponse?> fetchedProfileAsync = ref.watch(
      userProfileProvider(userId: widget.userId, guildId: widget.guildId),
    );
    final AsyncValue<UserProfileFullResponse?> profileAsync =
        fetchedProfileAsync.isLoading &&
            !fetchedProfileAsync.hasValue &&
            cachedUser != null &&
            cachedMemberAsync.hasValue
        ? AsyncValue<UserProfileFullResponse?>.data(
            userProfileFromCachedUser(
              cachedUser,
              member: cachedMemberAsync.value,
            ),
          )
        : fetchedProfileAsync;
    return profileAsync.when(
      loading: () => widget.modal
          ? const Center(child: FluxerLoadingSpinner())
          : widget.popout
          ? const _PopoutLoadingCard()
          : UserProfileLoadingSkeleton(
              scrollController: widget.scrollController,
              showTopHandle: widget.showTopHandle,
            ),
      error: (_, _) => _ErrorState(
        onRetry: () => ref.invalidate(
          userProfileProvider(userId: widget.userId, guildId: widget.guildId),
        ),
        message: l10n.userProfileLoadError,
        onClose: widget.onCloseRequested,
      ),
      data: (UserProfileFullResponse? response) {
        if (response == null) {
          return _ErrorState(
            onRetry: () => ref.invalidate(
              userProfileProvider(
                userId: widget.userId,
                guildId: widget.guildId,
              ),
            ),
            message: l10n.userProfileLoadError,
            onClose: widget.onCloseRequested,
          );
        }
        final String? guildId = widget.guildId;
        final List<String> guildRoleIds =
            response.guildMember?.roles ?? const <String>[];
        final AsyncValue<db.Server?> guildInfoAsync = guildId == null
            ? const AsyncValue<db.Server?>.data(null)
            : ref.watch(userProfileGuildInfoProvider(guildId));
        final db.Server? guildInfo = guildInfoAsync.value;
        final AsyncValue<List<MemberRole>> allGuildRolesAsync = guildId == null
            ? const AsyncValue<List<MemberRole>>.data(<MemberRole>[])
            : ref.watch(userProfileGuildRolesProvider(guildId));
        final List<MemberRole> allGuildRoles =
            allGuildRolesAsync.value ?? const <MemberRole>[];
        final Map<String, MemberRole> roleById = <String, MemberRole>{
          for (final MemberRole role in allGuildRoles) role.id: role,
        };
        final List<MemberRole> memberRoles = resolveMemberRolesFromIds(
          roleIds: guildRoleIds,
          roleById: roleById,
        );
        final bool isCurrentProfile = ownUserId == response.user.id;
        final DateTime? guildMemberTimeoutUntil =
            response.guildMember?.communicationDisabledUntil;
        ProfileMenuCapabilities menuCaps = ProfileMenuCapabilities.none;
        bool canManageRoles = false;
        bool isGuildOwner = false;
        MemberRole? viewerHighestRole;
        final Set<String> memberRoleIdSet = guildRoleIds.toSet();
        if (guildId != null) {
          final String? ownerId = guildInfo?.ownerId;
          final int everyonePermissions = roleById[guildId]?.permissions ?? 0;
          isGuildOwner = ownerId != null && ownerId == ownUserId;

          final AsyncValue<CurrentUserMemberIdentity?> viewerIdentityAsync = ref
              .watch(currentUserMemberIdentityProvider(guildId));
          final String? viewerRoleIdsJson =
              viewerIdentityAsync.value?.roleIdsJson;
          final List<String> viewerRoleIds =
              (viewerRoleIdsJson != null && viewerRoleIdsJson.isNotEmpty)
              ? List<String>.from(
                  jsonDecode(viewerRoleIdsJson) as List<dynamic>,
                )
              : <String>[];
          final List<MemberRole> viewerRoles = viewerRoleIds
              .where((String id) => id != guildId)
              .map((String id) => roleById[id])
              .whereType<MemberRole>()
              .toList(growable: false);
          viewerHighestRole = highestRole(viewerRoles);

          final int viewerPermissions = resolveGuildPermissions(
            guildOwnerId: ownerId ?? '',
            currentUserId: ownUserId,
            everyonePermissions: everyonePermissions,
            memberRoles: viewerRoles,
            guildMfaRestricted: isGuildMfaRestricted(
              guildMfaLevel: guildInfo?.mfaLevel ?? 0,
              isGuildOwner: isGuildOwner,
              userLacksMfa: ref.watch(
                userSettingsViewModelProvider.select(
                  (UserSettingsViewState s) => s.lacksMfa,
                ),
              ),
            ),
          );
          canManageRoles = hasPermission(
            viewerPermissions,
            PermissionBits.manageRoles,
          );

          final List<MemberRole> targetHierarchyRoles = memberRoles
              .where((MemberRole role) => role.id != guildId)
              .toList(growable: false);
          final int targetPermissions = resolveGuildPermissions(
            guildOwnerId: ownerId ?? '',
            currentUserId: response.user.id,
            everyonePermissions: everyonePermissions,
            memberRoles: targetHierarchyRoles,
          );

          menuCaps = resolveProfileMenuCapabilities(
            isCurrentUser: isCurrentProfile,
            hasGuildMember: response.guildMember != null,
            targetIsTimedOut:
                guildMemberTimeoutUntil != null &&
                guildMemberTimeoutUntil.isAfter(DateTime.now()),
            targetIsBot: response.user.bot ?? false,
            viewerIsOwner: isGuildOwner,
            viewerPermissions: viewerPermissions,
            canManageTarget: canManageTarget(
              currentUserId: ownUserId,
              ownerId: ownerId,
              viewerHighest: viewerHighestRole,
              targetHighest: highestRole(targetHierarchyRoles),
              targetIsOwner: ownerId != null && ownerId == response.user.id,
            ),
            targetHasAdministrator: hasPermission(
              targetPermissions,
              PermissionBits.administrator,
            ),
            hasAssignableRoles: guildHasAssignableRoles(
              guildId: guildId,
              allGuildRoles: allGuildRoles,
            ),
          );
        }
        final GuildUserDisplay profileDisplay =
            resolveGuildUserDisplayFromProfile(
              response: response,
              guildId: guildId,
              friendNickname: relationshipAsync.value?.nickname,
              showGlobalProfile: _showGlobalProfile,
            );
        final List<ProfileBadgeResponse> profileBadges =
            response.profileBadges ?? const <ProfileBadgeResponse>[];
        return _buildLoadedView(
          forkImported: isImportedPlaceholder(response.user.flags),
          userId: response.user.id,
          username: response.user.username,
          discriminator: response.user.discriminator,
          displayName: profileDisplay.displayName,
          avatarUrl: profileDisplay.avatarUrl,
          avatarColor: response.user.avatarColor,
          bannerColor:
              profileDisplay.bannerColor ??
              resolveGuildProfileBannerColor(
                bannerColor: null,
                accentColor: response.userProfile.accentColor,
                avatarColor: response.user.avatarColor,
              ),
          bannerUrl: profileDisplay.bannerUrl,
          bio: profileDisplay.bio,
          accountMemberSince: dateTimeFromUserSnowflakeOrNull(response.user.id),
          guildMemberSince: response.guildMember?.joinedAt,
          guildName: guildInfo?.name,
          guildIconUrl: guildInfo == null
              ? null
              : FluxerMediaUrl.guildIcon(
                  guildId: guildInfo.id,
                  hash: guildInfo.icon,
                ),
          memberRoles: memberRoles,
          profileBadges: profileBadges,
          isBot: response.user.bot ?? false,
          isSystem: response.user.system ?? false,
          mutualFriends: isCurrentProfile
              ? const <UserPartialResponse>[]
              : response.mutualFriends ?? const <UserPartialResponse>[],
          mutualCommunities: isCurrentProfile
              ? const <UserProfileFullResponseMutualGuilds>[]
              : response.mutualGuilds ??
                    const <UserProfileFullResponseMutualGuilds>[],
          actionUser: response.user,
          connections:
              response.connectedAccounts ?? const <ConnectionResponse>[],
          relationship: relationshipAsync.value,
          pronouns: profileDisplay.pronouns,
          customStatus: presenceCustomStatus,
          presenceAsync: presenceAsync,
          note: noteAsync.value,
          isCurrentUser: isCurrentProfile,
          hasGuildProfile: profileDisplay.hasGuildProfile,
          isShowingGlobalProfile: profileDisplay.isShowingGlobalProfile,
          menuCaps: menuCaps,
          guildMemberNick: response.guildMember?.nick,
          guildMemberTimeoutUntil: guildMemberTimeoutUntil,
          profileGuildId: guildId,
          memberRoleIds: memberRoleIdSet,
          allGuildRoles: allGuildRoles,
          canManageRoles: canManageRoles,
          isGuildOwner: isGuildOwner,
          viewerHighestRole: viewerHighestRole,
          canCall: canCallUser(
            isBot: response.user.bot ?? false,
            isSystem: response.user.system ?? false,
          ),
          timezoneOffset: response.timezoneOffset,
          profileLimited: response.profileLimited ?? false,
        );
      },
    );
  }
}

class _PopoutLoadingCard extends StatelessWidget {
  const _PopoutLoadingCard();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 240,
      child: Center(child: FluxerLoadingSpinner()),
    );
  }
}

class _MoreButton extends StatefulWidget {
  const _MoreButton({required this.onTap});
  final ValueChanged<Offset> onTap;
  @override
  State<_MoreButton> createState() => _MoreButtonState();
}

class _MoreButtonState extends State<_MoreButton> {
  final GlobalKey _key = GlobalKey();
  void _emit() {
    final RenderBox? renderBox =
        _key.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) {
      return;
    }
    final Offset position = renderBox.localToGlobal(
      Offset(0, renderBox.size.height),
    );
    widget.onTap(position);
  }

  @override
  Widget build(BuildContext context) {
    return FluxerButton.circleAlt(
      key: _key,
      onPressed: _emit,
      icon: PhosphorIconsBold.dotsThree,
      semanticLabel: FluxerLocalizations.of(context).uiMoreActions,
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({
    required this.onRetry,
    required this.message,
    this.onClose,
  });
  final VoidCallback onRetry;
  final String message;
  final VoidCallback? onClose;
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final layout = context.layout;
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    return Stack(
      children: <Widget>[
        Padding(
          padding: EdgeInsets.all(layout.s4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              PhosphorIcon(
                PhosphorIconsFill.prohibit,
                size: 48,
                color: colors.textPrimaryMuted,
              ),
              SizedBox(height: layout.s3),
              Text(
                message,
                style: context.textStyles.bodySmall.copyWith(
                  color: colors.textPrimaryMuted,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: layout.s4),
              FluxerButton.primary(
                label: l10n.userProfileRetry,
                onPressed: onRetry,
              ),
            ],
          ),
        ),
        if (onClose != null)
          PositionedDirectional(
            top: layout.s2,
            end: layout.s2,
            child: FluxerButton.circleAlt(
              onPressed: onClose,
              icon: PhosphorIconsBold.x,
              semanticLabel: l10n.uiClose,
            ),
          ),
      ],
    );
  }
}
