// Fork: proves that a Future an `onDispose` callback drops cannot complete with
// an error, so `unhandled-async-ondispose` need not report it
// (tyne-chat/tyne#990). Every proof rests on dart:async behaviour read in the
// SDK (Dart 3.12, Flutter 3.50):
// - `StreamController.close()` returns the done future, which both controller
//   kinds only ever complete with `null`, whatever `onCancel` does.
// - A broadcast controller's `_recordCancel` always returns `null`, so a
//   subscription's `cancel()` never fails, whatever its `onCancel` does.
// - A single-subscription controller's cancel future fails through its
//   `onCancel` or a pending `addStream`; since either can be set through an
//   alias, those subscriptions are left unproven.
// - `where`, `map`, `expand`, `handleError`, `take`, `skip`, `distinct`,
//   `takeWhile` and `skipWhile` are `_ForwardingStream`s and `asyncMap` sets
//   `onCancel = subscription.cancel`: their cancel future is the source's.
// Names are followed only where every value they can hold is known: locals of
// the linted file by element; elsewhere by lexical scope over the unresolved
// declaration, giving up on parameters, pattern and loop variables, shadowing,
// compound writes, and a declared type whose member could be an extension's.
// A private field counts every write in its library (parts included,
// constructor initializers and `this.` parameters too). Instance members are
// left unproven when any production subtype could override them (a subclass
// declaring the member, or anything implementing or mixing in the class).
// Anything else (another package, an interface call, a test double) stays
// reported or reviewed.
// Fork: CLI linter imports analyzer from transitive SDK deps.
// ignore_for_file: depend_on_referenced_packages

import 'dart:io';

import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/scope.dart';
import 'package:analyzer/dart/element/type.dart';

/// Stream methods whose subscription's `cancel()` is the source's.
const Set<String> _kTransparentStreamMethods = <String>{
  'where',
  'map',
  'expand',
  'handleError',
  'take',
  'skip',
  'distinct',
  'takeWhile',
  'skipWhile',
  'asyncMap',
};

const int _kMaxDepth = 6;

/// Where an expression comes from: the resolved file being linted (elements
/// and types known), or another file's unresolved parse.
enum _Ctx { resolved, parsed }

/// An expression a name can hold, with where it comes from.
typedef _Val = ({Expression expr, _Ctx ctx});

/// A declaration node, with where it comes from.
typedef _Decl = ({AstNode node, _Ctx ctx});

/// Kind of a `dart:async` StreamController construction.
enum _ControllerKind { single, broadcast }

/// The parts of a class-like declaration the override scan needs.
typedef _Shape = ({
  String name,
  List<String> extendsOrOn,
  List<String> interfaces,
  List<String> mixins,
  List<ClassMember> members,
});

class DisposeFutureProver {
  DisposeFutureProver({required this.repoRoot});

  /// One prover per run, rooted at the working directory (the app
  /// repository), so parsed libraries and the override scan are shared.
  static final DisposeFutureProver shared = DisposeFutureProver(
    repoRoot: Directory.current.absolute.path,
  );

  /// Absolute path of the app repository; production code lives under
  /// `lib/`, `dart_sdk/lib/` and `packages/*/lib/`.
  final String repoRoot;

  final Map<String, ParsedLibraryResult?> _parsedLibraries =
      <String, ParsedLibraryResult?>{};
  final Map<CompilationUnit, LibraryFragment> _fragmentOfUnit =
      Map<CompilationUnit, LibraryFragment>.identity();
  final Map<String, List<CompilationUnitMember>> _declarationsByName =
      <String, List<CompilationUnitMember>>{};
  final Map<String, CompilationUnit> _parsedFiles = <String, CompilationUnit>{};
  final Map<String, String> _fileText = <String, String>{};
  List<File>? _productionFiles;

  /// The resolved unit of the current [provesSafe] call, and its path.
  CompilationUnit? _current;
  String? _currentPath;

  /// Whether the Future [dropped] produces cannot complete with an error.
  /// [dropped] is the expression the rule reports, from a resolved unit: an
  /// invocation such as `sub.cancel()`, or a tear-off such as `bus.dispose`.
  bool provesSafe(AstNode dropped) {
    final AstNode root = dropped.root;
    if (root is! CompilationUnit) {
      return false;
    }
    _current = root;
    _currentPath = root.declaredFragment?.source.fullName;
    try {
      return _futureCannotFail(dropped, _Ctx.resolved, 0);
    } on Exception {
      // Such as a stale analysis session: leave the finding to review.
      return false;
    } finally {
      _current = null;
      _currentPath = null;
    }
  }

