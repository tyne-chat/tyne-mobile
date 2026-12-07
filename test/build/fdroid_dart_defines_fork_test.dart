import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// One Flutter version for Tyne's builds (tyne-chat/tyne#1164):
// tool/fork_flutter_version.sh gives upstream's pin
// (tool/fdroid/flutter_version.txt) or the fork's override
// (tool/fork_flutter_version.txt) when that is newer, and the fork's release
// workflows read it at run time instead of pinning a version of their own.
// Upstream's fdroid_dart_defines_test.dart checks the literal pins; this checks
// the rest.
void main() {
  final Directory root = _findProjectRoot(Directory.current);
  final String script = '${root.path}/tool/fork_flutter_version.sh';

  test("the fork's release workflows take Flutter's version from the script", () {
    final List<File> workflows = Directory('${root.path}/.github/workflows')
        .listSync()
        .whereType<File>()
        .where((File f) {
          final String name = f.uri.pathSegments.last;
          return name.startsWith('fork-') && name.endsWith('.yml');
        })
        .toList();
    int setups = 0;
    for (final File workflow in workflows) {
      final String text = workflow.readAsStringSync();
      final String name = workflow.uri.pathSegments.last;
      final int uses = RegExp(
        r'uses:\s*\S+/flutter-action@',
      ).allMatches(text).length;
      setups += uses;
      expect(
        RegExp(
          r'flutter-version: \$\{\{ steps\.flutter-version\.outputs\.version \}\}',
        ).allMatches(text).length,
        uses,
        reason: "$name: every Flutter setup takes the script's version",
      );
      expect(
        RegExp(r'id: flutter-version\b').allMatches(text).length,
        uses,
        reason: '$name: one step asks the script for each Flutter setup',
      );
      expect(
        RegExp(r'flutter-version:\s*[0-9]').hasMatch(text),
        isFalse,
        reason: '$name: no version pinned by hand',
      );
      if (uses > 0) {
        expect(text, contains('bash tool/fork_flutter_version.sh'));
      }
    }
    expect(setups, greaterThan(0), reason: 'the check found no Flutter setup');
  });

  group('tool/fork_flutter_version.sh', () {
    late Directory repo;

    setUp(() {
      repo = Directory.systemTemp.createTempSync('fork_flutter_version');
      Directory('${repo.path}/tool/fdroid').createSync(recursive: true);
    });

    tearDown(() => repo.deleteSync(recursive: true));

    Future<ProcessResult> run(String upstream, [String? override]) {
      File(
        '${repo.path}/tool/fdroid/flutter_version.txt',
      ).writeAsStringSync('$upstream\n');
      if (override != null) {
        File(
          '${repo.path}/tool/fork_flutter_version.txt',
        ).writeAsStringSync(override);
      }
      return Process.run('bash', <String>[script, '--repo', repo.path]);
    }

    test("gives upstream's pin when the fork has no override", () async {
      final ProcessResult result = await run('3.50.2');
      expect(result.exitCode, 0, reason: '${result.stderr}');
      expect((result.stdout as String).trim(), '3.50.2');
    });

    test('gives an override that is ahead of upstream', () async {
      final ProcessResult result = await run(
        '3.50.2',
        '# A security fix (tyne-chat/tyne#0).\n3.50.3\n',
      );
      expect(result.exitCode, 0, reason: '${result.stderr}');
      expect((result.stdout as String).trim(), '3.50.3');
    });

    test('compares versions by number, not as text', () async {
      expect(
        ((await run('3.9.0', '3.10.0')).stdout as String).trim(),
        '3.10.0',
      );
      expect(
        ((await run('3.10.0', '3.9.9')).stdout as String).trim(),
        '3.10.0',
      );
    });

    test(
      'gives upstream once it has caught up, and says to delete the override',
      () async {
        final ProcessResult result = await run('3.51.0', '3.50.3');
        expect(result.exitCode, 0, reason: '${result.stderr}');
        expect((result.stdout as String).trim(), '3.51.0');
        expect(result.stderr as String, contains('delete that file'));
      },
    );

    test('refuses a version that is not N.N.N', () async {
      final ProcessResult override = await run('3.50.2', '3.50');
      expect(override.exitCode, isNot(0));
      expect(override.stdout as String, isEmpty);
      final ProcessResult upstream = await run('stable');
      expect(upstream.exitCode, isNot(0));
    });
  });
}

Directory _findProjectRoot(Directory start) {
  Directory? current = start;
  while (current != null) {
    if (File('${current.path}/pubspec.yaml').existsSync()) {
      return current;
    }
    current = current.parent;
  }
  throw StateError('Could not find project root (pubspec.yaml)');
}
