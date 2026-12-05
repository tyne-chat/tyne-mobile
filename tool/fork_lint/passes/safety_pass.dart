// Fork: Stage 4 `safety` pass consuming shared `DartFileIR` (`ClassIR`,
// `GuardSemantics`, `enclosingSymbol`, `DirectiveTable`).
// Fork: CLI linter imports analyzer from transitive SDK deps.
// ignore_for_file: depend_on_referenced_packages

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/source/line_info.dart';

import '../ir.dart';
import '../production_subtypes.dart';
import '../rules.dart' show kAllSafetyRules;
import '../source_unit.dart';
import 'dispose_future_prover.dart';
import 'keepalive_build_once.dart';
import 'safety_roadmap_rules.dart' show runSafetyRoadmapPass;

export '../rules.dart' show kAllSafetyRules;

typedef SafetyEmit =
    bool Function({
      required String linter,
      required String rule,
      required int line,
      required int col,
      required String message,
      required String formatted,
      required List<String> ignoreKinds,
      String enclosing,
      String? symbol,
      String? target,
      List<int>? ignoreLines,
    });

final RegExp _chatPath = RegExp('(^|/)lib/features/chat/');
final RegExp _chatPanelOrListPath = RegExp(
  '(^|/)lib/features/chat/presentation/(pages/|widgets/(channel|messages)/)',
);
final RegExp _httpMethod = RegExp(
  r'^(get|post|put|patch|delete|head|fetch|request|getUri|postUri|putUri|patchUri|deleteUri)$',
);
final RegExp _repoNetworkVerb = RegExp(
  r'^(fetch|get|load|list|search|query|create|update|edit|delete|remove|send|add|put|patch|post|sync|ensure|resolve)\w*$',
);

Set<String> _collectFormalParamNames(FunctionBody body) {
  final Set<String> names = <String>{};
  final AstNode? parent = body.parent;
  final NodeList<FormalParameter>? params = parent is MethodDeclaration
      ? parent.parameters?.parameters
      : (parent is FunctionExpression ? parent.parameters?.parameters : null);
  if (params != null) {
    for (final FormalParameter p in params) {
      if (p is FieldFormalParameter || p is SuperFormalParameter) {
        continue;
      }
      final String? n = p.name?.lexeme;
      if (n != null && n.isNotEmpty) {
        names.add(n);
      }
    }
  }
  return names;
}

void _collectOnDisposeInvocationResets(
  MethodInvocation call,
  Map<String, MethodDeclaration> syncMethodsByName,
  Set<String> declaredFields,
  Set<String> enclosingShadows,
  Set<String> out,
) {
  if (call.methodName.name != 'onDispose' ||
      call.isNullAware ||
      call.argumentList.arguments.length != 1) {
    return;
  }
  final Argument rawArg = call.argumentList.arguments.single;
  final AstNode arg = rawArg is Expression ? rawArg.unParenthesized : rawArg;
  if (arg is FunctionExpression) {
    if (arg.body.keyword != null || arg.body.star != null) {
      return;
    }
    out.addAll(
      definitelyResetFieldsInBody(
        arg.body,
        syncMethodsByName,
        null,
        declaredFields,
        enclosingShadows,
      ),
    );
    return;
  }
  if (arg is Expression) {
    final bool isExplicitThis =
        (arg is PropertyAccess && arg.target is ThisExpression) ||
        (arg is PrefixedIdentifier && arg.prefix.name == 'this');
    final String? methodName = DartFileIR.fieldTargetName(arg);
    final bool shadowedLocal =
        !isExplicitThis &&
        methodName != null &&
        enclosingShadows.contains(methodName);
    final MethodDeclaration? helper = (methodName == null || shadowedLocal)
        ? null
        : syncMethodsByName[methodName];
    if (helper != null) {
      out.addAll(
        definitelyResetFieldsInBody(
          helper.body,
          syncMethodsByName,
          null,
          declaredFields,
        ),
      );
    }
  }
}

Set<String> _collectUnconditionalOnDisposeResets(
  DartFileIR ir,
  FunctionBody buildBody,
  Map<String, MethodDeclaration> methodsByName,
  Set<String> declaredFields,
) {
  final Set<String> reset = <String>{};
  if (buildBody is! BlockFunctionBody) {
    return reset;
  }
  final Map<String, MethodDeclaration> syncMethodsByName =
      <String, MethodDeclaration>{
        for (final MapEntry<String, MethodDeclaration> e
            in methodsByName.entries)
          if (!e.value.isStatic &&
              e.value.body.keyword == null &&
              e.value.body.star == null)
            e.key: e.value,
      };
  final Set<String> enclosingShadows = _collectFormalParamNames(buildBody);
  for (final Statement stmt in buildBody.block.statements) {
    if (stmt is VariableDeclarationStatement) {
      for (final VariableDeclaration v in stmt.variables.variables) {
        enclosingShadows.add(v.name.lexeme);
      }
    } else if (stmt is FunctionDeclarationStatement) {
      enclosingShadows.add(stmt.functionDeclaration.name.lexeme);
    } else if (stmt is PatternVariableDeclarationStatement) {
      final _DeclaredPatternNameCollector collector =
          _DeclaredPatternNameCollector(enclosingShadows);
      stmt.declaration.pattern.accept(collector);
    }
  }
  if (enclosingShadows.contains('ref')) {
    return reset;
  }
  // A reset counts only when nothing before its registration can throw and
  // end `build()` first (tyne-chat/tyne#976 F-008): the prologue may hold
  // other `ref.onDispose` registrations and inert statements, nothing else.
  for (final Statement stmt in buildBody.block.statements) {
    if (ir.containsSyncControlExitOrAwait(stmt)) {
      break;
    }
    if (_isInertPrologueStatement(stmt)) {
      continue;
    }
    if (stmt is! ExpressionStatement) {
      break;
    }
    final Expression expr = stmt.expression.unParenthesized;
    if (expr is MethodInvocation &&
        !expr.isNullAware &&
        expr.methodName.name == 'onDispose') {
      final Expression? target = expr.target?.unParenthesized;
      if (target is SimpleIdentifier && target.name == 'ref') {
        _collectOnDisposeInvocationResets(
          expr,
          syncMethodsByName,
          declaredFields,
          enclosingShadows,
          reset,
        );
        continue;
      }
    } else if (expr is CascadeExpression && !expr.isNullAware) {
      final Expression target = expr.target.unParenthesized;
      if (target is SimpleIdentifier && target.name == 'ref') {
        bool onlyRegistrations = true;
        for (final Expression section in expr.cascadeSections) {
          if (section is! MethodInvocation ||
              !section.isCascaded ||
              section.target != null ||
              section.isNullAware ||
              section.methodName.name != 'onDispose' ||
              ir.containsSyncControlExitOrAwait(section)) {
            onlyRegistrations = false;
            break;
          }
          _collectOnDisposeInvocationResets(
            section,
            syncMethodsByName,
            declaredFields,
            enclosingShadows,
            reset,
          );
        }
        if (onlyRegistrations) {
          continue;
        }
      }
    }
    break;
  }
  return reset;
}

/// Whether a statement in `build()`'s prologue cannot throw: a declaration of
/// locals initialized with inert values, a plain write of an inert value to a
/// local or field without a setter of its own, or `++`/`--` on an `int`
/// local or field. Writes are judged by their resolved element, so unresolved
/// code has no inert writes.
bool _isInertPrologueStatement(Statement parsed) {
  // The safety visitor walks the parse; elements live on the resolved twin.
  final Statement stmt = resolvedTwin(parsed) ?? parsed;
  if (stmt is EmptyStatement) {
    return true;
  }
  if (stmt is VariableDeclarationStatement) {
    return !stmt.variables.isLate &&
        stmt.variables.variables.every(
          (VariableDeclaration v) =>
              v.initializer == null || _isInertValue(v.initializer!),
        );
  }
  if (stmt is! ExpressionStatement) {
    return false;
  }
  final Expression e = stmt.expression.unParenthesized;
  if (e is AssignmentExpression) {
    return e.operator.type == TokenType.EQ &&
        _isPlainWrite(e.writeElement) &&
        _isInertValue(e.rightHandSide);
  }
  if (e is PrefixExpression || e is PostfixExpression) {
    final TokenType op = e is PrefixExpression
        ? e.operator.type
        : (e as PostfixExpression).operator.type;
    final CompoundAssignmentExpression c = e as CompoundAssignmentExpression;
    return (op == TokenType.PLUS_PLUS || op == TokenType.MINUS_MINUS) &&
        _isPlainWrite(c.writeElement) &&
        (c.readType?.isDartCoreInt ?? false);
  }
  return false;
}

/// A write that cannot run code: to a local, or through the implicit setter
/// of a field that is not `late final`.
bool _isPlainWrite(Element? element) {
  if (element is LocalVariableElement) {
    return !element.isLate;
  }
  if (element is SetterElement && element.isOriginVariable) {
    final PropertyInducingElement variable = element.variable;
    return !(variable.isLate && variable.isFinal);
  }
  return false;
}

/// A value whose evaluation cannot throw: a literal without interpolation, a
/// function literal, a `const` expression or resolved constant, a resolved
/// read of a non-`late` local or parameter, or a collection literal of such
/// values.
bool _isInertValue(Expression value) {
  final Expression v = value.unParenthesized;
  if (v is NullLiteral ||
      v is FunctionExpression ||
      v is BooleanLiteral ||
      v is IntegerLiteral ||
      v is DoubleLiteral ||
      v is SimpleStringLiteral) {
    return true;
  }
  if (v is InstanceCreationExpression) {
    return v.isConst;
  }
  if (v is ListLiteral) {
    return v.isConst ||
        v.elements.every(
          (CollectionElement e) => e is Expression && _isInertValue(e),
        );
  }
  if (v is SetOrMapLiteral) {
    return v.isConst ||
        v.elements.every(
          (CollectionElement e) =>
              (e is Expression && _isInertValue(e)) ||
              (e is MapLiteralEntry &&
                  _isInertValue(e.key) &&
                  _isInertValue(e.value)),
        );
  }
  final Element? element = switch (v) {
    SimpleIdentifier() => v.element,
    PrefixedIdentifier() => v.identifier.element,
    _ => null,
  };
  return (element is GetterElement && element.variable.isConst) ||
      (v is SimpleIdentifier &&
          ((element is LocalVariableElement && !element.isLate) ||
              element is FormalParameterElement));
}

final RegExp _buildScopedCollectionType = RegExp(
  r'^(Map|Set|List|Queue|HashMap|LinkedHashMap|HashSet|LinkedHashSet)\b',
);

class _ScopedDeclaredNameCollector extends RecursiveAstVisitor<void> {
  _ScopedDeclaredNameCollector(this.names, {this.descendIntoClosures = false});

  final Set<String> names;
  final bool descendIntoClosures;

  @override
  void visitVariableDeclaration(VariableDeclaration node) {
    if (node.parent?.parent is! FieldDeclaration &&
        node.parent?.parent is! TopLevelVariableDeclaration) {
      names.add(node.name.lexeme);
    }
    super.visitVariableDeclaration(node);
  }

  @override
  void visitDeclaredVariablePattern(DeclaredVariablePattern node) {
    names.add(node.name.lexeme);
    super.visitDeclaredVariablePattern(node);
  }

  @override
  void visitFunctionDeclaration(FunctionDeclaration node) {
    names.add(node.name.lexeme);
    if (descendIntoClosures) {
      super.visitFunctionDeclaration(node);
    }
  }

  @override
  void visitFunctionExpression(FunctionExpression node) {
    if (descendIntoClosures) {
      super.visitFunctionExpression(node);
    }
  }

  @override
  void visitCatchClause(CatchClause node) {
    final String? exc = node.exceptionParameter?.name.lexeme;
    if (exc != null && exc.isNotEmpty) {
      names.add(exc);
    }
    final String? st = node.stackTraceParameter?.name.lexeme;
    if (st != null && st.isNotEmpty) {
      names.add(st);
    }
    super.visitCatchClause(node);
  }

  @override
  void visitRegularFormalParameter(RegularFormalParameter node) {
    final String? n = node.name?.lexeme;
    if (n != null && n.isNotEmpty) {
      names.add(n);
    }
    super.visitRegularFormalParameter(node);
  }
}

String? _terminalIdentifierOfTarget(Expression expr) {
  final Expression cur = expr.unParenthesized;
  if (cur is SimpleIdentifier) {
    return cur.name;
  }
  if (cur is PrefixedIdentifier) {
    return cur.identifier.name;
  }
  if (cur is PropertyAccess) {
    return cur.propertyName.name;
  }
  return null;
}

ClassDeclaration? _enclosingClassNode(AstNode node) {
  AstNode? cur = node;
  while (cur != null) {
    if (cur is ClassDeclaration) {
      return cur;
    }
    cur = cur.parent;
  }
  return null;
}

bool _isInsideExtensionOrMixin(AstNode node) {
  AstNode? cur = node;
  while (cur != null) {
    if (cur is ExtensionDeclaration ||
        cur is ExtensionTypeDeclaration ||
        cur is MixinDeclaration) {
      return true;
    }
    cur = cur.parent;
  }
  return false;
}

