// Fork: a real-time `Stopwatch` whose elapsed time decides what the app does
// cannot be steered by a widget test's fake clock, so the test passes or fails
// by how fast the machine runs it (tyne-chat/tyne#1077). `clock.stopwatch()`
// (package:clock) is real time in the app and the fake clock in tests.
// Fork: CLI linter imports analyzer from transitive SDK deps.
// ignore_for_file: depend_on_referenced_packages

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';

import '../ir.dart';
import 'safety_pass.dart' show SafetyEmit;

/// Reports `real-time-stopwatch` in `lib/`: the elapsed time of a
/// `Stopwatch()` that reaches a comparison or condition ("decides"), or that
/// leaves where other code can compare it ("leaves": returned, including from
/// a getter or closure, stored in a collection, a public variable or another
/// object), and a stopwatch itself handed on. It follows the value through
/// locals, fields, arithmetic and `Duration` getters; string interpolation and
/// null checks are fine. Static limits: a time passed to a call is not
/// followed (telemetry takes durations as arguments, and following them
/// reported mostly telemetry), nor are reads of a private field through
/// another instance (`other._x`) or other real-time sources (`DateTime.now()`).
void runRealTimeStopwatchRule(
  DartFileIR ir,
  CompilationUnit unit,
  LineInfo lineInfo,
  SafetyEmit emit,
) {
  final String file = ir.sourceUnit.file;
  if (!file.startsWith('lib/') || !ir.sourceUnit.source.contains('Stopwatch')) {
    return;
  }
  final _Analysis analysis = _Analysis(ir, unit, lineInfo, emit, file);
  unit.accept(_CreationFinder(analysis));
}

const Set<String> _kElapsedGetters = <String>{
  'elapsed',
  'elapsedMilliseconds',
  'elapsedMicroseconds',
  'elapsedTicks',
};

/// Calls that only re-wrap a time value, which goes on being followed.
const Set<String> _kValueCalls = <String>{'max', 'min', 'Duration'};

bool _isStopwatchType(NamedType type) => type.name.lexeme == 'Stopwatch';

/// Whether [e] creates a real-time stopwatch: `Stopwatch()` (possibly with a
/// cascade such as `..start()`, or an import prefix).
bool _isRealStopwatchCreation(Expression e) {
  Expression u = e.unParenthesized;
  if (u is CascadeExpression) {
    u = u.target.unParenthesized;
  }
  if (u is InstanceCreationExpression) {
    return _isStopwatchType(u.constructorName.type) &&
        u.constructorName.name == null;
  }
  if (u is MethodInvocation) {
    final Expression? target = u.target;
    return u.methodName.name == 'Stopwatch' &&
        (target == null || target is SimpleIdentifier);
  }
  return false;
}

/// A variable or parameter: what a stopwatch or a time value is bound to.
class _Binding {
  _Binding(this.name, this.declaration, this.scope, {required this.isPublic});

  final String name;

  /// The declaring node: a `VariableDeclaration` or a `FormalParameter`.
  final AstNode declaration;

  /// Where references to it can be: a function body, a class or the unit.
  final AstNode scope;

  /// A public field or top-level variable, readable from other files.
  final bool isPublic;
}

class _CreationFinder extends RecursiveAstVisitor<void> {
  _CreationFinder(this.analysis);

  final _Analysis analysis;

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    if (_isRealStopwatchCreation(node)) {
      analysis.stopwatchCreated(node);
    }
    super.visitInstanceCreationExpression(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (_isRealStopwatchCreation(node)) {
      analysis.stopwatchCreated(node);
    }
    super.visitMethodInvocation(node);
  }

  // `Stopwatch.new` before resolution.
  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    if (node.prefix.name == 'Stopwatch' && node.identifier.name == 'new') {
      analysis.leaves(node, 'Stopwatch.new', 'a tear-off of the constructor');
    }
    super.visitPrefixedIdentifier(node);
  }

  @override
  void visitConstructorReference(ConstructorReference node) {
    if (_isStopwatchType(node.constructorName.type)) {
      analysis.leaves(node, 'Stopwatch.new', 'a tear-off of the constructor');
    }
    super.visitConstructorReference(node);
  }
}

