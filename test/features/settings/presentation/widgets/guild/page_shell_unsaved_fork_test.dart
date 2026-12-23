// SPDX-License-Identifier: AGPL-3.0-or-later

// A phone's community settings page keeps unsaved edits when the person goes
// Back: the save bar flashes instead (tyne-chat/tyne#1274). A notification or
// a link asks first, as it does over the persona editor (tyne-chat/tyne#1270).

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/guilds/domain/guild.dart';
import 'package:fluxer_app/features/guilds/providers/guild_providers.dart';
import 'package:fluxer_app/features/guilds/providers/guild_sync_provider.dart';
import 'package:fluxer_app/features/settings/domain/guild/settings_tab.dart';
import 'package:fluxer_app/features/settings/presentation/widgets/guild/page_shell.dart';
import 'package:fluxer_app/features/settings/providers/guild/settings_tab_providers.dart';
import 'package:fluxer_app/features/ui/bottom_sheet/fork_unsaved_sheets.dart';
import 'package:fluxer_dart/constants.dart';
import 'package:go_router/go_router.dart';

import '../../../../../fork_support/discard_changes.dart';
import '../../../../../fork_support/unsaved_settings_pages.dart';
import '../../../../../helpers/test_account_user_id.dart';

const String _guildId = 'guild-1';

// The page asks the gateway for the community's data; there is none here.
class _NoSync extends GuildSync {
  @override
  Set<String> build(String accountUserId) => const <String>{};

  @override
  void syncIfNeeded(String guildId, {bool force = false}) {}
}

Future<GoRouter> _open(WidgetTester tester) => pumpSettingsPage(
  tester,
  overrides: [
    guildSyncProvider(kTestAccountUserId).overrideWith(_NoSync.new),
    guildByIdProvider(
      _guildId,
    ).overrideWith((Ref ref) => const Guild(id: _guildId, name: 'Community')),
    guildSettingsPermissionsProvider(
      _guildId,
    ).overrideWithValue(PermissionBits.manageGuild),
  ],
  page: (_) => const GuildSettingsPageShell(
    guildId: _guildId,
    tab: GuildSettingsTab.overview,
    body: ForkEditablePage(),
  ),
);

void main() {
  testWidgets('Back leaves a page without edits', (tester) async {
    await _open(tester);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
    expect(find.byType(ForkEditablePage), findsNothing);
  });

  testWidgets('the back arrow keeps the edits and flashes the bar', (
    tester,
  ) async {
    await _open(tester);
    await tester.tap(find.text('edit'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pump();
    expect(saveBarFlashes(tester), isTrue);
    await settleAfterBack(tester);
    expect(find.text('edited'), findsOneWidget);
  });

  testWidgets('system Back keeps them too, until they are reset', (
    tester,
  ) async {
    await _open(tester);
    await tester.tap(find.text('edit'));
    await tester.pumpAndSettle();
    await pressSystemBack(tester);
    expect(saveBarFlashes(tester), isTrue);
    await settleAfterBack(tester);
    expect(find.text('edited'), findsOneWidget);

    await tester.tap(find.text('Reset'));
    await pressDiscardChanges(tester);
    await pressSystemBack(tester);
    await settleAfterBack(tester);
    expect(find.byType(ForkEditablePage), findsNothing);
  });

  testWidgets('a notification asks before it leaves the edits', (tester) async {
    final GoRouter router = await _open(tester);
    void leave() => router.go('/other');
    expect(forkAskBeforeLeavingUnsavedSheets(leave), isFalse);

    await tester.tap(find.text('edit'));
    await tester.pumpAndSettle();
    expect(forkHoldsReconnecting(), isTrue);
    expect(forkAskBeforeLeavingUnsavedSheets(leave), isTrue);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.text('edited'), findsOneWidget);

    expect(forkAskBeforeLeavingUnsavedSheets(leave), isTrue);
    await pressDiscardChanges(tester);
    expect(find.text('other page'), findsOneWidget);
    expect(find.byType(ForkEditablePage), findsNothing);
    expect(forkHoldsReconnecting(), isFalse);
  });
}
