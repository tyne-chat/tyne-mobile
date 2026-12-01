import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/ui/stepped_carousel/fluxer_stepped_carousel.dart';

// Fork: under Reduced Motion the carousel's AnimatedSize ran with
// Duration.zero, which re-dirties RenderAnimatedSize inside its own
// performLayout when a step changes height (tyne-chat/tyne#944).
void main() {
  Widget carousel({required int step, required double height}) {
    return MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: FluxerSteppedCarousel<int>(
            step: step,
            steps: const <int>[0, 1],
            child: SizedBox(width: 100, height: height),
          ),
        ),
      ),
    );
  }

  testWidgets('a step of another height lays out without an error', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(carousel(step: 0, height: 10));
    await tester.pumpWidget(carousel(step: 1, height: 40));
    expect(tester.takeException(), isNull);

    await tester.pump(const Duration(milliseconds: 16));
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(FluxerSteppedCarousel<int>)).height, 40);
  });
}