/// Whether [other] may inherit [target]'s members, so an unqualified name in
/// it can mean [target]'s field (tyne-chat/tyne#976 F-010): by resolved
/// supertypes, all levels. Unresolved, through any chain of this unit's
/// classes, and whenever a chain leaves the unit (another library's class
/// can extend [target]).
bool _mayInheritFrom(ClassDeclaration other, ClassDeclaration target) {
  final InterfaceElement? targetElement = resolvedTwin(
    target,
  )?.declaredFragment?.element;
  final InterfaceElement? otherElement = resolvedTwin(
    other,
  )?.declaredFragment?.element;
  if (targetElement != null && otherElement != null) {
    return otherElement.allSupertypes.any(
      (InterfaceType t) => t.element == targetElement,
    );
  }
  final AstNode root = other.root;
  final Map<String, ClassDeclaration> unitClasses = <String, ClassDeclaration>{
    if (root is CompilationUnit)
      for (final ClassDeclaration d
          in root.declarations.whereType<ClassDeclaration>())
        d.namePart.typeName.lexeme: d,
  };
  final String targetName = target.namePart.typeName.lexeme;
  final Set<String> seen = <String>{};
  bool reaches(ClassDeclaration from) {
    for (final NamedType t in <NamedType>[
      ?from.extendsClause?.superclass,
      ...?from.withClause?.mixinTypes,
      ...?from.implementsClause?.interfaces,
    ]) {
      final String name = t.name.lexeme;
      if (name == targetName) {
        return true;
      }
      final ClassDeclaration? next = unitClasses[name];
      if (next == null) {
        return true;
      }
      if (seen.add(name) && reaches(next)) {
        return true;
      }
    }
    return false;
  }

  return reaches(other);
}

class _UnitFieldWriteInspector extends RecursiveAstVisitor<void> {
  _UnitFieldWriteInspector(
    this.classNode,
    this.className,
    this.fieldName, {
    required this.isBool,
  });

  final ClassDeclaration classNode;
  final String className;
  final String fieldName;
  final bool isBool;
  bool invalid = false;
  final List<AssignmentExpression> nonResetWrites = <AssignmentExpression>[];

  bool _isUnrelatedUnqualifiedWrite(AstNode site) {
    if (_isInsideExtensionOrMixin(site)) {
      return false;
    }
    final ClassDeclaration? enc = _enclosingClassNode(site);
    if (enc == null) {
      return true;
    }
    if (identical(enc, classNode)) {
      return false;
    }
    return !_mayInheritFrom(enc, classNode);
  }

  @override
  void visitAssignedVariablePattern(AssignedVariablePattern node) {
    if (node.name.lexeme == fieldName && !_isUnrelatedUnqualifiedWrite(node)) {
      invalid = true;
    }
    super.visitAssignedVariablePattern(node);
  }

  @override
  void visitForEachPartsWithIdentifier(ForEachPartsWithIdentifier node) {
    if (_terminalIdentifierOfTarget(node.identifier) == fieldName) {
      final bool isUnqualified =
          DartFileIR.fieldTargetName(node.identifier) == fieldName &&
          !(node.identifier is PropertyAccess &&
              (node.identifier as PropertyAccess).isCascaded);
      if (!isUnqualified || !_isUnrelatedUnqualifiedWrite(node)) {
        invalid = true;
      }
    }
    super.visitForEachPartsWithIdentifier(node);
  }

  @override
  void visitConstructorFieldInitializer(ConstructorFieldInitializer node) {
    if (node.fieldName.name == fieldName &&
        !_isUnrelatedUnqualifiedWrite(node)) {
      invalid = true;
    }
    super.visitConstructorFieldInitializer(node);
  }

  @override
  void visitFieldFormalParameter(FieldFormalParameter node) {
    if (node.name.lexeme == fieldName && !_isUnrelatedUnqualifiedWrite(node)) {
      invalid = true;
    }
    super.visitFieldFormalParameter(node);
  }

  @override
  void visitSuperFormalParameter(SuperFormalParameter node) {
    if (node.name.lexeme == fieldName && !_isUnrelatedUnqualifiedWrite(node)) {
      invalid = true;
    }
    super.visitSuperFormalParameter(node);
  }

  @override
  void visitPrefixExpression(PrefixExpression node) {
    final String op = node.operator.lexeme;
    if ((op == '++' || op == '--') &&
        _terminalIdentifierOfTarget(node.operand) == fieldName) {
      final bool isUnqualified =
          DartFileIR.fieldTargetName(node.operand) == fieldName &&
          !(node.operand is PropertyAccess &&
              (node.operand as PropertyAccess).isCascaded);
      if (!isUnqualified || !_isUnrelatedUnqualifiedWrite(node)) {
        invalid = true;
      }
    }
    super.visitPrefixExpression(node);
  }

  @override
  void visitPostfixExpression(PostfixExpression node) {
    final String op = node.operator.lexeme;
    if ((op == '++' || op == '--') &&
        _terminalIdentifierOfTarget(node.operand) == fieldName) {
      final bool isUnqualified =
          DartFileIR.fieldTargetName(node.operand) == fieldName &&
          !(node.operand is PropertyAccess &&
              (node.operand as PropertyAccess).isCascaded);
      if (!isUnqualified || !_isUnrelatedUnqualifiedWrite(node)) {
        invalid = true;
      }
    }
    super.visitPostfixExpression(node);
  }

  @override
  void visitAssignmentExpression(AssignmentExpression node) {
    final Expression lhs = node.leftHandSide.unParenthesized;
    if (_terminalIdentifierOfTarget(lhs) == fieldName) {
      final bool isCascaded = lhs is PropertyAccess && lhs.isCascaded;
      final bool isSelfTarget =
          !isCascaded && DartFileIR.fieldTargetName(lhs) == fieldName;
      if (!isSelfTarget) {
        invalid = true;
      } else if (identical(_enclosingClassNode(node), classNode) &&
          !_isInsideExtensionOrMixin(node)) {
        if (node.operator.lexeme != '=') {
          invalid = true;
        } else {
          final bool isReset = isBool
              ? _isFalseLiteral(node.rightHandSide)
              : _isNullLiteral(node.rightHandSide);
          if (!isReset) {
            nonResetWrites.add(node);
          }
        }
      } else if (!_isUnrelatedUnqualifiedWrite(node)) {
        invalid = true;
      }
    }
    super.visitAssignmentExpression(node);
  }
}

/// `_field?.cancel()` that cannot throw before the reset after it runs: the
/// field only ever holds a subscription to a broadcast-derived SDK stream
/// (tyne-chat/tyne#976 F-009, F-028). Other teardown calls (`close()`,
/// `dispose()`, `stop()`, or `cancel()` on anything else) can throw first.
bool _isDirectNullAwareFieldTeardown(MethodInvocation call, String fieldName) {
  if (!call.isNullAware ||
      call.isCascaded ||
      call.argumentList.arguments.isNotEmpty ||
      call.methodName.name != 'cancel') {
    return false;
  }
  final Expression? target = call.target?.unParenthesized;
  final MethodInvocation? resolved = resolvedTwin(call);
  return target != null &&
      DartFileIR.fieldTargetName(target) == fieldName &&
      resolved != null &&
      DisposeFutureProver.shared.provesCancelCannotThrow(resolved);
}

bool _isSafePreResetOnDisposeExpr(
  Expression expr,
  String fieldName,
  ClassIR classIR,
  Set<String> localShadows,
) {
  final Expression cur = expr.unParenthesized;
  if (cur is MethodInvocation) {
    if (_isDirectNullAwareFieldTeardown(cur, fieldName)) {
      return true;
    }
    if (!cur.isNullAware &&
        !cur.isCascaded &&
        cur.target == null &&
        cur.methodName.name == 'unawaited' &&
        cur.argumentList.arguments.length == 1 &&
        !localShadows.contains('unawaited') &&
        !classIR.methodsByName.containsKey('unawaited')) {
      final Argument innerArg = cur.argumentList.arguments.single;
      if (innerArg is Expression) {
        final Expression unwrappedInner = innerArg.unParenthesized;
        return unwrappedInner is MethodInvocation &&
            _isDirectNullAwareFieldTeardown(unwrappedInner, fieldName);
      }
    }
    return false;
  }
  if (cur is FunctionExpressionInvocation &&
      cur.typeArguments == null &&
      cur.argumentList.arguments.length == 1 &&
      !localShadows.contains('unawaited') &&
      !classIR.methodsByName.containsKey('unawaited')) {
    final Expression fn = cur.function.unParenthesized;
    if (fn is SimpleIdentifier && fn.name == 'unawaited') {
      final Argument innerArg = cur.argumentList.arguments.single;
      if (innerArg is Expression) {
        final Expression unwrappedInner = innerArg.unParenthesized;
        return unwrappedInner is MethodInvocation &&
            _isDirectNullAwareFieldTeardown(unwrappedInner, fieldName);
      }
    }
  }
  return false;
}

bool _onDisposeBlockSafelyResetsField(
  Block block,
  ClassIR classIR,
  String fieldName,
  Set<String> localShadows, {
  required bool isBool,
}) {
  for (final Statement stmt in block.statements) {
    if (stmt is EmptyStatement) {
      continue;
    }
    if (stmt is ExpressionStatement) {
      final Expression expr = stmt.expression.unParenthesized;
      if (expr is AssignmentExpression &&
          _isResetAssignmentForKind(expr, fieldName, isBool: isBool)) {
        return true;
      }
      if (!isBool &&
          _isSafePreResetOnDisposeExpr(
            expr,
            fieldName,
            classIR,
            localShadows,
          )) {
        continue;
      }
      return false;
    }
    if (stmt is VariableDeclarationStatement && !stmt.variables.isLate) {
      bool allCapturesSafe = true;
      for (final VariableDeclaration v in stmt.variables.variables) {
        final Expression? init = v.initializer?.unParenthesized;
        if (init != null && DartFileIR.fieldTargetName(init) != fieldName) {
          allCapturesSafe = false;
          break;
        }
      }
      if (allCapturesSafe) {
        continue;
      }
      return false;
    }
    if (stmt is TryStatement && stmt.finallyBlock != null) {
      return _onDisposeBlockSafelyResetsField(
        stmt.finallyBlock!,
        classIR,
        fieldName,
        localShadows,
        isBool: isBool,
      );
    }
    return false;
  }
  return false;
}

bool _onDisposeBodySafelyResetsField(
  FunctionBody body,
  ClassIR classIR,
  String fieldName,
  Set<String> localShadows, {
  required bool isBool,
}) {
  if (body.keyword != null || body.star != null) {
    return false;
  }
  if (body is ExpressionFunctionBody) {
    final Expression expr = body.expression.unParenthesized;
    return expr is AssignmentExpression &&
        _isResetAssignmentForKind(expr, fieldName, isBool: isBool);
  }
  if (body is BlockFunctionBody) {
    return _onDisposeBlockSafelyResetsField(
      body.block,
      classIR,
      fieldName,
      localShadows,
      isBool: isBool,
    );
  }
  return false;
}

Set<String> _collectSyncBodyDeclaredNames(
  MethodDeclaration method, {
  bool includeOwnParams = true,
}) {
  final Set<String> names = <String>{};
  if (includeOwnParams) {
    for (final FormalParameter p
        in method.parameters?.parameters ?? const <FormalParameter>[]) {
      if (p is FieldFormalParameter || p is SuperFormalParameter) {
        continue;
      }
      final String? n = p.name?.lexeme;
      if (n != null && n.isNotEmpty) {
        names.add(n);
      }
    }
  }
  method.body.accept(_ScopedDeclaredNameCollector(names));
  return names;
}

Set<String> _collectClosureDeclaredNames(FunctionExpression closure) {
  final Set<String> names = <String>{};
  for (final FormalParameter p
      in closure.parameters?.parameters ?? const <FormalParameter>[]) {
    if (p is FieldFormalParameter || p is SuperFormalParameter) {
      continue;
    }
    final String? n = p.name?.lexeme;
    if (n != null && n.isNotEmpty) {
      names.add(n);
    }
  }
  closure.body.accept(
    _ScopedDeclaredNameCollector(names, descendIntoClosures: true),
  );
  return names;
}

bool _isSyncBuildBlockWrite(
  AssignmentExpression assignment,
  MethodDeclaration buildMethod,
) {
  AstNode? stmt = assignment.parent;
  while (stmt is ParenthesizedExpression) {
    stmt = stmt.parent;
  }
  if (stmt is! ExpressionStatement) {
    return false;
  }
  final AstNode? block = stmt.parent;
  if (block is! Block) {
    return false;
  }
  AstNode? cur = block;
  while (cur != null && !identical(cur, buildMethod.body)) {
    if (cur is ClassDeclaration ||
        (cur is MethodDeclaration && !identical(cur, buildMethod)) ||
        cur is ConstructorDeclaration ||
        cur is FunctionExpression ||
        cur is FunctionDeclaration ||
        cur is WhileStatement ||
        cur is DoStatement ||
        cur is ForStatement ||
        cur is ForElement ||
        cur is CatchClause ||
        cur is SwitchExpression) {
      return false;
    }
    cur = cur.parent;
  }
  return identical(cur, buildMethod.body);
}