  bool _futureCannotFail(AstNode node, _Ctx ctx, int depth) {
    if (depth > _kMaxDepth) {
      return false;
    }
    final Expression? target;
    final String name;
    final Element? element;
    if (node is MethodInvocation) {
      target = node.realTarget;
      name = node.methodName.name;
      element = node.methodName.element;
    } else if (node is PrefixedIdentifier) {
      target = node.prefix;
      name = node.identifier.name;
      element = node.identifier.element;
    } else if (node is PropertyAccess) {
      target = node.realTarget;
      name = node.propertyName.name;
      element = node.propertyName.element;
    } else {
      return false;
    }
    if (target == null) {
      return false;
    }
    final bool resolved = ctx == _Ctx.resolved;
    if (name == 'close' &&
        (!resolved || _isDartAsyncMember(element, 'StreamController'))) {
      return _controllerKind(target, ctx, depth + 1, member: 'close') != null;
    }
    if (name == 'cancel' &&
        (!resolved || _isDartAsyncMember(element, 'StreamSubscription'))) {
      return _subscriptionCancelSafe(target, ctx, depth + 1);
    }
    // A method of ours that only returns another provable Future.
    if (resolved && element is MethodElement) {
      return _delegatesToSafeFuture(element, depth + 1);
    }
    return false;
  }

  bool _isDartAsyncMember(Element? element, String className) {
    final Element? owner = element?.enclosingElement;
    return owner is InterfaceElement &&
        owner.name == className &&
        owner.library.uri.toString() == 'dart:async';
  }

  // ---------------------------------------------------------------------------
  // Subscriptions

  bool _subscriptionCancelSafe(Expression receiver, _Ctx ctx, int depth) {
    final List<_Val>? sources = _assignedValues(receiver, ctx, 'cancel');
    if (sources == null || sources.isEmpty) {
      return false;
    }
    for (final _Val value in sources) {
      final Expression v = value.expr.unParenthesized;
      if (v is NullLiteral) {
        continue;
      }
      if (v is ConditionalExpression) {
        if (!_branchIsListenOrNull(v.thenExpression, value.ctx, depth) ||
            !_branchIsListenOrNull(v.elseExpression, value.ctx, depth)) {
          return false;
        }
        continue;
      }
      if (!_isListenOnSafeStream(v, value.ctx, depth)) {
        return false;
      }
    }
    return true;
  }

  bool _branchIsListenOrNull(Expression e, _Ctx ctx, int depth) {
    final Expression u = e.unParenthesized;
    return u is NullLiteral || _isListenOnSafeStream(u, ctx, depth);
  }

  bool _isListenOnSafeStream(Expression e, _Ctx ctx, int depth) {
    if (e is! MethodInvocation || e.methodName.name != 'listen') {
      return false;
    }
    final Expression? stream = e.realTarget;
    if (stream == null) {
      return false;
    }
    if (ctx == _Ctx.resolved &&
        !_isDartAsyncMember(e.methodName.element, 'Stream')) {
      return false;
    }
    return _streamCancelSafe(stream, ctx, depth + 1);
  }

  /// Whether cancelling a subscription to [stream] cannot fail.
  bool _streamCancelSafe(Expression stream, _Ctx ctx, int depth) {
    if (depth > _kMaxDepth) {
      return false;
    }
    final Expression e = stream.unParenthesized;
    // A forwarding transform: the cancel is the source's.
    if (e is MethodInvocation &&
        _kTransparentStreamMethods.contains(e.methodName.name)) {
      final Expression? source = e.realTarget;
      if (source == null) {
        return false;
      }
      if (ctx == _Ctx.resolved &&
          !_isDartAsyncMember(e.methodName.element, 'Stream')) {
        return false;
      }
      return _streamCancelSafe(source, ctx, depth + 1);
    }
    // `controller.stream`.
    final ({Expression target, String name, Element? element})? access =
        _propertyAccess(e);
    if (access != null && access.name == 'stream') {
      if (ctx == _Ctx.resolved &&
          !_isDartAsyncMember(access.element, 'StreamController')) {
        return _streamFromMember(e, ctx, depth);
      }
      // A single-subscription controller's cancel can fail through an
      // `onCancel` or `addStream` set on any alias of it: not proven.
      return _controllerKind(access.target, ctx, depth + 1, member: 'stream') ==
          _ControllerKind.broadcast;
    }
    return _streamFromMember(e, ctx, depth);
  }

  /// A getter, function, local or field of ours that yields a stream.
  bool _streamFromMember(Expression e, _Ctx ctx, int depth) {
    if (ctx == _Ctx.resolved) {
      final Element? element = _elementOf(e);
      if (element is GetterElement && element.isOriginDeclaration) {
        return _returnsSafeStream(element, depth + 1);
      }
      if (e is MethodInvocation &&
          (element is TopLevelFunctionElement ||
              (element is MethodElement && element.isStatic))) {
        return _returnsSafeStream(element! as ExecutableElement, depth + 1);
      }
      return _allValuesSafeStreams(_assignedValues(e, ctx, 'listen'), depth);
    }
    if (e is SimpleIdentifier ||
        (e is PropertyAccess && e.target is ThisExpression)) {
      return _allValuesSafeStreams(_assignedValues(e, ctx, 'listen'), depth);
    }
    if (e is MethodInvocation && e.realTarget == null) {
      final Element? fn = _lookUpExpressionName(e.methodName.name, e);
      if (fn is TopLevelFunctionElement) {
        return _returnsSafeStream(fn, depth + 1);
      }
    }
    return false;
  }

  bool _allValuesSafeStreams(List<_Val>? values, int depth) =>
      values != null &&
      values.isNotEmpty &&
      values.every((_Val v) => _streamCancelSafe(v.expr, v.ctx, depth + 1));

