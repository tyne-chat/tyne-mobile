// Fork: tyne-chat/tyne#1412. An open forum asks for the first messages of its
// posts again once a new session has begun: what happened to them while the
// phone was away was never told.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' as db;
import 'package:fluxer_app/core/permissions/thread_permissions.dart';
import 'package:fluxer_app/core/providers/gateway/connection_provider.dart';
import 'package:fluxer_app/core/providers/gateway/session_recovery_provider.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/channels/domain/channel.dart';
import 'package:fluxer_app/features/channels/providers/channel_providers.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/forum/data/forum_repository.dart';
import 'package:fluxer_app/features/forum/domain/forum_channel.dart';
import 'package:fluxer_app/features/forum/presentation/channel_view.dart';
import 'package:fluxer_app/features/forum/providers/posts_provider.dart';
import 'package:fluxer_app/features/threads/providers/thread_ui_providers.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_dart/constants.dart';
import 'package:fluxer_dart/gateway.dart' show GatewayConnection, GatewayState;

import '../../../helpers/core_test_provider_overrides.dart';
import '../../../helpers/open_test_database.dart';
import '../../../helpers/test_l10n.dart';

const Channel _forum = Channel(
  id: '900',
  guildId: 'g1',
  name: 'questions',
  type: ChannelType.guildForum,
);

const Channel _post = Channel(
  id: '901',
  guildId: 'g1',
  parentId: '900',
  name: 'How to test?',
  type: ChannelType.publicThread,
);

class _Repository extends Fake implements ForumRepository {
  final List<List<String>> asked = <List<String>>[];

  /// The post's first message as the server has it, null once it is deleted.
  String? text = 'Here is how';

  @override
  Future<Map<String, Message?>> fetchPostData({
    required String guildId,
    required String forumId,
    required List<String> postIds,
  }) async {
    asked.add(postIds);
    return <String, Message?>{
      for (final String id in postIds)
        id: text == null
            ? null
            : Message(
                id: id,
                channelId: id,
                authorId: '42',
                authorName: 'Alice',
                content: text!,
                timestamp: DateTime.utc(2026, 12, 30),
              ),
    };
  }

  @override
  Future<ForumSearchOutcome> searchPosts({
    required String guildId,
    required String forumId,
    required ForumSearchQuery query,
  }) async => const ForumSearchPage(
    postIds: <String>[],
    hasMore: false,
    firstMessages: <String, Message>{},
  );
}

class _Gateway extends Fake implements GatewayConnection {
  final StreamController<GatewayState> states =
      StreamController<GatewayState>.broadcast();

  @override
  GatewayState get state => GatewayState.connected;

  @override
  Stream<GatewayState> get stateChanges => states.stream;

  Future<void> close() => states.close();
}

void main() {
  testWidgets('an open forum asks for its first messages once per session', (
    WidgetTester tester,
  ) async {
    final db.FluxerDatabase database = openTestDatabase();
    final _Repository repository = _Repository();
    final _Gateway gateway = _Gateway();
    addTearDown(gateway.close);
    final ProviderContainer container = ProviderContainer(
      overrides: coreTestProviderOverrides(
        database: database,
        extra: [
          forumRepositoryProvider.overrideWithValue(repository),
          gatewayConnectionProvider.overrideWithValue(gateway),
          channelByIdProvider(
            _forum.id,
          ).overrideWithValue(const AsyncData<Channel?>(_forum)),
          forumStoredPostsProvider(_forum.id).overrideWithValue(
            const AsyncData<ForumStoredPosts>(
              ForumStoredPosts(posts: <Channel>[_post]),
            ),
          ),
          parentThreadActorProvider(
            _forum.guildId,
            _forum.id,
          ).overrideWithValue(
            const ThreadActor(
              permissions:
                  PermissionBits.viewChannel |
                  PermissionBits.readMessageHistory,
            ),
          ),
        ],
      ),
    );
    addTearDown(container.dispose);
    final colorTheme = buildDarkColorTheme();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: kTestLocale,
          localizationsDelegates: fluxerLocalizationsDelegates,
          supportedLocales: FluxerLocalizations.supportedLocales,
          theme: buildFluxerTheme(
            colorTheme: colorTheme,
            textTheme: FluxerTextTheme.fromColors(colorTheme),
            layoutTheme: FluxerLayoutTheme.scaled(),
          ),
          home: Scaffold(body: ForumChannelView(channelId: _forum.id)),
        ),
      ),
    );
    Future<void> settle() async {
      await tester.pump();
      await tester.pump(forumPostDataDebounce * 2);
      await tester.pump();
    }

    await settle();
    expect(
      find.textContaining('Here is how', findRichText: true),
      findsOneWidget,
    );
    expect(repository.asked, <List<String>>[
      <String>[_post.id],
    ]);

    // A resumed session has missed nothing.
    gateway.states.add(GatewayState.connected);
    await settle();
    expect(repository.asked, hasLength(1));

    repository.text = null;
    database.messageDao.forkBeginSession();
    container.read(gatewayFullRecoveryProvider.notifier).bump();
    await settle();

    expect(
      find.textContaining('Here is how', findRichText: true),
      findsNothing,
    );
    expect(repository.asked, hasLength(2));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(kForumPostsIdleRetention);
  });
}
