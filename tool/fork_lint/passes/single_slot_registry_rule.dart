// Fork: a registry that holds one registrant in a single slot forgets the
// right one when two registrants overlap: the later one overwrites the slot,
// and when it leaves it clears the slot, so the earlier one, still alive, is
// no longer registered (tyne-chat/tyne#1047: the attachment panel's voice
// button after a server switch; tyne-chat/tyne#1048: keyboard message
// navigation after a voice chat sheet).
// Fork: CLI linter imports analyzer from transitive SDK deps.
// ignore_for_file: depend_on_referenced_packages

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';

import '../ir.dart';
import 'safety_pass.dart' show SafetyEmit;

/// Reports `single-slot-registry` in app code: a slot (field, top-level
/// variable or a notifier's `state`) that one function sets from a
/// non-primitive parameter (`_x = p`) and another clears (`_x = null`) only
/// while it still holds the registrant it is handed (`if (_x == q)`,
/// `identical`, or an early `return` on `!=`). A slot set from a `String`,
/// number or `bool` holds a value, not a registrant, and is left alone.
void runSingleSlotRegistryRule(
  DartFileIR ir,
  CompilationUnit unit,
  LineInfo lineInfo,
  SafetyEmit emit,
) {
  final String file = ir.sourceUnit.file;
  if (!file.startsWith('lib/')) {
    return;
  }
  final _Reporter reporter = _Reporter(ir, lineInfo, emit, file);
  for (final CompilationUnitMember decl in unit.declarations) {
    if (decl is ClassDeclaration) {
      final ClassBody body = decl.body;
      if (body is BlockClassBody) {
        _checkContainer(_functionsOf(body.members), reporter);
      }
    } else if (decl is MixinDeclaration) {
      final ClassBody body = decl.body;
      if (body is BlockClassBody) {
        _checkContainer(_functionsOf(body.members), reporter);
      }
    }
  }
  _checkContainer(<_Fn>[
    for (final FunctionDeclaration f
        in unit.declarations.whereType<FunctionDeclaration>())
      if (f.functionExpression.parameters != null)
        _Fn(
          f,
          f.name.lexeme,
          f.functionExpression.parameters!,
          f.functionExpression.body,
        ),
  ], reporter);
}

class _Fn {
  _Fn(this.node, this.name, this.parameters, this.body);

  final AstNode node;
  final String name;
  final FormalParameterList parameters;
  final FunctionBody body;

  Map<String, String> get params => <String, String>{
    for (final FormalParameter p in parameters.parameters)
      if (p.name != null) p.name!.lexeme: _typeOf(p),
  };
}

String _typeOf(FormalParameter p) =>
    p.type?.toSource().replaceAll('?', '') ?? '';

List<_Fn> _functionsOf(NodeList<ClassMember> members) => <_Fn>[
  for (final MethodDeclaration m in members.whereType<MethodDeclaration>())
    if (m.parameters != null && !m.isGetter && !m.isSetter)
      _Fn(m, m.name.lexeme, m.parameters!, m.body),
];

/// `x = p` with `x` not a local or parameter of the function and `p` one of
/// its parameters.
class _SetFromParam {
  _SetFromParam(this.slot, this.param, this.assignment);

  final String slot;
  final String param;
  final AssignmentExpression assignment;
}

void _checkContainer(List<_Fn> fns, _Reporter reporter) {
  final Set<String> reported = <String>{};
  for (final _Fn register in fns) {
    for (final _SetFromParam set in _setsFromParams(register)) {
      for (final _Fn unregister in fns) {
        if (identical(unregister, register) || reported.contains(set.slot)) {
          continue;
        }
        if (!_clearsWhileHeld(unregister, set)) {
          continue;
        }
        reported.add(set.slot);
        reporter.report(set, register, unregister);
      }
    }
  }
}

String? _slotName(Expression target) {
  if (target is SimpleIdentifier) {
    return target.name;
  }
  if (target is PropertyAccess && target.target is ThisExpression) {
    return target.propertyName.name;
  }
  return null;
}

Set<String> _localsOf(_Fn fn) {
  final Set<String> locals = <String>{...fn.params.keys};
  fn.body.accept(_LocalCollector(locals));
  return locals;
}

class _LocalCollector extends RecursiveAstVisitor<void> {
  _LocalCollector(this.names);

  final Set<String> names;

  @override
  void visitVariableDeclaration(VariableDeclaration node) {
    names.add(node.name.lexeme);
    super.visitVariableDeclaration(node);
  }
}

/// A slot set from one of these holds a value, not a registrant.
const Set<String> _primitiveTypes = <String>{
  'String',
  'int',
  'double',
  'num',
  'bool',
};

List<_SetFromParam> _setsFromParams(_Fn fn) {
  final Map<String, String> params = fn.params;
  final Set<String> locals = _localsOf(fn);
  final List<_SetFromParam> out = <_SetFromParam>[];
  fn.body.accept(
    _AssignmentVisitor((AssignmentExpression a) {
      if (a.operator.type != TokenType.EQ) {
        return;
      }
      final String? slot = _slotName(a.leftHandSide);
      final Expression rhs = a.rightHandSide.unParenthesized;
      if (slot == null ||
          (locals.contains(slot) && a.leftHandSide is SimpleIdentifier) ||
          rhs is! SimpleIdentifier ||
          !params.containsKey(rhs.name) ||
          _primitiveTypes.contains(params[rhs.name])) {
        return;
      }
      out.add(_SetFromParam(slot, rhs.name, a));
    }),
  );
  return out;
}

