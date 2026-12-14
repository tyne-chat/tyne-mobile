// SPDX-License-Identifier: AGPL-3.0-or-later

// Fork: community invite candidate lookup and DM invite delivery must survive
// widget unmount without reading disposed WidgetRef and abort if the auth
// session changes mid-flight (tyne-chat/tyne#969).
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/api/fluxer_client_provider.dart';
import 'package:fluxer_app/core/api/fork_session_request_guard.dart';
import 'package:fluxer_app/core/database/daos/channel_dao.dart';
import 'package:fluxer_app/core/database/daos/member_dao.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' as db;
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/providers/instance/well_known_provider.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/features/channels/domain/channel.dart';
import 'package:fluxer_app/features/channels/utils/invite_capability.dart';
import 'package:fluxer_app/features/chat/data/message_repository.dart';
import 'package:fluxer_app/features/chat/domain/api_attachment_metadata.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_providers.dart';
import 'package:fluxer_app/features/dm/data/dm_repository.dart';
import 'package:fluxer_app/features/dm/providers/dm_providers.dart';
import 'package:fluxer_app/features/guilds/domain/guild.dart';
import 'package:fluxer_app/features/guilds/providers/guild_list_view_model.dart';
import 'package:fluxer_app/features/guilds/utils/invites/community_invite_candidates.dart';
import 'package:fluxer_app/features/guilds/utils/invites/invitable_channel.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_dart/export.dart' hide ChannelType;
import 'package:fluxer_dart/models/channel_type.dart' as sdk_channel;
import 'package:riverpod/src/framework.dart' show Override;

import '../../../../helpers/test_l10n.dart';

const Guild _kGuild = Guild(id: 'g1', name: 'Guild One');

const CommunityInviteCandidate _kCandidate = CommunityInviteCandidate(
  guildId: 'g1',
  guildName: 'Guild One',
  match: InvitableChannelMatch(
    channel: Channel(id: 'c1', guildId: 'g1', name: 'general'),
    capability: ChannelInviteCapability(canInvite: true),
  ),
);

class _OneGuildList extends GuildListViewModel {
  @override
  GuildListViewState build() =>
      const GuildListViewState(guilds: <Guild>[_kGuild]);
}

class _DelayedMemberDao implements MemberDao {
  _DelayedMemberDao(this._completer);
  final Completer<db.Member?> _completer;

