// Fork: Fluxer's own pages are only about an instance that is not
// self-hosted (tyne-chat/tyne#1021, #1023).

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/instance/instance_runtime_config.dart';
import 'package:fluxer_app/core/providers/instance/fork_fluxer_hosted_provider.dart';
import 'package:fluxer_app/material_ui.dart';

import '../../../helpers/fork_instance_hosting.dart';

Future<T> _readWithRef<T>(
  WidgetTester tester, {
  required bool selfHosted,
  required T Function(WidgetRef ref) read,
}) async {
  late T value;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [forkActiveInstanceSaying(selfHosted: selfHosted)],
      child: Consumer(
        builder: (BuildContext context, WidgetRef ref, Widget? child) {
          value = read(ref);
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return value;
}

void main() {
  group('forkInstanceIsFluxerHostedProvider', () {
    for (final (bool selfHosted, bool expected) in <(bool, bool)>[
      (true, false),
      (false, true),
    ]) {
      test('self_hosted $selfHosted: $expected', () {
        final ProviderContainer container = ProviderContainer(
          overrides: [forkActiveInstanceSaying(selfHosted: selfHosted)],
        );
        addTearDown(container.dispose);

        expect(container.read(forkInstanceIsFluxerHostedProvider), expected);
      });
    }
  });

  group('forkServerListButtons', () {
    const InstanceServerListButtons buttons = InstanceServerListButtons(
      favorites: false,
      download: false,
    );

    testWidgets('drop the help button on a self-hosted instance', (
      WidgetTester tester,
    ) async {
      final InstanceServerListButtons shown = await _readWithRef(
        tester,
        selfHosted: true,
        read: (WidgetRef ref) => forkServerListButtons(ref, buttons),
      );
      expect(shown.help, isFalse);
      expect(shown.favorites, isFalse);
      expect(shown.explore, isTrue);
      expect(shown.createJoin, isTrue);
      expect(shown.download, isFalse);
    });

    testWidgets("keep the instance's buttons where Fluxer hosts it", (
      WidgetTester tester,
    ) async {
      final InstanceServerListButtons shown = await _readWithRef(
        tester,
        selfHosted: false,
        read: (WidgetRef ref) => forkServerListButtons(ref, buttons),
      );
      expect(shown, buttons);
    });
  });
}
