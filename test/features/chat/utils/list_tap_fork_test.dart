// Fork: tyne-chat/tyne#1412. Whoever taps a pin or a search result wants to see
// the message in its channel. The list's copy can be older than the one in the
// database by then, and must not take its place.
@Tags(['slow'])
library;

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart'
    show ChannelsCompanion, FluxerDatabase;
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/providers/gateway/gateway_ready_provider.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/core/router/route_state_providers.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/chat/data/channel_pins_repository.dart';
import 'package:fluxer_app/features/chat/domain/channel_details_jump_request.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/channel/header/pins_content.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/messages/message_preview_tile.dart';
import 'package:fluxer_app/features/chat/providers/channel/details_providers.dart';
import 'package:fluxer_app/features/chat/utils/channel_details_jump.dart';
import 'package:fluxer_app/features/search/utils/result_navigator.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../helpers/instance_runtime_config_override.dart';
import '../../../helpers/open_test_database.dart';
import '../../../helpers/pump_fluxer_app.dart';
import '../../../helpers/test_l10n.dart';

const String _guildId = 'guild_1';
const String _channelId = 'chan_1';
const String _messageId = '1000000000000000000';
const String _targetPath = '/channels/$_guildId/$_channelId/$_messageId';

Message _copy({List<Embed> embeds = const <Embed>[]}) => Message(
  id: _messageId,
  channelId: _channelId,
  authorId: '1000000000000000009',
  authorName: 'Author',
  content: 'a song for you',
  timestamp: DateTime.utc(2024),
  embeds: embeds,
);

class _OldPins extends ChannelPins {
  @override
  Future<ChannelPinsState> build(String channelId) async => ChannelPinsState(
    items: <PinnedMessageEntry>[
      PinnedMessageEntry(message: _copy(), pinnedAt: DateTime.utc(2024)),
    ],
    hasMore: false,
  );
}

void main() {
  late FluxerDatabase database;
  late GoRouter router;
  late ProviderContainer container;

  setUp(() async {
    database = openTestDatabase();
    await database.channelDao.upsertChannel(
      ChannelsCompanion.insert(
        id: _channelId,
        guildId: _guildId,
        name: 'general',
        type: const Value(0),
      ),
    );
    // The gateway has told of the link's embed.
    await database.messageDao.upsertMessage(
      _copy(
        embeds: const <Embed>[Embed(type: EmbedType.link, title: 'Song')],
      ).toCompanion(),
    );
    router = GoRouter(
      initialLocation: '/',
      routes: <RouteBase>[
        GoRoute(path: '/', builder: (_, _) => const SizedBox.shrink()),
        GoRoute(
          path: '/channels/:guildId/:channelId/:messageId',
          builder: (_, _) => const SizedBox.shrink(),
        ),
      ],
    );
    addTearDown(router.dispose);
    container = ProviderContainer(
      overrides: [
        instanceRuntimeConfigOverride(),
        fluxerDatabaseProvider.overrideWithValue(database),
        fluxerRouterProvider.overrideWithValue(router),
        activeChannelIdProvider.overrideWithValue(null),
        channelPinsProvider(_channelId).overrideWith(_OldPins.new),
      ],
    );
    addTearDown(container.dispose);
    container.read(gatewayReadyProvider.notifier).setReady();
  });

  Future<void> expectJumped() async {
    expect(router.routeInformationProvider.value.uri.path, _targetPath);
    final row = await database.messageDao.getMessage(_channelId, _messageId);
    expect(Message.fromRow(row!).embeds, isNotEmpty);
  }

  Future<void> pump(WidgetTester tester, Widget child) async {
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
          home: Scaffold(body: child),
        ),
      ),
    );
    await pumpFluxerFrames(tester);
  }

  testWidgets('a tap on a search result keeps the newer copy', (tester) async {
    await pump(tester, const SizedBox.expand());
    unawaited(
      openSearchResultMessage(
        container: container,
        message: _copy(),
        guildId: _guildId,
      ),
    );
    await pumpFluxerFrames(tester);
    await expectJumped();
  });

  testWidgets('and so does one in the details of a channel', (tester) async {
    await pump(tester, const SizedBox.expand());
    unawaited(
      executeChannelDetailsJumpRequest(
        container: container,
        request: ChannelDetailsJumpRequest(message: _copy(), guildId: _guildId),
      ),
    );
    await pumpFluxerFrames(tester);
    await expectJumped();
  });

  testWidgets('and one on a pin in the header', (tester) async {
    await pump(
      tester,
      ChannelPinsContent(
        channelId: _channelId,
        guildId: _guildId,
        onClose: () {},
      ),
    );
    await tester.tap(find.byType(MessagePreviewTile));
    await pumpFluxerFrames(tester);
    await expectJumped();
  });
}
