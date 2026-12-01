// Fork: Ctrl+Shift+H opens Fluxer's help center only on Fluxer's instance; on
// a self-hosted one it does nothing, as on the web (tyne-chat/tyne#1023).

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/input/domain/keybind_action.dart';
import 'package:fluxer_app/features/input/providers/keybind_handler_registry.dart';
import 'package:fluxer_app/features/input/services/keybind_app_handlers.dart';
import 'package:fluxer_app/material_ui.dart';

import '../../../helpers/fork_instance_hosting.dart';

void main() {
  testWidgets('on a self-hosted instance the help shortcut opens nothing', (
    WidgetTester tester,
  ) async {
    final List<MethodCall> launches = <MethodCall>[];
    const MethodChannel urlLauncher = MethodChannel(
      'plugins.flutter.io/url_launcher',
    );
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      urlLauncher,
      (MethodCall call) async {
        launches.add(call);
        return true;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        urlLauncher,
        null,
      ),
    );
    final KeybindHandlerRegistry registry = KeybindHandlerRegistry();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [forkActiveInstanceSaying(selfHosted: true)],
        child: MaterialApp(
          home: Consumer(
            builder: (BuildContext context, WidgetRef ref, Widget? child) {
              registerAppKeybindHandlers(
                ref: ref,
                context: context,
                registry: registry,
              );
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );

    expect(await registry.invoke(KeybindAction.miscHelp), isFalse);
    await tester.pumpAndSettle();
    expect(launches, isEmpty);
    expect(find.byType(BottomSheet), findsNothing);
  });
}
