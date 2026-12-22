import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/bookmarks/domain/bookmark_item.dart';
import 'package:fluxer_app/features/bookmarks/presentation/widgets/card/message_card.dart';
import 'package:fluxer_app/features/ui/button/fluxer_button.dart';
import 'package:fluxer_app/l10n_fork/fork_localizations_x.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/icons/phosphor.dart';

import '../../../../../helpers/rendered_text_test_helpers.dart';
import '../../../../../helpers/test_l10n.dart';
import '../../../bookmark_fixtures.dart';
import '../bookmarks_harness.dart';

const String _id = '1500000000000000009';
const String _text = 'Remember to water the plants on Friday';

// The bookmarks list asks before it removes a bookmark, however the removal is
// started (tyne-chat/tyne#742, #1303). Upstream removes it at once.
void main() {
  FakeBookmarksApi newApi() => FakeBookmarksApi(
    pages: <List<BookmarkItem>>[
      <BookmarkItem>[bookmarkFixture(id: _id)],
    ],
  );

  Finder question() =>
      find.text(testL10n.fork.bookmarkRemoveConfirmDescription);
  Finder removeButton() =>
      find.widgetWithText(FluxerButton, testL10n.chatMessageRemoveBookmark);

  Future<void> removeFromMenu(WidgetTester tester) async {
    await tester.longPress(findRenderedTextContaining(_text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(testL10n.savedMessagesRemoveTooltip));
    await tester.pumpAndSettle();
    // The menu has closed, and the question stands on its own.
    expect(find.text(testL10n.bookmarksEditLabel), findsNothing);
  }

  Future<void> removeFromCross(WidgetTester tester) async {
    await tester.tap(find.byIcon(PhosphorIconsBold.x));
    await tester.pumpAndSettle();
  }

  Future<void> removeFromScreenReader(WidgetTester tester) async {
    final Semantics card = tester
        .widgetList<Semantics>(
          find.descendant(
            of: find.byType(BookmarkCard),
            matching: find.byType(Semantics),
          ),
        )
        .firstWhere(
          (Semantics s) => s.properties.customSemanticsActions != null,
        );
    card.properties.customSemanticsActions![CustomSemanticsAction(
      label: testL10n.savedMessagesRemoveTooltip,
    )]!();
    await tester.pumpAndSettle();
  }

  for (final ({
        String name,
        bool touch,
        Future<void> Function(WidgetTester) start,
      })
      way
      in <
        ({String name, bool touch, Future<void> Function(WidgetTester) start})
      >[
        (name: 'long-press menu', touch: true, start: removeFromMenu),
        (name: '× on a card', touch: false, start: removeFromCross),
        (
          name: 'screen reader action',
          touch: true,
          start: removeFromScreenReader,
        ),
      ]) {
    testWidgets('the ${way.name} asks first, and Back keeps the bookmark', (
      WidgetTester tester,
    ) async {
      final FakeBookmarksApi api = newApi();
      await pumpBookmarksList(tester, api: api, touch: way.touch);

      await way.start(tester);
      expect(question(), findsOneWidget);
      expect(api.removed, isEmpty);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(question(), findsNothing);
      expect(api.removed, isEmpty);
      expect(findRenderedTextContaining(_text), findsOneWidget);
      await disposeBookmarks(tester);
    });

    testWidgets('the ${way.name} removes the bookmark after a yes', (
      WidgetTester tester,
    ) async {
      final FakeBookmarksApi api = newApi();
      await pumpBookmarksList(tester, api: api, touch: way.touch);

      await way.start(tester);
      await tester.tap(removeButton());
      await tester.pumpAndSettle();

      expect(question(), findsNothing);
      expect(api.removed, <String>[_id]);
      expect(findRenderedTextContaining(_text), findsNothing);
      await disposeBookmarks(tester);
    });
  }
}
