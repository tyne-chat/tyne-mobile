// Fork: when a keep-alive notifier's build() provably runs once per instance,
// its fields cannot carry state from one build() into the next, so
// `keepalive-reset` has nothing to report (tyne-chat/tyne#1101). Riverpod 3
// creates a notifier once per provider element and reuses it on every rebuild,
// automatic retries after build() throws included, so "once" needs all of:
// - build() cannot throw: it only returns or assigns literals, null, const
//   values (resolved reads of `const` variables and enum values included),
//   parameters and fields, and calls `ref.listen` and `ref.onDispose`
//   (Riverpod runs listeners, fireImmediately ones too, guarded);
// - the class never calls `invalidateSelf()`;
// - no production code invalidates or refreshes its provider
//   (`ProviderInvalidations`), and its annotation names no other provider.
// The caller checks that no subtype can override build().
// Fork: CLI linter imports analyzer from transitive SDK deps.
// ignore_for_file: depend_on_referenced_packages

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';

import '../ir.dart';
import '../provider_invalidations.dart';

/// Whether [build] of [classIR] provably runs once per notifier instance.
/// [current] is the unit being linted.
bool keepAliveBuildRunsOnce(
  ClassIR classIR,
  MethodDeclaration build, {
  CompilationUnit? current,
  ProviderInvalidations? invalidations,
}) {
  if (_annotationNamesProvider(classIR.node) ||
      _callsInvalidateSelf(classIR.node)) {
    return false;
  }
  final Set<String> parameters = <String>{
    for (final FormalParameter p
        in build.parameters?.parameters ?? const <FormalParameter>[])
      ?p.name?.lexeme,
  };
  final Set<String> fields = <String>{
    for (final ClassMember member in classIR.node.body.members)
      if (member is FieldDeclaration && !member.isStatic)
        for (final VariableDeclaration v in member.fields.variables)
          v.name.lexeme,
  };
  final _SafeBuild safe = _SafeBuild(names: <String>{...parameters, ...fields});
  if (!safe.body(build.body)) {
    return false;
  }
  return !(invalidations ?? ProviderInvalidations.shared).mayInvalidate(
    providerNamesFor(classIR.name),
    current: current,
  );
}

/// The names riverpod_generator may give the provider of class [className]:
/// `fooProvider` for `Foo`, and also `fooProvider` for `FooNotifier`.
Set<String> providerNamesFor(String className) {
  String lowerFirst(String s) =>
      s.isEmpty ? s : s[0].toLowerCase() + s.substring(1);
  return <String>{
    '${lowerFirst(className)}Provider',
    if (className.endsWith('Notifier') && className.length > 'Notifier'.length)
      '${lowerFirst(className.substring(0, className.length - 8))}Provider',
  };
}

/// `@Riverpod(name: ...)` renames the provider: its invalidations cannot be
/// matched, so build() is not credited.
bool _annotationNamesProvider(ClassDeclaration node) => node.metadata.any(
  (Annotation a) =>
      a.name.name == 'Riverpod' &&
      (a.arguments?.arguments.any(
            (Argument arg) => arg is NamedArgument && arg.name.lexeme == 'name',
          ) ??
          false),
);

bool _callsInvalidateSelf(ClassDeclaration node) {
  final _InvalidateSelfFinder finder = _InvalidateSelfFinder();
  node.accept(finder);
  return finder.found;
}

class _InvalidateSelfFinder extends RecursiveAstVisitor<void> {
  bool found = false;

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (node.methodName.name == 'invalidateSelf') {
      found = true;
    }
    super.visitMethodInvocation(node);
  }

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    // A tear-off (`onTap: ref.invalidateSelf`) can run it later too.
    if (node.name == 'invalidateSelf') {
      found = true;
    }
    super.visitSimpleIdentifier(node);
  }
}

/// Recognises a build() that cannot throw; anything it does not know is
/// unsafe.
class _SafeBuild {
  _SafeBuild({required this.names});

  /// Build parameters and the class's fields: reading them cannot throw.
  final Set<String> names;

  bool body(FunctionBody body) => switch (body) {
    ExpressionFunctionBody(:final Expression expression) =>
      !body.isAsynchronous && !body.isGenerator && value(expression),
    BlockFunctionBody(:final Block block) =>
      !body.isAsynchronous &&
          !body.isGenerator &&
          block.statements.every(statement),
    _ => false,
  };

