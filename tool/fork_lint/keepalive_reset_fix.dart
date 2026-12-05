// Fork: `--fix` for `keepalive-reset` (tyne-chat/tyne#1118). Writes the reset a
// reported field needs into its notifier's fork reset block where the reset is
// mechanical, and leaves every other field for a person, with the reason.
//
// The resets, from the field's declaration:
// - a `final` collection: `x.clear();`
// - a nullable `Timer` or `StreamSubscription`: `x?.cancel();` then `x = null;`
// - any other nullable field without a starting value: `x = null;`
// - a field whose starting value is a constant (a literal, an empty or `const`
//   collection, a `const` object, a `const` declared in the same file):
//   `x = <that value>;`
//
// Where they go: at the end of the notifier's own `_fork…Reset…` helper that
// `build()` calls (directly or through another helper), else after the run of
// resets that starts `build()`, else at the start of `build()` under a
// `// Fork:` comment.
// Fork: CLI linter imports analyzer from transitive SDK deps.
// ignore_for_file: depend_on_referenced_packages

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'ir.dart' show DartFileIR, kMutableCollectionTypes;

/// One reported field: `symbol` is `Class.field`, as the rule reports it.
typedef KeepAliveResetFinding = ({String id, String file, String symbol});

/// What `--fix` changed and what it left.
class KeepAliveResetFixPlan {
  /// The new source of each changed file.
  final Map<String, String> sources = <String, String>{};

  /// The ids of the findings fixed, and where each reset went.
  final Map<String, String> fixed = <String, String>{};

  /// The ids left for a person, with the reason.
  final Map<String, String> unfixed = <String, String>{};
}

const Set<String> _kCancellableTypes = <String>{'Timer', 'StreamSubscription'};

final RegExp _forkResetHelper = RegExp(r'^_fork\w*Reset');

/// Plans the resets for [findings], reading each file's source with [read].
/// Pure: nothing is written.
KeepAliveResetFixPlan planKeepAliveResetFixes(
  List<KeepAliveResetFinding> findings,
  String Function(String file) read,
) {
  final KeepAliveResetFixPlan plan = KeepAliveResetFixPlan();
  final Map<String, List<KeepAliveResetFinding>> byFile =
      <String, List<KeepAliveResetFinding>>{};
  for (final KeepAliveResetFinding f in findings) {
    byFile.putIfAbsent(f.file, () => <KeepAliveResetFinding>[]).add(f);
  }
  for (final MapEntry<String, List<KeepAliveResetFinding>> entry
      in byFile.entries) {
    final String source = read(entry.key);
    final CompilationUnit unit = parseString(
      content: source,
      throwIfDiagnostics: false,
    ).unit;
    final List<({int offset, String text})> edits =
        <({int offset, String text})>[];
    final Map<String, List<KeepAliveResetFinding>> byClass =
        <String, List<KeepAliveResetFinding>>{};
    for (final KeepAliveResetFinding f in entry.value) {
      final int dot = f.symbol.indexOf('.');
      if (dot <= 0) {
        plan.unfixed[f.id] = 'no `Class.field` in the finding';
        continue;
      }
      byClass
          .putIfAbsent(
            f.symbol.substring(0, dot),
            () => <KeepAliveResetFinding>[],
          )
          .add(f);
    }
    for (final MapEntry<String, List<KeepAliveResetFinding>> cls
        in byClass.entries) {
      _planClass(unit, source, cls.key, cls.value, plan, edits);
    }
    if (edits.isEmpty) {
      continue;
    }
    edits.sort(
      (({int offset, String text}) a, ({int offset, String text}) b) =>
          b.offset.compareTo(a.offset),
    );
    String next = source;
    for (final ({int offset, String text}) e in edits) {
      next = next.replaceRange(e.offset, e.offset, e.text);
    }
    plan.sources[entry.key] = next;
  }
  return plan;
}

