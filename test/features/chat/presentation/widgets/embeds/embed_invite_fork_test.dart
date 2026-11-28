// Fork: regression test proving _GroupDmInviteCard._joinGroup guards
// WidgetRef/navigation after awaiting acceptInvite when unmounted
// (tyne-chat/tyne#955).

// Root ProviderScope built with overrides inline; keep test self-contained.
// ignore_for_file: riverpod_lint/scoped_providers_should_specify_dependencies

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/api/fluxer_client_provider.dart';
import 'package:fluxer_app/core/providers/instance/well_known_provider.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/embeds/embed_invite.dart';
import 'package:fluxer_app/features/chat/providers/messages/invite_embed_provider.dart';
import 'package:fluxer_app/features/dm/domain/dm_conversation.dart';
import 'package:fluxer_app/features/dm/providers/dm_view_model.dart';
import 'package:fluxer_app/features/friends/domain/friend.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_dart/export.dart';
import 'package:go_router/go_router.dart';

import '../../../../../helpers/fake_well_known.dart';
import '../../../../../helpers/instance_runtime_config_override.dart';
import '../../../../../helpers/test_l10n.dart';

const String _code = 'gdm123';
const String _groupChannelId = '1000000000000000099';

final InviteResponseSchema _groupInviteSchema = InviteResponseSchema.fromJson(
  <String, dynamic>{
    'code': _code,
    'temporary': false,
    'type': 1,
    'channel': <String, dynamic>{
      'id': _groupChannelId,
      'type': 3,
      'name': 'Group Invite Room',
    },
    'member_count': 3,
  },
);

class _FakeDms extends DmViewModel {
  @override
  DmViewState build() => const DmViewState(
    conversations: <DmConversation>[],
    friendsList: <Friend>[],
    activeTab: FriendsTab.online,
    searchQuery: '',
  );
}

class _PendingAcceptInvitesApi extends Fake implements InvitesApi {
  final Completer<InviteResponseSchema> acceptCompleter =
      Completer<InviteResponseSchema>();

  @override
  Future<InviteResponseSchema> acceptInvite({required String inviteCode}) =>
      acceptCompleter.future;
}

class _FakeFluxerClient extends FluxerClient {
  _FakeFluxerClient(this._invites) : super(Dio());

  final InvitesApi _invites;

  @override
  InvitesApi get invites => _invites;
}

