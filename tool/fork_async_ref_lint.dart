// Fork: WidgetRef async-gap AST check (tyne-chat/tyne#943, #953, #955). Delegated
// to the unified 4-stage compiler pipeline (`tool/fork_lint.dart` / `engine.dart`).
// Uses resolved `WidgetRef` CFG analysis; returns `Future<List<String>>`.

import 'fork_lint/engine.dart';
import 'fork_lint_reviewed.dart';

/// Lints [source] (pretending its path is [file]) on [lines] (`null` checks
/// every line), optionally skipping entries matched in [reviewed].
// ignore: unreachable_from_main // Fork: test entry point
Future<List<String>> lintAsyncRefSource(
  String file,
  String source,
  Set<int>? lines, {
  ReviewedLintCatalog? reviewed,
  bool resolveWithAnalyzer = true,
}) async {
  final DartPipelineResult result = await lintDartFileWithPipeline(
    file,
    source,
    lines,
    linters: const <String>['async-ref'],
    reviewed: reviewed,
    resolveWithAnalyzer: resolveWithAnalyzer,
  );
  return result.problems;
}

Future<void> main(List<String> args) => runForkLintCli(
  args,
  defaultLinters: const <String>['async-ref'],
  failureFooter: (int count) =>
      '\n$count unguarded WidgetRef read(s) after `await`. '
      'Pre-capture `ref.container` before `await`, guard with `mounted` / '
      '`context.mounted` / `ref.context.mounted`, mark fork lines with '
      '`// async-ref-ignore: <reason>`, or record reviewed upstream entries '
      'in `$kDefaultReviewedLintPath`.',
);
