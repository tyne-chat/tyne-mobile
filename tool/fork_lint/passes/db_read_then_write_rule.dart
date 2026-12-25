// Fork: a database function that awaits a read and then writes the value back
// outside a transaction overwrites whatever another write stored in between:
// a vote on a poll (tyne-chat/tyne#1375), a channel's newest message id
// (tyne-chat/tyne#1376).
// Fork: CLI linter imports analyzer from transitive SDK deps.
// ignore_for_file: depend_on_referenced_packages

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';

import '../ir.dart';
import 'safety_pass.dart' show SafetyEmit;

const Set<String> _reads = <String>{'select', 'selectOnly', 'customSelect'};
const Set<String> _customWrites = <String>{
  'customUpdate',
  'customInsert',
  'customStatement',
  'customWriteReturning',
};
const Set<String> _statementWrites = <String>{'write', 'replace'};

/// Calls on a local collection that put their argument into it.
const Set<String> _collects = <String>{
  'add',
  'addAll',
  'addEntries',
  'insert',
  'insertAll',
  'putIfAbsent',
  'update',
};

/// Reports `db-read-then-write` in the DAOs of `lib/` (classes that extend
/// `DatabaseAccessor`): a value read from the database ends up in a value the
/// same method writes, and no one `transaction` holds both.
///
/// Values are followed by name through locals, collections, loops, patterns
/// and the same class's methods (one that returns what it read, one that
/// writes what it is handed). Only what is written counts.
///
/// Known gaps: a value that decides whether to write (`if`, `? :`), picks a
/// row (`where`, an index) or names rows to delete. That can be a bug too (two
/// callers both find a row missing and both insert it), but the 12 methods
/// that did so on 2026-12-25 were harmless on review, so they are not
/// reported. Also values handed in by a caller (`snapshots:`), other DAOs'
/// methods, and callers that already hold a transaction, which are recorded in
/// `fork_lint_reviewed.json`.
void runDbReadThenWriteRule(
  DartFileIR ir,
  CompilationUnit unit,
  LineInfo lineInfo,
  SafetyEmit emit,
) {
  final String file = ir.sourceUnit.file;
  if (!file.startsWith('lib/')) {
    return;
  }
  for (final ClassDeclaration decl
      in unit.declarations.whereType<ClassDeclaration>()) {
    final ClassBody body = decl.body;
    if (decl.extendsClause?.superclass.name.lexeme != 'DatabaseAccessor' ||
        body is! BlockClassBody) {
      continue;
    }
    final _Dao dao = _Dao(<String, MethodDeclaration>{
      for (final MethodDeclaration m
          in body.members.whereType<MethodDeclaration>())
        m.name.lexeme: m,
    });
    for (final MethodDeclaration method in dao.methods.values) {
      final AstNode? write = dao.writesBack(method);
      if (write == null) {
        continue;
      }
      final CharacterLocation loc = lineInfo.getLocation(write.offset);
      final String message =
          '`${method.name.lexeme}` writes a value it read outside the '
          'transaction that writes it, so a change stored in between is '
          'overwritten (put the read and the write in one `transaction`; '
          'tyne-chat/tyne#1375)';
      emit(
        linter: 'safety',
        rule: 'db-read-then-write',
        line: loc.lineNumber,
        col: loc.columnNumber,
        message: message,
        formatted:
            '$file:${loc.lineNumber}:${loc.columnNumber}: '
            '[db-read-then-write] $message',
        ignoreKinds: const <String>['safety-lint-ignore'],
        enclosing: ir.enclosingSymbol(write),
        symbol: method.name.lexeme,
      );
    }
  }
}

class _Dao {
  _Dao(this.methods);

  final Map<String, MethodDeclaration> methods;
  final Map<MethodDeclaration, bool> _returnsRead = <MethodDeclaration, bool>{};
  final Map<(MethodDeclaration, String), bool> _writesParam =
      <(MethodDeclaration, String), bool>{};

  /// The write in [method] that takes a value read outside its transaction.
  AstNode? writesBack(MethodDeclaration method) {
    for (final _Write write in _writesOf(method)) {
      if (_Flow(this, method, write).reaches) {
        return write.call;
      }
    }
    return null;
  }

  MethodDeclaration? ownMethod(MethodInvocation call) =>
      call.realTarget == null || call.realTarget is ThisExpression
      ? methods[call.methodName.name]
      : null;

  /// Whether [call] reads the database, itself or through a method of this
  /// class that returns what it read.
  bool isRead(MethodInvocation call) {
    if (call.realTarget != null && call.realTarget is! ThisExpression) {
      return false;
    }
    if (_reads.contains(call.methodName.name)) {
      return true;
    }
    final MethodDeclaration? own = ownMethod(call);
    if (own == null) {
      return false;
    }
    final bool? known = _returnsRead[own];
    if (known != null) {
      return known;
    }
    _returnsRead[own] = false; // recursion
    final String type = own.returnType?.toSource() ?? '';
    return _returnsRead[own] =
        type != 'Future<void>' &&
        type != 'void' &&
        !type.startsWith('Stream') &&
        _callsIn(own.body).any(isRead);
  }