  /// Whether every value [exec] returns is a stream whose cancel cannot fail.
  bool _returnsSafeStream(ExecutableElement exec, int depth) {
    if (!_isProduction(exec) ||
        _mayBeOverridden(exec) ||
        !_typeAllows(exec.returnType, 'listen')) {
      return false;
    }
    final _Decl? decl = _declaration(exec);
    if (decl == null) {
      return false;
    }
    final FunctionBody? body = _bodyOf(decl.node);
    if (body == null || body.isAsynchronous || body.isGenerator) {
      return false;
    }
    final List<Expression>? returns = _returnedExpressions(body);
    return returns != null &&
        returns.isNotEmpty &&
        returns.every((Expression r) => _streamCancelSafe(r, decl.ctx, depth));
  }

  // ---------------------------------------------------------------------------
  // Delegation: `Future<void> dispose() => _controller.close();`

  bool _delegatesToSafeFuture(MethodElement method, int depth) {
    if (!_isProduction(method) || _mayBeOverridden(method)) {
      return false;
    }
    final _Decl? decl = _declaration(method);
    if (decl == null) {
      return false;
    }
    final FunctionBody? body = _bodyOf(decl.node);
    if (body is! ExpressionFunctionBody || body.isAsynchronous) {
      return false;
    }
    return _futureCannotFail(body.expression.unParenthesized, decl.ctx, depth);
  }

  // ---------------------------------------------------------------------------
  // StreamController constructions

  /// The kind of `dart:async` StreamController [e] always holds, or null.
  /// [member] is what the caller invokes on it (`close`, `stream`).
  _ControllerKind? _controllerKind(
    Expression e,
    _Ctx ctx,
    int depth, {
    required String member,
  }) {
    if (depth > _kMaxDepth) {
      return null;
    }
    final Expression u = e.unParenthesized;
    final _ControllerKind? direct = _constructionKind(u, ctx);
    if (direct != null) {
      return direct;
    }
    final List<_Val>? values = _assignedValues(u, ctx, member);
    if (values == null || values.isEmpty) {
      return null;
    }
    _ControllerKind? kind;
    for (final _Val v in values) {
      final _ControllerKind? k = _constructionKind(
        v.expr.unParenthesized,
        v.ctx,
      );
      if (k == null || (kind != null && k != kind)) {
        return null;
      }
      kind = k;
    }
    return kind;
  }

  /// `StreamController<T>(...)` or `StreamController<T>.broadcast(...)` where
  /// `StreamController` is dart:async's.
  _ControllerKind? _constructionKind(Expression e, _Ctx ctx) {
    final String typeName;
    final String? ctorName;
    Element? typeElement;
    if (e is InstanceCreationExpression) {
      if (e.constructorName.type.importPrefix != null && ctx == _Ctx.parsed) {
        return null;
      }
      typeName = e.constructorName.type.name.lexeme;
      ctorName = e.constructorName.name?.name;
      typeElement = e.constructorName.type.element;
    } else if (ctx == _Ctx.parsed &&
        e is MethodInvocation &&
        e.realTarget is SimpleIdentifier) {
      // Unresolved `StreamController.broadcast(...)`.
      typeName = (e.realTarget! as SimpleIdentifier).name;
      ctorName = e.methodName.name;
    } else if (ctx == _Ctx.parsed &&
        e is MethodInvocation &&
        e.target == null) {
      // Unresolved `StreamController(...)`.
      typeName = e.methodName.name;
      ctorName = null;
    } else {
      return null;
    }
    if (typeName != 'StreamController') {
      return null;
    }
    if (ctx == _Ctx.parsed) {
      typeElement = _lookUpExpressionName('StreamController', e);
    }
    if (typeElement is! InterfaceElement ||
        typeElement.library.uri.toString() != 'dart:async') {
      return null;
    }
    return switch (ctorName) {
      null => _ControllerKind.single,
      'broadcast' => _ControllerKind.broadcast,
      _ => null,
    };
  }

  // ---------------------------------------------------------------------------
  // Values a name can hold

  /// Every expression [e] (a local, or a private field) is ever assigned,
  /// with where each comes from; null when that cannot be told. The name's
  /// declared type must have [member] as an instance member (or be
  /// `dynamic`), so the call dispatches to the value's own `member`.
  List<_Val>? _assignedValues(Expression e, _Ctx ctx, String member) {
    final Expression u = e.unParenthesized;
    if (ctx == _Ctx.resolved) {
      final Element? element = _elementOf(u);
      if (element is LocalVariableElement) {
        return _resolvedLocalValues(element, member);
      }
      final FieldElement? field = _fieldOf(element);
      return field == null ? null : _fieldValues(field, member);
    }
    if (u is PropertyAccess && u.target is ThisExpression) {
      final AstNode? at = _enclosingMember(u);
      final FieldElement? field = at == null
          ? null
          : _lexicalClass(at)?.getField(u.propertyName.name);
      return field == null ? null : _fieldValues(field, member);
    }
    if (u is SimpleIdentifier) {
      return _parsedNameValues(u, member);
    }
    return null;
  }

  FieldElement? _fieldOf(Element? element) {
    if (element is FieldElement) {
      return element;
    }
    if (element is GetterElement && element.isOriginVariable) {
      final PropertyInducingElement variable = element.variable;
      return variable is FieldElement ? variable : null;
    }
    return null;
  }

