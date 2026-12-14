// SPDX-License-Identifier: AGPL-3.0-or-later

// Fork: InvitePeopleFlow container-backed helpers survive caller widget unmount
// without touching disposed WidgetRef (tyne-chat/tyne#969).
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/api/fluxer_client_provider.dart';
import 'package:fluxer_app/core/providers/instance/well_known_provider.dart';
import 'package:fluxer_app/features/chat/data/message_repository.dart';
import 'package:fluxer_app/features/chat/domain/api_attachment_metadata.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_providers.dart';
import 'package:fluxer_app/features/dm/data/dm_repository.dart';
import 'package:fluxer_app/features/dm/domain/dm_conversation.dart';
import 'package:fluxer_app/features/dm/providers/dm_providers.dart';
import 'package:fluxer_app/features/friends/data/friend_repository.dart';
import 'package:fluxer_app/features/friends/domain/friend.dart';
import 'package:fluxer_app/features/friends/providers/friend_providers.dart';
import 'package:fluxer_app/features/guilds/domain/invite_people_recipient.dart';
import 'package:fluxer_app/features/guilds/utils/invites/invite_people_actions.dart';
import 'package:fluxer_app/features/guilds/utils/invites/invite_people_recipients.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_dart/export.dart' hide ChannelType;
import 'package:fluxer_dart/models/channel_type.dart' as sdk_channel;
import 'package:riverpod/src/framework.dart' show Override;

import '../../../../helpers/test_l10n.dart';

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
    final InviteMetadataResponseSchemaGroupDmInviteMetadataResponse body =
        InviteMetadataResponseSchemaGroupDmInviteMetadataResponse(
          code: 'abc123',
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
      jsonEncode(body.toJson()),
      200,
      headers: const <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _GatedFriendRepo extends Fake implements FriendRepository {
  _GatedFriendRepo(this._gate);
  final Completer<void> _gate;

  @override
  Future<List<Friend>> getRelationships() async {
    await _gate.future;
    return const <Friend>[
      Friend(
        id: 'u2',
        username: 'bob',
        globalName: 'Bob',
        friendStatus: FriendStatus.accepted,
      ),
    ];
  }
}

class _GatedDmRepo extends Fake implements DmRepository {
  _GatedDmRepo(this._gate);
  final Completer<void> _gate;
  final List<String> ensuredUserIds = <String>[];

  @override
  Future<List<DmConversation>> getDmChannels() async => <DmConversation>[
    DmConversation(
      id: 'dm_u2',
      type: 1,
      recipientId: 'u2',
      recipientName: 'Bob',
      lastMessage: '',
      lastMessageTime: DateTime.utc(2026),
    ),
  ];

  @override
  Future<String> ensureDmChannel(String userId) async {
    await _gate.future;
    ensuredUserIds.add(userId);
    return 'dm_$userId';
  }
}

class _RecordingMessageRepo extends Fake implements MessageRepository {
  final List<(String channelId, String content)> sent = <(String, String)>[];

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
    sent.add((channelId, content));
    return Message(
      id: 'm1',
      channelId: channelId,
      authorId: 'u1',
      authorName: 'Me',
      content: content,
      timestamp: DateTime.utc(2026),
    );
  }
}

Future<void> _pumpCaller(
  WidgetTester tester, {
  required ProviderContainer container,
  required ValueNotifier<bool> mountedCaller,
  required void Function(WidgetRef ref) onBuild,
}) async {
  bool started = false;
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: ValueListenableBuilder<bool>(
        valueListenable: mountedCaller,
        builder: (_, bool mounted, _) {
          if (!mounted) {
            return const SizedBox.shrink();
          }
          return Consumer(
            builder: (_, WidgetRef ref, _) {
              if (!started) {
                started = true;
                onBuild(ref);
              }
              return const SizedBox.shrink();
            },
          );
        },
      ),
    ),
  );
}

void main() {
  testWidgets(
    'forkCreateChannelInviteLink resolves cleanly after caller unmounts',
    (WidgetTester tester) async {
      final Completer<void> gate = Completer<void>();
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://test.fluxer.invalid'))
        ..httpClientAdapter = _GatedInviteAdapter(gate);
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          fluxerClientProvider.overrideWithValue(
            FluxerClient(dio, baseUrl: 'https://test.fluxer.invalid'),
          ),
          instanceInviteBaseUrlProvider.overrideWithValue(
            'https://invite.test',
          ),
        ],
      );
      addTearDown(container.dispose);
      final ValueNotifier<bool> mountCaller = ValueNotifier<bool>(true);
      addTearDown(mountCaller.dispose);

      late Future<({String url, String channelName, bool useVanityUrl})?>
      future;
      await _pumpCaller(
        tester,
        container: container,
        mountedCaller: mountCaller,
        onBuild: (WidgetRef ref) {
          future = forkCreateChannelInviteLink(
            container: ref.container,
            channelId: 'c1',
            channelName: 'general',
          );
        },
      );

      mountCaller.value = false;
      await tester.pump();
      gate.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      final result = await future;
      expect(result?.url, 'https://invite.test/abc123');
      expect(result?.channelName, 'general');
      expect(result?.useVanityUrl, isFalse);
    },
  );

  testWidgets(
    'forkLoadInvitePeopleRecipients and forkSendInviteLinkMessage succeed after caller unmounts',
    (WidgetTester tester) async {
      final Completer<void> recipientsGate = Completer<void>();
      final Completer<void> dmGate = Completer<void>();
      final _GatedFriendRepo friendRepo = _GatedFriendRepo(recipientsGate);
      final _GatedDmRepo dmRepo = _GatedDmRepo(dmGate);
      final _RecordingMessageRepo messageRepo = _RecordingMessageRepo();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          friendRepositoryProvider.overrideWithValue(friendRepo),
          dmRepositoryProvider.overrideWithValue(dmRepo),
          messageRepositoryProvider.overrideWithValue(messageRepo),
        ],
      );
      addTearDown(container.dispose);
      final ValueNotifier<bool> mountCaller = ValueNotifier<bool>(true);
      addTearDown(mountCaller.dispose);

      late Future<List<InvitePeopleRecipient>> recipientsFuture;
      late Future<void> sendFuture;
      await _pumpCaller(
        tester,
        container: container,
        mountedCaller: mountCaller,
        onBuild: (WidgetRef ref) {
          final ProviderContainer captured = ref.container;
          recipientsFuture = forkLoadInvitePeopleRecipients(
            container: captured,
            l10n: testL10n,
          );
          sendFuture = forkSendInviteLinkMessage(
            container: captured,
            channelId: null,
            recipientId: 'u2',
            url: 'https://invite.test/abc123',
          );
        },
      );

      mountCaller.value = false;
      await tester.pump();
      recipientsGate.complete();
      dmGate.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      final List<InvitePeopleRecipient> recipients = await recipientsFuture;
      await sendFuture;

      expect(recipients.single.id, 'u2');
      expect(recipients.single.channelId, 'dm_u2');
      expect(dmRepo.ensuredUserIds, <String>['u2']);
      expect(messageRepo.sent, <(String, String)>[
        ('dm_u2', 'https://invite.test/abc123'),
      ]);
    },
  );
}
