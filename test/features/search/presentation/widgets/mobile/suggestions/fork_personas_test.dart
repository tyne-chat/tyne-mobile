import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/api/fluxer_client_provider.dart';
import 'package:fluxer_app/features/chat/data/channel_persona_mention_cache.dart';
import 'package:fluxer_app/features/search/domain/token.dart';
import 'package:fluxer_app/features/search/domain/token_kind.dart';
import 'package:fluxer_app/features/search/presentation/widgets/mobile/suggestions/fork_personas.dart';
import 'package:fluxer_app/material_ui.dart';

import '../../../../../../helpers/pump_fluxer_app.dart';

/// Fails the test if the widget goes to the network: the personas below are
/// already in the cache.
class _NoNetwork extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    fail('unexpected request to ${options.path}');
  }
}

void main() {
  Widget suggestions({
    required String query,
    required ValueChanged<SearchToken> onPick,
  }) {
    final Dio dio = Dio()..interceptors.add(_NoNetwork());
    return pumpFluxerApp(
      overrides: [
        fluxerDioProvider.overrideWithValue(dio),
        channelPersonaMentionCacheProvider.overrideWithValue(
          ChannelPersonaMentionCache()
            ..setChannelPersonas('c1', <Map<String, dynamic>>[
              <String, dynamic>{
                'id': '501',
                'name': 'Ash',
                'visibility': 'public',
                'use_count': 0,
                'owner_user_id': '700',
                'owner_username': 'alice',
              },
            ]),
        ),
      ],
      child: Scaffold(
        body: ListView(
          children: <Widget>[
            ChannelSearchPersonaSuggestions(
              channelId: 'c1',
              guildId: null,
              kind: SearchTokenKind.mentions,
              query: query,
              onPick: onPick,
            ),
          ],
        ),
      ),
    );
  }

  testWidgets('lists matching personas and picks one as a persona token', (
    WidgetTester tester,
  ) async {
    final List<SearchToken> picked = <SearchToken>[];
    await tester.pumpWidget(suggestions(query: 'as', onPick: picked.add));
    await tester.pump();

    expect(find.text('Personas'), findsOneWidget);
    expect(find.text('alice'), findsOneWidget);

    await tester.tap(find.text('Ash'));
    expect(picked, <SearchToken>[
      const SearchToken(
        kind: SearchTokenKind.mentions,
        value: 'persona:501',
        label: 'Ash',
      ),
    ]);
  });

  testWidgets('shows nothing before anything is typed', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(suggestions(query: '', onPick: (SearchToken _) {}));
    await tester.pump();

    expect(find.text('Personas'), findsNothing);
    expect(find.text('Ash'), findsNothing);
  });
}