  /// Values of a local of the linted file, matched by element.
  List<_Val>? _resolvedLocalValues(
    LocalVariableElement element,
    String member,
  ) {
    final CompilationUnit? unit = _current;
    if (unit == null || !_typeAllows(element.type, member)) {
      return null;
    }
    final _ResolvedLocalFinder finder = _ResolvedLocalFinder(element);
    unit.accept(finder);
    if (!finder.declared || finder.ambiguous) {
      return null;
    }
    return <_Val>[
      for (final Expression v in finder.values) (expr: v, ctx: _Ctx.resolved),
    ];
  }

  /// Values of a plain name in an unresolved declaration, by lexical scope.
  List<_Val>? _parsedNameValues(SimpleIdentifier id, String member) {
    final String name = id.name;
    final AstNode? at = _enclosingMember(id);
    if (at == null) {
      return null;
    }
    final _BindingFinder bindings = _BindingFinder(name);
    at.accept(bindings);
    if (bindings.otherBindings > 0 || bindings.locals.length > 1) {
      return null;
    }
    if (bindings.locals.length == 1) {
      final VariableDeclaration local = bindings.locals.single;
      if (bindings.ambiguousWrite ||
          !_inScopeOf(local, id) ||
          !_annotationAllows(local, member)) {
        return null;
      }
      return <_Val>[
        if (local.initializer != null)
          (expr: local.initializer!, ctx: _Ctx.parsed),
        for (final Expression w in bindings.writes) (expr: w, ctx: _Ctx.parsed),
      ];
    }
    final FieldElement? field = _lexicalClass(at)?.getField(name);
    return field == null ? null : _fieldValues(field, member);
  }

  /// Values of a private field: its initializer and, unless it is final and
  /// initialized where declared, every write in its library (parts included).
  List<_Val>? _fieldValues(FieldElement field, String member) {
    final String? name = field.name;
    final Element owner = field.enclosingElement;
    final String? ownerName = owner.name;
    if (name == null ||
        ownerName == null ||
        owner is! InterfaceElement ||
        !field.isPrivate ||
        !field.isOriginDeclaration ||
        field.isExternal ||
        field.isAbstract ||
        !_typeAllows(field.type, member)) {
      return null;
    }
    // A subclass in the library could override the field with a getter.
    if (!field.isStatic && _subtypeMayOverride(ownerName, name)) {
      return null;
    }
    final _Decl? decl = _declaration(field);
    if (decl == null) {
      return null;
    }
    final AstNode node = decl.node;
    if (node is! VariableDeclaration ||
        node.parent?.parent is! FieldDeclaration) {
      return null;
    }
    final List<_Val> values = <_Val>[
      if (node.initializer != null) (expr: node.initializer!, ctx: decl.ctx),
    ];
    if (field.isFinal && node.initializer != null) {
      return values;
    }
    final List<({CompilationUnit unit, _Ctx ctx})>? units = _libraryUnits(
      field.library,
    );
    if (units == null) {
      return null;
    }
    for (final ({CompilationUnit unit, _Ctx ctx}) unit in units) {
      final _FieldWriteFinder finder = _FieldWriteFinder(name);
      unit.unit.accept(finder);
      if (finder.ambiguous) {
        return null;
      }
      values.addAll(<_Val>[
        for (final Expression v in finder.values) (expr: v, ctx: unit.ctx),
      ]);
    }
    return values;
  }

  /// Every unit of [library]: the linted file resolved, the others parsed.
  List<({CompilationUnit unit, _Ctx ctx})>? _libraryUnits(
    LibraryElement library,
  ) {
    final List<({CompilationUnit unit, _Ctx ctx})> units =
        <({CompilationUnit unit, _Ctx ctx})>[];
    ParsedLibraryResult? parsed;
    for (final LibraryFragment fragment in library.fragments) {
      final String path = fragment.source.fullName;
      if (path == _currentPath && _current != null) {
        units.add((unit: _current!, ctx: _Ctx.resolved));
        continue;
      }
      parsed ??= _parsedLibrary(library);
      final CompilationUnit? unit = parsed?.units
          .where((ParsedUnitResult u) => u.path == path)
          .firstOrNull
          ?.unit;
      if (unit == null) {
        return null;
      }
      units.add((unit: unit, ctx: _Ctx.parsed));
    }
    return units;
  }

  // ---------------------------------------------------------------------------
  // Lexical scope in unresolved declarations

  /// The class member, or top-level function or variable, holding [at].
  AstNode? _enclosingMember(AstNode at) {
    for (AstNode? cur = at; cur != null; cur = cur.parent) {
      if (cur is ClassMember) {
        return cur;
      }
      if (cur.parent is CompilationUnit) {
        return cur is FunctionDeclaration || cur is TopLevelVariableDeclaration
            ? cur
            : null;
      }
    }
    return null;
  }

