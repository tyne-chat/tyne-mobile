import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/fork_lint/engine.dart';

// Fork: `upstream-branding` reports literals naming an upstream (Fluxer) host
// or app ID (tyne-chat/tyne#1018); `fork-test-sleep` reports real-time waits in
// fork tests, which make them flaky under load (tyne-chat/tyne#1019).

Set<int> _marked(String source) => <int>{
  for (final (int index, String line) in source.split('\n').indexed)
    if (line.trimRight().endsWith('// reported')) index + 1,
};

List<int> _lines(List<String> problems) => <int>[
  for (final String problem in problems) int.parse(problem.split(':')[1]),
];

List<String> _lint(String file, String source, String rule) => lintDartFileSync(
  file,
  source,
  null,
  linters: const <String>['safety'],
  safetyRules: <String>{rule},
).problems;

void main() {
  test(
    'upstream_branding.dart.fixture: literals naming Fluxer, not identifiers, comments or imports',
    () {
      final String fixture = File(
        'tool/fork_lint/fixtures/upstream_branding.dart.fixture',
      ).readAsStringSync();
      final Set<int> marked = _marked(fixture);
      expect(marked, hasLength(6));

      final List<String> problems = _lint(
        'lib/core/constants/branding_fixture.dart',
        fixture,
        'upstream-branding',
      );
      expect(_lines(problems).toSet(), marked);
      expect(problems.join('\n'), contains('`com.fluxer`'));

      // Tests may name upstream hosts.
      expect(
        _lint(
          'test/core/branding_fixture_test.dart',
          fixture,
          'upstream-branding',
        ),
        isEmpty,
      );
    },
  );

  test(
    'fork_test_sleep.dart.fixture: real-time waits in fork tests, not on a fake clock',
    () {
      final String fixture = File(
        'tool/fork_lint/fixtures/fork_test_sleep.dart.fixture',
      ).readAsStringSync();
      final Set<int> marked = _marked(fixture);
      expect(marked, hasLength(5));

      expect(
        _lines(
          _lint(
            'test/features/sleep/sleep_fork_test.dart',
            fixture,
            'fork-test-sleep',
          ),
        ).toSet(),
        marked,
      );
      expect(
        _lines(
          _lint('test/tool/fork_sleep_test.dart', fixture, 'fork-test-sleep'),
        ).toSet(),
        marked,
      );

      // Upstream's tests are not checked.
      expect(
        _lint(
          'test/features/sleep/sleep_test.dart',
          fixture,
          'fork-test-sleep',
        ),
        isEmpty,
      );
    },
  );
}