bool _onDisposeInvocationResetsField(
  MethodInvocation call,
  ClassIR classIR,
  Map<String, MethodDeclaration> followable,
  String fieldName,
  Set<String> buildShadows, {
  required bool isBool,
}) {
  if (call.methodName.name != 'onDispose' ||
      call.isNullAware ||
      call.argumentList.arguments.length != 1) {
    return false;
  }
  final Argument rawArg = call.argumentList.arguments.single;
  final AstNode arg = rawArg is Expression ? rawArg.unParenthesized : rawArg;
  if (arg is FunctionExpression) {
    final Set<String> closureNames = _collectClosureDeclaredNames(arg);
    if (closureNames.contains(fieldName)) {
      return false;
    }
    return _onDisposeBodySafelyResetsField(
      arg.body,
      classIR,
      fieldName,
      <String>{...buildShadows, ...closureNames},
      isBool: isBool,
    );
  }
  if (arg is Expression) {
    final bool isExplicitThis =
        (arg is PropertyAccess && arg.target is ThisExpression) ||
        (arg is PrefixedIdentifier && arg.prefix.name == 'this');
    final String? helperName = DartFileIR.fieldTargetName(arg);
    if (helperName == null) {
      return false;
    }
    if (!isExplicitThis && buildShadows.contains(helperName)) {
      return false;
    }
    // A helper a subclass could override is not followed
    // (tyne-chat/tyne#976 F-025).
    final MethodDeclaration? helper = followable[helperName];
    if (helper == null ||
        helper.isStatic ||
        helper.body is! BlockFunctionBody ||
        helper.body.keyword != null ||
        helper.body.star != null) {
      return false;
    }
    final Set<String> helperShadows = _collectSyncBodyDeclaredNames(helper);
    if (helperShadows.contains(fieldName)) {
      return false;
    }
    return _onDisposeBodySafelyResetsField(
      helper.body,
      classIR,
      fieldName,
      helperShadows,
      isBool: isBool,
    );
  }
  return false;
}

bool _statementIsBuildScopedOnDisposeReset(
  Statement stmt,
  ClassIR classIR,
  Map<String, MethodDeclaration> followable,
  String fieldName,
  Set<String> buildShadows, {
  required bool isBool,
}) {
  if (stmt is! ExpressionStatement) {
    return false;
  }
  final Expression expr = stmt.expression.unParenthesized;
  if (expr is MethodInvocation && !expr.isNullAware && !expr.isCascaded) {
    final Expression? target = expr.target?.unParenthesized;
    if (target is SimpleIdentifier && target.name == 'ref') {
      return _onDisposeInvocationResetsField(
        expr,
        classIR,
        followable,
        fieldName,
        buildShadows,
        isBool: isBool,
      );
    }
  } else if (expr is CascadeExpression &&
      !expr.isNullAware &&
      expr.cascadeSections.isNotEmpty) {
    final Expression target = expr.target.unParenthesized;
    if (target is SimpleIdentifier && target.name == 'ref') {
      final Expression firstSection = expr.cascadeSections.first;
      return firstSection is MethodInvocation &&
          firstSection.isCascaded &&
          firstSection.target == null &&
          !firstSection.isNullAware &&
          _onDisposeInvocationResetsField(
            firstSection,
            classIR,
            followable,
            fieldName,
            buildShadows,
            isBool: isBool,
          );
    }
  }
  return false;
}

bool _hasOnlyGeneratedPartDirectives(CompilationUnit unit) {
  for (final Directive d in unit.directives) {
    if (d is PartOfDirective) {
      return false;
    }
    if (d is PartDirective) {
      final String? uri = d.uri.stringValue;
      if (uri == null ||
          (!uri.endsWith('.g.dart') && !uri.endsWith('.freezed.dart'))) {
        return false;
      }
    }
  }
  return true;
}

bool _isBuildScopedOnDisposeField(
  DartFileIR ir,
  MethodDeclaration buildMethod,
  ClassIR classIR,
  Map<String, MethodDeclaration> followable,
  VariableDeclaration field,
  String fieldName,
  String? typeSrc,
  ClassFieldUsage? usage,
) {
  final CompilationUnit? compUnit = ir.sourceUnit.unit;
  if (compUnit == null ||
      !fieldName.startsWith('_') ||
      !_hasOnlyGeneratedPartDirectives(compUnit)) {
    return false;
  }
  final FunctionBody buildBody = buildMethod.body;
  if (buildBody is! BlockFunctionBody ||
      buildBody.keyword != null ||
      buildBody.star != null) {
    return false;
  }
  final AstNode? declList = field.parent;
  if (declList is! VariableDeclarationList ||
      declList.isFinal ||
      declList.isLate) {
    return false;
  }
  final AstNode? fieldDecl = declList.parent;
  if (fieldDecl is FieldDeclaration && fieldDecl.isStatic) {
    return false;
  }
  for (final MethodDeclaration m
      in classIR.node.body.childEntities.whereType<MethodDeclaration>()) {
    if ((m.isSetter || m.isGetter) && m.name.lexeme == fieldName) {
      return false;
    }
  }

  final bool isBool =
      typeSrc == 'bool' &&
      field.initializer != null &&
      _isFalseLiteral(field.initializer!);
  final bool isNullable =
      typeSrc != null &&
      typeSrc.endsWith('?') &&
      !_buildScopedCollectionType.hasMatch(typeSrc) &&
      (field.initializer == null || _isNullLiteral(field.initializer!));
  if (!isBool && !isNullable) {
    return false;
  }

  if (usage == null ||
      usage.increments != 0 ||
      usage.decrements != 0 ||
      usage.assignments.isEmpty) {
    return false;
  }

  final _UnitFieldWriteInspector unitWrites = _UnitFieldWriteInspector(
    classIR.node,
    classIR.name,
    fieldName,
    isBool: isBool,
  );
  compUnit.accept(unitWrites);
  if (unitWrites.invalid || unitWrites.nonResetWrites.length != 1) {
    return false;
  }

  final Set<String> buildShadows = _collectSyncBodyDeclaredNames(buildMethod);
  if (buildShadows.contains('ref') || buildShadows.contains(fieldName)) {
    return false;
  }

  final AssignmentExpression write = unitWrites.nonResetWrites.single;
  if (!_isSyncBuildBlockWrite(write, buildMethod)) {
    return false;
  }

  AstNode? writeStmt = write.parent;
  while (writeStmt is ParenthesizedExpression) {
    writeStmt = writeStmt.parent;
  }
  if (writeStmt is! ExpressionStatement || writeStmt.parent is! Block) {
    return false;
  }
  final Block block = writeStmt.parent! as Block;
  final int idx = block.statements.indexOf(writeStmt);
  if (idx == -1) {
    return false;
  }

  int i = idx + 1;
  while (i < block.statements.length && block.statements[i] is EmptyStatement) {
    i++;
  }
  return i < block.statements.length &&
      _statementIsBuildScopedOnDisposeReset(
        block.statements[i],
        classIR,
        followable,
        fieldName,
        buildShadows,
        isBool: isBool,
      );
}

bool _isFalseLiteral(Expression expr) {
  final Expression unwrapped = expr.unParenthesized;
  return unwrapped is BooleanLiteral && !unwrapped.value;
}

bool _isTrueLiteral(Expression expr) {
  final Expression unwrapped = expr.unParenthesized;
  return unwrapped is BooleanLiteral && unwrapped.value;
}

bool _isNullLiteral(Expression expr) => expr.unParenthesized is NullLiteral;

bool _isResetAssignmentForKind(
  AssignmentExpression node,
  String fieldName, {
  required bool isBool,
}) {
  if (DartFileIR.fieldTargetName(node.leftHandSide) != fieldName ||
      node.operator.lexeme != '=') {
    return false;
  }
  return isBool
      ? _isFalseLiteral(node.rightHandSide)
      : _isNullLiteral(node.rightHandSide);
}

bool _isNullableFutureType(String? typeSrc) =>
    typeSrc != null &&
    (typeSrc == 'Future?' ||
        (typeSrc.startsWith('Future<') && typeSrc.endsWith('?')));

bool _isNonNullFutureType(String? typeSrc) =>
    typeSrc != null &&
    (typeSrc == 'Future' ||
        (typeSrc.startsWith('Future<') && !typeSrc.endsWith('?')));

bool _isFutureValueInitializer(Expression? init) {
  if (init == null) {
    return false;
  }
  final Expression unwrapped = init.unParenthesized;
  if (unwrapped is MethodInvocation && unwrapped.methodName.name == 'value') {
    final String? targetSrc = unwrapped.target?.toSource();
    return targetSrc != null &&
        (targetSrc == 'Future' || targetSrc.startsWith('Future<'));
  }
  if (unwrapped is InstanceCreationExpression) {
    final String nameSrc = unwrapped.constructorName.toSource();
    return nameSrc == 'Future.value' || nameSrc.startsWith('Future<');
  }
  return false;
}

bool _isPureMonotonicIntCounter(
  VariableDeclaration field,
  String? typeSrc,
  ClassFieldUsage? usage,
) {
  if (typeSrc != 'int' || field.initializer is! IntegerLiteral) {
    return false;
  }
  return usage != null &&
      usage.increments >= 1 &&
      usage.decrements == 0 &&
      usage.assignments.isEmpty &&
      usage.methodResets == 0 &&
      !usage.hasNonFenceRead;
}

bool _isIdentityComparisonWithField(
  Expression cond,
  String fieldName,
  String localVarName,
) {
  final Expression unwrapped = cond.unParenthesized;
  if (unwrapped is MethodInvocation &&
      unwrapped.target == null &&
      unwrapped.methodName.name == 'identical' &&
      unwrapped.argumentList.arguments.length == 2) {
    final Argument a0 = unwrapped.argumentList.arguments[0];
    final Argument a1 = unwrapped.argumentList.arguments[1];
    if (a0 is Expression && a1 is Expression) {
      final String? n0 = DartFileIR.fieldTargetName(a0.unParenthesized);
      final String? n1 = DartFileIR.fieldTargetName(a1.unParenthesized);
      if ((n0 == fieldName && n1 == localVarName) ||
          (n1 == fieldName && n0 == localVarName)) {
        return true;
      }
    }
  }
  if (unwrapped is BinaryExpression && unwrapped.operator.lexeme == '==') {
    final String? l = DartFileIR.fieldTargetName(
      unwrapped.leftOperand.unParenthesized,
    );
    final String? r = DartFileIR.fieldTargetName(
      unwrapped.rightOperand.unParenthesized,
    );
    return (l == fieldName && r == localVarName) ||
        (r == fieldName && l == localVarName);
  }
  return false;
}

bool _blockUnconditionallyResetsField(
  DartFileIR ir,
  Block block,
  String fieldName, {
  required bool isBool,
  String? matchLocalVar,
}) {
  for (final Statement stmt in block.statements) {
    if (stmt is ExpressionStatement) {
      final Expression expr = stmt.expression.unParenthesized;
      if (expr is AssignmentExpression &&
          _isResetAssignmentForKind(expr, fieldName, isBool: isBool)) {
        return true;
      }
    }
    if (stmt is IfStatement &&
        !isBool &&
        matchLocalVar != null &&
        stmt.elseStatement == null &&
        _isIdentityComparisonWithField(
          stmt.expression,
          fieldName,
          matchLocalVar,
        )) {
      final Statement thenStmt = stmt.thenStatement;
      if (thenStmt is Block &&
          _blockUnconditionallyResetsField(
            ir,
            thenStmt,
            fieldName,
            isBool: false,
            matchLocalVar: matchLocalVar,
          )) {
        return true;
      }
      if (thenStmt is ExpressionStatement &&
          thenStmt.expression.unParenthesized is AssignmentExpression &&
          _isResetAssignmentForKind(
            thenStmt.expression.unParenthesized as AssignmentExpression,
            fieldName,
            isBool: false,
          )) {
        return true;
      }
    }
    if (stmt is TryStatement &&
        stmt.finallyBlock != null &&
        _blockUnconditionallyResetsField(
          ir,
          stmt.finallyBlock!,
          fieldName,
          isBool: isBool,
          matchLocalVar: matchLocalVar,
        )) {
      return true;
    }
    if (ir.containsSyncControlExitOrAwait(stmt)) {
      return false;
    }
  }
  return false;
}

bool _isProtectedByFinallyReset(
  DartFileIR ir,
  AssignmentExpression assignment,
  String fieldName, {
  required bool isBool,
}) {
  AstNode? cur = assignment.parent;
  AstNode child = assignment;
  while (cur != null && cur is! FunctionBody && cur is! ClassDeclaration) {
    if (cur is TryStatement &&
        identical(cur.body, child) &&
        cur.finallyBlock != null &&
        _blockUnconditionallyResetsField(
          ir,
          cur.finallyBlock!,
          fieldName,
          isBool: isBool,
        )) {
      return true;
    }
    child = cur;
    cur = cur.parent;
  }

  final AstNode? stmt = assignment.parent;
  final AstNode? block = stmt?.parent;
  if (stmt is! ExpressionStatement || block is! Block) {
    return false;
  }
  final int index = block.statements.indexOf(stmt);
  if (index == -1) {
    return false;
  }
  for (int i = index + 1; i < block.statements.length; i++) {
    final Statement nextStmt = block.statements[i];
    if (nextStmt is TryStatement &&
        nextStmt.finallyBlock != null &&
        _blockUnconditionallyResetsField(
          ir,
          nextStmt.finallyBlock!,
          fieldName,
          isBool: isBool,
        )) {
      return true;
    }
    if (ir.containsSyncControlExitOrAwait(nextStmt)) {
      return false;
    }
  }
  return false;
}