void _planClass(
  CompilationUnit unit,
  String source,
  String className,
  List<KeepAliveResetFinding> findings,
  KeepAliveResetFixPlan plan,
  List<({int offset, String text})> edits,
) {
  void leaveAll(String reason) {
    for (final KeepAliveResetFinding f in findings) {
      plan.unfixed[f.id] = reason;
    }
  }

  ClassDeclaration? cls;
  for (final ClassDeclaration c
      in unit.declarations.whereType<ClassDeclaration>()) {
    if (c.classKeyword.next?.lexeme == className) {
      cls = c;
      break;
    }
  }
  if (cls == null) {
    leaveAll('class `$className` not found');
    return;
  }
  final Map<String, MethodDeclaration> methods = <String, MethodDeclaration>{
    for (final MethodDeclaration m
        in cls.body.childEntities.whereType<MethodDeclaration>())
      m.name.lexeme: m,
  };
  final MethodDeclaration? build = methods['build'];
  if (build == null || build.body is! BlockFunctionBody) {
    leaveAll('`build()` has no block body to put the reset in');
    return;
  }
  final _Constants constants = _Constants(unit, cls);

  // Field declaration order, so the resets read like the fields.
  final List<({KeepAliveResetFinding finding, List<String> lines})> planned =
      <({KeepAliveResetFinding finding, List<String> lines})>[];
  final Map<String, ({FieldDeclaration decl, VariableDeclaration v, int index})>
  fields =
      <String, ({FieldDeclaration decl, VariableDeclaration v, int index})>{};
  int index = 0;
  for (final FieldDeclaration decl
      in cls.body.childEntities.whereType<FieldDeclaration>()) {
    for (final VariableDeclaration v in decl.fields.variables) {
      fields[v.name.lexeme] = (decl: decl, v: v, index: index++);
    }
  }
  for (final KeepAliveResetFinding f in findings) {
    final String name = f.symbol.substring(f.symbol.indexOf('.') + 1);
    final ({FieldDeclaration decl, VariableDeclaration v, int index})? field =
        fields[name];
    if (field == null) {
      plan.unfixed[f.id] = 'field `$name` not found in `$className`';
      continue;
    }
    final ({List<String>? lines, String? reason}) reset = _resetFor(
      field.decl,
      field.v,
      constants,
    );
    if (reset.lines == null) {
      plan.unfixed[f.id] = reset.reason!;
      continue;
    }
    planned.add((finding: f, lines: reset.lines!));
  }
  if (planned.isEmpty) {
    return;
  }
  planned.sort(
    (
      ({KeepAliveResetFinding finding, List<String> lines}) a,
      ({KeepAliveResetFinding finding, List<String> lines}) b,
    ) => fields[a.finding.symbol.split('.').last]!.index.compareTo(
      fields[b.finding.symbol.split('.').last]!.index,
    ),
  );
  final List<String> lines = <String>[
    for (final ({KeepAliveResetFinding finding, List<String> lines}) p
        in planned)
      ...p.lines,
  ];

  final ({int offset, String indent, String where, bool newBlock}) at =
      _insertionPoint(source, build, methods, fields.keys.toSet());
  final StringBuffer text = StringBuffer();
  if (at.newBlock) {
    text.write(
      '\n${at.indent}// Fork: reset what an earlier build() left '
      '(keepalive-reset, tyne-chat/tyne#946).',
    );
  }
  for (final String line in lines) {
    text.write('\n${at.indent}$line');
  }
  edits.add((offset: at.offset, text: text.toString()));
  for (final ({KeepAliveResetFinding finding, List<String> lines}) p
      in planned) {
    plan.fixed[p.finding.id] = at.where;
  }
}

/// The statements that reset [v], or why there are none.
({List<String>? lines, String? reason}) _resetFor(
  FieldDeclaration decl,
  VariableDeclaration v,
  _Constants constants,
) {
  final String name = v.name.lexeme;
  final TypeAnnotation? type = decl.fields.type;
  final Expression? start = v.initializer;
  if (decl.fields.isFinal) {
    final String? typeName = type is NamedType ? type.name.lexeme : null;
    final Expression? s = start?.unParenthesized;
    final bool collection =
        (typeName != null && kMutableCollectionTypes.contains(typeName)) ||
        (typeName == null &&
            (s is TypedLiteral ||
                (s is InstanceCreationExpression &&
                    kMutableCollectionTypes.contains(
                      s.constructorName.type.name.lexeme,
                    ))));
    if (!collection) {
      return (lines: null, reason: '`$name` is final and not a collection');
    }
    final ({List<String>? cancel, String? reason}) held = _cancelHeld(
      name,
      type,
      start,
    );
    if (held.reason != null) {
      return (lines: null, reason: held.reason);
    }
    return (lines: <String>[...?held.cancel, '$name.clear();'], reason: null);
  }
  if (decl.fields.isLate && start == null) {
    return (
      lines: null,
      reason: '`$name` is `late` without a starting value: reset it by hand',
    );
  }
  final bool nullable =
      (type is NamedType && type.question != null) ||
      (type == null && start == null) ||
      (type is NamedType && type.name.lexeme == 'dynamic');
  final String? typeName = type is NamedType ? type.name.lexeme : null;
  if (nullable &&
      typeName != null &&
      _kCancellableTypes.contains(typeName) &&
      (start == null || start.unParenthesized is NullLiteral)) {
    return (lines: <String>['$name?.cancel();', '$name = null;'], reason: null);
  }
  if (start != null) {
    if (!constants.isConstant(start)) {
      return (
        lines: null,
        reason:
            'its starting value `${start.toSource()}` is not a constant: '
            'reset it by hand',
      );
    }
    final ({List<String>? cancel, String? reason}) held = _cancelHeld(
      name,
      type,
      start,
    );
    if (held.reason != null) {
      return (lines: null, reason: held.reason);
    }
    return (
      lines: <String>[...?held.cancel, '$name = ${start.toSource()};'],
      reason: null,
    );
  }
  if (!nullable) {
    return (
      lines: null,
      reason: '`$name` has no starting value and cannot be null',
    );
  }
  return (lines: <String>['$name = null;'], reason: null);
}

