// Fork: tyne-chat/tyne#946 — removing all reactions still happens when the
// caller (a message row or a search result) unmounts while the confirmation
// is open.
// Root ProviderScope built by a helper; the lint only exempts a
// ProviderScope written inline in pumpWidget.
// ignore_for_file: riverpod_lint/scoped_providers_should_specify_dependencies

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/chat/presentation/sheets/remove_all_reactions_confirm_sheet.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/ui/button/fluxer_button.dart';
import 'package:fluxer_app/material_ui.dart';

import '../../../../helpers/core_test_provider_overrides.dart';
import '../../../../helpers/open_test_database.dart';
import '../../../../helpers/test_l10n.dart';

class _RecordingChatViewModel extends ChatViewModel {
  final List<String> clearedMessageIds = <String>[];

  @override
  ChatViewState build() => ChatViewState.empty.copyWith(channelId: 'c1');

  @override
  Future<void> removeAllReactionsOnMessage(String messageId) async {
    clearedMessageIds.add(messageId);
  }
}

class _CallerHost extends StatefulWidget {
  const _CallerHost();

  @override
  State<_CallerHost> createState() => _CallerHostState();
}

class _CallerHostState extends State<_CallerHost> {
  bool _showCaller = true;

  void hideCaller() => setState(() => _showCaller = false);

  @override
  Widget build(BuildContext context) {
    if (!_showCaller) {
      return const SizedBox.shrink();
    }
    // The caller's context and ref go away together, as a row's do.
    return Consumer(
      builder: (BuildContext callerContext, WidgetRef callerRef, _) {
        return ElevatedButton(
          onPressed: () => unawaited(
            showRemoveAllReactionsConfirmSheet(
              callerContext,
              callerRef,
              messageId: 'm1',
            ),
          ),
          child: const Text('Open'),
        );
      },
    );
  }
}

void main() {
  testWidgets('removes all reactions after the caller unmounts', (
    tester,
  ) async {
    final _RecordingChatViewModel chat = _RecordingChatViewModel();
    final colorTheme = buildDarkColorTheme();
    try {
      await tester.pumpWidget(
        ProviderScope(
          overrides: coreTestProviderOverrides(
            extra: [chatViewModelProvider.overrideWith(() => chat)],
          ),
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
            home: const Scaffold(body: _CallerHost()),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(
        find.text(testL10n.chatMessageRemoveAllReactionsConfirmDescription),
        findsOneWidget,
      );

      tester.state<_CallerHostState>(find.byType(_CallerHost)).hideCaller();
      await tester.pump();
      expect(find.text('Open'), findsNothing);

      await tester.tap(
        find.widgetWithText(
          FluxerButton,
          testL10n.chatMessageRemoveAllReactions,
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text(testL10n.chatMessageRemoveAllReactionsConfirmDescription),
        findsNothing,
      );
      expect(chat.clearedMessageIds, <String>['m1']);
    } finally {
      await releaseTestWidgetTree(tester);
    }
  });
}