class _AssignmentVisitor extends RecursiveAstVisitor<void> {
  _AssignmentVisitor(this.onAssignment);

  final void Function(AssignmentExpression) onAssignment;

  @override
  void visitAssignmentExpression(AssignmentExpression node) {
    onAssignment(node);
    super.visitAssignmentExpression(node);
  }

  // A closure's assignments run later, under rules of their own.
  @override
  void visitFunctionExpression(FunctionExpression node) {}
}

bool _isNullClear(AstNode node, String slot) {
  return node is AssignmentExpression &&
      node.operator.type == TokenType.EQ &&
      _slotName(node.leftHandSide) == slot &&
      node.rightHandSide.unParenthesized is NullLiteral;
}

/// Whether [cond] compares [slot] with one of [params] by `==` (or `!=` when
/// [negated]) or `identical(...)` (negated with `!`).
bool _comparesSlotWithParam(
  Expression cond,
  String slot,
  Set<String> params, {
  required bool negated,
}) {
  final Expression e = cond.unParenthesized;
  bool sides(Expression a, Expression b) {
    final String? left = _slotName(a.unParenthesized);
    final Expression right = b.unParenthesized;
    return left == slot &&
        right is SimpleIdentifier &&
        params.contains(right.name);
  }

  if (e is BinaryExpression &&
      e.operator.type == (negated ? TokenType.BANG_EQ : TokenType.EQ_EQ)) {
    return sides(e.leftOperand, e.rightOperand) ||
        sides(e.rightOperand, e.leftOperand);
  }
  Expression call = e;
  if (negated) {
    if (e is! PrefixExpression || e.operator.type != TokenType.BANG) {
      return false;
    }
    call = e.operand.unParenthesized;
  }
  if (call is MethodInvocation &&
      call.target == null &&
      call.methodName.name == 'identical' &&
      call.argumentList.arguments.length == 2) {
    final Expression a = call.argumentList.arguments[0].argumentExpression;
    final Expression b = call.argumentList.arguments[1].argumentExpression;
    return sides(a, b) || sides(b, a);
  }
  return false;
}

bool _containsNullClear(AstNode node, String slot) {
  bool found = false;
  node.accept(
    _AssignmentVisitor((AssignmentExpression a) {
      found = found || _isNullClear(a, slot);
    }),
  );
  return found;
}

bool _isEarlyReturn(Statement s) {
  if (s is ReturnStatement) {
    return true;
  }
  return s is Block &&
      s.statements.length == 1 &&
      s.statements.single is ReturnStatement;
}

/// Where [unregister] clears the slot [set] writes while it still holds the
/// registrant [unregister] is handed, or null when it does not.
bool _clearsWhileHeld(_Fn unregister, _SetFromParam set) {
  final Map<String, String> params = unregister.params;
  if (params.isEmpty) {
    return false;
  }
  final Set<String> names = params.keys.toSet();
  bool found = false;
  unregister.body.accept(
    _IfVisitor((IfStatement node) {
      if (found) {
        return;
      }
      if (_comparesSlotWithParam(
            node.expression,
            set.slot,
            names,
            negated: false,
          ) &&
          _containsNullClear(node.thenStatement, set.slot)) {
        found = true;
        return;
      }
      if (_comparesSlotWithParam(
            node.expression,
            set.slot,
            names,
            negated: true,
          ) &&
          _isEarlyReturn(node.thenStatement)) {
        final AstNode? parent = node.parent;
        if (parent is Block) {
          final int at = parent.statements.indexOf(node);
          for (final Statement s in parent.statements.skip(at + 1)) {
            if (_containsNullClear(s, set.slot)) {
              found = true;
              return;
            }
          }
        }
      }
    }),
  );
  return found;
}

class _IfVisitor extends RecursiveAstVisitor<void> {
  _IfVisitor(this.onIf);

  final void Function(IfStatement) onIf;

  @override
  void visitIfStatement(IfStatement node) {
    onIf(node);
    super.visitIfStatement(node);
  }

  @override
  void visitFunctionExpression(FunctionExpression node) {}
}

class _Reporter {
  _Reporter(this.ir, this.lineInfo, this.emit, this.file);

  final DartFileIR ir;
  final LineInfo lineInfo;
  final SafetyEmit emit;
  final String file;

  void report(_SetFromParam set, _Fn register, _Fn unregister) {
    final CharacterLocation loc = lineInfo.getLocation(set.assignment.offset);
    final String message =
        '`${register.name}` stores one registrant in `${set.slot}` and '
        '`${unregister.name}` clears it only while it still holds its own: '
        'when two registrants overlap, the earlier '
        'one is forgotten once the later one leaves (keep every registrant; '
        'tyne-chat/tyne#1047)';
    emit(
      linter: 'safety',
      rule: 'single-slot-registry',
      line: loc.lineNumber,
      col: loc.columnNumber,
      message: message,
      formatted:
          '$file:${loc.lineNumber}:${loc.columnNumber}: '
          '[single-slot-registry] $message',
      ignoreKinds: const <String>['safety-lint-ignore'],
      enclosing: ir.enclosingSymbol(set.assignment),
      symbol: set.slot,
    );
  }
}
