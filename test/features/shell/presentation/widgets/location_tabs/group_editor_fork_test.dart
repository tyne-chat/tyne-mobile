// Fork (tyne-chat/tyne#1309): a tab group's new name is kept when the tab bar goes away while the dialog
// is open, as when a tablet or a foldable changes to the narrow layout.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/shell/domain/location_tab.dart';
import 'package:fluxer_app/features/shell/domain/tab_group.dart';
import 'package:fluxer_app/features/shell/presentation/widgets/location_tabs/group_editor.dart';
import 'package:fluxer_app/features/shell/providers/tabs/location_tabs_provider.dart';
import 'package:fluxer_app/material_ui.dart';

import '../../../../../helpers/pump_fluxer_app.dart';
import '../../../../../helpers/test_l10n.dart';

class _Tabs extends LocationTabs {
  final List<String> names = <String>[];

  @override
  LocationTabsState build() => const LocationTabsState(
    groups: <TabGroup>[TabGroup(id: 'group-1', color: TabGroupColor.blue)],
  );

  @override
  void editGroup(
    String id, {
    required String name,
    required TabGroupColor color,
  }) => names.add(name);
}

void main() {
  for (final bool barGoesAway in <bool>[false, true]) {
    testWidgets('a group keeps its new name '
        '${barGoesAway ? 'when the tab bar is gone by then' : 'on save'}', (
      WidgetTester tester,
    ) async {
      final _Tabs tabs = _Tabs();
      final ValueNotifier<bool> barShown = ValueNotifier<bool>(true);
      addTearDown(barShown.dispose);
      await tester.pumpWidget(
        pumpFluxerApp(
          overrides: [locationTabsProvider.overrideWith(() => tabs)],
          child: Scaffold(
            body: Builder(
              builder: (BuildContext host) => ValueListenableBuilder<bool>(
                valueListenable: barShown,
                builder: (_, bool shown, _) => shown
                    ? Consumer(
                        builder: (_, WidgetRef ref, _) => TextButton(
                          onPressed: () => unawaited(
                            TabGroupEditor.show(host, ref, 'group-1'),
                          ),
                          child: const Text('edit'),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('edit'));
      await pumpFluxerFrames(tester);
      await tester.enterText(find.byType(EditableText), 'Work');
      if (barGoesAway) {
        barShown.value = false;
        await tester.pump();
        expect(find.text('edit'), findsNothing);
      }
      await tester.tap(find.text(testL10n.save));
      await pumpFluxerFrames(tester);

      expect(tester.takeException(), isNull);
      expect(tabs.names, <String>['Work']);
    });
  }
}
