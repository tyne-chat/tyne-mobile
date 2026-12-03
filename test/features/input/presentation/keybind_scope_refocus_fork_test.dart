import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/input/presentation/keybind_scope.dart';
import 'package:fluxer_app/features/input/providers/keyboard_mode_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod/riverpod.dart';
import 'package:riverpod/src/framework.dart' show Override;

import '../../../helpers/composer_channel_textarea_harness.dart';
import '../../../helpers/input_modality_override.dart';
import '../../../helpers/open_test_database.dart';

// Fork: a tap right after the window comes back is the tap that refocused it
// and keeps keyboard mode; a later tap leaves it. KeybindScope measures that
// window with package:clock, so this test decides it with the fake clock, not
// with how fast the machine runs (tyne-chat/tyne#1077).

Future<ProviderContainer> _pumpInKeyboardMode(WidgetTester tester) async {
  final ProviderContainer container = await pumpComposerChannelTextareaHarness(
    tester,
    extraOverrides: <Override>[inputModalityOverride(touch: false)],
    home: const Scaffold(body: KeybindScope(child: SizedBox.expand())),
  );
  container.read(keyboardModeProvider.notifier).enter();
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  await tester.pump();
  return container;
}

Future<void> _release(WidgetTester tester) async {
  await releaseTestWidgetTree(tester);
  debugDefaultTargetPlatformOverride = null;
}

void main() {
  testWidgets('a tap within the refocus window keeps keyboard mode', (
    tester,
  ) async {
    final ProviderContainer container = await _pumpInKeyboardMode(tester);

    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(const Offset(20, 20));
    await tester.pump();

    expect(container.read(keyboardModeProvider), isTrue);
    await _release(tester);
  });

  testWidgets('a tap after the refocus window leaves keyboard mode', (
    tester,
  ) async {
    final ProviderContainer container = await _pumpInKeyboardMode(tester);

    await tester.pump(const Duration(milliseconds: 150));
    await tester.tapAt(const Offset(20, 20));
    await tester.pump();

    expect(container.read(keyboardModeProvider), isFalse);
    await _release(tester);
  });
}
