// Fork: fork tests that wait in real time are slow and flaky under load (a
// busy machine misses the window), like the gateway's `process.sleep` that
// `gleam-fork-test-sleep` refuses (tyne-chat/tyne#1019).
// Fork: CLI linter imports analyzer from transitive SDK deps.
// ignore_for_file: depend_on_referenced_packages

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';

import '../ir.dart';
import '../rules.dart' show isForkTestFile;
import 'safety_pass.dart' show SafetyEmit;

/// Reports `fork-test-sleep` in fork test files: `Future.delayed` with a
/// non-zero duration and `sleep(...)`, unless the code runs on a fake clock
/// (`fakeAsync`, or a `testWidgets` body outside `tester.runAsync`).
void runForkTestSleepRule(
  DartFileIR ir,
  CompilationUnit unit,
  LineInfo lineInfo,
  SafetyEmit emit,
) {
  final String file = ir.sourceUnit.file;
  if (!isForkTestFile(file)) {
    return;
  }
  unit.accept(_SleepVisitor(ir, lineInfo, emit, file));
}

final RegExp _futureType = RegExp(r'^Future(<.*>)?$');

class _SleepVisitor extends RecursiveAstVisitor<void> {
  _SleepVisitor(this.ir, this.lineInfo, this.emit, this.file);

  final DartFileIR ir;
  final LineInfo lineInfo;
  final SafetyEmit emit;
  final String file;

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    if (node.constructorName.type.name.lexeme == 'Future' &&
        node.constructorName.name?.name == 'delayed') {
      _checkDelayed(node, node.argumentList);
    }
    super.visitInstanceCreationExpression(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final Expression? target = node.target;
    if (node.methodName.name == 'delayed' &&
        target != null &&
        _futureType.hasMatch(target.toSource())) {
      _checkDelayed(node, node.argumentList);
    } else if (node.methodName.name == 'sleep' &&
        target == null &&
        node.argumentList.arguments.isNotEmpty &&
        !_onFakeClock(node)) {
      _report(node, 'sleep');
    }
    super.visitMethodInvocation(node);
  }

  void _checkDelayed(AstNode node, ArgumentList args) {
    final Argument? first = args.arguments.isEmpty
        ? null
        : args.arguments.first;
    final Expression? duration = first is Expression ? first : null;
    if (duration == null || _isZeroDuration(duration) || _onFakeClock(node)) {
      return;
    }
    _report(node, 'Future.delayed');
  }

  /// `Duration.zero`, `Duration()`, or a `Duration` whose arguments are all 0:
  /// one event-loop turn, not a wait.
  bool _isZeroDuration(Expression e) {
    final Expression u = e.unParenthesized;
    if (u.toSource() == 'Duration.zero') {
      return true;
    }
    final ArgumentList? args = switch (u) {
      InstanceCreationExpression(:final ArgumentList argumentList)
          when u.constructorName.type.name.lexeme == 'Duration' &&
              u.constructorName.name == null =>
        argumentList,
      MethodInvocation(:final ArgumentList argumentList)
          when u.target == null && u.methodName.name == 'Duration' =>
        argumentList,
      _ => null,
    };
    if (args == null) {
      return false;
    }
    return args.arguments.every(
      (Argument a) =>
          a is NamedArgument &&
          a.argumentExpression is IntegerLiteral &&
          (a.argumentExpression as IntegerLiteral).value == 0,
    );
  }

  /// Whether [node] runs on a fake clock: inside a `fakeAsync` callback, or in
  /// a `testWidgets` body without passing through `runAsync` on the way out.
  bool _onFakeClock(AstNode node) {
    for (AstNode? cur = node.parent; cur != null; cur = cur.parent) {
      if (cur is! FunctionExpression) {
        continue;
      }
      final AstNode? argList = cur.parent is NamedArgument
          ? cur.parent!.parent
          : cur.parent;
      final AstNode? call = argList?.parent;
      if (argList is! ArgumentList || call is! MethodInvocation) {
        continue;
      }
      final String name = call.methodName.name;
      if (name == 'runAsync') {
        return false;
      }
      if (name == 'fakeAsync' || name == 'testWidgets') {
        return true;
      }
      if (name == 'run' && (call.target?.toSource() ?? '') == 'FakeAsync()') {
        return true;
      }
    }
    return false;
  }

  void _report(AstNode node, String symbol) {
    final CharacterLocation loc = lineInfo.getLocation(node.offset);
    final String message =
        '`$symbol(...)` waits in real time in a fork test, which makes it '
        'slow and flaky under load (wait for the condition, '
        '`pumpEventQueue()` or a fake clock; tyne-chat/tyne#1019)';
    emit(
      linter: 'safety',
      rule: 'fork-test-sleep',
      line: loc.lineNumber,
      col: loc.columnNumber,
      message: message,
      formatted:
          '$file:${loc.lineNumber}:${loc.columnNumber}: '
          '[fork-test-sleep] $message',
      ignoreKinds: const <String>['safety-lint-ignore'],
      enclosing: ir.enclosingSymbol(node),
      symbol: symbol,
    );
  }
}
