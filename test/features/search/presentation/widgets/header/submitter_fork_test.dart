// Fork: tyne-chat/tyne#1254. HeaderSearchSubmitter._parseContext returned
// _syncParseContext after awaiting the member and user lookups, and that
// getter reads the field's WidgetRef and context: a field that closed
// meanwhile threw out of buildQuery instead of returning.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/dm/domain/dm_conversation.dart';
import 'package:fluxer_app/features/members/data/guild_mention_member_search.dart';
import 'package:fluxer_app/features/members/domain/member.dart';
import 'package:fluxer_app/features/members/providers/member_providers.dart';
import 'package:fluxer_app/features/search/domain/query.dart';
import 'package:fluxer_app/features/search/presentation/widgets/header/host.dart';
import 'package:fluxer_app/features/search/presentation/widgets/header/sources.dart';
import 'package:fluxer_app/features/search/presentation/widgets/header/submitter.dart';
import 'package:fluxer_app/material_ui.dart';

import '../../../../../helpers/core_test_provider_overrides.dart';
import '../../../../../helpers/open_test_database.dart';
import '../../../../../helpers/test_l10n.dart';

class _SuspendingMemberSearch implements GuildMentionMemberSearch {
  _SuspendingMemberSearch(this.completer);

  final Completer<void> completer;
  int calls = 0;

  @override
  Future<List<Member>> cachedMembersAfterGatewayQueries({
    required String guildId,
    required Iterable<String> queries,
  }) async {
    calls++;
    await completer.future;
    return const <Member>[];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SearchHost extends ConsumerStatefulWidget {
  const _SearchHost({required this.onSubmitter});

  final void Function(HeaderSearchSubmitter submitter) onSubmitter;

  @override
  ConsumerState<_SearchHost> createState() => _SearchHostState();
}

class _SearchHostState extends ConsumerState<_SearchHost>
    implements HeaderSearchFieldHost {
  @override
  void initState() {
    super.initState();
    final HeaderSearchSources sources = HeaderSearchSources(
      ref,
      this,
      onChanged: () {},
    );
    widget.onSubmitter(HeaderSearchSubmitter(ref, this, sources));
  }

  @override
  bool get hasFocus => false;

  @override
  bool get suggestionsVisible => false;

  @override
  String get channelId => 'ch-search-1';

  @override
  String? get guildId => 'guild-search-1';

  @override
  DmConversation? get dm => null;

  @override
  void refresh() {}

  @override
  void showSuggestions() {}

  @override
  void hideSuggestions() {}

  @override
  void unfocus() {}

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

void main() {
  testWidgets(
    'buildQuery returns when the field closes during the member lookup (tyne-chat/tyne#1254)',
    (WidgetTester tester) async {
      final Completer<void> lookup = Completer<void>();
      final _SuspendingMemberSearch memberSearch = _SuspendingMemberSearch(
        lookup,
      );
      final ProviderContainer container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: openTestDatabase(),
          extra: <Override>[
            guildMentionMemberSearchProvider.overrideWithValue(memberSearch),
          ],
        ),
      );
      addTearDown(container.dispose);
      final ValueNotifier<bool> mountField = ValueNotifier<bool>(true);
      addTearDown(mountField.dispose);
      HeaderSearchSubmitter? submitter;

      final colorTheme = buildDarkColorTheme();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            navigatorKey: rootNavigatorKey,
            locale: kTestLocale,
            localizationsDelegates: fluxerLocalizationsDelegates,
            supportedLocales: FluxerLocalizations.supportedLocales,
            theme: buildFluxerTheme(
              colorTheme: colorTheme,
              textTheme: FluxerTextTheme.fromColors(colorTheme),
              layoutTheme: FluxerLayoutTheme.scaled(),
            ),
            home: ValueListenableBuilder<bool>(
              valueListenable: mountField,
              builder: (_, bool mounted, _) => mounted
                  ? _SearchHost(onSubmitter: (s) => submitter = s)
                  : const SizedBox.shrink(),
            ),
          ),
        ),
      );

      Object? error;
      MessageSearchQuery? built;
      unawaited(
        submitter!
            .buildQuery('from:alice hello')
            .then(
              (MessageSearchQuery q) => built = q,
              onError: (Object e) => error = e,
            ),
      );
      await tester.pump();
      expect(memberSearch.calls, 1);

      mountField.value = false;
      await tester.pump();
      lookup.complete();
      await tester.pump();

      expect(error, isNull);
      expect(built, isNotNull);
      expect(built!.rawQuery, 'from:alice hello');
    },
  );
}