  /// The class, mixin or enum declaring [member]; null for a top-level
  /// member or an extension (whose names can resolve to the extended type).
  InterfaceElement? _lexicalClass(AstNode member) {
    for (AstNode? cur = member.parent; cur != null; cur = cur.parent) {
      final String? name = switch (cur) {
        ClassDeclaration(:final ClassNamePart namePart) =>
          namePart.typeName.lexeme,
        MixinDeclaration(:final Token name) => name.lexeme,
        EnumDeclaration(:final ClassNamePart namePart) =>
          namePart.typeName.lexeme,
        _ => null,
      };
      if (name != null) {
        final Element? element = _scopeOf(cur)?.lookup(name).getter;
        return element is InterfaceElement ? element : null;
      }
      if (cur is CompilationUnitMember) {
        return null;
      }
    }
    return null;
  }

  /// What a name used as an expression at [at] means at library level, or
  /// null when a local, parameter, type parameter or class member (inherited
  /// ones included) could shadow it.
  Element? _lookUpExpressionName(String name, AstNode at) {
    final AstNode? member = _enclosingMember(at);
    if (member == null) {
      return null;
    }
    final _BindingFinder bindings = _BindingFinder(name);
    member.accept(bindings);
    if (bindings.otherBindings > 0 || bindings.locals.isNotEmpty) {
      return null;
    }
    if (member is ClassMember) {
      final InterfaceElement? cls = _lexicalClass(member);
      if (cls == null ||
          cls.typeParameters.any((TypeParameterElement p) => p.name == name)) {
        return null;
      }
      for (final InterfaceType t in <InterfaceType>[
        cls.thisType,
        ...cls.allSupertypes,
      ]) {
        if (t.getMethod(name) != null ||
            t.getGetter(name) != null ||
            t.getSetter(name) != null) {
          return null;
        }
      }
    }
    return _scopeOf(at)?.lookup(name).getter;
  }

  Scope? _scopeOf(AstNode at) {
    final AstNode root = at.root;
    if (root is! CompilationUnit) {
      return null;
    }
    return (_fragmentOfUnit[root] ?? root.declaredFragment)?.scope;
  }

  /// Whether [use] is inside the block (or `for`) that declares [local].
  bool _inScopeOf(VariableDeclaration local, AstNode use) {
    final AstNode? holder = local.parent?.parent;
    final AstNode? scope =
        holder is VariableDeclarationStatement ||
            holder is ForPartsWithDeclarations
        ? holder?.parent
        : null;
    if (scope == null) {
      return false;
    }
    for (AstNode? cur = use; cur != null; cur = cur.parent) {
      if (identical(cur, scope)) {
        return true;
      }
    }
    return false;
  }

  /// Whether a local's type annotation, if any, has [member] as an instance
  /// member. Without one the type is inferred from the values, which are
  /// checked themselves.
  bool _annotationAllows(VariableDeclaration local, String member) {
    final AstNode? list = local.parent;
    if (list is! VariableDeclarationList) {
      return false;
    }
    final TypeAnnotation? type = list.type;
    if (type == null) {
      return true;
    }
    if (type is! NamedType || type.importPrefix != null) {
      return false;
    }
    final String name = type.name.lexeme;
    if (name == 'dynamic') {
      return true;
    }
    if (_declaresTypeParameter(local, name)) {
      return false;
    }
    final Element? element = _scopeOf(local)?.lookup(name).getter;
    return element is InterfaceElement && _typeAllows(element.thisType, member);
  }

  bool _declaresTypeParameter(AstNode at, String name) {
    AstNode? top = at;
    while (top != null && top.parent is! CompilationUnit) {
      top = top.parent;
    }
    final _TypeParameterFinder finder = _TypeParameterFinder(name);
    top?.accept(finder);
    return finder.found;
  }

  /// Whether a value of static type [type] dispatches `member` to the
  /// value's own instance member rather than to an extension.
  bool _typeAllows(DartType? type, String member) {
    if (type is DynamicType) {
      return true;
    }
    if (type is! InterfaceType) {
      return false;
    }
    for (final InterfaceType t in <InterfaceType>[
      type,
      ...type.allSupertypes,
    ]) {
      if (t.getMethod(member) != null || t.getGetter(member) != null) {
        return true;
      }
    }
    return false;
  }

  // ---------------------------------------------------------------------------
  // Declarations and production code

  /// [element]'s declaration: from the linted file when it is declared there,
  /// else from its library's parse.
  _Decl? _declaration(Element element) {
    final Fragment fragment = element.firstFragment;
    final String? path = fragment.libraryFragment?.source.fullName;
    final CompilationUnit? current = _current;
    if (current != null && path != null && path == _currentPath) {
      final _DeclarationFinder finder = _DeclarationFinder(fragment);
      current.accept(finder);
      final AstNode? node = finder.node;
      return node == null ? null : (node: node, ctx: _Ctx.resolved);
    }
    final LibraryElement? library = element.library;
    if (library == null) {
      return null;
    }
    final AstNode? node = _parsedLibrary(
      library,
    )?.getFragmentDeclaration(fragment)?.node;
    return node == null ? null : (node: node, ctx: _Ctx.parsed);
  }

