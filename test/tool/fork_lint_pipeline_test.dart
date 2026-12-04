// Fork: tests for the unified mobile 4-stage compiler-pipeline linter
// (`tool/fork_lint.dart` and `tool/fork_lint/*`, tyne-chat/tyne#953).

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/fork_lint/engine.dart';
import '../../tool/fork_lint/ir.dart';
import '../../tool/fork_lint_reviewed.dart';

// Fork: a reset helper the lint cannot follow, so every keep-alive notifier in
// a source ending with it may rebuild, as these tests assume
// (tyne-chat/tyne#1101).
const String _mayRebuild = '''

void resetAnyProvider(Ref ref, ProviderOrFamily provider) =>
    ref.invalidate(provider);
''';

void main() {
  test(
    'parses once and dispatches string, async-ref, and safety over shared IR',
    () async {
      const String source = '''
class _BrokenState extends ConsumerState<BrokenWidget> {
  Future<void> save() async {
    await Future<void>.delayed(Duration.zero);
    Text('Unsaved changes');
    ref.read(otherProvider);
  }

  @override
  void dispose() {
    ref.read(coordProvider).cleanup();
    super.dispose();
  }
}
''';

      final List<String> parsedFiles = <String>[];
      final DartPipelineResult result = await lintDartFileWithPipeline(
        'lib/broken.dart',
        source,
        null,
        onParse: parsedFiles.add,
      );

      expect(parsedFiles, <String>['lib/broken.dart']);
      expect(result.parseCount, 1);
      expect(result.ir, isNotNull);
      expect(result.problemsByLinter['string'], <String>[
        'lib/broken.dart:4:10: Text(): "Unsaved changes"',
      ]);
      expect(result.problemsByLinter['async-ref'], <String>[
        "lib/broken.dart:5:5: [async-ref] WidgetRef 'ref' used across an async gap without a mounted check (_BrokenState.save)",
      ]);
      expect(result.problemsByLinter['safety'], <String>[
        'lib/broken.dart:10:5: [dispose-ref] `ref` read inside `State.dispose()` (cache the provider/notifier in a field in `initState` instead)',
      ]);
    },
  );

  test(
    'shares ClassIR, ControlFlowIR, and logOnlyPrivateNamedParams in DartFileIR',
    () async {
      const String source = '''
class _PanelState extends ConsumerState<PanelWidget> {
  void _logOnly({required String detail}) {
    debugPrint(detail);
  }

  Future<void> work() async {
    _logOnly(detail: 'Internal trace detail');
    if (!mounted) {
      return;
    }
    await Future<void>.delayed(Duration.zero);
    if (!mounted) {
      return;
    }
    debugPrint(context.toString());
  }
}
''';

      final DartPipelineResult result = await lintDartFileWithPipeline(
        'lib/panel.dart',
        source,
        null,
      );
      final DartFileIR ir = result.ir!;
      expect(ir.classesByNode.length, 1);
      final ClassIR cls = ir.classesByNode.values.single;
      expect(cls.name, '_PanelState');
      expect(cls.isConsumerStateClass, isTrue);
      expect(ir.logOnlyPrivateNamedParams, contains('_logOnly:detail'));
      expect(result.problems, isEmpty);
    },
  );

  test(
    'evaluates multi-linter reviewed catalog stats and stale entries',
    () async {
      final ReviewedLintCatalog catalog =
          ReviewedLintCatalog.fromEntries(<ReviewedLintEntry>[
            const ReviewedLintEntry(
              linter: 'safety',
              rule: 'dispose-ref',
              file: 'lib/sample.dart',
              enclosing: '_SampleState.dispose',
              reason: 'reviewed fixture',
            ),
            const ReviewedLintEntry(
              linter: 'async-ref',
              rule: 'async-ref',
              file: 'lib/sample.dart',
              enclosing: '_SampleState.missing',
              target: 'ref',
              reason: 'deliberately stale fixture',
            ),
          ]);

      const String source = '''
class _SampleState extends ConsumerState<SampleWidget> {
  @override
  void dispose() {
    ref.read(coordProvider).cleanup();
    super.dispose();
  }
}
''';

      await lintDartFileWithPipeline(
        'lib/sample.dart',
        source,
        null,
        reviewed: catalog,
      );

      final ReviewedMultiSummary summary = evaluateReviewedForLinters(
        catalog,
        <String>['safety', 'async-ref'],
      );
      expect(summary.totalSuppressed, 1);
      expect(summary.byLinter['safety']?.suppressed, 1);
      expect(summary.byLinter['safety']?.staleEntries, isEmpty);
      expect(summary.allStaleEntries, hasLength(1));
      expect(summary.allStaleEntries.first.linter, 'async-ref');
      expect(reviewedCatalogExists(), isTrue);
    },
  );

  test('produces violations and staleReviewed in one --audit-json pass', () {
    final Directory tempDir = Directory.systemTemp.createTempSync(
      'fork-lint-mobile-audit-',
    );
    try {
      final File catalogFile = File('${tempDir.path}/reviewed.json')
        ..writeAsStringSync(
          jsonEncode(<String, Object?>{
            'version': 1,
            'entries': <Map<String, Object?>>[
              <String, Object?>{
                'linter': 'async-ref',
                'rule': 'async-ref',
                'file': 'lib/nonexistent.dart',
                'enclosing': 'Missing.fn',
                'target': 'ref',
                'reason': 'stale fixture for audit-json test',
              },
            ],
          }),
        );

      final ProcessResult res = Process.runSync('dart', <String>[
        'tool/fork_lint.dart',
        '--upstream',
        'HEAD',
        '--linter',
        'safety,async-ref',
        '--reviewed',
        catalogFile.path,
        '--audit-json',
        'lib/features/settings/providers/preferences/time_format_providers.dart',
      ]);
      expect(res.exitCode, 0, reason: '${res.stderr}');
      final Map<String, Object?> decoded =
          jsonDecode(res.stdout as String) as Map<String, Object?>;
      final Map<String, Object?> linters =
          decoded['linters']! as Map<String, Object?>;
      final Map<String, Object?> safety =
          linters['safety']! as Map<String, Object?>;
      final Map<String, Object?> asyncRef =
          linters['async-ref']! as Map<String, Object?>;
      expect(safety['violations']! as List<Object?>, isNotEmpty);
      expect(asyncRef['violations']! as List<Object?>, isEmpty);
      final List<Object?> stale = asyncRef['staleReviewed']! as List<Object?>;
      expect(stale, hasLength(1));
      expect(stale.first! as String, contains('Stale reviewed entry:'));
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  test(
    'mergeBaseSource subtraction catches new regressions anchored on untouched lines while dropping shifted pre-existing findings',
    () async {
      const String baseSource =
          r'''
@Riverpod(keepAlive: true)
class MySyncNotifier extends _$MySyncNotifier {
  bool _preexisting = false;
  bool _regressed = false;

  @override
  int build() {
    _regressed = false;
    return 0;
  }
}
''' +
          _mayRebuild;
      const String headSource =
          r'''
// Fork comment shifting lines downward.

@Riverpod(keepAlive: true)
class MySyncNotifier extends _$MySyncNotifier {
  bool _preexisting = false;
  bool _regressed = false;

  @override
  int build() {
    // Removed reset here on fork line 10.
    return 0;
  }
}
''' +
          _mayRebuild;

      final DartPipelineResult result = await lintDartFileWithPipeline(
        'lib/sync_notifier.dart',
        headSource,
        const <int>{1, 10},
        linters: const <String>['safety'],
        forkLines: const <int>{1, 10},
        mergeBaseSource: baseSource,
      );
      expect(result.problems, <String>[
        'lib/sync_notifier.dart:6:8: [keepalive-reset] mutable field `_regressed` on `@Riverpod(keepAlive: true)` notifier `MySyncNotifier` is not reset in `build()`',
      ]);
    },
  );

  test(
    'detects ReviewedLintCatalog count mismatches and never suppresses forkLines',
    () async {
      final ReviewedLintCatalog catalog =
          ReviewedLintCatalog.fromEntries(<ReviewedLintEntry>[
            const ReviewedLintEntry(
              linter: 'string',
              file: 'lib/count_test.dart',
              target: 'Text()',
              count: 2,
              reason: 'expected 2 matches',
            ),
          ]);

      const String source = '''
void fn() {
  Text('Fork line');
  Text('Upstream line');
}
''';

      // Fork line 2 must NOT be suppressed, while line 3 matches only once
      // (below count=2 -> stale count mismatch).
      final DartPipelineResult res = await lintDartFileWithPipeline(
        'lib/count_test.dart',
        source,
        null,
        linters: const <String>['string'],
        forkLines: const <int>{2},
        reviewed: catalog,
      );
      expect(res.problems, <String>[
        'lib/count_test.dart:2:8: Text(): "Fork line"',
      ]);
      final List<String> stale = catalog.staleDescriptions('string');
      expect(stale, hasLength(1));
      expect(stale.first, contains('expected count=2, matched=1'));
    },
  );

  test(
    'mergeBaseSource subtraction ignores catalog and preserves new or rewritten fork-line findings',
    () async {
      const String baseSource = '''
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<int> p = Provider<int>((Ref r) => 0);

Future<void> fn(WidgetRef ref) async {
  await Future<void>.delayed(Duration.zero);
  ref.read(p);
}
''';
      final ReviewedLintCatalog catalog =
          ReviewedLintCatalog.fromEntries(<ReviewedLintEntry>[
            const ReviewedLintEntry(
              linter: 'async-ref',
              rule: 'async-ref',
              file: 'lib/reviewed_diff.dart',
              enclosing: 'fn',
              target: 'ref',
              count: 1,
              reason: 'pre-existing reviewed upstream read',
            ),
          ]);

      // Keeps new fork-line finding alongside pre-existing reviewed upstream copy.
      const String addedLineHead = '''
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<int> p = Provider<int>((Ref r) => 0);

Future<void> fn(WidgetRef ref) async {
  await Future<void>.delayed(Duration.zero);
  ref.read(p);
  ref.read(p);
}
''';
      final DartPipelineResult addedRes = await lintDartFileWithPipeline(
        'lib/reviewed_diff.dart',
        addedLineHead,
        const <int>{8},
        linters: const <String>['async-ref'],
        forkLines: const <int>{8},
        mergeBaseSource: baseSource,
        reviewed: catalog,
      );
      expect(addedRes.problems, <String>[
        "lib/reviewed_diff.dart:8:3: [async-ref] WidgetRef 'ref' used across an async gap without a mounted check (fn)",
      ]);

      // Rewriting an existing violating upstream line still reports the fork edit.
      const String rewrittenHead = '''
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<int> p = Provider<int>((Ref r) => 0);

Future<void> fn(WidgetRef ref) async {
  await Future<void>.delayed(Duration.zero);
  ref.watch(p);
}
''';
      final DartPipelineResult rewrittenRes = await lintDartFileWithPipeline(
        'lib/reviewed_diff.dart',
        rewrittenHead,
        const <int>{7},
        linters: const <String>['async-ref'],
        forkLines: const <int>{7},
        mergeBaseSource: baseSource,
        reviewed: ReviewedLintCatalog.fromEntries(catalog.entries),
      );
      expect(rewrittenRes.problems, <String>[
        "lib/reviewed_diff.dart:7:3: [async-ref] WidgetRef 'ref' used across an async gap without a mounted check (fn)",
      ]);
    },
  );

  test(
    'discovery canonicalizes path spellings, handles spaced paths and untracked files, and fails closed on missing upstream in diff mode',
    () {
      final Directory tempDir = Directory.systemTemp.createTempSync(
        'fork-lint-git-discovery-',
      );
      final String pkgCfg = File(
        '.dart_tool/package_config.json',
      ).absolute.path;
      final String toolScript = File('tool/fork_lint.dart').absolute.path;

      ProcessResult gitInTemp(List<String> args) {
        final ProcessResult res = Process.runSync(
          'git',
          args,
          workingDirectory: tempDir.path,
        );
        expect(
          res.exitCode,
          0,
          reason: 'git ${args.join(' ')} failed: ${res.stderr}',
        );
        return res;
      }

      ProcessResult runCli(List<String> args) => Process.runSync(
        'dart',
        <String>['--packages=$pkgCfg', toolScript, ...args],
        workingDirectory: tempDir.path,
      );

      try {
        gitInTemp(const <String>['init']);
        gitInTemp(const <String>['config', 'user.email', 'lint@example.test']);
        gitInTemp(const <String>['config', 'user.name', 'Lint Test']);
        File('${tempDir.path}/pubspec.yaml').writeAsStringSync('name: tmp\n');
        Directory('${tempDir.path}/lib').createSync();
        File('${tempDir.path}/lib/app.dart').writeAsStringSync('''
void baseFn() {
  Text('Upstream base text');
}
''');
        File('${tempDir.path}/lib/spaced file.dart').writeAsStringSync('''
void spacedBase() {}
''');
        gitInTemp(const <String>['add', '.']);
        gitInTemp(const <String>['commit', '-m', 'upstream base']);
        gitInTemp(const <String>['branch', 'upstream']);

        // Fork edits + untracked file.
        File('${tempDir.path}/lib/app.dart').writeAsStringSync('''
void baseFn() {
  Text('Upstream base text');
}
void forkFn() {
  Text('Fork edited text');
}
''');
        File('${tempDir.path}/lib/spaced file.dart').writeAsStringSync('''
void spacedBase() {}
void spacedFork() {
  Text('Spaced file text');
}
''');
        File('${tempDir.path}/lib/untracked_new.dart').writeAsStringSync('''
void fresh() {
  Text('Untracked new text');
}
''');

        // All 3 spellings (repo-relative, ./, absolute) run diff checks on lib/app.dart.
        for (final String spelling in <String>[
          'lib/app.dart',
          './lib/app.dart',
          '${tempDir.path}/lib/app.dart',
        ]) {
          final ProcessResult res = runCli(<String>[
            '--upstream',
            'upstream',
            '--linter',
            'string',
            spelling,
          ]);
          expect(res.exitCode, 1, reason: 'spelling=$spelling');
          expect(
            res.stdout as String,
            contains('lib/app.dart:5:8: Text(): "Fork edited text"'),
          );
          expect(res.stdout as String, isNot(contains('Upstream base text')));
        }

        // Modified path with spaces preserves diff provenance.
        final ProcessResult diffAll = runCli(const <String>[
          '--upstream',
          'upstream',
          '--linter',
          'string',
        ]);
        expect(diffAll.exitCode, 1);
        expect(
          diffAll.stdout as String,
          contains('lib/spaced file.dart:3:8: Text(): "Spaced file text"'),
        );
        expect(
          diffAll.stdout as String,
          contains('lib/untracked_new.dart:2:8: Text(): "Untracked new text"'),
        );

        // `--all` includes untracked files and refuses reviewed suppression when upstream is missing.
        final File reviewedFile = File('${tempDir.path}/reviewed.json')
          ..writeAsStringSync(
            jsonEncode(<String, Object?>{
              'version': 1,
              'entries': <Map<String, Object?>>[
                <String, Object?>{
                  'linter': 'string',
                  'file': 'lib/app.dart',
                  'target': 'Text()',
                  'reason': 'upstream text fixture',
                },
              ],
            }),
          );
        final ProcessResult allValidUpstream = runCli(<String>[
          '--all',
          '--upstream',
          'upstream',
          '--linter',
          'string',
          '--reviewed',
          reviewedFile.path,
        ]);
        expect(allValidUpstream.exitCode, 1);
        expect(
          allValidUpstream.stdout as String,
          isNot(contains('Upstream base text')),
        );
        expect(
          allValidUpstream.stdout as String,
          contains('lib/untracked_new.dart:2:8: Text(): "Untracked new text"'),
        );

        // Missing upstream fails closed (exit 2) in diff mode.
        final ProcessResult missingDiff = runCli(const <String>[
          '--upstream',
          'missing-upstream-ref',
          '--linter',
          'string',
        ]);
        expect(missingDiff.exitCode, 2);
        expect(missingDiff.stderr as String, contains('missing-upstream-ref'));

        // Missing upstream with `--all --check-reviewed` or `--audit-json` exits 2 instead of reporting false stale entries (F-110).
        for (final List<String> flag in const <List<String>>[
          <String>['--check-reviewed'],
          <String>['--audit-json'],
        ]) {
          final ProcessResult missingChecked = runCli(<String>[
            '--all',
            ...flag,
            '--upstream',
            'missing-upstream-ref',
            '--linter',
            'string',
            '--reviewed',
            reviewedFile.path,
          ]);
          expect(missingChecked.exitCode, 2, reason: 'flags=$flag');
          expect(
            missingChecked.stderr as String,
            contains(
              'Cannot verify reviewed lint catalog without resolving upstream ref',
            ),
            reason: 'flags=$flag',
          );
          expect(
            missingChecked.stderr as String,
            isNot(contains('stale or count-mismatched')),
            reason: 'flags=$flag',
          );
        }

        // Missing upstream in `--all` (without --check-reviewed/--audit-json) warns and keeps upstream findings unsuppressed.
        final ProcessResult missingAll = runCli(<String>[
          '--all',
          '--upstream',
          'missing-upstream-ref',
          '--linter',
          'string',
          '--reviewed',
          reviewedFile.path,
        ]);
        expect(missingAll.exitCode, 1);
        expect(missingAll.stderr as String, contains('provenance is unknown'));
        expect(
          missingAll.stdout as String,
          contains('lib/app.dart:2:8: Text(): "Upstream base text"'),
        );
      } finally {
        tempDir.deleteSync(recursive: true);
      }
    },
  );

  test(
    'applies reviewed catalog after merge-base subtraction without excusing fork lines (F-099)',
    () async {
      const String baseSrc = '''
class UpstreamOld {
  void render() {
    Text('Shifted upstream text');
  }
}
''';
      const String headSrc = '''
class UpstreamRenamed {
  void render() {
    Text('Shifted upstream text');
    Text('Fork edited text');
  }
}
''';
      final ReviewedLintCatalog reviewed = ReviewedLintCatalog.fromJsonString(
        jsonEncode(<String, Object?>{
          'version': 1,
          'entries': <Map<String, Object?>>[
            <String, Object?>{
              'linter': 'string',
              'file': 'lib/post_sub.dart',
              'enclosing': 'UpstreamRenamed.render',
              'target': 'Text()',
              'reason': 'upstream text under renamed enclosing class',
            },
          ],
        }),
      );

      final DartPipelineResult result = await lintDartFileWithPipeline(
        'lib/post_sub.dart',
        headSrc,
        const <int>{1, 4},
        forkLines: const <int>{1, 4},
        linters: const <String>{'string'},
        mergeBaseSource: baseSrc,
        reviewed: reviewed,
        resolveWithAnalyzer: false,
      );

      expect(result.problems, <String>[
        'lib/post_sub.dart:4:10: Text(): "Fork edited text"',
      ]);
      expect(reviewed.suppressedCount('string'), 1);
      expect(reviewed.unmatchedEntries('string'), isEmpty);
    },
  );

  test(
    'location-mapped subtraction catches new unedited-line findings and blocks reviewed budget reuse (F-006, F-127)',
    () async {
      const String baseSrc = '''
class UpstreamDemo {
  void a() {
    Text('Existing text');
  }

  void b() {}
}
''';
      const String headSrc = '''
class UpstreamDemo {
  // fork header shift
  void a() {
    Text('Existing text');
  }

  void b() {
    Text('Existing text');
  }
}
''';
      final ReviewedLintCatalog reviewed = ReviewedLintCatalog.fromJsonString(
        jsonEncode(<String, Object?>{
          'version': 1,
          'entries': <Map<String, Object?>>[
            <String, Object?>{
              'linter': 'string',
              'file': 'lib/loc_map.dart',
              'enclosing': 'UpstreamDemo',
              'target': 'Text()',
              'count': 2,
              'reason': 'only base line 3 existed in upstream base',
            },
          ],
        }),
      );

      final DartPipelineResult res = await lintDartFileWithPipeline(
        'lib/loc_map.dart',
        headSrc,
        const <int>{2, 8},
        forkLines: const <int>{2},
        linters: const <String>{'string'},
        mergeBaseSource: baseSrc,
        reviewed: reviewed,
        resolveWithAnalyzer: false,
      );

      // Head line 4 shifted from base line 3 (subtracted), while line 8 had 0
      // baseline findings so it must NOT be subtracted or suppressed by reviewed.
      expect(res.problems, <String>[
        'lib/loc_map.dart:8:10: Text(): "Existing text"',
      ]);
    },
  );

  test('normalizes Windows drive and UNC repository prefixes (F-010)', () {
    expect(
      canonicalizeRepoPathForTest(
        r'C:\Users\dev\tyne-mobile\lib\a.dart',
        const <String>[r'C:\Users\dev\tyne-mobile'],
      ),
      'lib/a.dart',
    );
    expect(
      canonicalizeRepoPathForTest(
        'c:/Users/dev/tyne-mobile/lib/a.dart',
        const <String>[r'C:\Users\dev\tyne-mobile\'],
      ),
      'lib/a.dart',
    );
    expect(
      canonicalizeRepoPathForTest(
        r'\\server\share\tyne-mobile\lib\sub\b.dart',
        const <String>[r'\\server\share\tyne-mobile'],
      ),
      'lib/sub/b.dart',
    );
  });

  test(
    'git diff fork discovery ignores diff.noprefix and diff.mnemonicPrefix config (F-082)',
    () {
      final String discoverySource = File(
        'tool/fork_lint/discovery.dart',
      ).readAsStringSync();
      expect(discoverySource, contains("'diff.mnemonicPrefix=false'"));
      expect(discoverySource, contains("'diff.noprefix=false'"));
      expect(discoverySource, contains("'--no-ext-diff'"));
      expect(discoverySource, contains("'--src-prefix=a/'"));
      expect(discoverySource, contains("'--dst-prefix=b/'"));
    },
  );

  test(
    'never lets reviewed post-subtraction borrow another column/symbol baseline budget on an unchanged line (F-127)',
    () async {
      const String baseSrc =
          r'''
@Riverpod(keepAlive: true)
class MultiFieldNotifier extends _$MultiFieldNotifier {
  int _existingA = 0, _regressedB = 0;

  @override
  int build() {
    _regressedB = 0;
    return 0;
  }
}
''' +
          _mayRebuild;
      const String headSrc =
          r'''
@Riverpod(keepAlive: true)
class MultiFieldNotifier extends _$MultiFieldNotifier {
  int _existingA = 0, _regressedB = 0;

  @override
  int build() {
    _existingA = 0;
    return 0;
  }
}
''' +
          _mayRebuild;
      final ReviewedLintCatalog reviewed = ReviewedLintCatalog.fromJsonString(
        jsonEncode(<String, Object?>{
          'version': 1,
          'entries': <Map<String, Object?>>[
            <String, Object?>{
              'linter': 'safety',
              'rule': 'keepalive-reset',
              'file': 'lib/multi_site.dart',
              'enclosing': 'MultiFieldNotifier',
              'count': 2,
              'reason': 'base finding was only _existingA at col 7',
            },
          ],
        }),
      );

      final DartPipelineResult res = await lintDartFileWithPipeline(
        'lib/multi_site.dart',
        headSrc,
        const <int>{7},
        forkLines: const <int>{7},
        linters: const <String>{'safety'},
        mergeBaseSource: baseSrc,
        reviewed: reviewed,
        resolveWithAnalyzer: false,
      );

      expect(res.problems, <String>[
        'lib/multi_site.dart:3:23: [keepalive-reset] mutable field `_regressedB` on `@Riverpod(keepAlive: true)` notifier `MultiFieldNotifier` is not reset in `build()`',
      ]);
    },
  );

  test(
    'readGitFilesAtRef supports cat-file -Z and --batch fallback without POSIX worktree files, and CLI exits 2 cleanly (F-142, F-166, F-167, F-172)',
    () async {
      final Directory tempDir = Directory.systemTemp.createTempSync(
        'fork-lint-batch-z-',
      );
      final Directory prevCwd = Directory.current;
      try {
        ProcessResult git(
          List<String> args, {
          Map<String, String>? env,
          String? stdinText,
        }) {
          final ProcessResult res = Process.runSync(
            'git',
            args,
            workingDirectory: tempDir.path,
            environment: env,
            stderrEncoding: utf8,
            stdoutEncoding: utf8,
          );
          if (stdinText != null) {
            throw StateError('Use Process.start when providing stdin');
          }
          if (res.exitCode != 0) {
            throw StateError('git ${args.join(' ')} failed: ${res.stderr}');
          }
          return res;
        }

        Future<String> gitPipe(
          List<String> args,
          String stdinText, {
          Map<String, String>? env,
        }) async {
          final Process proc = await Process.start(
            'git',
            args,
            workingDirectory: tempDir.path,
            environment: env,
          );
          proc.stdin.add(utf8.encode(stdinText));
          await proc.stdin.close();
          final String out = await utf8.decodeStream(proc.stdout);
          final String err = await utf8.decodeStream(proc.stderr);
          if (await proc.exitCode != 0) {
            throw StateError('git ${args.join(' ')} failed: $err');
          }
          return out.trim();
        }

        git(<String>['init']);
        git(<String>['config', 'user.email', 'test@tyne.test']);
        git(<String>['config', 'user.name', 'Test']);

        const String baseDemoSrc =
            r'''
@Riverpod(keepAlive: true)
class DemoNotifier extends _$DemoNotifier {
  int _existing = 0, _regressed = 0;

  @override
  int build() {
    _regressed = 0;
    return 0;
  }
}
''' +
            _mayRebuild;
        File('${tempDir.path}/lib/demo.dart')
          ..parent.createSync(recursive: true)
          ..writeAsStringSync(baseDemoSrc);
        git(<String>['add', '--', 'lib/demo.dart']);
        git(<String>['commit', '-m', 'base']);
        git(<String>['branch', '-M', 'upstream_base']);
        git(<String>['checkout', '-b', 'fork_head']);

        File('${tempDir.path}/lib/demo.dart').writeAsStringSync(
          r'''
@Riverpod(keepAlive: true)
class DemoNotifier extends _$DemoNotifier {
  int _existing = 0, _regressed = 0;

  @override
  int build() {
    _existing = 0;
    return 0;
  }
}
''' +
              _mayRebuild,
        );
        git(<String>['add', 'lib/demo.dart']);
        git(<String>['commit', '-m', 'fork']);

        // Build a synthetic Git tree containing a newline path in object storage
        // only so no POSIX-only filename is materialized in the working tree (F-166).
        const String nlPath = 'lib/line\nbreak.dart';
        final String nlBlob = await gitPipe(<String>[
          'hash-object',
          '-w',
          '--stdin',
        ], 'final int baseVal = 1;\n');
        final String demoBlob = await gitPipe(<String>[
          'hash-object',
          '-w',
          '--stdin',
        ], baseDemoSrc);
        final Map<String, String> nlEnv = <String, String>{
          ...Platform.environment,
          'GIT_INDEX_FILE': '${tempDir.path}/nl.idx',
        };
        await gitPipe(
          <String>['update-index', '-z', '--index-info'],
          '100644 blob $nlBlob\t$nlPath\x00100644 blob $demoBlob\tlib/demo.dart\x00',
          env: nlEnv,
        );
        final String nlTree = git(<String>[
          'write-tree',
        ], env: nlEnv).stdout.toString().trim();
        final String nlCommit = git(<String>[
          'commit-tree',
          nlTree,
          '-m',
          'nl tree',
        ]).stdout.toString().trim();
        git(<String>['update-ref', 'refs/heads/nl_ref', nlCommit]);

        Directory.current = tempDir;
        final bool hostSupportsBatchZ =
            Process.runSync('git', const <String>[
              'cat-file',
              '--batch',
              '-Z',
            ], workingDirectory: tempDir.path).exitCode ==
            0;
        for (final bool? preferBatchZ in <bool?>[
          null,
          false,
          if (hostSupportsBatchZ) true,
        ]) {
          final Map<String, String?> blobs = await readGitFilesAtRef(
            'nl_ref',
            <String>[nlPath, 'lib/demo.dart', 'lib/does_not_exist.dart'],
            preferBatchZ: preferBatchZ,
          );
          expect(blobs[nlPath], 'final int baseVal = 1;\n');
          expect(blobs['lib/demo.dart'], baseDemoSrc);
          expect(blobs['lib/does_not_exist.dart'], isNull);
          expect(
            (await readGitFilesAtRef('refs/heads/nonexistent-955', <String>[
              nlPath,
            ], preferBatchZ: preferBatchZ))[nlPath],
            isNull,
          );
        }
        Directory.current = prevCwd;

        final String pathSep = Platform.isWindows ? ';' : ':';
        String resolveDartExecutable() {
          final String exeName = Platform.isWindows ? 'dart.exe' : 'dart';
          final String resolved = Platform.resolvedExecutable;
          final String base = resolved
              .split(RegExp(r'[\\/]'))
              .last
              .toLowerCase();
          if (base == 'dart' || base == 'dart.exe') {
            return resolved;
          }
          Directory dir = File(resolved).parent;
          for (int i = 0; i < 5; i++) {
            final File candidate = File('${dir.path}/dart-sdk/bin/$exeName');
            if (candidate.existsSync()) {
              return candidate.path;
            }
            final Directory parent = dir.parent;
            if (parent.path == dir.path) {
              break;
            }
            dir = parent;
          }
          for (final String entry in (Platform.environment['PATH'] ?? '').split(
            pathSep,
          )) {
            if (entry.isEmpty) {
              continue;
            }
            final File candidate = File('$entry/$exeName');
            if (candidate.existsSync()) {
              return candidate.path;
            }
          }
          return exeName;
        }

        final String dartExe = resolveDartExecutable();

        // CLI fails closed (exit 2) when baseline ref cannot be resolved.
        final ProcessResult badRef = Process.runSync(dartExe, <String>[
          'run',
          'tool/fork_lint.dart',
          '--upstream',
          'refs/heads/nonexistent-upstream-f142',
        ]);
        expect(badRef.exitCode, 2);

        // Portable Dart process shim (F-166) exercising both missing-blob fail-closed
        // exit 2 and automatic fallback from unsupported `cat-file --batch -Z` (F-167/F-172).
        String resolveRealGitExecutable() {
          if (Platform.isWindows) {
            final ProcessResult whereRes = Process.runSync(
              'where.exe',
              const <String>['git'],
            );
            if (whereRes.exitCode == 0) {
              for (final String line in '${whereRes.stdout}'.split(
                RegExp(r'\r?\n'),
              )) {
                final String trimmed = line.trim();
                if (trimmed.isNotEmpty) {
                  return trimmed;
                }
              }
            }
          } else {
            final ProcessResult cmdRes = Process.runSync('sh', const <String>[
              '-c',
              'command -v git',
            ]);
            if (cmdRes.exitCode == 0) {
              final String trimmed = '${cmdRes.stdout}'.trim();
              if (trimmed.isNotEmpty) {
                return trimmed;
              }
            }
          }
          return 'git';
        }

        final String realGitExe = resolveRealGitExecutable();
        final Directory shimBin = Directory('${tempDir.path}/bin')
          ..createSync();
        final File fakeGitScript = File('${shimBin.path}/fake_git.dart')
          ..writeAsStringSync('''
import 'dart:convert';
import 'dart:io';

Future<void> main(List<String> args) async {
  const String defaultRealGit = ${jsonEncode(realGitExe)};
  final String realGit = Platform.environment['REAL_GIT_EXE'] ?? defaultRealGit;
  final String mode = Platform.environment['FAKE_GIT_MODE'] ?? '';
  final String shimDir = Platform.environment['FAKE_GIT_SHIM_DIR'] ?? '';
  final String pathSep = Platform.isWindows ? ';' : ':';
  final String cleanPath = (Platform.environment['PATH'] ?? '')
      .split(pathSep)
      .where((String p) => p.isNotEmpty && p != shimDir)
      .join(pathSep);
  final Map<String, String> forwardEnv = <String, String>{
    ...Platform.environment,
    'PATH': cleanPath,
  };

  if (args.isNotEmpty && args.first == 'cat-file') {
    if (mode == 'missing') {
      final List<int> inputBytes = await stdin.fold<List<int>>(
        <int>[],
        (List<int> a, List<int> b) => a..addAll(b),
      );
      final List<String> specs = utf8
          .decode(inputBytes)
          .split('\\x00')
          .where((String s) => s.isNotEmpty)
          .toList();
      for (final String spec in specs) {
        stdout.add(utf8.encode('\$spec missing\\x00'));
      }
      await stdout.flush();
      exit(0);
    }
    if (mode == 'unsupported_batch_z' && args.contains('-Z')) {
      stderr.writeln("error: unknown switch `Z'");
      await stderr.flush();
      exit(129);
    }
  }

  final List<int> inBytes = await stdin.fold<List<int>>(
    <int>[],
    (List<int> a, List<int> b) => a..addAll(b),
  );
  final Process proc = await Process.start(
    realGit,
    args,
    environment: forwardEnv,
  );
  proc.stdin.done.ignore();
  if (inBytes.isNotEmpty) {
    proc.stdin.add(inBytes);
  }
  await proc.stdin.close().catchError((Object _) {});
  await Future.wait<void>(<Future<void>>[
    stdout.addStream(proc.stdout),
    stderr.addStream(proc.stderr),
  ]);
  await stdout.flush();
  await stderr.flush();
  exit(await proc.exitCode);
}
''');
        if (Platform.isWindows) {
          final ProcessResult compileRes = Process.runSync(dartExe, <String>[
            'compile',
            'exe',
            fakeGitScript.path,
            '-o',
            '${shimBin.path}/git.exe',
          ]);
          expect(compileRes.exitCode, 0, reason: '${compileRes.stderr}');
        } else {
          final File gitWrapper = File('${shimBin.path}/git')
            ..writeAsStringSync(
              '#!/bin/sh\nexec "$dartExe" "${fakeGitScript.path}" "\$@"\n',
            );
          Process.runSync('chmod', <String>['+x', gitWrapper.path]);
        }

        final String entryScript = File(
          '${prevCwd.path}/tool/fork_lint.dart',
        ).absolute.path;
        final String pkgConfig = File(
          '${prevCwd.path}/.dart_tool/package_config.json',
        ).absolute.path;
        final String shimmedPath =
            '${shimBin.path}$pathSep${Platform.environment['PATH'] ?? ''}';

        final ProcessResult missingBlob = Process.runSync(
          dartExe,
          <String>[
            '--packages=$pkgConfig',
            entryScript,
            '--upstream',
            'upstream_base',
          ],
          workingDirectory: tempDir.path,
          environment: <String, String>{
            ...Platform.environment,
            'PATH': shimmedPath,
            'FAKE_GIT_SHIM_DIR': shimBin.path,
            'FAKE_GIT_MODE': 'missing',
          },
        );
        expect(missingBlob.exitCode, 2);
        expect(
          '${missingBlob.stderr}',
          contains('Unable to read baseline blob'),
        );

        final ProcessResult legacyFallback = Process.runSync(
          dartExe,
          <String>[
            '--packages=$pkgConfig',
            entryScript,
            '--upstream',
            'upstream_base',
          ],
          workingDirectory: tempDir.path,
          environment: <String, String>{
            ...Platform.environment,
            'PATH': shimmedPath,
            'FAKE_GIT_SHIM_DIR': shimBin.path,
            'FAKE_GIT_MODE': 'unsupported_batch_z',
          },
        );
        expect(legacyFallback.exitCode, 1);
        expect(
          '${legacyFallback.stdout}',
          contains('mutable field `_regressed`'),
        );
        expect(
          '${legacyFallback.stdout}',
          isNot(contains('mutable field `_existing`')),
        );
      } finally {
        Directory.current = prevCwd;
        if (tempDir.existsSync()) {
          tempDir.deleteSync(recursive: true);
        }
      }
    },
  );

  test(
    'primary baseline subtraction keys by column on an unchanged mapped line (F-162, F-181)',
    () async {
      const String baseSrc = '''
class _ColSwapState extends State<Demo> {
  void run() {
    Future<void>.delayed(Duration.zero, () {
      if (mounted) {
        setState(() {}); } else { setState(() {});
      }
    });
  }
}
''';
      const String headSrc = '''
class _ColSwapState extends State<Demo> {
  void run() {
    Future<void>.delayed(Duration.zero, () {
      if (!mounted) {
        setState(() {}); } else { setState(() {});
      }
    });
  }
}
''';
      final DartPipelineResult res = await lintDartFileWithPipeline(
        'lib/col_swap.dart',
        headSrc,
        const <int>{4},
        forkLines: const <int>{4},
        linters: const <String>{'safety'},
        safetyRules: const <String>{'unmounted-listener'},
        mergeBaseSource: baseSrc,
        resolveWithAnalyzer: false,
      );

      expect(res.problems, <String>[
        'lib/col_swap.dart:5:9: [unmounted-listener] `setState` in `Future.delayed` callback without `mounted` check',
      ]);
    },
  );
}