bool _isTryFinallyScopedMutex(
  DartFileIR ir,
  VariableDeclaration field,
  String fieldName,
  String? typeSrc,
  ClassFieldUsage? usage,
) {
  final bool isBool =
      typeSrc == 'bool' &&
      field.initializer != null &&
      _isFalseLiteral(field.initializer!);
  final bool isFuture =
      _isNullableFutureType(typeSrc) &&
      (field.initializer == null || _isNullLiteral(field.initializer!));
  if (!isBool && !isFuture) {
    return false;
  }
  if (usage == null ||
      usage.increments > 0 ||
      usage.decrements > 0 ||
      usage.methodResets > 0 ||
      usage.assignments.isEmpty) {
    return false;
  }
  int nonResetWrites = 0;
  for (final AssignmentExpression a in usage.assignments) {
    if (a.operator.lexeme != '=') {
      return false;
    }
    final bool isReset = isBool
        ? _isFalseLiteral(a.rightHandSide)
        : _isNullLiteral(a.rightHandSide);
    if (isReset) {
      continue;
    }
    nonResetWrites++;
    if (!_isProtectedByFinallyReset(ir, a, fieldName, isBool: isBool)) {
      return false;
    }
  }
  return nonResetWrites >= 1;
}

class _LocalVarInitCollector extends RecursiveAstVisitor<void> {
  final Map<String, Expression> initializers = <String, Expression>{};

  @override
  void visitFunctionExpression(FunctionExpression node) {}

  @override
  void visitVariableDeclaration(VariableDeclaration node) {
    if (node.initializer != null) {
      initializers[node.name.lexeme] = node.initializer!;
    }
    super.visitVariableDeclaration(node);
  }
}

Map<String, Expression> _collectBodyLocalInitializers(
  AssignmentExpression node,
) {
  final FunctionBody? body = node.thisOrAncestorOfType<FunctionBody>();
  if (body == null) {
    return const <String, Expression>{};
  }
  final _LocalVarInitCollector collector = _LocalVarInitCollector();
  body.visitChildren(collector);
  return collector.initializers;
}

bool _expressionChainsFromField(
  Expression expr,
  String fieldName,
  Map<String, Expression> localInits,
  Set<String> visitedLocals, {
  required bool sawCombinator,
}) {
  final Expression unwrapped = expr.unParenthesized;
  if (unwrapped is MethodInvocation) {
    final String name = unwrapped.methodName.name;
    final Expression? target = unwrapped.target;
    if (target != null &&
        (name == 'then' || name == 'catchError' || name == 'whenComplete')) {
      return _expressionChainsFromField(
        target,
        fieldName,
        localInits,
        visitedLocals,
        sawCombinator: true,
      );
    }
    return false;
  }
  final String? targetName = DartFileIR.fieldTargetName(unwrapped);
  if (targetName == fieldName && sawCombinator) {
    return true;
  }
  if (unwrapped is SimpleIdentifier &&
      localInits.containsKey(unwrapped.name) &&
      visitedLocals.add(unwrapped.name)) {
    return _expressionChainsFromField(
      localInits[unwrapped.name]!,
      fieldName,
      localInits,
      visitedLocals,
      sawCombinator: sawCombinator,
    );
  }
  return false;
}

bool _isSequentialFutureQueue(
  VariableDeclaration field,
  String fieldName,
  String? typeSrc,
  ClassFieldUsage? usage,
) {
  if (!_isNonNullFutureType(typeSrc) ||
      !_isFutureValueInitializer(field.initializer)) {
    return false;
  }
  if (usage == null ||
      usage.increments > 0 ||
      usage.decrements > 0 ||
      usage.methodResets > 0 ||
      usage.assignments.isEmpty) {
    return false;
  }
  for (final AssignmentExpression a in usage.assignments) {
    if (a.operator.lexeme != '=') {
      return false;
    }
    final Map<String, Expression> localInits = _collectBodyLocalInitializers(a);
    if (!_expressionChainsFromField(
      a.rightHandSide,
      fieldName,
      localInits,
      <String>{},
      sawCombinator: false,
    )) {
      return false;
    }
  }
  return true;
}

class _WhenCompleteCallFinder extends RecursiveAstVisitor<void> {
  _WhenCompleteCallFinder({this.requiredTargetName});

  final String? requiredTargetName;
  final List<MethodInvocation> matches = <MethodInvocation>[];

  @override
  void visitFunctionExpression(FunctionExpression node) {}

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (node.methodName.name == 'whenComplete' &&
        node.argumentList.arguments.isNotEmpty &&
        node.argumentList.arguments.first is FunctionExpression) {
      if (requiredTargetName == null ||
          DartFileIR.fieldTargetName(node.target?.unParenthesized) ==
              requiredTargetName) {
        matches.add(node);
      }
    }
    super.visitMethodInvocation(node);
  }
}

bool _whenCompleteClosureResetsField(
  DartFileIR ir,
  FunctionExpression callback,
  String fieldName, {
  required bool isBool,
  String? matchLocalVar,
}) {
  final FunctionBody body = callback.body;
  if (body is BlockFunctionBody) {
    return _blockUnconditionallyResetsField(
      ir,
      body.block,
      fieldName,
      isBool: isBool,
      matchLocalVar: matchLocalVar,
    );
  }
  if (body is ExpressionFunctionBody) {
    final Expression expr = body.expression.unParenthesized;
    return expr is AssignmentExpression &&
        _isResetAssignmentForKind(expr, fieldName, isBool: isBool);
  }
  return false;
}

bool _isWhenCompleteWorkerBool(
  DartFileIR ir,
  VariableDeclaration field,
  String fieldName,
  String? typeSrc,
  ClassFieldUsage? usage,
) {
  if (typeSrc != 'bool' ||
      field.initializer == null ||
      !_isFalseLiteral(field.initializer!)) {
    return false;
  }
  if (usage == null ||
      usage.increments > 0 ||
      usage.decrements > 0 ||
      usage.methodResets > 0 ||
      usage.assignments.isEmpty) {
    return false;
  }
  int nonResetWrites = 0;
  for (final AssignmentExpression a in usage.assignments) {
    if (a.operator.lexeme != '=') {
      return false;
    }
    if (_isFalseLiteral(a.rightHandSide)) {
      continue;
    }
    if (!_isTrueLiteral(a.rightHandSide)) {
      return false;
    }
    nonResetWrites++;
    final AstNode? stmt = a.parent;
    final AstNode? block = stmt?.parent;
    if (stmt is! ExpressionStatement || block is! Block) {
      return false;
    }
    final int idx = block.statements.indexOf(stmt);
    if (idx == -1) {
      return false;
    }
    bool found = false;
    for (int i = idx + 1; i < block.statements.length; i++) {
      final Statement nextStmt = block.statements[i];
      final _WhenCompleteCallFinder finder = _WhenCompleteCallFinder();
      nextStmt.accept(finder);
      for (final MethodInvocation call in finder.matches) {
        final FunctionExpression cb =
            call.argumentList.arguments.first as FunctionExpression;
        if (_whenCompleteClosureResetsField(ir, cb, fieldName, isBool: true)) {
          found = true;
          break;
        }
      }
      if (found) {
        break;
      }
      if (ir.containsSyncControlExitOrAwait(nextStmt)) {
        return false;
      }
    }
    if (!found) {
      return false;
    }
  }
  return nonResetWrites >= 1;
}

bool _isWhenCompleteWorkerField(
  DartFileIR ir,
  VariableDeclaration field,
  String fieldName,
  String? typeSrc,
  ClassFieldUsage? usage,
  Set<String> verifiedBoolWorkers,
) {
  if (_isWhenCompleteWorkerBool(ir, field, fieldName, typeSrc, usage)) {
    return true;
  }
  if (usage == null ||
      usage.increments > 0 ||
      usage.decrements > 0 ||
      usage.methodResets > 0 ||
      usage.assignments.isEmpty) {
    return false;
  }

  final bool isNullableFuture =
      _isNullableFutureType(typeSrc) &&
      (field.initializer == null || _isNullLiteral(field.initializer!));
  if (isNullableFuture) {
    int nonResetWrites = 0;
    for (final AssignmentExpression a in usage.assignments) {
      if (a.operator.lexeme != '=') {
        return false;
      }
      if (_isNullLiteral(a.rightHandSide)) {
        continue;
      }
      nonResetWrites++;
      final Expression rhs = a.rightHandSide.unParenthesized;
      if (rhs is MethodInvocation &&
          rhs.methodName.name == 'whenComplete' &&
          rhs.argumentList.arguments.isNotEmpty &&
          rhs.argumentList.arguments.first is FunctionExpression) {
        final FunctionExpression cb =
            rhs.argumentList.arguments.first as FunctionExpression;
        if (_whenCompleteClosureResetsField(ir, cb, fieldName, isBool: false)) {
          continue;
        }
      }
      if (rhs is SimpleIdentifier &&
          a.parent is ExpressionStatement &&
          a.parent!.parent is Block) {
        final Block block = a.parent!.parent! as Block;
        final int idx = block.statements.indexOf(a.parent! as Statement);
        if (idx != -1) {
          bool found = false;
          for (int i = idx + 1; i < block.statements.length; i++) {
            final Statement nextStmt = block.statements[i];
            final _WhenCompleteCallFinder finder = _WhenCompleteCallFinder(
              requiredTargetName: rhs.name,
            );
            nextStmt.accept(finder);
            for (final MethodInvocation call in finder.matches) {
              final FunctionExpression cb =
                  call.argumentList.arguments.first as FunctionExpression;
              if (_whenCompleteClosureResetsField(
                ir,
                cb,
                fieldName,
                isBool: false,
                matchLocalVar: rhs.name,
              )) {
                found = true;
                break;
              }
            }
            if (found) {
              break;
            }
            if (ir.containsSyncControlExitOrAwait(nextStmt)) {
              return false;
            }
          }
          if (found) {
            continue;
          }
        }
      }
      return false;
    }
    return nonResetWrites >= 1;
  }

  final bool isNonNullFuture =
      _isNonNullFutureType(typeSrc) &&
      _isFutureValueInitializer(field.initializer);
  if (isNonNullFuture && verifiedBoolWorkers.isNotEmpty) {
    for (final AssignmentExpression a in usage.assignments) {
      if (a.operator.lexeme != '=') {
        return false;
      }
      final Expression rhs = a.rightHandSide.unParenthesized;
      if (rhs is! MethodInvocation ||
          rhs.methodName.name != 'whenComplete' ||
          rhs.argumentList.arguments.isEmpty ||
          rhs.argumentList.arguments.first is! FunctionExpression) {
        return false;
      }
      final FunctionExpression cb =
          rhs.argumentList.arguments.first as FunctionExpression;
      final bool clearsPairedWorker = verifiedBoolWorkers.any(
        (String flagName) =>
            _whenCompleteClosureResetsField(ir, cb, flagName, isBool: true),
      );
      if (!clearsPairedWorker) {
        return false;
      }
    }
    return true;
  }

  return false;
}

class _SafetyVisitor extends RecursiveAstVisitor<void> {
  _SafetyVisitor({
    required this.ir,
    required this.emit,
    required this.enabledRules,
  });

  final DartFileIR ir;
  final SafetyEmit emit;
  final Set<String> enabledRules;

  bool _inStateClass = false;
  bool _inConsumerStateClass = false;
  bool _inWidgetClass = false;
  bool _inDisposeMethod = false;
  bool _inDidChangeDependencies = false;
  bool _inBuildMethod = false;

  void _report(AstNode node, String rule, String message, {String? symbol}) {
    if (!enabledRules.contains(rule)) {
      return;
    }
    final DartSourceUnit unit = ir.sourceUnit;
    final CharacterLocation loc = unit.lineInfo!.getLocation(node.offset);
    final int line = loc.lineNumber;
    emit(
      linter: 'safety',
      rule: rule,
      line: line,
      col: loc.columnNumber,
      message: message,
      formatted: '${unit.file}:$line:${loc.columnNumber}: [$rule] $message',
      ignoreKinds: const <String>['safety-lint-ignore'],
      enclosing: ir.enclosingSymbol(node),
      symbol: symbol,
    );
  }

