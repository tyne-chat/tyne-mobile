// Fork: tyne-chat/tyne#1137 — GuildSidebarLineReveal keeps animating its size
// after an animated reveal, so once Reduced Motion turns on its AnimatedSize
// gets Duration.zero from context.motion (tyne-chat/tyne#944's bug class).
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/channels/presentation/widgets/guild_sidebar/line_reveal.dart';
import 'package:fluxer_app/material_ui.dart';

import '../../../../../helpers/pump_fluxer_app.dart';

void main() {
  Widget reveal({
    required bool shown,
    required bool reducedMotion,
    required double rowHeight,
  }) => pumpFluxerApp(
    disableAnimations: reducedMotion,
    child: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: 200,
        child: GuildSidebarLineReveal(
          shown: shown,
          line: const SizedBox(height: 16),
          builder: (BuildContext context, Widget? line) => Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox(height: rowHeight, width: 200),
              ?line,
            ],
          ),
        ),
      ),
    ),
  );

  testWidgets(
    'the row resizes without a layout error when Reduced Motion turns on '
    'after an animated reveal',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        reveal(shown: false, reducedMotion: false, rowHeight: 20),
      );
      // Revealed on screen with animations on: the widget now animates its
      // size until the next time `shown` changes.
      await tester.pumpWidget(
        reveal(shown: true, reducedMotion: false, rowHeight: 20),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(GuildSidebarLineReveal)).height, 36);

      // Reduced Motion on, and the row grows for a reason other than the line.
      await tester.pumpWidget(
        reveal(shown: true, reducedMotion: true, rowHeight: 40),
      );
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(GuildSidebarLineReveal)).height, 56);
    },
  );
}
