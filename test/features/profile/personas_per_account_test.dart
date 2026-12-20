// SPDX-License-Identifier: AGPL-3.0-or-later

// tyne-chat/tyne#1299: two accounts can be loaded at once, each in a provider
// container of its own. Neither sees the other's personas: not the selection,
// usage or display tag kept on the device, the mention lists, or the names
// message search knows.

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/api/fluxer_client_provider.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/features/chat/data/channel_persona_mention_cache.dart';
import 'package:fluxer_app/features/chat/data/persona_search_ids.dart';
import 'package:fluxer_app/features/profile/domain/persona.dart';
import 'package:fluxer_app/features/profile/providers/multi_persona_reactions_provider.dart';
import 'package:fluxer_app/features/profile/providers/persona_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../fork_support/wait_until.dart';

/// Never answers: what the device holds is for the moments before it does.
class _Server extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {}
}

class _Personas extends MyPersonasNotifier {
  _Personas(this._personas);

  final List<Persona> _personas;

  @override
  AsyncValue<List<Persona>> build() => AsyncValue.data(_personas);
}

ProviderContainer _session(
  String? accountId, {
  List<Override> overrides = const <Override>[],
}) {
  final ProviderContainer container = ProviderContainer(
    overrides: [
      sessionAccountIdProvider.overrideWithValue(accountId),
      fluxerDioProvider.overrideWithValue(Dio()..interceptors.add(_Server())),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final String? fallback = accountUserIdTestFallback;
    accountUserIdTestFallback = null;
    addTearDown(() => accountUserIdTestFallback = fallback);
  });

  test(
    "a new start gives each account what it kept, not the other's",
    () async {
      for (final String account in <String>['a', 'b']) {
        final ProviderContainer session = _session(account);
        final ActivePersonaNotifier active = session.read(
          activePersonaProvider.notifier,
        );
        await active.setActivePersona('persona-of-$account');
        await active.recordUsage('persona-of-$account');
        session
            .read(systemDisplayTagProvider.notifier)
            .syncFromSettings(text: 'tag of $account', iconUrl: null);
        session
            .read(multiPersonaReactionsProvider.notifier)
            .syncFromSettings(enabled: account == 'a');
        await pumpEventQueue(times: 50);
      }

      final ProviderContainer a = _session('a');
      final ProviderContainer b = _session('b');
      for (final ProviderContainer session in <ProviderContainer>[a, b]) {
        session
          ..read(activePersonaProvider)
          ..read(systemDisplayTagProvider)
          ..read(multiPersonaReactionsProvider);
      }
      await waitUntil(
        () =>
            a.read(activePersonaProvider).activePersonaId != null &&
            b.read(activePersonaProvider).activePersonaId != null &&
            a.read(systemDisplayTagProvider).isNotEmpty &&
            b.read(systemDisplayTagProvider).isNotEmpty &&
            !b.read(multiPersonaReactionsProvider),
        'both accounts to read the device',
      );

      expect(a.read(activePersonaProvider).activePersonaId, 'persona-of-a');
      expect(b.read(activePersonaProvider).activePersonaId, 'persona-of-b');
      expect(a.read(activePersonaProvider).frecencyUsage.keys, <String>[
        'persona-of-a',
      ]);
      expect(b.read(activePersonaProvider).frecencyUsage.keys, <String>[
        'persona-of-b',
      ]);
      expect(a.read(systemDisplayTagProvider).text, 'tag of a');
      expect(b.read(systemDisplayTagProvider).text, 'tag of b');
      expect(a.read(multiPersonaReactionsProvider), isTrue);
    },
  );

  test('the sign-in screens keep nothing on the device', () async {
    final ProviderContainer signIn = _session(null);

    await signIn.read(activePersonaProvider.notifier).setActivePersona('p1');
    await signIn.read(activePersonaProvider.notifier).recordUsage('p1');
    await pumpEventQueue(times: 50);

    expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
  });

  testWidgets('message search and the mention lists know only the personas of '
      'their own account', (WidgetTester tester) async {
    Future<String? Function(String)> searchIn(
      String account,
      List<Persona> own,
      List<Map<String, dynamic>> mentioned,
    ) async {
      final ProviderContainer session = _session(
        account,
        overrides: <Override>[
          myPersonasProvider.overrideWith(() => _Personas(own)),
        ],
      )..read(myPersonasProvider);
      session
          .read(channelPersonaMentionCacheProvider)
          .setChannelPersonas('c1', mentioned);
      late Iterable<Map<String, dynamic>> Function() known;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          key: ValueKey<String>(account),
          container: session,
          child: Consumer(
            builder: (BuildContext context, WidgetRef ref, _) {
              known = personasKnownToSearch(ref);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      return (String name) => resolvePersonaSearchName(name, known: known());
    }

    final String? Function(String) inA = await searchIn('a', const <Persona>[
      Persona(id: '1', name: 'SΛTVRN', aliases: <String>['Saturn']),
    ], const <Map<String, dynamic>>[]);
    final String? Function(String) inB = await searchIn(
      'b',
      const <Persona>[],
      <Map<String, dynamic>>[
        <String, dynamic>{'id': '2', 'name': 'Ash'},
      ],
    );

    // Also by an alias, and before any mention list is fetched
    // (tyne-chat/tyne#707).
    expect(inA('saturn'), personaSearchId('1'));
    expect(inA('ash'), isNull);
    expect(inB('ash'), personaSearchId('2'));
    expect(inB('saturn'), isNull);
  });
}