  void _checkKeepAliveClass(ClassIR classIR) {
    if (!enabledRules.contains('keepalive-reset') ||
        !classIR.isKeepAliveRiverpod) {
      return;
    }
    // `final` collections the class changes are checked like mutable fields,
    // and `clear()` resets them (tyne-chat/tyne#1118).
    final List<({VariableDeclaration field, String? typeSrc})> collections =
        classIR.mutatedFinalCollections;
    if (classIR.mutableFields.isEmpty && collections.isEmpty) {
      return;
    }
    final Set<String> candidateNames = <String>{
      ...classIR.mutableFieldNames,
      for (final ({VariableDeclaration field, String? typeSrc}) c
          in collections)
        c.field.name.lexeme,
    };
    final Set<String> collectionNames = <String>{
      for (final ({VariableDeclaration field, String? typeSrc}) c
          in collections)
        c.field.name.lexeme,
    };
    final MethodDeclaration? buildMethod = classIR.methodsByName['build'];
    if (buildMethod == null) {
      return;
    }
    // A production subclass could replace `build()` or a helper it calls, so
    // neither is credited then (tyne-chat/tyne#976 F-025).
    bool overridable(String member) => ProductionSubtypes.shared.mayOverride(
      classIR.name,
      member,
      current: ir.sourceUnit.unit,
    );
    final bool buildOverridable = overridable('build');
    final Map<String, MethodDeclaration> followable = buildOverridable
        ? const <String, MethodDeclaration>{}
        : <String, MethodDeclaration>{
            for (final MapEntry<String, MethodDeclaration> e
                in classIR.methodsByName.entries)
              if (!overridable(e.key)) e.key: e.value,
          };
    final Set<String> resetInBuild = buildOverridable
        ? <String>{}
        : (definitelyResetFieldsInBody(
            buildMethod.body,
            followable,
            null,
            candidateNames,
          )..addAll(
            _collectUnconditionalOnDisposeResets(
              ir,
              buildMethod.body,
              followable,
              candidateNames,
            ),
          ));

    final List<({VariableDeclaration field, String? typeSrc})> unreset =
        <({VariableDeclaration field, String? typeSrc})>[
              ...classIR.mutableFields,
              ...collections,
            ]
            .where(
              (({VariableDeclaration field, String? typeSrc}) entry) =>
                  !resetInBuild.contains(entry.field.name.lexeme),
            )
            .toList();
    if (unreset.isEmpty) {
      return;
    }
    // A build() that provably runs once per instance leaves no state from an
    // earlier build() to reset (tyne-chat/tyne#1101).
    if (!buildOverridable &&
        keepAliveBuildRunsOnce(
          classIR,
          buildMethod,
          current: ir.sourceUnit.unit,
        )) {
      return;
    }

    final Map<String, ClassFieldUsage> usages = classIR.fieldUsages;
    final Set<String> verifiedBoolWorkers = <String>{
      for (final ({VariableDeclaration field, String? typeSrc}) entry
          in unreset)
        if (_isWhenCompleteWorkerBool(
          ir,
          entry.field,
          entry.field.name.lexeme,
          entry.typeSrc,
          usages[entry.field.name.lexeme],
        ))
          entry.field.name.lexeme,
    };

    for (final ({VariableDeclaration field, String? typeSrc}) entry
        in unreset) {
      final VariableDeclaration field = entry.field;
      final String fieldName = field.name.lexeme;
      final String? typeSrc = entry.typeSrc;
      final ClassFieldUsage? usage = usages[fieldName];
      if (_isPureMonotonicIntCounter(field, typeSrc, usage) ||
          _isTryFinallyScopedMutex(ir, field, fieldName, typeSrc, usage) ||
          _isSequentialFutureQueue(field, fieldName, typeSrc, usage) ||
          (!buildOverridable &&
              _isBuildScopedOnDisposeField(
                ir,
                buildMethod,
                classIR,
                followable,
                field,
                fieldName,
                typeSrc,
                usage,
              )) ||
          _isWhenCompleteWorkerField(
            ir,
            field,
            fieldName,
            typeSrc,
            usage,
            verifiedBoolWorkers,
          )) {
        continue;
      }
      _report(
        field,
        'keepalive-reset',
        collectionNames.contains(fieldName)
            ? 'collection field `$fieldName` on `@Riverpod(keepAlive: true)` '
                  'notifier `${classIR.name}` is changed but not cleared in '
                  '`build()`'
            : 'mutable field `$fieldName` on `@Riverpod(keepAlive: true)` '
                  'notifier `${classIR.name}` is not reset in `build()`',
        symbol: '${classIR.name}.$fieldName',
      );
    }
  }

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final ClassIR classIR =
        ir.classesByNode[node] ?? ClassIR.fromDeclaration(node);
    _checkKeepAliveClass(classIR);
    final bool prevState = _inStateClass;
    final bool prevConsumer = _inConsumerStateClass;
    final bool prevWidget = _inWidgetClass;

    _inStateClass = classIR.isStateClass;
    _inConsumerStateClass = classIR.isConsumerStateClass;
    _inWidgetClass = classIR.isWidgetClass;

    super.visitClassDeclaration(node);

    _inStateClass = prevState;
    _inConsumerStateClass = prevConsumer;
    _inWidgetClass = prevWidget;
  }

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    final String name = node.name.lexeme;
    final bool prevDispose = _inDisposeMethod;
    final bool prevDidChange = _inDidChangeDependencies;
    final bool prevBuild = _inBuildMethod;

    _inDisposeMethod = _inStateClass && !node.isStatic && name == 'dispose';
    _inDidChangeDependencies =
        _inStateClass && !node.isStatic && name == 'didChangeDependencies';
    _inBuildMethod =
        _inWidgetClass &&
        !node.isStatic &&
        (name == 'build' || name.startsWith('_build'));

    super.visitMethodDeclaration(node);

    _inDisposeMethod = prevDispose;
    _inDidChangeDependencies = prevDidChange;
    _inBuildMethod = prevBuild;
  }

  @override
  void visitFunctionExpression(FunctionExpression node) {
    final bool prevDispose = _inDisposeMethod;
    final bool prevDidChange = _inDidChangeDependencies;
    final bool prevBuild = _inBuildMethod;

    _inDisposeMethod = false;
    _inDidChangeDependencies = false;
    _inBuildMethod = false;

    super.visitFunctionExpression(node);

    _inDisposeMethod = prevDispose;
    _inDidChangeDependencies = prevDidChange;
    _inBuildMethod = prevBuild;
  }

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    if (_inDisposeMethod &&
        DartFileIR.isValueRead(node) &&
        !GuardSemantics.isCheckingMountedProperty(node)) {
      if (_inConsumerStateClass && node.name == 'ref') {
        _report(
          node,
          'dispose-ref',
          '`ref` read inside `State.dispose()` (cache the provider/notifier in '
              'a field in `initState` instead)',
        );
      } else if (node.name == 'context') {
        _report(node, 'dispose-ref', '`context` read inside `State.dispose()`');
      }
    }
    super.visitSimpleIdentifier(node);
  }

  bool _isDeferredStateCallback(
    MethodInvocation call,
    FunctionExpression closure,
  ) {
    if (!_inStateClass) {
      return false;
    }
    final String method = call.methodName.name;
    final String targetSrc = call.target?.toSource() ?? '';
    final NodeList<Argument> rawArgs = call.argumentList.arguments;
    final List<Argument> positionalArgs = rawArgs
        .where((Argument a) => a is! NamedArgument)
        .toList();
    if (method == 'listenManual' && targetSrc == 'ref') {
      return positionalArgs.length >= 2 &&
          identical(positionalArgs[1], closure);
    }
    if (method == 'addPostFrameCallback') {
      return true;
    }
    if (method == 'delayed' &&
        (targetSrc == 'Future' || targetSrc.startsWith('Future<'))) {
      return positionalArgs.length >= 2 &&
          identical(positionalArgs[1], closure);
    }
    if (method == 'then') {
      if (positionalArgs.isNotEmpty && identical(positionalArgs[0], closure)) {
        return true;
      }
      for (final Argument a in rawArgs) {
        if (a is NamedArgument &&
            a.name.lexeme == 'onError' &&
            identical(a.argumentExpression, closure)) {
          return true;
        }
      }
      return false;
    }
    if (method == 'catchError' || method == 'whenComplete') {
      return positionalArgs.isNotEmpty && identical(positionalArgs[0], closure);
    }
    if (method == 'listen') {
      final bool isRiverpodRefListen =
          targetSrc == 'ref' ||
          (call.isCascaded &&
              call.parent is CascadeExpression &&
              (call.parent! as CascadeExpression).target.toSource() == 'ref');
      return !isRiverpodRefListen;
    }
    if (DartFileIR.isAsyncStreamHofCallback(call)) {
      return positionalArgs.isNotEmpty && identical(positionalArgs[0], closure);
    }
    return false;
  }

  void _checkDeferredCallbackBody(
    FunctionExpression closure,
    String sourceDesc,
  ) {
    if (!enabledRules.contains('unmounted-listener')) {
      return;
    }
    final Set<String> paramNames = <String>{
      for (final FormalParameter p
          in closure.parameters?.parameters ?? const <FormalParameter>[])
        if (p.name != null) p.name!.lexeme,
    };
    _DeferredCallbackChecker(
      visitor: this,
      sourceDesc: sourceDesc,
      initialShadowedNames: paramNames,
    ).checkBody(closure.body);
  }

  void _checkLayoutSensitiveClosure(AstNode body, String contextDesc) {
    if (!enabledRules.contains('chat-layout')) {
      return;
    }
    body.accept(
      _LayoutMutationInspector(
        onMutation: (AstNode node, String what) {
          _report(
            node,
            'chat-layout',
            'synchronous `$what` inside `$contextDesc` (defer to '
                '`addPostFrameCallback` with a `mounted` check)',
          );
        },
      ),
    );
  }

  bool _looksLikeDirectNetworkCall(MethodInvocation node) {
    final String method = node.methodName.name;
    final Expression? target = node.target;
    if (target == null) {
      return false;
    }
    final String targetSrc = target.toSource();
    if (_httpMethod.hasMatch(method) &&
        (RegExp(
              r'(^|\.)_?(dio|http|httpClient)$',
              caseSensitive: false,
            ).hasMatch(targetSrc) ||
            targetSrc.contains('DioProvider'))) {
      return true;
    }
    if (targetSrc.contains('fluxerClientProvider')) {
      return true;
    }
    if (targetSrc.contains('RepositoryProvider)') &&
        _repoNetworkVerb.hasMatch(method)) {
      return true;
    }
    return false;
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final String typeName = node.constructorName.type.name.lexeme;
    final String file = ir.sourceUnit.file;

    if (_inStateClass && typeName == 'Timer') {
      for (final Argument arg in node.argumentList.arguments) {
        if (arg is FunctionExpression) {
          _checkDeferredCallbackBody(arg, 'Timer');
        }
      }
    }

    if (_inStateClass &&
        typeName == 'Future' &&
        node.constructorName.name?.name == 'delayed') {
      final List<Argument> positional = node.argumentList.arguments
          .where((Argument a) => a is! NamedArgument)
          .toList();
      if (positional.length >= 2 && positional[1] is Expression) {
        final Expression callback =
            (positional[1] as Expression).unParenthesized;
        if (callback is FunctionExpression) {
          _checkDeferredCallbackBody(callback, 'Future.delayed');
        }
      }
    }

    if (typeName == 'LayoutBuilder' || typeName == 'SliverLayoutBuilder') {
      if (typeName == 'LayoutBuilder' && _chatPanelOrListPath.hasMatch(file)) {
        _report(
          node.constructorName,
          'chat-layout',
          'bare `LayoutBuilder` in chat list/panel path (use '
              '`RebuildSafeLayoutBuilder`, or mark `// safety-lint-ignore[chat-layout]: '
              '<reason>` if this subtree never holds `MessageList`)',
        );
      }
      for (final Argument arg in node.argumentList.arguments) {
        if (arg is NamedArgument &&
            arg.name.lexeme == 'builder' &&
            arg.argumentExpression is FunctionExpression) {
          _checkLayoutSensitiveClosure(
            (arg.argumentExpression as FunctionExpression).body,
            typeName,
          );
        }
      }
    }

    if (typeName == 'NotificationListener') {
      final String fullType = node.constructorName.type.toSource();
      if (fullType.contains('Scroll')) {
        for (final Argument arg in node.argumentList.arguments) {
          if (arg is NamedArgument &&
              arg.name.lexeme == 'onNotification' &&
              arg.argumentExpression is FunctionExpression) {
            _checkLayoutSensitiveClosure(
              (arg.argumentExpression as FunctionExpression).body,
              'NotificationListener<$fullType>',
            );
          }
        }
      }
    }

    super.visitInstanceCreationExpression(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final String method = node.methodName.name;
    final String file = ir.sourceUnit.file;

    if (_inStateClass &&
        (method == 'Timer' ||
            (method == 'periodic' && node.target?.toSource() == 'Timer'))) {
      for (final Argument arg in node.argumentList.arguments) {
        if (arg is FunctionExpression) {
          _checkDeferredCallbackBody(arg, 'Timer');
        }
      }
    }

    if ((method == 'LayoutBuilder' || method == 'SliverLayoutBuilder') &&
        node.target == null) {
      if (method == 'LayoutBuilder' && _chatPanelOrListPath.hasMatch(file)) {
        _report(
          node.methodName,
          'chat-layout',
          'bare `LayoutBuilder` in chat list/panel path (use '
              '`RebuildSafeLayoutBuilder`, or mark `// safety-lint-ignore[chat-layout]: '
              '<reason>` if this subtree never holds `MessageList`)',
        );
      }
      for (final Argument arg in node.argumentList.arguments) {
        if (arg is NamedArgument &&
            arg.name.lexeme == 'builder' &&
            arg.argumentExpression is FunctionExpression) {
          _checkLayoutSensitiveClosure(
            (arg.argumentExpression as FunctionExpression).body,
            method,
          );
        }
      }
    }

    if (method == 'NotificationListener' && node.target == null) {
      final String typeArgs = node.typeArguments?.toSource() ?? '';
      if (typeArgs.contains('Scroll')) {
        for (final Argument arg in node.argumentList.arguments) {
          if (arg is NamedArgument &&
              arg.name.lexeme == 'onNotification' &&
              arg.argumentExpression is FunctionExpression) {
            _checkLayoutSensitiveClosure(
              (arg.argumentExpression as FunctionExpression).body,
              'NotificationListener$typeArgs',
            );
          }
        }
      }
    }

    for (final Argument arg in node.argumentList.arguments) {
      if (arg is FunctionExpression && _isDeferredStateCallback(node, arg)) {
        _checkDeferredCallbackBody(arg, method);
      } else if (arg is NamedArgument &&
          arg.argumentExpression is FunctionExpression &&
          ((method == 'listen' && _inStateClass) ||
              _isDeferredStateCallback(
                node,
                arg.argumentExpression as FunctionExpression,
              ))) {
        _checkDeferredCallbackBody(
          arg.argumentExpression as FunctionExpression,
          '$method(${arg.name.lexeme})',
        );
      }
    }

    if (_inDidChangeDependencies && _chatPath.hasMatch(file)) {
      if (method == 'setState' || method == 'notifyListeners') {
        _report(
          node.methodName,
          'chat-layout',
          'synchronous `$method` inside `didChangeDependencies`',
        );
      } else if (method == 'invalidate' && node.target?.toSource() == 'ref') {
        _report(
          node,
          'chat-layout',
          'synchronous `ref.invalidate` inside `didChangeDependencies`',
        );
      }
    }

    if (_inBuildMethod && _looksLikeDirectNetworkCall(node)) {
      _report(
        node,
        'build-network',
        'direct network call `${node.target}.${node.methodName.name}()` inside '
            '`build()` (triggers a request per rebuild; see AGENTS.md '
            '"Network calls")',
      );
    }

    super.visitMethodInvocation(node);
  }

  @override
  void visitAssignmentExpression(AssignmentExpression node) {
    if (_inDidChangeDependencies && _chatPath.hasMatch(ir.sourceUnit.file)) {
      final String lhs = node.leftHandSide.toSource();
      if (lhs.endsWith('.state') || lhs.endsWith('.value')) {
        _report(
          node,
          'chat-layout',
          'synchronous `$lhs = ...` inside `didChangeDependencies`',
        );
      }
    }
    super.visitAssignmentExpression(node);
  }
}