/// For a collection field: the statements that cancel the timers or
/// subscriptions it holds before it is cleared or replaced, or why that cannot
/// be told. Fields that are not collections need nothing.
({List<String>? cancel, String? reason}) _cancelHeld(
  String name,
  TypeAnnotation? type,
  Expression? start,
) {
  final Expression? s = start?.unParenthesized;
  String? collection;
  List<TypeAnnotation>? args;
  if (type is NamedType) {
    if (!kMutableCollectionTypes.contains(type.name.lexeme)) {
      return (cancel: null, reason: null);
    }
    collection = type.name.lexeme;
    args = type.typeArguments?.arguments;
  } else if (s is TypedLiteral) {
    collection = s is ListLiteral
        ? 'List'
        : ((s as SetOrMapLiteral).isMap ? 'Map' : 'Set');
    args = s.typeArguments?.arguments;
  } else if (s is InstanceCreationExpression &&
      kMutableCollectionTypes.contains(s.constructorName.type.name.lexeme)) {
    collection = s.constructorName.type.name.lexeme;
    args = s.constructorName.type.typeArguments?.arguments;
  } else {
    return (cancel: null, reason: null);
  }
  if (args == null || args.isEmpty) {
    return (
      cancel: null,
      reason:
          'what `$name` holds is not written out, so whether it holds timers '
          'to cancel cannot be told: reset it by hand',
    );
  }
  final bool isMap = collection.endsWith('Map');
  final TypeAnnotation element = isMap && args.length > 1 ? args[1] : args[0];
  final String? elementName = element is NamedType ? element.name.lexeme : null;
  if (elementName == null || !_kCancellableTypes.contains(elementName)) {
    return (cancel: null, reason: null);
  }
  final String op = element.question != null ? '?.' : '.';
  final String source = isMap ? '$name.values' : name;
  return (
    cancel: <String>[
      'for (final ${element.toSource()} held in $source) {',
      '  held${op}cancel();',
      '}',
    ],
    reason: null,
  );
}

({int offset, String indent, String where, bool newBlock}) _insertionPoint(
  String source,
  MethodDeclaration build,
  Map<String, MethodDeclaration> methods,
  Set<String> fieldNames,
) {
  // 1. The notifier's own `_fork…Reset…` helper that build() reaches.
  final MethodDeclaration? helper = _findForkResetHelper(build, methods);
  if (helper != null) {
    final Block block = (helper.body as BlockFunctionBody).block;
    final String indent = block.statements.isNotEmpty
        ? _indentOf(source, block.statements.first.offset)
        : '${_indentOf(source, helper.offset)}  ';
    final int offset = block.statements.isNotEmpty
        ? block.statements.last.end
        : block.leftBracket.end;
    return (
      offset: offset,
      indent: indent,
      where: '${helper.name.lexeme}()',
      newBlock: false,
    );
  }
  final Block block = (build.body as BlockFunctionBody).block;
  // 2. After the run of resets that starts build().
  Statement? lastReset;
  for (final Statement stmt in block.statements) {
    if (!_isResetStatement(stmt, fieldNames)) {
      break;
    }
    lastReset = stmt;
  }
  if (lastReset != null) {
    return (
      offset: lastReset.end,
      indent: _indentOf(source, block.statements.first.offset),
      where: 'the resets at the start of build()',
      newBlock: false,
    );
  }
  // 3. At the start of build().
  return (
    offset: block.leftBracket.end,
    indent: block.statements.isNotEmpty
        ? _indentOf(source, block.statements.first.offset)
        : '${_indentOf(source, build.offset)}  ',
    where: 'the start of build()',
    newBlock: true,
  );
}