class _Analysis {
  _Analysis(this.ir, this.unit, this.lineInfo, this.emit, this.file);

  final DartFileIR ir;
  final CompilationUnit unit;
  final LineInfo lineInfo;
  final SafetyEmit emit;
  final String file;

  final Set<int> _reported = <int>{};
  final Set<AstNode> _stopwatchBindings = <AstNode>{};
  final Set<AstNode> _timeBindings = <AstNode>{};

  /// The stopwatch [creation] makes: follow it to where it is bound.
  void stopwatchCreated(Expression creation) {
    _followStopwatchValue(_valueOf(creation), _stopwatchName(creation));
  }

  String _stopwatchName(AstNode node) {
    for (AstNode? cur = node.parent; cur != null; cur = cur.parent) {
      if (cur is VariableDeclaration) {
        return cur.name.lexeme;
      }
      if (cur is Statement || cur is FunctionBody) {
        break;
      }
    }
    return 'Stopwatch()';
  }

  /// [e] climbed past parentheses and cascade targets: the node whose value
  /// is the same object as [e]'s.
  Expression _valueOf(Expression e) {
    Expression cur = e;
    while (true) {
      final AstNode? parent = cur.parent;
      if (parent is ParenthesizedExpression) {
        cur = parent;
      } else if (parent is CascadeExpression && parent.target == cur) {
        cur = parent;
      } else if (parent is PostfixExpression && parent.operator.lexeme == '!') {
        cur = parent;
      } else {
        return cur;
      }
    }
  }

  /// [value] is a stopwatch object named [name] (for messages).
  void _followStopwatchValue(Expression value, String name) {
    final AstNode? parent = value.parent;
    if (parent is PrefixedIdentifier && parent.prefix == value) {
      if (_kElapsedGetters.contains(parent.identifier.name)) {
        _followTime(parent, name);
      }
      return;
    }
    if (parent is PropertyAccess && parent.target == value) {
      if (_kElapsedGetters.contains(parent.propertyName.name)) {
        _followTime(parent, name);
      }
      return;
    }
    if (parent is MethodInvocation && parent.target == value) {
      return; // start(), stop(), reset()
    }
    if (parent is ExpressionStatement || parent is InterpolationExpression) {
      return;
    }
    final _Binding? binding = _bindingAssigned(value);
    if (binding != null) {
      if (binding.isPublic) {
        leaves(value, name, 'a public variable other files can read');
        return;
      }
      if (_stopwatchBindings.add(binding.declaration)) {
        for (final Expression ref in _references(binding)) {
          _followStopwatchValue(_valueOf(ref), binding.name);
        }
      }
      return;
    }
    if (_isWrite(value)) {
      return;
    }
    leaves(value, name, _escapeKind(value));
  }