class _DeferredOutcome {
  const _DeferredOutcome({
    this.normal,
    this.breaks = const <String?, bool>{},
    this.continues = const <String?, bool>{},
  });

  factory _DeferredOutcome.normalOnly(bool? mountedProven) =>
      _DeferredOutcome(normal: mountedProven);

  final bool? normal;
  final Map<String?, bool> breaks;
  final Map<String?, bool> continues;
}

bool? _joinMounted(bool? a, bool? b) {
  if (a == null) {
    return b;
  }
  if (b == null) {
    return a;
  }
  return a && b;
}

bool? _joinAllMounted(Iterable<bool?> values) {
  bool? acc;
  for (final bool? v in values) {
    acc = _joinMounted(acc, v);
  }
  return acc;
}

Map<String?, bool> _mergeMountedMaps(
  Map<String?, bool> a,
  Map<String?, bool> b,
) {
  if (a.isEmpty) {
    return b;
  }
  if (b.isEmpty) {
    return a;
  }
  final Map<String?, bool> out = Map<String?, bool>.from(a);
  for (final MapEntry<String?, bool> e in b.entries) {
    out[e.key] = _joinMounted(out[e.key], e.value)!;
  }
  return out;
}

class _DeferredTryScope {
  bool? catchEntry;
  bool? abruptExitMounted;
  bool insideCatch = false;
  bool? uncaughtCatchExit;

  void recordAwait() {
    if (insideCatch) {
      uncaughtCatchExit = false;
    } else {
      catchEntry = false;
    }
  }

  void recordAbrupt(bool? mountedProven) {
    abruptExitMounted = _joinMounted(abruptExitMounted, mountedProven);
  }
}

/// Flow-sensitive dominant `mounted` checker for deferred State callbacks.
///
/// Tracks `mountedProven` along actual control-flow paths rather than raw
/// character offset `<`, so guards inside un-taken branches or preceding an
/// `await` do not protect later `setState` / `ref` / `context` reads.
class _DeferredCallbackChecker {
  _DeferredCallbackChecker({
    required this.visitor,
    required this.sourceDesc,
    required Set<String> initialShadowedNames,
  }) : _shadowedNames = Set<String>.from(initialShadowedNames);

  final _SafetyVisitor visitor;
  final String sourceDesc;
  Set<String> _shadowedNames;
  final List<_DeferredTryScope> _tryStack = <_DeferredTryScope>[];
  final Set<String> _reported = <String>{};
  bool _suppressEmit = false;

  void checkBody(FunctionBody body) {
    if (body is BlockFunctionBody) {
      _execStatement(body.block, false);
    } else if (body is ExpressionFunctionBody) {
      _evalExpression(body.expression, false);
    }
  }

  T _withScope<T>(Set<String> extraShadows, T Function() fn) {
    final Set<String> prev = _shadowedNames;
    if (extraShadows.isNotEmpty) {
      _shadowedNames = <String>{...prev, ...extraShadows};
    }
    try {
      return fn();
    } finally {
      _shadowedNames = prev;
    }
  }

  T _withSuppress<T>(bool suppress, T Function() fn) {
    final bool prev = _suppressEmit;
    _suppressEmit = prev || suppress;
    try {
      return fn();
    } finally {
      _suppressEmit = prev;
    }
  }

  void _notifyAwait() {
    for (final _DeferredTryScope t in _tryStack) {
      t.recordAwait();
    }
  }

  void _notifyAbrupt(bool? mountedProven) {
    for (final _DeferredTryScope t in _tryStack) {
      t.recordAbrupt(mountedProven);
    }
  }

  void _emitUnmounted(AstNode node, String message) {
    if (_suppressEmit) {
      return;
    }
    final String key = '${node.offset}:$message';
    if (_reported.add(key)) {
      visitor._report(node, 'unmounted-listener', message);
    }
  }

  _DeferredOutcome _execStatement(Statement stmt, bool? entry) {
    if (entry == null) {
      return const _DeferredOutcome();
    }

    if (stmt is Block) {
      return _withScope(const <String>{}, () {
        bool? cur = entry;
        Map<String?, bool> breaks = const <String?, bool>{};
        Map<String?, bool> continues = const <String?, bool>{};
        for (final Statement s in stmt.statements) {
          if (cur == null) {
            break;
          }
          final _DeferredOutcome out = _execStatement(s, cur);
          cur = out.normal;
          breaks = _mergeMountedMaps(breaks, out.breaks);
          continues = _mergeMountedMaps(continues, out.continues);
        }
        return _DeferredOutcome(
          normal: cur,
          breaks: breaks,
          continues: continues,
        );
      });
    }

    if (stmt is VariableDeclarationStatement) {
      bool? cur = entry;
      for (final VariableDeclaration v in stmt.variables.variables) {
        final Expression? init = v.initializer;
        if (init != null && cur != null) {
          cur = _evalExpression(init, cur);
        }
        _shadowedNames = <String>{..._shadowedNames, v.name.lexeme};
      }
      return _DeferredOutcome.normalOnly(cur);
    }

    if (stmt is ExpressionStatement) {
      return _DeferredOutcome.normalOnly(
        _evalExpression(stmt.expression, entry),
      );
    }

    if (stmt is ReturnStatement) {
      final Expression? expr = stmt.expression;
      final bool? after = expr != null ? _evalExpression(expr, entry) : entry;
      if (after != null) {
        _notifyAbrupt(after);
      }
      return const _DeferredOutcome();
    }

    if (stmt is BreakStatement) {
      return _DeferredOutcome(
        breaks: <String?, bool>{stmt.label?.name.lexeme: entry},
      );
    }

    if (stmt is ContinueStatement) {
      return _DeferredOutcome(
        continues: <String?, bool>{stmt.label?.name.lexeme: entry},
      );
    }

    if (stmt is YieldStatement) {
      _evalExpression(stmt.expression, entry);
      return _DeferredOutcome.normalOnly(entry);
    }

    if (stmt is EmptyStatement) {
      return _DeferredOutcome.normalOnly(entry);
    }

    if (stmt is AssertStatement) {
      final bool? c = _evalExpression(stmt.condition, entry);
      final Expression? m = stmt.message;
      final bool? after = (m != null && c != null) ? _evalExpression(m, c) : c;
      return _DeferredOutcome.normalOnly(after);
    }

    if (stmt is IfStatement) {
      final CaseClause? caseClause = stmt.caseClause;
      if (caseClause == null) {
        final ({bool? ifTrue, bool? ifFalse}) cond = _evalCondition(
          stmt.expression,
          entry,
        );
        final _DeferredOutcome t = _execStatement(
          stmt.thenStatement,
          cond.ifTrue,
        );
        final Statement? elseStmt = stmt.elseStatement;
        final _DeferredOutcome e = elseStmt != null
            ? _execStatement(elseStmt, cond.ifFalse)
            : _DeferredOutcome.normalOnly(cond.ifFalse);
        return _DeferredOutcome(
          normal: _joinMounted(t.normal, e.normal),
          breaks: _mergeMountedMaps(t.breaks, e.breaks),
          continues: _mergeMountedMaps(t.continues, e.continues),
        );
      }
      final bool? cur = _evalExpression(stmt.expression, entry);
      final Expression? whenExpr =
          caseClause.guardedPattern.whenClause?.expression;
      bool? thenEntry = cur;
      bool? elseEntry = cur;
      if (whenExpr != null && cur != null) {
        final ({bool? ifTrue, bool? ifFalse}) w = _evalCondition(whenExpr, cur);
        thenEntry = w.ifTrue;
        elseEntry = _joinMounted(cur, w.ifFalse);
      }
      final _DeferredOutcome t = _execStatement(stmt.thenStatement, thenEntry);
      final Statement? elseStmt = stmt.elseStatement;
      final _DeferredOutcome e = elseStmt != null
          ? _execStatement(elseStmt, elseEntry)
          : _DeferredOutcome.normalOnly(elseEntry);
      return _DeferredOutcome(
        normal: _joinMounted(t.normal, e.normal),
        breaks: _mergeMountedMaps(t.breaks, e.breaks),
        continues: _mergeMountedMaps(t.continues, e.continues),
      );
    }

    if (stmt is WhileStatement) {
      return _execWhile(stmt, entry, label: null);
    }

    if (stmt is DoStatement) {
      return _execDo(stmt, entry, label: null);
    }

    if (stmt is ForStatement) {
      return _execFor(stmt, entry, label: null);
    }

    if (stmt is SwitchStatement) {
      return _execSwitch(stmt, entry, label: null);
    }

    if (stmt is LabeledStatement) {
      final String label = stmt.labels.first.name.lexeme;
      final Statement inner = stmt.statement;
      if (inner is WhileStatement) {
        return _execWhile(inner, entry, label: label);
      }
      if (inner is DoStatement) {
        return _execDo(inner, entry, label: label);
      }
      if (inner is ForStatement) {
        return _execFor(inner, entry, label: label);
      }
      if (inner is SwitchStatement) {
        return _execSwitch(inner, entry, label: label);
      }
      final _DeferredOutcome out = _execStatement(inner, entry);
      final Map<String?, bool> breaks = Map<String?, bool>.from(out.breaks);
      final bool? lblBreak = breaks.remove(label);
      return _DeferredOutcome(
        normal: _joinMounted(out.normal, lblBreak),
        breaks: breaks,
        continues: out.continues,
      );
    }

    if (stmt is TryStatement) {
      final _DeferredTryScope tryScope = _DeferredTryScope();
      _tryStack.add(tryScope);
      late _DeferredOutcome tryOut;
      late bool? postTryNormal;
      Map<String?, bool> breaks = const <String?, bool>{};
      Map<String?, bool> continues = const <String?, bool>{};
      try {
        tryOut = _execStatement(stmt.body, entry);
        final bool catchEntry =
            _joinMounted(entry, tryScope.catchEntry) ?? entry;
        tryScope.insideCatch = true;
        if (!catchEntry && stmt.catchClauses.isNotEmpty) {
          tryScope.uncaughtCatchExit = false;
        }
        final List<bool?> catchNormals = <bool?>[];
        breaks = tryOut.breaks;
        continues = tryOut.continues;
        for (final CatchClause c in stmt.catchClauses) {
          final _DeferredOutcome co = _execStatement(c.body, catchEntry);
          catchNormals.add(co.normal);
          breaks = _mergeMountedMaps(breaks, co.breaks);
          continues = _mergeMountedMaps(continues, co.continues);
        }
        postTryNormal = stmt.catchClauses.isEmpty
            ? tryOut.normal
            : _joinMounted(tryOut.normal, _joinAllMounted(catchNormals));
      } finally {
        _tryStack.removeLast();
      }
      final Block? finallyBlock = stmt.finallyBlock;
      if (finallyBlock == null) {
        return _DeferredOutcome(
          normal: postTryNormal,
          breaks: breaks,
          continues: continues,
        );
      }
      final bool finallyEntry =
          _joinAllMounted(<bool?>[
            postTryNormal,
            tryScope.abruptExitMounted,
            ...breaks.values,
            ...continues.values,
            if (stmt.catchClauses.isEmpty) tryScope.catchEntry,
            tryScope.uncaughtCatchExit,
          ]) ??
          entry;
      final _DeferredOutcome finOut = _execStatement(
        finallyBlock,
        finallyEntry,
      );
      Map<String?, bool> transferredBreaks = const <String?, bool>{};
      Map<String?, bool> transferredContinues = const <String?, bool>{};
      if (finOut.normal != null) {
        for (final MapEntry<String?, bool> b in breaks.entries) {
          late _DeferredOutcome bOut;
          _withSuppress(true, () {
            bOut = _execStatement(finallyBlock, b.value);
          });
          if (bOut.normal != null) {
            transferredBreaks = _mergeMountedMaps(
              transferredBreaks,
              <String?, bool>{b.key: bOut.normal!},
            );
          }
          transferredBreaks = _mergeMountedMaps(transferredBreaks, bOut.breaks);
          transferredContinues = _mergeMountedMaps(
            transferredContinues,
            bOut.continues,
          );
        }
        for (final MapEntry<String?, bool> c in continues.entries) {
          late _DeferredOutcome cOut;
          _withSuppress(true, () {
            cOut = _execStatement(finallyBlock, c.value);
          });
          if (cOut.normal != null) {
            transferredContinues = _mergeMountedMaps(
              transferredContinues,
              <String?, bool>{c.key: cOut.normal!},
            );
          }
          transferredBreaks = _mergeMountedMaps(transferredBreaks, cOut.breaks);
          transferredContinues = _mergeMountedMaps(
            transferredContinues,
            cOut.continues,
          );
        }
      }
      breaks = _mergeMountedMaps(transferredBreaks, finOut.breaks);
      continues = _mergeMountedMaps(transferredContinues, finOut.continues);
      if (postTryNormal == null || finOut.normal == null) {
        return _DeferredOutcome(breaks: breaks, continues: continues);
      }
      late _DeferredOutcome normalThroughFinally;
      _withSuppress(true, () {
        normalThroughFinally = _execStatement(finallyBlock, postTryNormal);
      });
      return _DeferredOutcome(
        normal: normalThroughFinally.normal,
        breaks: breaks,
        continues: continues,
      );
    }

    return _DeferredOutcome.normalOnly(entry);
  }