  @override
  Future<db.Member?> getMemberByUserId(String userId, String guildId) =>
      _completer.future;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SpyDatabase implements db.FluxerDatabase {
  _SpyDatabase(this._memberDao);
  final _DelayedMemberDao _memberDao;
  int channelDaoAccesses = 0;

  @override
  MemberDao get memberDao => _memberDao;

  @override
  ChannelDao get channelDao {
    channelDaoAccesses++;
    throw StateError('channelDao should not run after unmount');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _GatedInviteAdapter implements HttpClientAdapter {
  _GatedInviteAdapter(this._gate);
  final Completer<void> _gate;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await _gate.future;
    final InviteMetadataResponseSchemaGroupDmInviteMetadataResponse group =
        InviteMetadataResponseSchemaGroupDmInviteMetadataResponse(
          code: 'inv1',
          type: 1,
          channel: const ChannelPartialResponse(
            id: 'c1',
            type: sdk_channel.ChannelType.guildText,
          ),
          memberCount: 2,
          temporary: false,
          createdAt: DateTime.utc(2026),
          uses: 0,
          maxUses: 0,
        );
    return ResponseBody.fromString(
      jsonEncode(group.toJson()),
      200,
      headers: const <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _SpyDmRepository implements DmRepository {
  int ensureCalls = 0;

  @override
  Future<String> ensureDmChannel(String userId) async {
    ensureCalls++;
    return 'dm_1';
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SpyMessageRepository implements MessageRepository {
  final List<({String channelId, String content})> sent =
      <({String channelId, String content})>[];

  @override
  Future<Message> sendMessage({
    required String channelId,
    required String content,
    String? replyToId,
    bool replyMention = true,
    String? clientNonce,
    List<String> stickerIds = const <String>[],
    String? favoriteItemId,
    String? favoriteMemeId,
    List<ApiAttachmentMetadata>? attachmentMetadata,
    List<XFile>? attachmentFiles,
    int? messageFlags,
    bool tts = false,
    PollCreateRequest? poll,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    Map<String, dynamic>? personaData,
  }) async {
    sent.add((channelId: channelId, content: content));
    return Message(
      id: 'msg_1',
      channelId: channelId,
      authorId: 'u1',
      authorName: 'Self',
      content: content,
      timestamp: DateTime.utc(2026),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets(
    'resolveCommunityInviteCandidates aborts cleanly when unmounted mid-getMemberByUserId',
    (WidgetTester tester) async {
      final Completer<db.Member?> memberGate = Completer<db.Member?>();
      final _SpyDatabase spyDb = _SpyDatabase(_DelayedMemberDao(memberGate));
      late Future<List<CommunityInviteCandidate>> lookupFuture;

      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            guildListViewModelProvider.overrideWith(_OneGuildList.new),
            fluxerDatabaseProvider.overrideWithValue(spyDb),
          ],
          child: Consumer(
            builder: (BuildContext context, WidgetRef ref, _) {
              lookupFuture = resolveCommunityInviteCandidates(ref, 'target_1');
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      await tester.pumpWidget(const SizedBox.shrink());
      memberGate.complete(null);
      await tester.pump();
      await tester.pump();

      final List<CommunityInviteCandidate> result = await lookupFuture;
      expect(result, isEmpty);
      expect(spyDb.channelDaoAccesses, 0);
    },
  );

  testWidgets(
    'sendCommunityInvite completes without disposed-ref error after unmount mid-createChannelInvite',
    (WidgetTester tester) async {
      final Completer<void> inviteGate = Completer<void>();
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://test.fluxer.invalid'))
        ..httpClientAdapter = _GatedInviteAdapter(inviteGate);
      final _SpyDmRepository dmRepo = _SpyDmRepository();
      final _SpyMessageRepository msgRepo = _SpyMessageRepository();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          currentUserIdProvider.overrideWithValue('u1'),
          instanceInviteBaseUrlProvider.overrideWithValue(
            'https://invite.fluxer.invalid',
          ),
          fluxerClientProvider.overrideWithValue(
            FluxerClient(dio, baseUrl: 'https://test.fluxer.invalid'),
          ),
          dmRepositoryProvider.overrideWithValue(dmRepo),
          messageRepositoryProvider.overrideWithValue(msgRepo),
        ],
      );
      addTearDown(container.dispose);

      late Future<void> sendFuture;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: Consumer(
            builder: (BuildContext context, WidgetRef ref, _) {
              sendFuture = sendCommunityInvite(
                ref,
                testL10n,
                candidate: _kCandidate,
                recipientId: 'target_1',
              );
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      await tester.pumpWidget(const SizedBox.shrink());
      inviteGate.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await sendFuture;
      await tester.pump(const Duration(seconds: 5));

      expect(dmRepo.ensureCalls, 1);
      expect(msgRepo.sent, <({String channelId, String content})>[
        (channelId: 'dm_1', content: 'https://invite.fluxer.invalid/inv1'),
      ]);
    },
  );

  testWidgets(
    'sendCommunityInvite aborts delivery when session epoch changes mid-createChannelInvite',
    (WidgetTester tester) async {
      final Completer<void> inviteGate = Completer<void>();
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://test.fluxer.invalid'))
        ..httpClientAdapter = _GatedInviteAdapter(inviteGate);
      final _SpyDmRepository dmRepo = _SpyDmRepository();
      final _SpyMessageRepository msgRepo = _SpyMessageRepository();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          currentUserIdProvider.overrideWithValue('u1'),
          instanceInviteBaseUrlProvider.overrideWithValue(
            'https://invite.fluxer.invalid',
          ),
          fluxerClientProvider.overrideWithValue(
            FluxerClient(dio, baseUrl: 'https://test.fluxer.invalid'),
          ),
          dmRepositoryProvider.overrideWithValue(dmRepo),
          messageRepositoryProvider.overrideWithValue(msgRepo),
        ],
      );
      addTearDown(container.dispose);

      late Future<void> sendFuture;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: Consumer(
            builder: (BuildContext context, WidgetRef ref, _) {
              sendFuture = sendCommunityInvite(
                ref,
                testL10n,
                candidate: _kCandidate,
                recipientId: 'target_1',
              );
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      container.read(forkAuthSessionEpochProvider.notifier).bump();
      inviteGate.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await sendFuture;

      expect(dmRepo.ensureCalls, 0);
      expect(msgRepo.sent, isEmpty);
    },
  );
}