  ParsedLibraryResult? _parsedLibrary(LibraryElement library) {
    final String key = library.uri.toString();
    if (_parsedLibraries.containsKey(key)) {
      return _parsedLibraries[key];
    }
    final SomeParsedLibraryResult result = library.session
        .getParsedLibraryByElement(library);
    final ParsedLibraryResult? parsed = result is ParsedLibraryResult
        ? result
        : null;
    _parsedLibraries[key] = parsed;
    if (parsed != null) {
      for (final ParsedUnitResult unit in parsed.units) {
        final LibraryFragment? fragment = library.fragments
            .where((LibraryFragment f) => f.source.fullName == unit.path)
            .firstOrNull;
        if (fragment != null) {
          _fragmentOfUnit[unit.unit] = fragment;
        }
      }
    }
    return parsed;
  }

  bool _isProduction(Element element) {
    final String? path = element.library?.firstFragment.source.fullName;
    if (path == null || !path.startsWith(repoRoot)) {
      return false;
    }
    final String rel = path.substring(repoRoot.length);
    return rel.startsWith('/lib/') ||
        rel.startsWith('/dart_sdk/lib/') ||
        RegExp('^/packages/[^/]+/lib/').hasMatch(rel);
  }

  /// Whether an instance member could dispatch elsewhere at run time.
  /// Static and top-level members cannot.
  bool _mayBeOverridden(ExecutableElement exec) {
    if (exec is TopLevelFunctionElement || exec.isStatic) {
      return false;
    }
    final Element? owner = exec.enclosingElement;
    final String? className = owner?.name;
    final String? member = exec.name;
    if (owner is! InterfaceElement || className == null || member == null) {
      return true;
    }
    return _subtypeMayOverride(className, member);
  }

  /// Whether any production subtype of the class named [className] (matched
  /// by name, so over-approximated) may override [member]: one that declares
  /// it, and anything that implements or mixes in a class on the way, since
  /// such a class can inherit another implementation.
  bool _subtypeMayOverride(String className, String member) {
    final Set<String> seen = <String>{className};
    final List<String> queue = <String>[className];
    while (queue.isNotEmpty) {
      final String name = queue.removeLast();
      for (final CompilationUnitMember decl in _declarationsNaming(name)) {
        final _Shape? shape = _shape(decl);
        if (shape == null) {
          continue;
        }
        if (shape.interfaces.contains(name) || shape.mixins.contains(name)) {
          return true;
        }
        if (!shape.extendsOrOn.contains(name)) {
          continue;
        }
        if (shape.mixins.isNotEmpty ||
            decl is ClassTypeAlias ||
            shape.members.any((ClassMember m) => _declaresName(m, member))) {
          return true;
        }
        if (seen.add(shape.name)) {
          queue.add(shape.name);
        }
      }
    }
    return false;
  }

  /// Top-level declarations of every production file mentioning [name], and
  /// of the linted file (which may differ from disk).
  List<CompilationUnitMember> _declarationsNaming(String name) =>
      <CompilationUnitMember>[
        ..._declarationsByName.putIfAbsent(name, () {
          final RegExp word = RegExp(r'\b' + RegExp.escape(name) + r'\b');
          return <CompilationUnitMember>[
            for (final File file in _production())
              if (word.hasMatch(
                _fileText.putIfAbsent(file.path, file.readAsStringSync),
              ))
                ..._parsedFiles
                    .putIfAbsent(
                      file.path,
                      () => parseString(
                        content: _fileText[file.path]!,
                        throwIfDiagnostics: false,
                      ).unit,
                    )
                    .declarations,
          ];
        }),
        ...?_current?.declarations,
      ];

  _Shape? _shape(CompilationUnitMember decl) {
    List<String> names(Iterable<NamedType>? types) => <String>[
      for (final NamedType t in types ?? const <NamedType>[]) t.name.lexeme,
    ];
    return switch (decl) {
      ClassDeclaration() => (
        name: decl.namePart.typeName.lexeme,
        extendsOrOn: names(<NamedType>[?decl.extendsClause?.superclass]),
        interfaces: names(decl.implementsClause?.interfaces),
        mixins: names(decl.withClause?.mixinTypes),
        members: decl.body.members,
      ),
      MixinDeclaration() => (
        name: decl.name.lexeme,
        extendsOrOn: names(decl.onClause?.superclassConstraints),
        interfaces: names(decl.implementsClause?.interfaces),
        mixins: const <String>[],
        members: decl.body.members,
      ),
      EnumDeclaration() => (
        name: decl.namePart.typeName.lexeme,
        extendsOrOn: const <String>[],
        interfaces: names(decl.implementsClause?.interfaces),
        mixins: names(decl.withClause?.mixinTypes),
        members: decl.body.members,
      ),
      ClassTypeAlias() => (
        name: decl.name.lexeme,
        extendsOrOn: names(<NamedType>[decl.superclass]),
        interfaces: names(decl.implementsClause?.interfaces),
        mixins: names(decl.withClause.mixinTypes),
        members: const <ClassMember>[],
      ),
      _ => null,
    };
  }

  bool _declaresName(ClassMember member, String name) => switch (member) {
    MethodDeclaration() => member.name.lexeme == name,
    FieldDeclaration() => member.fields.variables.any(
      (VariableDeclaration v) => v.name.lexeme == name,
    ),
    _ => false,
  };