  ({bool? matched, Map<String?, bool> remaining}) _extractTarget(
    Map<String?, bool> map,
    String? label,
  ) {
    if (map.isEmpty) {
      return (matched: null, remaining: map);
    }
    final Map<String?, bool> copy = Map<String?, bool>.from(map);
    final bool? u = copy.remove(null);
    final bool? l = label != null ? copy.remove(label) : null;
    return (matched: _joinMounted(u, l), remaining: copy);
  }

  _DeferredOutcome _execWhile(
    WhileStatement stmt,
    bool entry, {
    required String? label,
  }) {
    bool header = entry;
    _withSuppress(true, () {
      final ({bool? ifTrue, bool? ifFalse}) c1 = _evalCondition(
        stmt.condition,
        header,
      );
      final _DeferredOutcome b1 = _execStatement(stmt.body, c1.ifTrue);
      final ({bool? matched, Map<String?, bool> remaining}) cont =
          _extractTarget(b1.continues, label);
      header = _joinAllMounted(<bool?>[entry, b1.normal, cont.matched])!;
    });
    final ({bool? ifTrue, bool? ifFalse}) c2 = _evalCondition(
      stmt.condition,
      header,
    );
    final _DeferredOutcome b2 = _execStatement(stmt.body, c2.ifTrue);
    final ({bool? matched, Map<String?, bool> remaining}) brk = _extractTarget(
      b2.breaks,
      label,
    );
    final ({bool? matched, Map<String?, bool> remaining}) cont = _extractTarget(
      b2.continues,
      label,
    );
    return _DeferredOutcome(
      normal: _joinMounted(c2.ifFalse, brk.matched),
      breaks: brk.remaining,
      continues: cont.remaining,
    );
  }

  _DeferredOutcome _execDo(
    DoStatement stmt,
    bool entry, {
    required String? label,
  }) {
    bool start = entry;
    _withSuppress(true, () {
      final _DeferredOutcome b1 = _execStatement(stmt.body, start);
      final ({bool? matched, Map<String?, bool> remaining}) cont =
          _extractTarget(b1.continues, label);
      final bool? ce = _joinMounted(b1.normal, cont.matched);
      if (ce != null) {
        start = _joinMounted(entry, _evalCondition(stmt.condition, ce).ifTrue)!;
      }
    });
    final _DeferredOutcome b2 = _execStatement(stmt.body, start);
    final ({bool? matched, Map<String?, bool> remaining}) cont = _extractTarget(
      b2.continues,
      label,
    );
    final ({bool? matched, Map<String?, bool> remaining}) brk = _extractTarget(
      b2.breaks,
      label,
    );
    final bool? ce = _joinMounted(b2.normal, cont.matched);
    final bool? fExit = ce != null
        ? _evalCondition(stmt.condition, ce).ifFalse
        : null;
    return _DeferredOutcome(
      normal: _joinMounted(fExit, brk.matched),
      breaks: brk.remaining,
      continues: cont.remaining,
    );
  }

  _DeferredOutcome _execFor(
    ForStatement stmt,
    bool entry, {
    required String? label,
  }) {
    return _withScope(const <String>{}, () {
      final ForLoopParts parts = stmt.forLoopParts;
      if (parts is ForParts) {
        bool initState = entry;
        if (parts is ForPartsWithDeclarations) {
          for (final VariableDeclaration v in parts.variables.variables) {
            if (v.initializer != null) {
              initState =
                  _evalExpression(v.initializer!, initState) ?? initState;
            }
            _shadowedNames = <String>{..._shadowedNames, v.name.lexeme};
          }
        } else if (parts is ForPartsWithExpression &&
            parts.initialization != null) {
          initState =
              _evalExpression(parts.initialization!, initState) ?? initState;
        }
        bool header = initState;
        _withSuppress(true, () {
          final ({bool? ifTrue, bool? ifFalse}) c1 = parts.condition != null
              ? _evalCondition(parts.condition!, header)
              : (ifTrue: header, ifFalse: null);
          final _DeferredOutcome b1 = _execStatement(stmt.body, c1.ifTrue);
          final ({bool? matched, Map<String?, bool> remaining}) cont =
              _extractTarget(b1.continues, label);
          bool? upd = _joinMounted(b1.normal, cont.matched);
          if (upd != null) {
            for (final Expression u in parts.updaters) {
              upd = _evalExpression(u, upd) ?? upd;
            }
          }
          header = _joinMounted(initState, upd)!;
        });
        final ({bool? ifTrue, bool? ifFalse}) c2 = parts.condition != null
            ? _evalCondition(parts.condition!, header)
            : (ifTrue: header, ifFalse: null);
        final _DeferredOutcome b2 = _execStatement(stmt.body, c2.ifTrue);
        final ({bool? matched, Map<String?, bool> remaining}) cont =
            _extractTarget(b2.continues, label);
        final ({bool? matched, Map<String?, bool> remaining}) brk =
            _extractTarget(b2.breaks, label);
        bool? upd = _joinMounted(b2.normal, cont.matched);
        if (upd != null) {
          for (final Expression u in parts.updaters) {
            upd = _evalExpression(u, upd) ?? upd;
          }
        }
        return _DeferredOutcome(
          normal: _joinMounted(c2.ifFalse, brk.matched),
          breaks: brk.remaining,
          continues: cont.remaining,
        );
      }

      if (parts is ForEachParts) {
        bool iterState = _evalExpression(parts.iterable, entry) ?? entry;
        if (stmt.awaitKeyword != null) {
          iterState = false;
          _notifyAwait();
        }
        bool header = iterState;
        _withSuppress(true, () {
          final _DeferredOutcome b1 = _execStatement(stmt.body, header);
          final ({bool? matched, Map<String?, bool> remaining}) cont =
              _extractTarget(b1.continues, label);
          header = _joinAllMounted(<bool?>[
            iterState,
            b1.normal,
            cont.matched,
          ])!;
        });
        final _DeferredOutcome b2 = _execStatement(stmt.body, header);
        final ({bool? matched, Map<String?, bool> remaining}) cont =
            _extractTarget(b2.continues, label);
        final ({bool? matched, Map<String?, bool> remaining}) brk =
            _extractTarget(b2.breaks, label);
        return _DeferredOutcome(
          normal: _joinMounted(header, brk.matched),
          breaks: brk.remaining,
          continues: cont.remaining,
        );
      }
      return _DeferredOutcome.normalOnly(entry);
    });
  }

  _DeferredOutcome _execSwitch(
    SwitchStatement stmt,
    bool entry, {
    required String? label,
  }) {
    final bool scrutinee = _evalExpression(stmt.expression, entry) ?? entry;
    bool hasDefaultOrWildcard = false;
    final List<bool?> exitNormals = <bool?>[];
    Map<String?, bool> breaks = const <String?, bool>{};
    Map<String?, bool> continues = const <String?, bool>{};
    final List<Expression> pendingWhen = <Expression>[];
    bool groupDefault = false;
    bool groupHasUnguardedCase = false;

    for (final SwitchMember m in stmt.members) {
      if (m is SwitchDefault) {
        groupDefault = true;
        groupHasUnguardedCase = true;
      } else if (m is SwitchCase) {
        groupHasUnguardedCase = true;
      } else if (m is SwitchPatternCase) {
        final DartPattern pattern = m.guardedPattern.pattern;
        final Expression? w = m.guardedPattern.whenClause?.expression;
        if (w != null) {
          pendingWhen.add(w);
        } else {
          groupHasUnguardedCase = true;
          if (pattern is WildcardPattern && pattern.type == null) {
            groupDefault = true;
          }
        }
      }
      if (m.statements.isEmpty) {
        continue;
      }
      if (groupDefault) {
        hasDefaultOrWildcard = true;
      }

      bool armEntry = scrutinee;
      if (pendingWhen.isNotEmpty) {
        final List<bool?> entries = <bool?>[];
        for (final Expression w in pendingWhen) {
          entries.add(_evalCondition(w, scrutinee).ifTrue);
        }
        armEntry =
            ((groupDefault || groupHasUnguardedCase)
                ? _joinMounted(scrutinee, _joinAllMounted(entries))
                : _joinAllMounted(entries)) ??
            scrutinee;
      }
      pendingWhen.clear();
      groupDefault = false;
      groupHasUnguardedCase = false;

      bool? cur = armEntry;
      for (final Statement s in m.statements) {
        if (cur == null) {
          break;
        }
        final _DeferredOutcome out = _execStatement(s, cur);
        cur = out.normal;
        breaks = _mergeMountedMaps(breaks, out.breaks);
        continues = _mergeMountedMaps(continues, out.continues);
      }
      exitNormals.add(cur);
    }

    final ({bool? matched, Map<String?, bool> remaining}) brk = _extractTarget(
      breaks,
      label,
    );
    exitNormals.add(brk.matched);
    if (!hasDefaultOrWildcard) {
      exitNormals.add(scrutinee);
    }

    return _DeferredOutcome(
      normal: _joinAllMounted(exitNormals),
      breaks: brk.remaining,
      continues: continues,
    );
  }

  ({bool? ifTrue, bool? ifFalse}) _evalCondition(Expression expr, bool? entry) {
    if (entry == null) {
      return (ifTrue: null, ifFalse: null);
    }
    final Expression e = expr.unParenthesized;

    if (e is BooleanLiteral) {
      return e.value
          ? (ifTrue: entry, ifFalse: null)
          : (ifTrue: null, ifFalse: entry);
    }

    if (e is PrefixExpression && e.operator.type == TokenType.BANG) {
      final ({bool? ifTrue, bool? ifFalse}) inner = _evalCondition(
        e.operand,
        entry,
      );
      return (ifTrue: inner.ifFalse, ifFalse: inner.ifTrue);
    }

    if (e is BinaryExpression) {
      final TokenType op = e.operator.type;
      if (op == TokenType.AMPERSAND_AMPERSAND) {
        final ({bool? ifTrue, bool? ifFalse}) left = _evalCondition(
          e.leftOperand,
          entry,
        );
        final ({bool? ifTrue, bool? ifFalse}) right = left.ifTrue != null
            ? _evalCondition(e.rightOperand, left.ifTrue)
            : (ifTrue: null, ifFalse: null);
        return (
          ifTrue: right.ifTrue,
          ifFalse: _joinMounted(left.ifFalse, right.ifFalse),
        );
      }
      if (op == TokenType.BAR_BAR) {
        final ({bool? ifTrue, bool? ifFalse}) left = _evalCondition(
          e.leftOperand,
          entry,
        );
        final ({bool? ifTrue, bool? ifFalse}) right = left.ifFalse != null
            ? _evalCondition(e.rightOperand, left.ifFalse)
            : (ifTrue: null, ifFalse: null);
        return (
          ifTrue: _joinMounted(left.ifTrue, right.ifTrue),
          ifFalse: right.ifFalse,
        );
      }
      if (op == TokenType.EQ_EQ || op == TokenType.BANG_EQ) {
        final Expression lu = e.leftOperand.unParenthesized;
        final Expression ru = e.rightOperand.unParenthesized;
        if (ru is BooleanLiteral) {
          final ({bool? ifTrue, bool? ifFalse}) inner = _evalCondition(
            lu,
            entry,
          );
          final bool wantTrue = (op == TokenType.EQ_EQ) == ru.value;
          return wantTrue
              ? inner
              : (ifTrue: inner.ifFalse, ifFalse: inner.ifTrue);
        }
        if (lu is BooleanLiteral) {
          final ({bool? ifTrue, bool? ifFalse}) inner = _evalCondition(
            ru,
            entry,
          );
          final bool wantTrue = (op == TokenType.EQ_EQ) == lu.value;
          return wantTrue
              ? inner
              : (ifTrue: inner.ifFalse, ifFalse: inner.ifTrue);
        }
      }
    }

    if (e is ConditionalExpression) {
      final ({bool? ifTrue, bool? ifFalse}) c = _evalCondition(
        e.condition,
        entry,
      );
      final ({bool? ifTrue, bool? ifFalse}) t = _evalCondition(
        e.thenExpression,
        c.ifTrue,
      );
      final ({bool? ifTrue, bool? ifFalse}) f = _evalCondition(
        e.elseExpression,
        c.ifFalse,
      );
      return (
        ifTrue: _joinMounted(t.ifTrue, f.ifTrue),
        ifFalse: _joinMounted(t.ifFalse, f.ifFalse),
      );
    }

    if (_isPositiveMountedExpr(e)) {
      return (ifTrue: true, ifFalse: entry);
    }

    final bool? after = _evalExpression(e, entry);
    return (ifTrue: after, ifFalse: after);
  }

