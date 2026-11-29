import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/talker.dart';
import 'package:fluxer_app/features/guilds/domain/guild.dart';
import 'package:fluxer_app/features/guilds/providers/guild_list_view_model.dart';
import 'package:fluxer_app/features/guilds/utils/invites/invitable_channel.dart';
import 'package:fluxer_app/features/guilds/utils/invites/invite_people_actions.dart';
import 'package:fluxer_app/features/ui/ui.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';

// Fork imports.
// ignore: directives_ordering // Fork: keep fork imports below upstream imports.
import 'package:fluxer_app/core/api/fork_session_request_guard.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/features/chat/data/message_repository.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_providers.dart';
import 'package:fluxer_app/features/dm/data/dm_repository.dart';
import 'package:fluxer_app/features/dm/providers/dm_providers.dart';

class CommunityInviteCandidate {
  const CommunityInviteCandidate({
    required this.guildId,
    required this.guildName,
    required this.match,
  });

  final String guildId;
  final String guildName;
  final InvitableChannelMatch match;
}

Future<List<CommunityInviteCandidate>> resolveCommunityInviteCandidates(
  WidgetRef ref,
  String userId,
) async {
  final FluxerDatabase db = ref.read(fluxerDatabaseProvider);
  final List<Guild> guilds = ref.read(guildListViewModelProvider).guilds;
  final List<CommunityInviteCandidate?> resolved = await Future.wait(
    guilds.map((Guild guild) async {
      if (await db.memberDao.getMemberByUserId(userId, guild.id) != null ||
          !ref.context.mounted) {
        return null;
      }
      final InvitableChannelMatch? match = await resolveGuildInvitableChannel(
        ref: ref,
        guildId: guild.id,
        preferSelectedChannel: false,
      );
      return match == null
          ? null
          : CommunityInviteCandidate(
              guildId: guild.id,
              guildName: guild.name,
              match: match,
            );
    }),
  );
  return resolved.nonNulls.toList()..sort(
    (CommunityInviteCandidate a, CommunityInviteCandidate b) =>
        a.guildName.toLowerCase().compareTo(b.guildName.toLowerCase()),
  );
}

Future<void> sendCommunityInvite(
  WidgetRef ref,
  FluxerLocalizations l10n, {
  required CommunityInviteCandidate candidate,
  String? channelId,
  String? recipientId,
}) async {
  final Toast toasts = ref.read(toastProvider.notifier);
  // Fork: capture container, repos, and auth session before await so an
  // unmount or account switch never touches a disposed ref or sends across sessions.
  final _ForkInviteSendScope forkScope = _forkCaptureInviteSendScope(ref);
  try {
    final String url = await communityInviteUrlFor(
      ref: ref,
      match: candidate.match,
    );
    final bool sent = await _forkSendInviteLinkMessage(
      forkScope,
      channelId: channelId,
      recipientId: recipientId,
      url: url,
    );
    if (!sent) {
      return;
    }
    toasts.show(
      FluxerToast(
        message: l10n.dmInviteSentFor(candidate.guildName),
        variant: FluxerToastVariant.success,
      ),
    );
  } on Object catch (error, stackTrace) {
    if (!forkScope.isSameSession()) {
      return;
    }
    talker.error('[Invite] community invite failed', error, stackTrace);
    toasts.show(
      FluxerToast(
        message: l10n.dmInviteSendFailed,
        variant: FluxerToastVariant.danger,
      ),
    );
  }
}

class _ForkInviteSendScope {
  const _ForkInviteSendScope({
    required this.container,
    required this.originUserId,
    required this.originEpoch,
    required this.dmRepo,
    required this.messageRepo,
  });

  final ProviderContainer container;
  final String? originUserId;
  final int originEpoch;
  final DmRepository dmRepo;
  final MessageRepository messageRepo;

  bool isSameSession() =>
      accountUserIdOrNull(container) == originUserId &&
      container.read(forkAuthSessionEpochProvider) == originEpoch;
}

_ForkInviteSendScope _forkCaptureInviteSendScope(WidgetRef ref) =>
    _ForkInviteSendScope(
      container: ref.container,
      originUserId: accountUserIdOrNull(ref),
      originEpoch: ref.read(forkAuthSessionEpochProvider),
      dmRepo: ref.read(dmRepositoryProvider),
      messageRepo: ref.read(messageRepositoryProvider),
    );

Future<bool> _forkSendInviteLinkMessage(
  _ForkInviteSendScope scope, {
  required String? channelId,
  required String? recipientId,
  required String url,
}) async {
  if (!scope.isSameSession()) {
    return false;
  }
  String? targetId = channelId;
  if (targetId == null && recipientId != null) {
    targetId = await scope.dmRepo.ensureDmChannel(recipientId);
  }
  if (targetId == null || !scope.isSameSession()) {
    return false;
  }
  await scope.messageRepo.sendMessage(channelId: targetId, content: url);
  return true;
}
