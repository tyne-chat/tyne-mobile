import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/shared/widgets/fork_animated_size.dart';

// Fork: tyne-chat/tyne#944.
void main() {
  Widget host({
    required bool reduceMotion,
    required double height,
    Widget? below,
  }) {
    return MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: Builder(
            builder: (BuildContext context) => ForkAnimatedSize(
              // Without Reduced Motion, a set duration: the test has no theme.
              duration: reduceMotion
                  ? context.motion.panel
                  : const Duration(milliseconds: 200),
              child: SizedBox(width: 100, height: height, child: below),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets(
    "under Reduced Motion, a resize with the motion theme's duration lays out "
    'without an error and shows the new size on the next frame',
    (WidgetTester tester) async {
      await tester.pumpWidget(host(reduceMotion: true, height: 10));
      await tester.pumpWidget(host(reduceMotion: true, height: 40));
      expect(tester.takeException(), isNull);

      await tester.pump(const Duration(milliseconds: 16));
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(ForkAnimatedSize)).height, 40);
    },
  );

  testWidgets(
    "Flutter's own AnimatedSize still fails for Duration.zero; once this fails, "
    'drop ForkAnimatedSize',
    (WidgetTester tester) async {
      Widget plain(double height) => Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: AnimatedSize(
            duration: Duration.zero,
            child: SizedBox(width: 100, height: height),
          ),
        ),
      );
      await tester.pumpWidget(plain(10));
      await tester.pumpWidget(plain(40));

      expect(
        tester.takeException(),
        isA<FlutterError>().having(
          (FlutterError e) => e.message,
          'message',
          contains('was mutated in its own performLayout'),
        ),
      );
    },
  );

  testWidgets('the child keeps its state when Reduced Motion changes', (
    WidgetTester tester,
  ) async {
    _CounterState counter() =>
        tester.state<_CounterState>(find.byType(_Counter));
    await tester.pumpWidget(
      host(reduceMotion: false, height: 10, below: const _Counter()),
    );
    counter().count = 3;

    await tester.pumpWidget(
      host(reduceMotion: true, height: 10, below: const _Counter()),
    );

    expect(counter().count, 3);
  });
}

class _Counter extends StatefulWidget {
  const _Counter();

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int count = 0;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