  /// [time] holds a time read from the stopwatch named [name].
  void _followTime(Expression time, String name) {
    Expression cur = time;
    while (true) {
      final AstNode? parent = cur.parent;
      switch (parent) {
        case final ParenthesizedExpression p:
          cur = p;
          continue;
        case final AsExpression p:
          cur = p;
          continue;
        case final AwaitExpression p:
          cur = p;
          continue;
        case final PrefixExpression p:
          cur = p;
          continue;
        case final PostfixExpression p when p.operator.lexeme == '!':
          cur = p;
          continue;
        case final PrefixedIdentifier p when p.prefix == cur:
          cur = p; // .inMilliseconds and other getters
          continue;
        case final PropertyAccess p when p.target == cur:
          cur = p;
          continue;
        case final MethodInvocation p when p.target == cur:
          if (p.methodName.name == 'compareTo') {
            _decides(p, name);
            return;
          }
          cur = p; // abs(), round(), toStringAsFixed() ...
          continue;
        case final BinaryExpression p:
          final String op = p.operator.lexeme;
          if (const <String>{'<', '<=', '>', '>='}.contains(op)) {
            _decides(p, name);
            return;
          }
          if (op == '==' || op == '!=') {
            final Expression other = p.leftOperand == cur
                ? p.rightOperand
                : p.leftOperand;
            if (other.unParenthesized is NullLiteral) {
              return; // a null check, not a time comparison
            }
            _decides(p, name);
            return;
          }
          if (const <String>{
            '+',
            '-',
            '*',
            '/',
            '~/',
            '%',
            '??',
          }.contains(op)) {
            cur = p;
            continue;
          }
          leaves(p, name, 'operator $op');
          return;
        case final ConditionalExpression p:
          if (p.condition == cur) {
            _decides(p, name);
            return;
          }
          cur = p;
          continue;
        case IsExpression() ||
            InterpolationExpression() ||
            ExpressionStatement():
          return;
        case final SwitchExpression p:
          _decides(p, name);
          return;
        case final SwitchStatement p:
          _decides(p, name);
          return;
        case final IndexExpression p:
          _decides(p, name);
          return;
        case final IfStatement p:
          _decides(p, name);
          return;
        case final WhileStatement p:
          _decides(p, name);
          return;
        case final DoStatement p:
          _decides(p, name);
          return;
        case final ForParts p:
          _decides(p, name);
          return;
        case final AssertStatement p:
          _decides(p, name);
          return;
        case final AssertInitializer p:
          _decides(p, name);
          return;
        case final NamedArgument p:
          final AstNode? args = p.parent;
          if (args is ArgumentList) {
            if (_followArgument(args)) {
              cur = args.parent! as Expression;
              continue;
            }
            return;
          }
          leaves(p, name, _escapeKind(cur));
          return;
        case final ArgumentList p:
          if (_followArgument(p)) {
            cur = p.parent! as Expression;
            continue;
          }
          return;
        default:
          final _Binding? binding = _bindingAssigned(cur);
          if (binding != null) {
            if (binding.isPublic) {
              leaves(cur, name, 'a public variable other files can read');
              return;
            }
            if (_timeBindings.add(binding.declaration)) {
              for (final Expression ref in _references(binding)) {
                _followTime(ref, name);
              }
            }
            return;
          }
          leaves(cur, name, _escapeKind(cur));
          return;
      }
    }
  }

  /// A time value is an argument in [args]. Returns true when the call only
  /// re-wraps it (`Duration(...)`, `max`, `min`) and the result goes on being
  /// followed. Other calls are not followed (a static limit, see the rule).
  bool _followArgument(ArgumentList args) {
    final AstNode? call = args.parent;
    if (call is MethodInvocation) {
      final Expression? target = call.realTarget;
      return _kValueCalls.contains(call.methodName.name) &&
          (target == null || target.toSource() == 'math');
    }
    return call is InstanceCreationExpression &&
        _kValueCalls.contains(call.constructorName.type.name.lexeme);
  }

  String _escapeKind(Expression e) {
    final AstNode? parent = e.parent;
    return switch (parent) {
      ReturnStatement() || ExpressionFunctionBody() => 'a return value',
      YieldStatement() => 'a yielded value',
      ListLiteral() ||
      SetOrMapLiteral() ||
      MapLiteralEntry() ||
      RecordLiteral() => 'a collection',
      AssignmentExpression() => 'an assignment this rule does not follow',
      ArgumentList() || NamedArgument() => 'an argument to a call',
      _ => 'an expression this rule does not follow',
    };
  }

  bool _isWrite(Expression e) {
    final AstNode? parent = e.parent;
    return parent is AssignmentExpression && parent.leftHandSide == e;
  }

  /// The variable [value] is stored in, when it is the initializer of a
  /// declaration or the right-hand side of an assignment to a local, a
  /// parameter, `this.x`, or a field or top-level variable of this file.
  _Binding? _bindingAssigned(Expression value) {
    final AstNode? parent = value.parent;
    if (parent is VariableDeclaration && parent.initializer == value) {
      return _bindingOfDeclaration(parent);
    }
    if (parent is ConstructorFieldInitializer && parent.expression == value) {
      return _fieldBinding(parent.fieldName.name, parent);
    }
    if (parent is AssignmentExpression && parent.rightHandSide == value) {
      final Expression lhs = parent.leftHandSide;
      if (lhs is SimpleIdentifier) {
        return _resolve(lhs);
      }
      if (lhs is PropertyAccess && lhs.target is ThisExpression) {
        return _fieldBinding(lhs.propertyName.name, parent);
      }
    }
    return null;
  }

