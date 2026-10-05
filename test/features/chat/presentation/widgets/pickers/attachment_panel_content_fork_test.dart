// Fork: tests the fork adds, kept out of upstream's attachment_panel_content_test.dart so
// that file stays as upstream has it.
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/pickers/attachment_panel_source_bar.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/pickers/fork_source_bar_layout.dart';
import 'package:fluxer_app/features/ui/button/fluxer_button.dart';
import 'package:fluxer_app/features/ui/button/fluxer_button_size.dart';
import 'package:fluxer_app/material_ui.dart';

import '../../../../../helpers/open_test_database.dart';
import 'attachment_panel_content_test.dart' hide main;

void main() {
  testWidgets(
    'the source bar gets the panel width and keeps its buttons full size',
    (WidgetTester tester) async {
      await forkUpstream.pumpGallery(tester);

      final Finder bar = find.byType(AttachmentPanelSourceBar);
      // tyne-chat/tyne#1216: a FittedBox above the bar shrinks it instead of
      // letting it wrap.
      expect(
        find.ancestor(of: bar, matching: find.byType(FittedBox)),
        findsNothing,
      );
      expect(
        find.ancestor(of: bar, matching: find.byType(ForkSourceBarBox)),
        findsOneWidget,
      );
      final Finder buttons = find.descendant(
        of: bar,
        matching: find.byType(FluxerButton),
      );
      expect(buttons, findsWidgets);
      final double panelWidth = tester.getSize(find.byType(Scaffold)).width;
      for (final Element button in buttons.evaluate()) {
        final Rect rect = tester.getRect(find.byWidget(button.widget));
        expect(rect.height, FluxerButtonSize.small.height);
        expect(rect.left, greaterThanOrEqualTo(0));
        expect(rect.right, lessThanOrEqualTo(panelWidth));
      }
      await releaseTestWidgetTree(tester);
    },
  );
}