  bool _isPositiveMountedExpr(Expression expr) {
    final Expression e = expr.unParenthesized;
    if (e is SimpleIdentifier && e.name == 'mounted') {
      return !_shadowedNames.contains('mounted');
    }
    if (e is PrefixedIdentifier && e.identifier.name == 'mounted') {
      final String p = e.prefix.name;
      if (p == 'this') {
        return true;
      }
      if (p == 'context') {
        return !_shadowedNames.contains('context');
      }
      if (visitor._inConsumerStateClass && p == 'ref') {
        return !_shadowedNames.contains('ref');
      }
      return false;
    }
    if (e is PropertyAccess && e.propertyName.name == 'mounted') {
      final Expression? t = e.target;
      if (t == null || t is ThisExpression) {
        return true;
      }
      if (t is SimpleIdentifier) {
        if (t.name == 'context') {
          return !_shadowedNames.contains('context');
        }
        if (visitor._inConsumerStateClass && t.name == 'ref') {
          return !_shadowedNames.contains('ref');
        }
        return false;
      }
      if (t is PrefixedIdentifier && t.identifier.name == 'context') {
        if (t.prefix.name == 'this') {
          return true;
        }
        return visitor._inConsumerStateClass &&
            t.prefix.name == 'ref' &&
            !_shadowedNames.contains('ref');
      }
      if (t is PropertyAccess && t.propertyName.name == 'context') {
        return t.target is ThisExpression ||
            (visitor._inConsumerStateClass &&
                DartFileIR.fieldTargetName(t.target) == 'ref' &&
                !_shadowedNames.contains('ref'));
      }
    }
    return false;
  }

  bool? _evalExpression(Expression expr, bool? entry) {
    if (entry == null) {
      return null;
    }
    final Expression e = expr.unParenthesized;

    if (e is AwaitExpression) {
      _evalExpression(e.expression, entry);
      _notifyAwait();
      return false;
    }
    if (e is ThrowExpression || e is RethrowExpression) {
      if (e is ThrowExpression) {
        final bool? after = _evalExpression(e.expression, entry);
        if (after != null) {
          _notifyAbrupt(after);
        }
      } else {
        _notifyAbrupt(entry);
      }
      return null;
    }
    if (e is FunctionExpression) {
      return entry;
    }

    if (e is SimpleIdentifier) {
      if (!entry &&
          DartFileIR.isValueRead(e) &&
          !GuardSemantics.isCheckingMountedProperty(e) &&
          !_shadowedNames.contains(e.name)) {
        if (visitor._inConsumerStateClass && e.name == 'ref') {
          _emitUnmounted(
            e,
            '`ref` read in `$sourceDesc` callback without `mounted` check',
          );
        } else if (e.name == 'context') {
          _emitUnmounted(
            e,
            '`context` read in `$sourceDesc` callback without `mounted` check',
          );
        }
      }
      return entry;
    }

    if (e is PrefixedIdentifier) {
      if (_isPositiveMountedExpr(e)) {
        return entry;
      }
      return _evalExpression(e.prefix, entry);
    }

    if (e is PropertyAccess) {
      if (_isPositiveMountedExpr(e)) {
        return entry;
      }
      return e.target != null ? _evalExpression(e.target!, entry) : entry;
    }

    if (e is MethodInvocation) {
      if (e.methodName.name == 'setState' &&
          (e.target == null || e.target is ThisExpression) &&
          !entry) {
        _emitUnmounted(
          e,
          '`setState` in `$sourceDesc` callback without `mounted` check',
        );
      }
      bool? cur = entry;
      if (e.target != null) {
        cur = _evalExpression(e.target!, cur);
      }
      final bool isSyncHof = DartFileIR.isSynchronousHofInvocation(e);
      for (final Argument arg in e.argumentList.arguments) {
        if (cur == null) {
          break;
        }
        final Expression argExpr = arg is NamedArgument
            ? arg.argumentExpression
            : arg as Expression;
        final Expression argUnwrapped = argExpr.unParenthesized;
        if (isSyncHof &&
            argUnwrapped is FunctionExpression &&
            argUnwrapped.body.keyword?.lexeme != 'async') {
          cur = _joinMounted(cur, _evalSyncClosure(argUnwrapped, cur));
        } else {
          cur = _evalExpression(argExpr, cur);
        }
      }
      return cur;
    }

    if (e is FunctionExpressionInvocation) {
      bool? cur = entry;
      final Expression fn = e.function.unParenthesized;
      for (final Argument arg in e.argumentList.arguments) {
        if (cur == null) {
          break;
        }
        final Expression argExpr = arg is NamedArgument
            ? arg.argumentExpression
            : arg as Expression;
        cur = _evalExpression(argExpr, cur);
      }
      if (cur != null &&
          fn is FunctionExpression &&
          fn.body.keyword?.lexeme != 'async') {
        return _evalSyncClosure(fn, cur);
      }
      return cur != null ? _evalExpression(e.function, cur) : null;
    }

    if (e is InstanceCreationExpression) {
      bool? cur = entry;
      for (final Argument arg in e.argumentList.arguments) {
        if (cur == null) {
          break;
        }
        final Expression argExpr = arg is NamedArgument
            ? arg.argumentExpression
            : arg as Expression;
        cur = _evalExpression(argExpr, cur);
      }
      return cur;
    }

    if (e is BinaryExpression) {
      final TokenType op = e.operator.type;
      if (op == TokenType.AMPERSAND_AMPERSAND || op == TokenType.BAR_BAR) {
        final ({bool? ifTrue, bool? ifFalse}) cond = _evalCondition(e, entry);
        return _joinMounted(cond.ifTrue, cond.ifFalse);
      }
      if (op == TokenType.QUESTION_QUESTION) {
        final bool? l = _evalExpression(e.leftOperand, entry);
        final bool? r = l != null ? _evalExpression(e.rightOperand, l) : null;
        return _joinMounted(l, r);
      }
      final bool? l = _evalExpression(e.leftOperand, entry);
      return l != null ? _evalExpression(e.rightOperand, l) : null;
    }

    if (e is ConditionalExpression) {
      final ({bool? ifTrue, bool? ifFalse}) cond = _evalCondition(
        e.condition,
        entry,
      );
      final bool? t = _evalExpression(e.thenExpression, cond.ifTrue);
      final bool? f = _evalExpression(e.elseExpression, cond.ifFalse);
      return _joinMounted(t, f);
    }

    if (e is AssignmentExpression) {
      if (e.operator.type == TokenType.QUESTION_QUESTION_EQ) {
        final bool? l = _evalExpression(e.leftHandSide, entry);
        final bool? r = l != null ? _evalExpression(e.rightHandSide, l) : null;
        return _joinMounted(l, r);
      }
      bool? cur = entry;
      if (e.leftHandSide is! SimpleIdentifier) {
        cur = _evalExpression(e.leftHandSide, cur);
      }
      return cur != null ? _evalExpression(e.rightHandSide, cur) : null;
    }

    if (e is CascadeExpression) {
      bool? cur = _evalExpression(e.target, entry);
      for (final Expression s in e.cascadeSections) {
        if (cur == null) {
          break;
        }
        cur = _evalExpression(s, cur);
      }
      return cur;
    }

    if (e is SwitchExpression) {
      final bool? s = _evalExpression(e.expression, entry);
      if (s == null) {
        return null;
      }
      final List<bool?> exits = <bool?>[];
      for (final SwitchExpressionCase c in e.cases) {
        final Expression? w = c.guardedPattern.whenClause?.expression;
        final bool armEntry = w != null
            ? (_evalCondition(w, s).ifTrue ?? s)
            : s;
        exits.add(_evalExpression(c.expression, armEntry));
      }
      return _joinAllMounted(exits);
    }

    if (e is PrefixExpression) {
      return _evalExpression(e.operand, entry);
    }
    if (e is PostfixExpression) {
      return _evalExpression(e.operand, entry);
    }
    if (e is AsExpression) {
      return _evalExpression(e.expression, entry);
    }
    if (e is IsExpression) {
      return _evalExpression(e.expression, entry);
    }
    if (e is IndexExpression) {
      final bool? cur = e.target != null
          ? _evalExpression(e.target!, entry)
          : entry;
      return cur != null ? _evalExpression(e.index, cur) : null;
    }
    if (e is ListLiteral || e is SetOrMapLiteral) {
      final NodeList<CollectionElement> elements = e is ListLiteral
          ? e.elements
          : (e as SetOrMapLiteral).elements;
      bool? cur = entry;
      for (final CollectionElement el in elements) {
        if (cur == null) {
          break;
        }
        if (el is Expression) {
          cur = _evalExpression(el, cur);
        } else if (el is MapLiteralEntry) {
          cur = _evalExpression(el.key, cur);
          if (cur != null) {
            cur = _evalExpression(el.value, cur);
          }
        } else if (el is SpreadElement) {
          cur = _evalExpression(el.expression, cur);
        }
      }
      return cur;
    }
    if (e is RecordLiteral) {
      bool? cur = entry;
      for (final RecordLiteralField f in e.fields) {
        if (cur == null) {
          break;
        }
        final Expression fieldExpr = f is RecordLiteralNamedField
            ? f.fieldExpression
            : f as Expression;
        cur = _evalExpression(fieldExpr, cur);
      }
      return cur;
    }
    if (e is StringInterpolation) {
      bool? cur = entry;
      for (final InterpolationElement el in e.elements) {
        if (cur == null) {
          break;
        }
        if (el is InterpolationExpression) {
          cur = _evalExpression(el.expression, cur);
        }
      }
      return cur;
    }

    return entry;
  }

  bool _evalSyncClosure(FunctionExpression fn, bool entry) {
    final Set<String> params = <String>{
      for (final FormalParameter p
          in fn.parameters?.parameters ?? const <FormalParameter>[])
        if (p.name != null) p.name!.lexeme,
    };
    return _withScope(params, () {
      final FunctionBody body = fn.body;
      if (body is BlockFunctionBody) {
        return _execStatement(body.block, entry).normal ?? entry;
      }
      if (body is ExpressionFunctionBody) {
        return _evalExpression(body.expression, entry) ?? entry;
      }
      return entry;
    });
  }
}

class _LayoutMutationInspector extends RecursiveAstVisitor<void> {
  _LayoutMutationInspector({required this.onMutation});

  final void Function(AstNode node, String what) onMutation;

  @override
  void visitFunctionExpression(FunctionExpression node) {}

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final String method = node.methodName.name;
    if ((method == 'setState' || method == 'notifyListeners') &&
        (node.target == null || node.target is ThisExpression)) {
      onMutation(node.methodName, method);
    } else if (method == 'invalidate' && node.target?.toSource() == 'ref') {
      onMutation(node, 'ref.invalidate');
    }
    super.visitMethodInvocation(node);
  }

  @override
  void visitAssignmentExpression(AssignmentExpression node) {
    final String lhs = node.leftHandSide.toSource();
    if (lhs.endsWith('.state') || lhs.endsWith('.value')) {
      onMutation(node, '$lhs = ...');
    }
    super.visitAssignmentExpression(node);
  }
}

/// Runs the Stage 4 `safety` pass over a shared [DartFileIR].
void runSafetyPass(
  DartFileIR ir,
  SafetyEmit emit, {
  Set<String> rules = kAllSafetyRules,
}) {
  if (ir.sourceUnit.isGenerated || ir.sourceUnit.unit == null) {
    return;
  }
  final _SafetyVisitor visitor = _SafetyVisitor(
    ir: ir,
    emit: emit,
    enabledRules: rules,
  );
  ir.sourceUnit.unit!.accept(visitor);
  runSafetyRoadmapPass(ir, emit, rules: rules);
}

class _DeclaredPatternNameCollector extends RecursiveAstVisitor<void> {
  _DeclaredPatternNameCollector(this.names);

  final Set<String> names;

  @override
  void visitDeclaredVariablePattern(DeclaredVariablePattern node) {
    names.add(node.name.lexeme);
    super.visitDeclaredVariablePattern(node);
  }
}