  _Binding? _bindingOfDeclaration(VariableDeclaration declaration) {
    final AstNode? list = declaration.parent;
    final AstNode? holder = list?.parent;
    final String name = declaration.name.lexeme;
    if (holder is FieldDeclaration) {
      final AstNode? owner = holder.parent;
      if (owner == null) {
        return null;
      }
      return _Binding(
        name,
        declaration,
        owner,
        isPublic: !name.startsWith('_'),
      );
    }
    if (holder is TopLevelVariableDeclaration) {
      return _Binding(name, declaration, unit, isPublic: !name.startsWith('_'));
    }
    final FunctionBody? body = declaration.thisOrAncestorOfType<FunctionBody>();
    if (body == null) {
      return null;
    }
    return _Binding(name, declaration, body, isPublic: false);
  }

  _Binding? _fieldBinding(String name, AstNode from) {
    for (AstNode? cur = from; cur != null; cur = cur.parent) {
      final NodeList<ClassMember>? members = _membersOf(cur);
      if (members == null) {
        continue;
      }
      for (final ClassMember member in members) {
        if (member is FieldDeclaration) {
          for (final VariableDeclaration v in member.fields.variables) {
            if (v.name.lexeme == name) {
              return _Binding(name, v, cur, isPublic: !name.startsWith('_'));
            }
          }
        }
      }
      return null;
    }
    return null;
  }

  NodeList<ClassMember>? _membersOf(AstNode node) => switch (node) {
    ClassDeclaration(:final body) when body is BlockClassBody => body.members,
    MixinDeclaration(:final body) => body.members,
    EnumDeclaration(:final body) => body.members,
    ExtensionDeclaration(:final body) => body.members,
    ExtensionTypeDeclaration(:final body) when body is BlockClassBody =>
      body.members,
    _ => null,
  };

  /// The declaration [id] refers to, walking out through blocks, parameters,
  /// classes and the unit. Null when it names something else (a method, a
  /// type, an import) or nothing this file declares.
  _Binding? _resolve(SimpleIdentifier id) {
    final String name = id.name;
    AstNode child = id;
    for (AstNode? cur = id.parent; cur != null; child = cur, cur = cur.parent) {
      if (cur is Block) {
        for (final Statement s in cur.statements) {
          if (s.offset >= child.offset) {
            break;
          }
          if (s is VariableDeclarationStatement) {
            for (final VariableDeclaration v in s.variables.variables) {
              if (v.name.lexeme == name) {
                return _bindingOfDeclaration(v);
              }
            }
          }
          if (s is FunctionDeclarationStatement &&
              s.functionDeclaration.name.lexeme == name) {
            return null;
          }
        }
      }
      if (cur is ForStatement) {
        final ForLoopParts parts = cur.forLoopParts;
        if (parts is ForPartsWithDeclarations) {
          for (final VariableDeclaration v in parts.variables.variables) {
            if (v.name.lexeme == name) {
              return _bindingOfDeclaration(v);
            }
          }
        }
        if (parts is ForEachPartsWithDeclaration &&
            parts.loopVariable.name.lexeme == name) {
          return null;
        }
      }
      if (cur is CatchClause &&
          (cur.exceptionParameter?.name.lexeme == name ||
              cur.stackTraceParameter?.name.lexeme == name)) {
        return null;
      }
      final FormalParameterList? params = switch (cur) {
        FunctionExpression(:final parameters) => parameters,
        MethodDeclaration(:final parameters) => parameters,
        ConstructorDeclaration(:final parameters) => parameters,
        _ => null,
      };
      if (params != null) {
        for (final FormalParameter p in params.parameters) {
          if (p.name?.lexeme == name) {
            final FunctionBody? body = switch (cur) {
              FunctionExpression(:final body) => body,
              MethodDeclaration(:final body) => body,
              ConstructorDeclaration(:final body) => body,
              _ => null,
            };
            return body == null
                ? null
                : _Binding(name, p, body, isPublic: false);
          }
        }
      }
      final NodeList<ClassMember>? members = _membersOf(cur);
      if (members != null) {
        for (final ClassMember member in members) {
          if (member is FieldDeclaration) {
            for (final VariableDeclaration v in member.fields.variables) {
              if (v.name.lexeme == name) {
                return _Binding(name, v, cur, isPublic: !name.startsWith('_'));
              }
            }
          } else if (member is MethodDeclaration &&
              member.name.lexeme == name) {
            return null;
          }
        }
      }
      if (cur is CompilationUnit) {
        for (final CompilationUnitMember member in cur.declarations) {
          if (member is TopLevelVariableDeclaration) {
            for (final VariableDeclaration v in member.variables.variables) {
              if (v.name.lexeme == name) {
                return _bindingOfDeclaration(v);
              }
            }
          }
        }
        return null;
      }
    }
    return null;
  }