  bool statement(Statement s) => switch (s) {
    ReturnStatement(:final Expression? expression) =>
      expression == null || value(expression),
    ExpressionStatement(:final Expression expression) => effect(expression),
    _ => false,
  };

  /// An expression statement: a plain assignment, or `ref.listen` /
  /// `ref.onDispose`, alone or as a cascade on `ref`.
  bool effect(Expression e) => switch (e) {
    AssignmentExpression(
      :final operator,
      :final Expression leftHandSide,
      :final Expression rightHandSide,
    ) =>
      operator.lexeme == '=' &&
          _assignable(leftHandSide) &&
          value(rightHandSide),
    MethodInvocation(:final Expression? target) =>
      _isRef(target) && _refCall(e),
    CascadeExpression(:final Expression target, :final cascadeSections) =>
      _isRef(target) &&
          cascadeSections.every(
            (Expression section) =>
                section is MethodInvocation && _refCall(section),
          ),
    _ => false,
  };

  bool _assignable(Expression e) => switch (e) {
    SimpleIdentifier(:final String name) => names.contains(name),
    PropertyAccess(:final Expression? target, :final propertyName) =>
      target is ThisExpression && names.contains(propertyName.name),
    _ => false,
  };

  bool _isRef(Expression? e) => e is SimpleIdentifier && e.name == 'ref';

  bool _refCall(MethodInvocation call) {
    final String name = call.methodName.name;
    if (name != 'listen' && name != 'onDispose') {
      return false;
    }
    return call.argumentList.arguments.every(
      (Argument a) => argument(a is NamedArgument ? a.argumentExpression : a),
    );
  }

  /// An argument to `ref.listen` / `ref.onDispose`: evaluating it cannot
  /// throw. Closures and tear-offs run later, and guarded.
  bool argument(Object? a) => switch (a) {
    FunctionExpression() => true,
    SimpleIdentifier() || PrefixedIdentifier() => true,
    Expression() when providerNameOf(a) != null => _providerArgs(a),
    Expression() => value(a),
    _ => false,
  };

  /// A provider expression whose own arguments cannot throw:
  /// `fooProvider(id)`, `fooProvider.select((s) => s.x)`.
  bool _providerArgs(Expression e) => switch (e) {
    MethodInvocation(:final Expression? target, :final argumentList) =>
      (target == null || argument(target)) &&
          argumentList.arguments.every(
            (Argument a) =>
                argument(a is NamedArgument ? a.argumentExpression : a),
          ),
    FunctionExpressionInvocation(
      :final Expression function,
      :final argumentList,
    ) =>
      argument(function) &&
          argumentList.arguments.every(
            (Argument a) =>
                argument(a is NamedArgument ? a.argumentExpression : a),
          ),
    PropertyAccess(:final Expression? target) =>
      target == null || argument(target),
    _ => true,
  };

  /// A value that cannot throw to compute.
  bool value(Expression e) => switch (e) {
    NullLiteral() ||
    BooleanLiteral() ||
    IntegerLiteral() ||
    DoubleLiteral() ||
    SimpleStringLiteral() => true,
    AdjacentStrings(:final strings) => strings.every(value),
    SimpleIdentifier(:final String name) =>
      names.contains(name) || _constReference(e),
    PrefixedIdentifier() || PropertyAccess() => _constReference(e),
    ParenthesizedExpression(:final Expression expression) => value(expression),
    InstanceCreationExpression(:final bool isConst) => isConst,
    TypedLiteral(:final constKeyword) when constKeyword != null => true,
    ListLiteral(:final elements) => elements.every(_element),
    SetOrMapLiteral(:final elements) => elements.every(_element),
    _ => false,
  };

  /// A read of a `const` variable: a static or top-level `const`, or an enum
  /// value (`CloudComposerAttachments.empty`, tyne-chat/tyne#1119). Known only
  /// from the resolved unit; a `static final` (initialised on first read) or a
  /// getter runs code, and an unresolved name may be either.
  bool _constReference(Expression e) {
    final Expression? resolved = resolvedTwin(e);
    final Element? element = switch (resolved) {
      SimpleIdentifier() => resolved.element,
      PrefixedIdentifier() => resolved.identifier.element,
      PropertyAccess() => resolved.propertyName.element,
      _ => null,
    };
    return element is GetterElement && element.variable.isConst;
  }

  bool _element(CollectionElement element) => switch (element) {
    Expression() => value(element),
    MapLiteralEntry(:final Expression key, :final Expression value) =>
      this.value(key) && this.value(value),
    _ => false,
  };
}