  List<File> _production() => _productionFiles ??= <File>[
    for (final String root in <String>['lib', 'dart_sdk/lib', 'packages'])
      if (Directory('$repoRoot/$root').existsSync())
        ...Directory('$repoRoot/$root')
            .listSync(recursive: true)
            .whereType<File>()
            .where(
              (File f) =>
                  f.path.endsWith('.dart') &&
                  (root != 'packages' || f.path.contains('/lib/')),
            ),
  ];

  // ---------------------------------------------------------------------------
  // Small helpers

  Element? _elementOf(Expression e) => switch (e) {
    SimpleIdentifier() => e.element,
    PrefixedIdentifier() => e.identifier.element,
    PropertyAccess() => e.propertyName.element,
    MethodInvocation() => e.methodName.element,
    _ => null,
  };

  ({Expression target, String name, Element? element})? _propertyAccess(
    Expression e,
  ) => switch (e) {
    PrefixedIdentifier() => (
      target: e.prefix,
      name: e.identifier.name,
      element: e.identifier.element,
    ),
    PropertyAccess() => (
      target: e.realTarget,
      name: e.propertyName.name,
      element: e.propertyName.element,
    ),
    _ => null,
  };

  FunctionBody? _bodyOf(AstNode node) => switch (node) {
    MethodDeclaration() => node.body,
    FunctionDeclaration() => node.functionExpression.body,
    _ => null,
  };

  /// Every `return`ed expression of a non-generator body, or null when a
  /// return has no value.
  List<Expression>? _returnedExpressions(FunctionBody body) {
    if (body is ExpressionFunctionBody) {
      return <Expression>[body.expression];
    }
    if (body is BlockFunctionBody) {
      final _ReturnFinder finder = _ReturnFinder();
      body.block.accept(finder);
      return finder.bare ? null : finder.values;
    }
    return null;
  }
}

/// The declaration and every write of one local of a resolved unit.
class _ResolvedLocalFinder extends RecursiveAstVisitor<void> {
  _ResolvedLocalFinder(this.element);

  final LocalVariableElement element;
  final List<Expression> values = <Expression>[];
  bool declared = false;
  bool ambiguous = false;

  @override
  void visitVariableDeclaration(VariableDeclaration node) {
    if (node.declaredFragment?.element == element) {
      declared = true;
      if (node.initializer != null) {
        values.add(node.initializer!);
      }
    }
    super.visitVariableDeclaration(node);
  }

  @override
  void visitAssignmentExpression(AssignmentExpression node) {
    if (node.writeElement == element) {
      if (node.operator.type == TokenType.EQ) {
        values.add(node.rightHandSide);
      } else {
        ambiguous = true;
      }
    }
    super.visitAssignmentExpression(node);
  }

  @override
  void visitPostfixExpression(PostfixExpression node) {
    if (node.writeElement == element) {
      ambiguous = true;
    }
    super.visitPostfixExpression(node);
  }

  @override
  void visitPrefixExpression(PrefixExpression node) {
    if (node.writeElement == element) {
      ambiguous = true;
    }
    super.visitPrefixExpression(node);
  }

  @override
  void visitAssignedVariablePattern(AssignedVariablePattern node) {
    if (node.element == element || node.name.lexeme == element.name) {
      ambiguous = true;
    }
    super.visitAssignedVariablePattern(node);
  }

  @override
  void visitForEachPartsWithIdentifier(ForEachPartsWithIdentifier node) {
    if (node.identifier.name == element.name) {
      ambiguous = true;
    }
    super.visitForEachPartsWithIdentifier(node);
  }
}

/// Every binding of [name] inside one member of an unresolved declaration,
/// and every plain write to it.
class _BindingFinder extends GeneralizingAstVisitor<void> {
  _BindingFinder(this.name);

  final String name;

  /// Locals declared with `var`, `final` or a type.
  final List<VariableDeclaration> locals = <VariableDeclaration>[];

  /// Parameters, loop and pattern variables, catch clauses, local functions
  /// and type parameters: names this prover does not follow.
  int otherBindings = 0;

  final List<Expression> writes = <Expression>[];
  bool ambiguousWrite = false;

  @override
  void visitVariableDeclaration(VariableDeclaration node) {
    final AstNode? holder = node.parent?.parent;
    if (node.name.lexeme == name &&
        holder is! FieldDeclaration &&
        holder is! TopLevelVariableDeclaration) {
      locals.add(node);
    }
    super.visitVariableDeclaration(node);
  }

  @override
  void visitFormalParameter(FormalParameter node) {
    if (node.name?.lexeme == name) {
      otherBindings++;
    }
    super.visitFormalParameter(node);
  }

  @override
  void visitDeclaredIdentifier(DeclaredIdentifier node) {
    if (node.name.lexeme == name) {
      otherBindings++;
    }
    super.visitDeclaredIdentifier(node);
  }

  @override
  void visitDeclaredVariablePattern(DeclaredVariablePattern node) {
    if (node.name.lexeme == name) {
      otherBindings++;
    }
    super.visitDeclaredVariablePattern(node);
  }

  @override
  void visitCatchClauseParameter(CatchClauseParameter node) {
    if (node.name.lexeme == name) {
      otherBindings++;
    }
    super.visitCatchClauseParameter(node);
  }