  /// Reads of [binding] in its scope: identifiers (or `this.x`) that resolve
  /// to its declaration, minus the places it is written.
  List<Expression> _references(_Binding binding) {
    final List<Expression> refs = <Expression>[];
    binding.scope.accept(
      _ReferenceFinder(binding.name, (SimpleIdentifier id) {
        final AstNode? parent = id.parent;
        final Expression ref;
        if (parent is PropertyAccess && parent.propertyName == id) {
          if (parent.target is! ThisExpression) {
            return;
          }
          ref = parent;
          if (_fieldBinding(id.name, parent)?.declaration !=
              binding.declaration) {
            return;
          }
        } else {
          if (_resolve(id)?.declaration != binding.declaration) {
            return;
          }
          ref = id;
        }
        if (!_isWrite(ref)) {
          refs.add(ref);
        }
      }),
    );
    return refs;
  }

  void _decides(AstNode at, String name) {
    _report(
      at,
      name,
      'decides',
      '`$name` is a real-time `Stopwatch`, and its elapsed time decides '
          '`${_snippet(at)}` here: a widget test’s fake clock cannot steer '
          'it, so the test passes or fails by machine speed; use '
          '`clock.stopwatch()` from package:clock (tyne-chat/tyne#1077)',
    );
  }

  void leaves(AstNode at, String name, String kind) {
    _report(
      at,
      name,
      'leaves',
      '`$name` is a real-time `Stopwatch`, and its elapsed time leaves here '
          'as $kind, where this rule cannot tell whether it decides '
          'behaviour: use `clock.stopwatch()` from package:clock if it does, '
          'or ignore with a reason if it is only measured (tyne-chat/tyne#1077)',
    );
  }

  String _snippet(AstNode node) {
    final String source = node.toSource();
    return source.length > 60 ? '${source.substring(0, 57)}...' : source;
  }

  void _report(AstNode at, String name, String kind, String message) {
    if (!_reported.add(at.offset)) {
      return;
    }
    final CharacterLocation loc = lineInfo.getLocation(at.offset);
    emit(
      linter: 'safety',
      rule: 'real-time-stopwatch',
      line: loc.lineNumber,
      col: loc.columnNumber,
      message: message,
      formatted:
          '$file:${loc.lineNumber}:${loc.columnNumber}: '
          '[real-time-stopwatch] $message',
      ignoreKinds: const <String>['safety-lint-ignore'],
      enclosing: ir.enclosingSymbol(at),
      symbol: name,
      target: kind,
    );
  }
}

/// Finds identifiers named [name] in reference positions: not a property
/// name, a method name, a named-argument label or a type.
class _ReferenceFinder extends RecursiveAstVisitor<void> {
  _ReferenceFinder(this.name, this.found);

  final String name;
  final void Function(SimpleIdentifier) found;

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    if (node.name != name) {
      return;
    }
    final AstNode? parent = node.parent;
    if (parent is PrefixedIdentifier && parent.identifier == node) {
      return;
    }
    if (parent is MethodInvocation && parent.methodName == node) {
      return;
    }
    if (parent is Label) {
      return;
    }
    if (parent is ConstructorFieldInitializer && parent.fieldName == node) {
      return; // `: _x = ...` writes the field
    }
    found(node);
  }
}
