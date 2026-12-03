import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/fork_lint/engine.dart';

// Fork: `keepalive-reset` credits a reset only when it provably runs
// (tyne-chat/tyne#976 F-008, F-009, F-010, F-025). The fixture is written
// under lib/ for the run and linted from disk with types resolved, as the
// sweep lints it.

const String _dir = 'lib/__fork_lint_virtual__/keepalive_soundness';

void main() {
  tearDownAll(() {
    final Directory dir = Directory(_dir);
    if (dir.existsSync()) {
      dir.deleteSync(recursive: true);
    }
    final Directory parent = dir.parent;
    if (parent.existsSync() && parent.listSync().isEmpty) {
      try {
        parent.deleteSync();
      } on FileSystemException {
        // Another lint test put its fixture there meanwhile; it removes the
        // folder itself (tyne-chat/tyne#1085).
      }
    }
  });

  test(
    'keepalive_reset_soundness.dart.fixture: reports each reset that may not run',
    () async {
      final String fixture = File(
        'tool/fork_lint/fixtures/keepalive_reset_soundness.dart.fixture',
      ).readAsStringSync();
      Directory(_dir).createSync(recursive: true);
      File('$_dir/case.dart').writeAsStringSync(fixture);

      final DartPipelineResult result = await lintDartFileWithPipeline(
        '$_dir/case.dart',
        fixture,
        null,
        linters: const <String>['safety'],
        safetyRules: const <String>{'keepalive-reset'},
      );

      final Set<int> expected = <int>{
        for (final (int index, String line) in fixture.split('\n').indexed)
          if (line.trimRight().endsWith('// reported')) index + 1,
      };
      expect(expected, hasLength(6));
      expect(<int>{
        for (final String problem in result.problems)
          int.parse(problem.split(':')[1]),
      }, expected);
    },
  );
}
