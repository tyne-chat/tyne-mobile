import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/fork_lint/engine.dart';

// Fork: `real-time-stopwatch` reports a `Stopwatch()` in lib/ whose elapsed
// time decides behaviour or leaves where the rule cannot follow it: a widget
// test's fake clock cannot steer it (tyne-chat/tyne#1077).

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
  safetyRules: const <String>{'real-time-stopwatch'},
).problems;

void main() {
  final String fixture = File(
    'tool/fork_lint/fixtures/real_time_stopwatch.dart.fixture',
  ).readAsStringSync();

  test('real_time_stopwatch.dart.fixture: decisions and hand-offs of a '
      'real-time elapsed time, not logs, null checks or package:clock', () {
    final Set<int> marked = _marked(fixture);
    expect(marked, hasLength(23));

    final List<String> problems = _lint(
      'lib/features/chat/stopwatch_fixture.dart',
      fixture,
    );
    expect(_lines(problems).toSet(), marked, reason: problems.join('\n'));
    expect(problems, hasLength(marked.length));
    expect(
      problems.first,
      contains(
        '`_sinceChange` is a real-time `Stopwatch`, and its elapsed time '
        'decides `_sinceChange.elapsed >= kSettle` here',
      ),
    );
    expect(
      problems.firstWhere((String p) => p.contains(':83:')),
      contains('leaves here as a return value'),
    );
  });

  test('only lib/ is checked: tests and tools may time with Stopwatch', () {
    expect(_lint('test/features/chat/stopwatch_test.dart', fixture), isEmpty);
    expect(_lint('tool/stopwatch_tool.dart', fixture), isEmpty);
  });

  test('the spacer fixed for #1077 is not reported', () {
    const String file =
        'lib/features/chat/presentation/widgets/pickers/chat_bottom_input_slot.dart';
    expect(_lint(file, File(file).readAsStringSync()), isEmpty);
  });
}
