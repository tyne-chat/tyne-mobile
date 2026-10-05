import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/pickers/attachment_panel_source_bar.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/pickers/fork_source_bar_layout.dart';
import 'package:fluxer_app/features/ui/button/fluxer_button.dart';
import 'package:fluxer_app/features/ui/button/fluxer_button_size.dart';
import 'package:fluxer_app/material_ui.dart';

import '../../../../../helpers/pump_fluxer_app.dart';

// About the widths of the source bar's five buttons in English and in Russian (dp).
const List<double> _english = <double>[99, 85, 125, 78, 81];
const List<double> _russian = <double>[139, 102, 125, 88, 82];

/// The app's own font, so that labels have their real widths; the test font draws
/// every glyph as a square of the same size.
Future<void> _loadAppFont() async {
  final FontLoader sans = FontLoader('IBMPlexSans');
  for (final String weight in <String>['Regular', 'Medium', 'SemiBold']) {
    sans.addFont(rootBundle.load('assets/fonts/IBMPlexSans-$weight.ttf'));
  }
  await sans.load();
}

/// The bar as the attachment panel lays it out, on a phone [width] dp wide.
Future<void> _pumpBar(
  WidgetTester tester, {
  required String locale,
  required double width,
  required List<String> pressed,
}) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    pumpFluxerApp(
      locale: Locale(locale),
      child: Column(
        children: <Widget>[
          const Expanded(child: SizedBox.expand()),
          ForkSourceBarBox(
            fit: BoxFit.scaleDown,
            child: AttachmentPanelSourceBar(
              onPhotosPressed: () => pressed.add('photos'),
              onFilesPressed: () => pressed.add('files'),
              onPollPressed: () => pressed.add('poll'),
              onTimestampPressed: () => pressed.add('time'),
              onVoicePressed: () => pressed.add('voice'),
            ),
          ),
        ],
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('forkBalancedRows', () {
    test('one row when the children fit', () {
      expect(forkBalancedRows(_english, 475), <int>[5]);
    });

    test('a row exactly as wide as the wrap fits; a hair less does not', () {
      expect(forkBalancedRows(_english, 468), <int>[5]);
      expect(forkBalancedRows(_english, 467.9), <int>[3, 2]);
    });

    test('three and two rather than four and one, which would also fit', () {
      expect(forkBalancedRows(_english, 400), <int>[3, 2]);
    });

    test('two and three when three and two do not fit', () {
      expect(forkBalancedRows(_russian, 352), <int>[2, 3]);
    });

    test('a third row only when no split into two fits', () {
      expect(forkBalancedRows(<double>[150, 150, 150, 150, 150], 320), <int>[
        2,
        2,
        1,
      ]);
    });

    test('one child per row when a child alone is too wide', () {
      expect(forkBalancedRows(<double>[400, 50], 300), <int>[1, 1]);
    });

    test('no children, no rows', () {
      expect(forkBalancedRows(<double>[], 100), isEmpty);
    });
  });

  group('the source bar in the attachment panel', () {
    setUpAll(_loadAppFont);

    for (final (String locale, double width, int rows)
        in <(String, double, int)>[
          ('en', 360, 2),
          ('de', 360, 2),
          ('ru', 360, 2),
          ('en', 412, 2),
          ('en', 600, 1),
        ]) {
      testWidgets('$locale on a $width dp phone: $rows row(s), full size', (
        WidgetTester tester,
      ) async {
        final List<String> pressed = <String>[];
        await _pumpBar(tester, locale: locale, width: width, pressed: pressed);

        final List<Element> buttons = find
            .byType(FluxerButton)
            .evaluate()
            .toList();
        expect(buttons, hasLength(5));
        final List<Rect> rects = <Rect>[
          for (final Element button in buttons)
            tester.getRect(find.byWidget(button.widget)),
        ];
        for (final Rect rect in rects) {
          // Upstream's FittedBox drew them at 66 to 87 % of this on such phones.
          expect(rect.height, FluxerButtonSize.small.height);
          expect(rect.left, greaterThanOrEqualTo(0));
          expect(rect.right, lessThanOrEqualTo(width));
        }
        final List<double> rowTops = <double>{
          for (final Rect rect in rects) rect.top,
        }.toList();
        expect(rowTops, hasLength(rows));
        if (rows == 2) {
          final int top = rects
              .where((Rect r) => r.top == rowTops.first)
              .length;
          expect(top, anyOf(2, 3), reason: 'no button alone on its line');
        }

        for (final Element button in buttons) {
          await tester.tap(find.byWidget(button.widget));
        }
        expect(pressed, <String>['photos', 'files', 'poll', 'time', 'voice']);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
