import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/fork_lint/engine.dart';

// Fork: `single-slot-registry` reports a registry that keeps one registrant in
// a single slot and clears it when that registrant leaves: when two overlap,
// the earlier one is forgotten (tyne-chat/tyne#1047, #1048).

Set<int> _marked(String source) => <int>{
  for (final (int index, String line) in source.split('\n').indexed)
    if (line.trimRight().endsWith('// reported')) index + 1,
};

List<int> _lines(List<String> problems) => <int>[
  for (final String problem in problems) int.parse(problem.split(':')[1]),
];

List<String> _lint(String file, String source) => lintDartFileSync(
  file,
  source,
  null,
  linters: const <String>['safety'],
  safetyRules: const <String>{'single-slot-registry'},
).problems;

void main() {
  test('single_slot_registry.dart.fixture: single-slot registries, not values, '
      'resets, lists, hand-backs or deferred writes', () {
    final String fixture = File(
      'tool/fork_lint/fixtures/single_slot_registry.dart.fixture',
    ).readAsStringSync();
    final Set<int> marked = _marked(fixture);
    expect(marked, hasLength(6));

    final List<String> problems = _lint(
      'lib/features/chat/registry_fixture.dart',
      fixture,
    );
    expect(_lines(problems).toSet(), marked);
    expect(problems, hasLength(marked.length));
    expect(
      problems.first,
      contains(
        '`register` stores one registrant in `_target` and `unregister` '
        'clears it only while it still holds its own',
      ),
    );

    // Tests may keep a registrant in one slot.
    expect(
      _lint('test/features/chat/registry_fixture_test.dart', fixture),
      isEmpty,
    );
  });

  test('the coordinators fixed for #1047 and #1048 are not reported', () {
    for (final String file in <String>[
      'lib/features/chat/presentation/widgets/composer/voice_message_recording_controller.dart',
      'lib/features/input/providers/message_keyboard_navigation_provider.dart',
    ]) {
      expect(_lint(file, File(file).readAsStringSync()), isEmpty, reason: file);
    }
  });
}