  bool writesParam(MethodDeclaration method, String param) {
    final (MethodDeclaration, String) key = (method, param);
    final bool? known = _writesParam[key];
    if (known != null) {
      return known;
    }
    _writesParam[key] = false; // recursion
    return _writesParam[key] = _writesOf(
      method,
    ).any((_Write write) => _Flow(this, method, write, param: param).reaches);
  }

  List<_Write> _writesOf(MethodDeclaration method) => <_Write>[
    for (final MethodInvocation call in _callsIn(method.body))
      if (_writtenValues(call) case final List<Expression> values
          when values.isNotEmpty)
        _Write(call, values),
  ];

  /// The values [call] stores, empty when it is no write.
  List<Expression> _writtenValues(MethodInvocation call) {
    final String name = call.methodName.name;
    final Expression? target = call.realTarget;
    final List<Expression> positional = <Expression>[
      for (final Argument argument in call.argumentList.arguments)
        if (argument is Expression) argument,
    ];
    if (target == null || target is ThisExpression) {
      if (_customWrites.contains(name)) {
        final String sql = positional.firstOrNull?.toSource() ?? '';
        return RegExp(r'''^r?['"]+\s*DELETE''').hasMatch(sql)
            ? const <Expression>[]
            : <Expression>[...positional.skip(1), ?_named(call, 'variables')];
      }
      final MethodDeclaration? own = methods[name];
      if (own == null) {
        // A helper such as `batchUpsert(batch, database, table, rows)`.
        final String? batch = _batchParameter(call);
        return batch != null &&
                positional.any((Expression e) => e.toSource() == batch)
            ? positional
            : const <Expression>[];
      }
      return <Expression>[
        for (final (String param, Expression value) in _bind(own, call))
          if (writesParam(own, param)) value,
      ];
    }
    final bool onBatch =
        target is SimpleIdentifier && target.name == _batchParameter(call);
    if (onBatch) {
      return name.startsWith('delete') || name == 'customStatement'
          ? const <Expression>[]
          : positional.skip(1).toList();
    }
    final bool onStatement = _callsIn(target).any(
      (MethodInvocation c) =>
          c.realTarget == null &&
          (c.methodName.name == 'into' || c.methodName.name == 'update'),
    );
    return onStatement &&
            (name.startsWith('insert') ||
                _statementWrites.contains(name) ||
                name == 'writeReturning')
        ? positional
        : const <Expression>[];
  }
}

class _Write {
  _Write(this.call, this.values);

  final MethodInvocation call;
  final List<Expression> values;
}

/// Follows what [method] reads outside [write]'s transaction (or, with
/// [param], what it is handed there) to the values [write] stores.
class _Flow extends RecursiveAstVisitor<void> {
  _Flow(this.dao, this.method, this.write, {this.param})
    : _transaction = _transactionOf(write.call) {
    if (param case final String name) {
      _names.add(name);
    }
  }

  final _Dao dao;
  final MethodDeclaration method;
  final _Write write;
  final String? param;
  final AstNode? _transaction;
  final Set<String> _names = <String>{};

  bool get reaches {
    int known;
    do {
      known = _names.length;
      method.body.accept(this);
    } while (_names.length != known);
    return write.values.any(_carries);
  }

  bool _carries(AstNode? value) {
    if (value == null) {
      return false;
    }
    final _Carries visitor = _Carries(_names, (MethodInvocation call) {
      if (param != null || !dao.isRead(call)) {
        return false;
      }
      final AstNode? transaction = _transactionOf(call);
      return transaction == null || !identical(transaction, _transaction);
    });
    value.accept(visitor);
    return visitor.found;
  }

  @override
  void visitVariableDeclaration(VariableDeclaration node) {
    if (_carries(node.initializer)) {
      _names.add(node.name.lexeme);
    }
    super.visitVariableDeclaration(node);
  }

  @override
  void visitAssignmentExpression(AssignmentExpression node) {
    final Expression left = node.leftHandSide;
    final String? name = _root(left is IndexExpression ? left.target : left);
    if (name != null && _carries(node.rightHandSide)) {
      _names.add(name);
    }
    super.visitAssignmentExpression(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (_collects.contains(node.methodName.name) &&
        _carries(node.argumentList)) {
      if (_root(node.realTarget) case final String name) {
        _names.add(name);
      }
    }
    super.visitMethodInvocation(node);
  }

  @override
  void visitForEachPartsWithDeclaration(ForEachPartsWithDeclaration node) {
    if (_carries(node.iterable)) {
      _names.add(node.loopVariable.name.lexeme);
    }
    super.visitForEachPartsWithDeclaration(node);
  }

  @override
  void visitForEachPartsWithPattern(ForEachPartsWithPattern node) {
    _bindPattern(node.pattern, node.iterable);
    super.visitForEachPartsWithPattern(node);
  }

  @override
  void visitPatternVariableDeclaration(PatternVariableDeclaration node) {
    _bindPattern(node.pattern, node.expression);
    super.visitPatternVariableDeclaration(node);
  }

  @override
  void visitIfStatement(IfStatement node) {
    _bindPattern(node.caseClause?.guardedPattern.pattern, node.expression);
    super.visitIfStatement(node);
  }

  @override
  void visitIfElement(IfElement node) {
    _bindPattern(node.caseClause?.guardedPattern.pattern, node.expression);
    super.visitIfElement(node);
  }

  void _bindPattern(DartPattern? pattern, Expression value) {
    if (pattern != null && _carries(value)) {
      pattern.accept(_PatternNames(_names));
    }
  }
}

/// Whether an expression's value comes from a carrying name or a read.
/// Conditions, `where` and index keys only choose, so they are skipped.
class _Carries extends RecursiveAstVisitor<void> {
  _Carries(this.names, this.isRead);

