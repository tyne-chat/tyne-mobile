import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/pickers/chat_bottom_input_slot.dart';
import 'package:fluxer_app/material_ui.dart';

// Fork: KeyboardResizeSpacer decides between following a new height at once
// and animating to it by the time since the last change. That time is read
// from package:clock, so tests decide it with the fake clock, not with how
// fast the machine runs them (tyne-chat/tyne#1077).

const double _from = 336;
const double _to = 270;

Finder _sizedBox() => find.descendant(
  of: find.byType(KeyboardResizeSpacer),
  matching: find.byType(SizedBox),
);

Widget _spacer(double height) => ProviderScope(
  child: MaterialApp(
    home: Column(
      children: <Widget>[
        const Expanded(child: SizedBox()),
        KeyboardResizeSpacer(height: height),
      ],
    ),
  ),
);

void main() {
  testWidgets('a change within the settle time follows at once', (
    tester,
  ) async {
    await tester.pumpWidget(_spacer(_from));
    await tester.pump(
      kKeyboardResizeSettleTime - const Duration(milliseconds: 1),
    );

    await tester.pumpWidget(_spacer(_to));
    expect(tester.getSize(_sizedBox()).height, _to);
  });

  testWidgets('a change after the settle time animates', (tester) async {
    await tester.pumpWidget(_spacer(_from));
    await tester.pump(kKeyboardResizeSettleTime);

    await tester.pumpWidget(_spacer(_to));
    expect(tester.getSize(_sizedBox()).height, _from);

    await tester.pump(kKeyboardResizeDuration ~/ 2);
    final double midway = tester.getSize(_sizedBox()).height;
    expect(midway, lessThan(_from));
    expect(midway, greaterThan(_to));

    await tester.pump(kKeyboardResizeDuration);
    expect(tester.getSize(_sizedBox()).height, _to);
  });
}