/// The first same-class method named `_fork…Reset…` that [build] calls,
/// directly or through other same-class methods it calls.
MethodDeclaration? _findForkResetHelper(
  MethodDeclaration build,
  Map<String, MethodDeclaration> methods,
) {
  final Set<String> seen = <String>{'build'};
  final List<MethodDeclaration> queue = <MethodDeclaration>[build];
  while (queue.isNotEmpty) {
    final MethodDeclaration m = queue.removeAt(0);
    final _SameClassCalls calls = _SameClassCalls();
    m.body.accept(calls);
    for (final String name in calls.names) {
      final MethodDeclaration? callee = methods[name];
      if (callee == null || !seen.add(name)) {
        continue;
      }
      if (_forkResetHelper.hasMatch(name) && callee.body is BlockFunctionBody) {
        return callee;
      }
      queue.add(callee);
    }
  }
  return null;
}

class _SameClassCalls extends RecursiveAstVisitor<void> {
  final List<String> names = <String>[];

  @override
  void visitFunctionExpression(FunctionExpression node) {}

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (node.target == null || node.target is ThisExpression) {
      names.add(node.methodName.name);
    }
    super.visitMethodInvocation(node);
  }
}

bool _isResetStatement(Statement stmt, Set<String> fieldNames) {
  if (stmt is! ExpressionStatement) {
    return false;
  }
  final Expression e = stmt.expression;
  if (e is AssignmentExpression && e.operator.type == TokenType.EQ) {
    final String? name = DartFileIR.fieldTargetName(e.leftHandSide);
    return name != null && fieldNames.contains(name);
  }
  if (e is MethodInvocation &&
      const <String>{'cancel', 'clear', 'reset'}.contains(e.methodName.name)) {
    final String? name = DartFileIR.fieldTargetName(e.target);
    return name != null && fieldNames.contains(name);
  }
  return false;
}

String _indentOf(String source, int offset) {
  final int lineStart = source.lastIndexOf('\n', offset - 1) + 1;
  final Match? m = RegExp(r'[ \t]*').matchAsPrefix(source, lineStart);
  return m?.group(0) ?? '';
}

/// Which starting values are constants, from syntax and the file's own
/// `const` declarations: evaluating one again gives the value the field
/// started with.
class _Constants {
  _Constants(CompilationUnit unit, ClassDeclaration cls) {
    for (final TopLevelVariableDeclaration d
        in unit.declarations.whereType<TopLevelVariableDeclaration>()) {
      if (d.variables.isConst) {
        for (final VariableDeclaration v in d.variables.variables) {
          _topLevel.add(v.name.lexeme);
        }
      }
    }
    for (final CompilationUnitMember d in unit.declarations) {
      if (d is EnumDeclaration) {
        final String? name = d.enumKeyword.next?.lexeme;
        if (name != null) {
          _enums.add(name);
        }
      } else if (d is ClassDeclaration) {
        final String? name = d.classKeyword.next?.lexeme;
        if (name == null) {
          continue;
        }
        for (final FieldDeclaration f
            in d.body.childEntities.whereType<FieldDeclaration>()) {
          if (f.isStatic && f.fields.isConst) {
            for (final VariableDeclaration v in f.fields.variables) {
              _staticConsts.add('$name.${v.name.lexeme}');
              if (identical(d, cls)) {
                _ownStaticConsts.add(v.name.lexeme);
              }
            }
          }
        }
      }
    }
  }

  final Set<String> _topLevel = <String>{};
  final Set<String> _enums = <String>{};
  final Set<String> _staticConsts = <String>{};
  final Set<String> _ownStaticConsts = <String>{};

  bool isConstant(Expression expr) {
    final Expression e = expr.unParenthesized;
    if (e is BooleanLiteral ||
        e is IntegerLiteral ||
        e is DoubleLiteral ||
        e is NullLiteral ||
        e is SimpleStringLiteral) {
      return true;
    }
    if (e is AdjacentStrings) {
      return e.strings.every(isConstant);
    }
    if (e is PrefixExpression && e.operator.type == TokenType.MINUS) {
      return e.operand is IntegerLiteral || e.operand is DoubleLiteral;
    }
    if (e is TypedLiteral) {
      // `const` literals, and empty ones: each evaluation is a new empty one.
      if (e.constKeyword != null) {
        return true;
      }
      return e is ListLiteral
          ? e.elements.isEmpty
          : (e as SetOrMapLiteral).elements.isEmpty;
    }
    if (e is InstanceCreationExpression) {
      return e.keyword?.lexeme == 'const';
    }
    if (e is SimpleIdentifier) {
      return _topLevel.contains(e.name) || _ownStaticConsts.contains(e.name);
    }
    if (e is PrefixedIdentifier) {
      return _enums.contains(e.prefix.name) ||
          _staticConsts.contains('${e.prefix.name}.${e.identifier.name}');
    }
    return false;
  }
}