  final Set<String> names;
  final bool Function(MethodInvocation call) isRead;
  bool found = false;

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    final AstNode? parent = node.parent;
    final bool isMember =
        (parent is PropertyAccess && parent.propertyName == node) ||
        (parent is PrefixedIdentifier && parent.identifier == node) ||
        (parent is MethodInvocation && parent.methodName == node);
    found = found || (!isMember && names.contains(node.name));
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (node.methodName.name == 'where') {
      node.realTarget?.accept(this);
      return;
    }
    found = found || isRead(node);
    super.visitMethodInvocation(node);
  }

  @override
  void visitNamedArgument(NamedArgument node) {
    if (node.name.lexeme != 'where') {
      super.visitNamedArgument(node);
    }
  }

  @override
  void visitIndexExpression(IndexExpression node) => node.target?.accept(this);

  @override
  void visitConditionalExpression(ConditionalExpression node) {
    node.thenExpression.accept(this);
    node.elseExpression.accept(this);
  }

  @override
  void visitIfElement(IfElement node) {
    node.thenElement.accept(this);
    node.elseElement?.accept(this);
  }

  @override
  void visitForElement(ForElement node) => node.body.accept(this);
}

class _PatternNames extends RecursiveAstVisitor<void> {
  _PatternNames(this.names);

  final Set<String> names;

  @override
  void visitDeclaredVariablePattern(DeclaredVariablePattern node) {
    names.add(node.name.lexeme);
    super.visitDeclaredVariablePattern(node);
  }
}

class _Calls extends RecursiveAstVisitor<void> {
  final List<MethodInvocation> all = <MethodInvocation>[];

  @override
  void visitMethodInvocation(MethodInvocation node) {
    all.add(node);
    super.visitMethodInvocation(node);
  }
}

List<MethodInvocation> _callsIn(AstNode node) {
  final _Calls calls = _Calls();
  node.accept(calls);
  return calls.all;
}

/// The outermost `transaction(...)` around [node] in its method.
AstNode? _transactionOf(AstNode node) {
  AstNode? outermost;
  for (
    AstNode? at = node.parent;
    at != null && at is! MethodDeclaration;
    at = at.parent
  ) {
    if (at is MethodInvocation && at.methodName.name == 'transaction') {
      outermost = at;
    }
  }
  return outermost;
}

/// The parameter of the `batch((b) { ... })` closure around [node].
String? _batchParameter(AstNode node) {
  for (AstNode? at = node.parent; at != null; at = at.parent) {
    if (at is FunctionExpression &&
        at.thisOrAncestorOfType<MethodInvocation>()?.methodName.name ==
            'batch') {
      return at.parameters?.parameters.firstOrNull?.name?.lexeme;
    }
  }
  return null;
}

/// The local a chain such as `rows.putIfAbsent(...).add(...)` starts from.
String? _root(Expression? expression) => switch (expression?.unParenthesized) {
  SimpleIdentifier(:final String name) => name,
  MethodInvocation(:final Expression realTarget) => _root(realTarget),
  PropertyAccess(:final Expression realTarget) => _root(realTarget),
  IndexExpression(:final Expression target) => _root(target),
  PostfixExpression(:final Expression operand) => _root(operand),
  _ => null,
};

Expression? _named(MethodInvocation call, String name) => call
    .argumentList
    .arguments
    .whereType<NamedArgument>()
    .where((NamedArgument argument) => argument.name.lexeme == name)
    .firstOrNull
    ?.argumentExpression;

/// [call]'s arguments with the names of [method]'s parameters.
Iterable<(String, Expression)> _bind(
  MethodDeclaration method,
  MethodInvocation call,
) sync* {
  final List<FormalParameter> positional = <FormalParameter>[
    for (final FormalParameter p
        in method.parameters?.parameters ?? const <FormalParameter>[])
      if (p.isPositional) p,
  ];
  int next = 0;
  for (final Argument argument in call.argumentList.arguments) {
    if (argument is NamedArgument) {
      yield (argument.name.lexeme, argument.argumentExpression);
    } else if (argument is Expression && next < positional.length) {
      yield (positional[next++].name?.lexeme ?? '', argument);
    }
  }
}
