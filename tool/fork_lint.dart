// Fork: Unified 4-stage compiler-pipeline custom AST linter for Tyne's Dart code.
// Usage:
//   dart run tool/fork_lint.dart [--upstream <git ref>] [--all] [--linter <l1,l2>] [--rule <r1,r2>] [--include-reviewed] [--check-reviewed] [--audit-json] [--reviewed <path>] [--fix] [<file>...]
//   --fix writes the resets `keepalive-reset` asks for where they are mechanical (tyne-chat/tyne#1118).

import 'fork_lint/engine.dart';

Future<void> main(List<String> args) => runForkLintCli(args);
