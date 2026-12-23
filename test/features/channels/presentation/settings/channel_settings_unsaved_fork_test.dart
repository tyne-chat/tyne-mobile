// SPDX-License-Identifier: AGPL-3.0-or-later

// Channel settings keep unsaved edits when the person goes Back, closes them
// or picks another tab: the save bar flashes instead (tyne-chat/tyne#1274).

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/channels/domain/channel.dart';
import 'package:fluxer_app/features/channels/presentation/settings/pages/settings_tab_pages.dart';
import 'package:fluxer_app/features/channels/presentation/settings/settings_modal.dart';
import 'package:fluxer_app/features/channels/presentation/settings/tabs/overview_widget.dart';
import 'package:fluxer_app/features/channels/providers/channel_providers.dart';
import 'package:fluxer_app/features/channels/providers/channel_settings_providers.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_dart/constants.dart';
import 'package:riverpod/src/framework.dart' show Override;

import '../../../../fork_support/discard_changes.dart';
import '../../../../fork_support/unsaved_settings_pages.dart';

const Channel _channel = Channel(
  id: 'text-1',
  guildId: 'guild-1',
  name: 'general',
);

List<Override> _overrides() => <Override>[
  channelByIdProvider(
    _channel.id,
  ).overrideWith((Ref ref) => Stream<Channel?>.value(_channel)),
  channelSettingsPermissionBitsProvider(_channel.id).overrideWith(
    (Ref ref) =>
        PermissionBits.viewChannel |
        PermissionBits.manageChannels |
        PermissionBits.manageRoles,
  ),
];

Finder get _topic => find.widgetWithText(TextField, 'unsaved topic');

Future<void> _editTopic(WidgetTester tester) async {
  await tester.enterText(find.byType(TextField).last, 'unsaved topic');
  await tester.pumpAndSettle();
  expect(_topic, findsOneWidget);
}

void main() {
  group('on a phone', () {
    Future<void> open(WidgetTester tester) => pumpSettingsPage(
      tester,
      overrides: _overrides(),
      page: (_) => const ChannelSettingsOverviewPage(channelId: 'text-1'),
    );

    testWidgets('Back leaves a page without edits', (tester) async {
      await open(tester);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);
      expect(find.byType(ChannelSettingsOverviewPage), findsNothing);
    });

    testWidgets('the back arrow keeps an edited topic and flashes the bar', (
      tester,
    ) async {
      await open(tester);
      await _editTopic(tester);
      await tester.tap(find.byTooltip('Back'));
      await tester.pump();
      expect(saveBarFlashes(tester), isTrue);
      await settleAfterBack(tester);
      expect(_topic, findsOneWidget);
    });

    testWidgets('system Back keeps it too, until it is reset', (tester) async {
      await open(tester);
      await _editTopic(tester);
      await pressSystemBack(tester);
      expect(saveBarFlashes(tester), isTrue);
      await settleAfterBack(tester);
      expect(_topic, findsOneWidget);

      await tester.tap(find.text('Reset'));
      await pressDiscardChanges(tester);
      await pressSystemBack(tester);
      await settleAfterBack(tester);
      expect(find.byType(ChannelSettingsOverviewPage), findsNothing);
    });
  });

  group('on a wide layout', () {
    Future<void> open(WidgetTester tester) => pumpSettingsPage(
      tester,
      size: kForkWideSize,
      overrides: _overrides(),
      page: (_) => const ChannelSettingsModal(channelId: 'text-1'),
    );

    testWidgets('another tab waits for the edited one', (tester) async {
      await open(tester);
      await _editTopic(tester);
      await tester.tap(find.text('Access control'));
      await tester.pump();
      expect(saveBarFlashes(tester), isTrue);
      await settleAfterBack(tester);
      expect(_topic, findsOneWidget);

      await tester.tap(find.text('Reset'));
      await pressDiscardChanges(tester);
      await tester.tap(find.text('Access control'));
      await tester.pumpAndSettle();
      expect(find.byType(ChannelOverviewWidget), findsNothing);
    });

    testWidgets('Close keeps the edited tab', (tester) async {
      await open(tester);
      await _editTopic(tester);
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pump();
      expect(saveBarFlashes(tester), isTrue);
      await settleAfterBack(tester);
      expect(_topic, findsOneWidget);
    });
  });
}
