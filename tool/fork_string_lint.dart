// Fork: Hardcoded user-facing string check (tyne-chat/tyne#184, #953, #955).
// Delegated to the unified 4-stage compiler pipeline (`tool/fork_lint.dart` /
// `engine.dart`).

import 'fork_lint/engine.dart';
import 'fork_lint_reviewed.dart';

/// Lints [source] (pretending its path is [file]) on [lines] (`null` checks
/// every line), optionally skipping entries matched in [reviewed].
// ignore: unreachable_from_main // Fork: test entry point
List<String> lintSource(
  String file,
  String source,
  Set<int>? lines, {
  ReviewedLintCatalog? reviewed,
}) => lintDartFileSync(
  file,
  source,
  lines,
  linters: const <String>['string'],
  reviewed: reviewed,
).problems;

Future<void> main(List<String> args) => runForkLintCli(
  args,
  defaultLinters: const <String>['string'],
  failureFooter: (int count) =>
      '\n$count hard-coded user-facing string(s). Move each into l10n_fork '
      '(see l10n_fork/README.md), mark fork lines with `// i18n-ignore: '
      '<reason>`, or record reviewed upstream entries in '
      '`$kDefaultReviewedLintPath`.',
);
