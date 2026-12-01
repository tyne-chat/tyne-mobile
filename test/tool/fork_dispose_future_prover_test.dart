import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/fork_lint/engine.dart';

// Fork: the `unhandled-async-ondispose` Future prover (tyne-chat/tyne#990)
// skips a dropped Future only when dart:async guarantees it cannot fail and it
// can see every value of every name on the way. The dependency fixture is
// and the linted case are written under lib/ for the run and linted as files
// on disk, as the sweep lints them: the prover reads the dependency
// unresolved, as it reads production code in other libraries.

const String _depDir = 'lib/__fork_lint_virtual__/prover_dep';

Future<Set<int>> _reportedLines(String source) async {
  File('$_depDir/case.dart').writeAsStringSync(source);
  final DartPipelineResult result = await lintDartFileWithPipeline(
    '$_depDir/case.dart',
    source,
    null,
    linters: const <String>['safety'],
    safetyRules: const <String>{'unhandled-async-ondispose'},
  );
  return <int>{
    for (final String problem in result.problems)
      int.parse(problem.split(':')[1]),
  };
}

Set<int> _markedLines(String source, String mark) => <int>{
  for (final (int index, String line) in source.split('\n').indexed)
    if (line.trimRight().endsWith('// $mark')) index + 1,
};

void main() {
  setUpAll(() {
    Directory(_depDir).createSync(recursive: true);
    File('$_depDir/dep.dart').writeAsStringSync(
      File(
        'tool/fork_lint/fixtures/dispose_future_prover_dep.dart.fixture',
      ).readAsStringSync(),
    );
  });

  tearDownAll(() {
    final Directory dir = Directory(_depDir);
    if (dir.existsSync()) {
      dir.deleteSync(recursive: true);
    }
    final Directory parent = dir.parent;
    if (parent.existsSync() && parent.listSync().isEmpty) {
      parent.deleteSync();
    }
  });

  test(
    'dispose_future_prover.dart.fixture: skips only provably safe Futures',
    () async {
      final String fixture = File(
        'tool/fork_lint/fixtures/dispose_future_prover.dart.fixture',
      ).readAsStringSync();
      final Set<int> proven = _markedLines(fixture, 'proven');
      final Set<int> reported = _markedLines(fixture, 'reported');
      expect(proven, hasLength(6));
      expect(reported, hasLength(13));

      expect(await _reportedLines(fixture), reported);
    },
  );
}