  @override
  void visitFunctionDeclaration(FunctionDeclaration node) {
    if (node.name.lexeme == name &&
        node.parent is FunctionDeclarationStatement) {
      otherBindings++;
    }
    super.visitFunctionDeclaration(node);
  }

  @override
  void visitTypeParameter(TypeParameter node) {
    if (node.name.lexeme == name) {
      otherBindings++;
    }
    super.visitTypeParameter(node);
  }

  @override
  void visitAssignmentExpression(AssignmentExpression node) {
    final Expression lhs = node.leftHandSide;
    if (lhs is SimpleIdentifier && lhs.name == name) {
      if (node.operator.type == TokenType.EQ) {
        writes.add(node.rightHandSide);
      } else {
        ambiguousWrite = true;
      }
    }
    super.visitAssignmentExpression(node);
  }

  @override
  void visitPostfixExpression(PostfixExpression node) {
    final Expression operand = node.operand;
    if (operand is SimpleIdentifier && operand.name == name) {
      ambiguousWrite = true;
    }
    super.visitPostfixExpression(node);
  }

  @override
  void visitPrefixExpression(PrefixExpression node) {
    final Expression operand = node.operand;
    if (operand is SimpleIdentifier &&
        operand.name == name &&
        (node.operator.type == TokenType.PLUS_PLUS ||
            node.operator.type == TokenType.MINUS_MINUS)) {
      ambiguousWrite = true;
    }
    super.visitPrefixExpression(node);
  }

  @override
  void visitAssignedVariablePattern(AssignedVariablePattern node) {
    if (node.name.lexeme == name) {
      ambiguousWrite = true;
    }
    super.visitAssignedVariablePattern(node);
  }

  @override
  void visitForEachPartsWithIdentifier(ForEachPartsWithIdentifier node) {
    if (node.identifier.name == name) {
      ambiguousWrite = true;
    }
    super.visitForEachPartsWithIdentifier(node);
  }
}

/// Every write to a field name in a library unit, through any receiver.
class _FieldWriteFinder extends RecursiveAstVisitor<void> {
  _FieldWriteFinder(this.name);

  final String name;
  final List<Expression> values = <Expression>[];
  bool ambiguous = false;

  bool _names(Expression e) => switch (e) {
    SimpleIdentifier() => e.name == name,
    PrefixedIdentifier() => e.identifier.name == name,
    PropertyAccess() => e.propertyName.name == name,
    _ => false,
  };

  @override
  void visitAssignmentExpression(AssignmentExpression node) {
    // `_x = v`, `this._x = v`, `other._x = v`, `a.b._x = v` and `.._x = v`.
    if (_names(node.leftHandSide)) {
      if (node.operator.type == TokenType.EQ) {
        values.add(node.rightHandSide);
      } else {
        ambiguous = true;
      }
    }
    super.visitAssignmentExpression(node);
  }

  @override
  void visitPostfixExpression(PostfixExpression node) {
    if (_names(node.operand)) {
      ambiguous = true;
    }
    super.visitPostfixExpression(node);
  }

  @override
  void visitPrefixExpression(PrefixExpression node) {
    if (_names(node.operand) &&
        (node.operator.type == TokenType.PLUS_PLUS ||
            node.operator.type == TokenType.MINUS_MINUS)) {
      ambiguous = true;
    }
    super.visitPrefixExpression(node);
  }

  @override
  void visitConstructorFieldInitializer(ConstructorFieldInitializer node) {
    if (node.fieldName.name == name) {
      values.add(node.expression);
    }
    super.visitConstructorFieldInitializer(node);
  }

  @override
  void visitFieldFormalParameter(FieldFormalParameter node) {
    // `this._x`: the value comes from each caller.
    if (node.name.lexeme == name) {
      ambiguous = true;
    }
    super.visitFieldFormalParameter(node);
  }

  @override
  void visitForEachPartsWithIdentifier(ForEachPartsWithIdentifier node) {
    if (node.identifier.name == name) {
      ambiguous = true;
    }
    super.visitForEachPartsWithIdentifier(node);
  }
}

/// The node in a resolved unit that declares [fragment].
class _DeclarationFinder extends GeneralizingAstVisitor<void> {
  _DeclarationFinder(this.fragment);

  final Fragment fragment;
  AstNode? node;

  @override
  void visitDeclaration(Declaration node) {
    if (this.node == null && identical(node.declaredFragment, fragment)) {
      this.node = node;
    }
    super.visitDeclaration(node);
  }
}

/// Whether a declaration has a type parameter named [name].
class _TypeParameterFinder extends RecursiveAstVisitor<void> {
  _TypeParameterFinder(this.name);

  final String name;
  bool found = false;

  @override
  void visitTypeParameter(TypeParameter node) {
    if (node.name.lexeme == name) {
      found = true;
    }
    super.visitTypeParameter(node);
  }
}

/// Collects returned expressions, outside nested closures.
class _ReturnFinder extends RecursiveAstVisitor<void> {
  final List<Expression> values = <Expression>[];
  bool bare = false;

  @override
  void visitFunctionExpression(FunctionExpression node) {}

  @override
  void visitReturnStatement(ReturnStatement node) {
    final Expression? e = node.expression;
    if (e == null) {
      bare = true;
    } else {
      values.add(e);
    }
  }
}