void main() {
  testWidgets(
    'unmounting before acceptInvite resolves does not read disposed WidgetRef',
    (WidgetTester tester) async {
      final GoRouter router = GoRouter(
        initialLocation: '/',
        routes: <RouteBase>[
          GoRoute(
            path: '/',
            builder: (BuildContext context, GoRouterState state) =>
                const SizedBox.shrink(),
          ),
          GoRoute(
            path: '/channels/@me/:channelId',
            builder: (BuildContext context, GoRouterState state) =>
                const SizedBox.shrink(),
          ),
        ],
      );
      addTearDown(router.dispose);

      final _PendingAcceptInvitesApi invites = _PendingAcceptInvitesApi();
      final colorTheme = buildDarkColorTheme();
      final ValueNotifier<bool> showEmbed = ValueNotifier<bool>(true);
      addTearDown(showEmbed.dispose);
      final ProviderContainer container = ProviderContainer(
        overrides: [
          instanceRuntimeConfigOverride(),
          wellKnownProvider.overrideWith(FakeWellKnown.new),
          currentUserIdProvider.overrideWithValue('user_1'),
          fluxerRouterProvider.overrideWithValue(router),
          fluxerClientProvider.overrideWithValue(_FakeFluxerClient(invites)),
          dmViewModelProvider.overrideWith(_FakeDms.new),
          inviteEmbedProvider(_code).overrideWith(
            (ref) => Future<InviteEmbedState>.value(
              InviteEmbedGroupDm(_groupInviteSchema.toGroupDmInviteResponse()),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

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
            home: Scaffold(
              body: ValueListenableBuilder<bool>(
                valueListenable: showEmbed,
                builder: (BuildContext context, bool visible, Widget? _) {
                  return visible
                      ? const EmbedInvite(code: _code)
                      : const SizedBox.shrink();
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byType(ElevatedButton).evaluate().isNotEmpty
            ? find.byType(ElevatedButton)
            : find.textContaining('Join'),
      );
      await tester.pump();

      // Unmount EmbedInvite row while app ProviderScope stays alive; same user still navigates.
      showEmbed.value = false;
      await tester.pump();
      invites.acceptCompleter.complete(_groupInviteSchema);
      await tester.pumpAndSettle();

      expect(
        router.routeInformationProvider.value.uri.path,
        '/channels/@me/$_groupChannelId',
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'refreshing inviteEmbedProvider to unavailable while parent EmbedInvite stays mounted skips navigation',
    (WidgetTester tester) async {
      final GoRouter router = GoRouter(
        initialLocation: '/',
        routes: <RouteBase>[
          GoRoute(
            path: '/',
            builder: (BuildContext context, GoRouterState state) =>
                const SizedBox.shrink(),
          ),
          GoRoute(
            path: '/channels/@me/:channelId',
            builder: (BuildContext context, GoRouterState state) =>
                const SizedBox.shrink(),
          ),
        ],
      );
      addTearDown(router.dispose);

      final _PendingAcceptInvitesApi invites = _PendingAcceptInvitesApi();
      final colorTheme = buildDarkColorTheme();
      InviteEmbedState currentState = InviteEmbedGroupDm(
        _groupInviteSchema.toGroupDmInviteResponse(),
      );
      final ProviderContainer container = ProviderContainer(
        overrides: [
          instanceRuntimeConfigOverride(),
          wellKnownProvider.overrideWith(FakeWellKnown.new),
          currentUserIdProvider.overrideWithValue('user_1'),
          fluxerRouterProvider.overrideWithValue(router),
          fluxerClientProvider.overrideWithValue(_FakeFluxerClient(invites)),
          dmViewModelProvider.overrideWith(_FakeDms.new),
          inviteEmbedProvider(_code).overrideWith(
            (Ref ref) => Future<InviteEmbedState>.value(currentState),
          ),
        ],
      );
      addTearDown(container.dispose);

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
            home: const Scaffold(body: EmbedInvite(code: _code)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byType(ElevatedButton).evaluate().isNotEmpty
            ? find.byType(ElevatedButton)
            : find.textContaining('Join'),
      );
      await tester.pump();

      // Replace only the inner group invite card with another group channel while parent stays mounted.
      final InviteResponseSchema otherGroupSchema =
          InviteResponseSchema.fromJson(<String, dynamic>{
            'code': _code,
            'temporary': false,
            'type': 1,
            'channel': <String, dynamic>{
              'id': '1000000000000000100',
              'type': 3,
              'name': 'Different Group Invite',
            },
            'member_count': 2,
          });
      currentState = InviteEmbedGroupDm(
        otherGroupSchema.toGroupDmInviteResponse(),
      );
      container.invalidate(inviteEmbedProvider(_code));
      await tester.pumpAndSettle();
      expect(find.byType(EmbedInvite), findsOneWidget);

      invites.acceptCompleter.complete(_groupInviteSchema);
      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, '/');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'replacing group card with not-found state skips navigation while parent stays mounted',
    (WidgetTester tester) async {
      final GoRouter router = GoRouter(
        initialLocation: '/',
        routes: <RouteBase>[
          GoRoute(
            path: '/',
            builder: (BuildContext context, GoRouterState state) =>
                const SizedBox.shrink(),
          ),
          GoRoute(
            path: '/channels/@me/:channelId',
            builder: (BuildContext context, GoRouterState state) =>
                const SizedBox.shrink(),
          ),
        ],
      );
      addTearDown(router.dispose);

      final _PendingAcceptInvitesApi invites = _PendingAcceptInvitesApi();
      final colorTheme = buildDarkColorTheme();
      InviteEmbedState currentState = InviteEmbedGroupDm(
        _groupInviteSchema.toGroupDmInviteResponse(),
      );
      final ProviderContainer container = ProviderContainer(
        overrides: [
          instanceRuntimeConfigOverride(),
          wellKnownProvider.overrideWith(FakeWellKnown.new),
          currentUserIdProvider.overrideWithValue('user_1'),
          fluxerRouterProvider.overrideWithValue(router),
          fluxerClientProvider.overrideWithValue(_FakeFluxerClient(invites)),
          dmViewModelProvider.overrideWith(_FakeDms.new),
          inviteEmbedProvider(_code).overrideWith(
            (Ref ref) => Future<InviteEmbedState>.value(currentState),
          ),
        ],
      );
      addTearDown(container.dispose);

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
            home: const Scaffold(body: EmbedInvite(code: _code)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byType(ElevatedButton).evaluate().isNotEmpty
            ? find.byType(ElevatedButton)
            : find.textContaining('Join'),
      );
      await tester.pump();

      currentState = InviteEmbedNotFound();
      container.invalidate(inviteEmbedProvider(_code));
      await tester.pumpAndSettle();
      expect(find.byType(EmbedInvite), findsOneWidget);

      invites.acceptCompleter.complete(_groupInviteSchema);
      await tester.pumpAndSettle();

      expect(router.routeInformationProvider.value.uri.path, '/');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('switching user mid-await in acceptInvite skips navigation', (
    WidgetTester tester,
  ) async {
    final GoRouter router = GoRouter(
      initialLocation: '/',
      routes: <RouteBase>[
        GoRoute(
          path: '/',
          builder: (BuildContext context, GoRouterState state) =>
              const SizedBox.shrink(),
        ),
        GoRoute(
          path: '/channels/@me/:channelId',
          builder: (BuildContext context, GoRouterState state) =>
              const SizedBox.shrink(),
        ),
      ],
    );
    addTearDown(router.dispose);

    final _PendingAcceptInvitesApi invites = _PendingAcceptInvitesApi();
    final colorTheme = buildDarkColorTheme();
    final ProviderContainer container = ProviderContainer(
      overrides: [
        instanceRuntimeConfigOverride(),
        wellKnownProvider.overrideWith(FakeWellKnown.new),
        fluxerRouterProvider.overrideWithValue(router),
        fluxerClientProvider.overrideWithValue(_FakeFluxerClient(invites)),
        dmViewModelProvider.overrideWith(_FakeDms.new),
        inviteEmbedProvider(_code).overrideWith(
          (Ref ref) => Future<InviteEmbedState>.value(
            InviteEmbedGroupDm(_groupInviteSchema.toGroupDmInviteResponse()),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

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
          home: const Scaffold(body: EmbedInvite(code: _code)),
        ),
      ),
    );
    container.read(currentUserIdProvider.notifier).set('user_1');
    await tester.pumpAndSettle();

    await tester.tap(
      find.byType(ElevatedButton).evaluate().isNotEmpty
          ? find.byType(ElevatedButton)
          : find.textContaining('Join'),
    );
    await tester.pump();

    container.read(currentUserIdProvider.notifier).set('user_2');
    invites.acceptCompleter.complete(_groupInviteSchema);
    await tester.pumpAndSettle();

    expect(router.routeInformationProvider.value.uri.path, '/');
    expect(tester.takeException(), isNull);
  });
}
