// Fork: Stage 3 of the mobile custom compiler-pipeline linter — shared
// `DartFileIR`, lazy `MobileAnalyzerSession` (`AnalysisContextCollection` +
// `OverlayResourceProvider`), all-path `keepalive-reset` dominance, dominant
// guard checks, class tables, and def-use flow (tyne-chat/tyne#953, #955).
// Fork: CLI linter imports analyzer from transitive SDK deps.
// ignore_for_file: depend_on_referenced_packages

import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context.dart';
import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/file_system/overlay_file_system.dart';
import 'package:analyzer/file_system/physical_file_system.dart';
import 'package:analyzer/source/line_info.dart';

import '../fork_lint_reviewed.dart';
import 'source_unit.dart';

final RegExp _stateSuperclass = RegExp(
  r'^(State|ConsumerState|_?ConsumerState)\b',
);
final RegExp _consumerStateSuperclass = RegExp(r'^(ConsumerState)\b');
final RegExp _widgetSuperclass = RegExp(
  r'^(StatelessWidget|StatefulWidget|ConsumerWidget|ConsumerStatefulWidget|HookWidget|HookConsumerWidget)\b',
);

final RegExp kNotShownSinkCall = RegExp(
  '^(print|debugPrint|log|assert|Key|ValueKey|ObjectKey|PageStorageKey|GlobalKey'
  r'|\w*Exception|\w*Error|Uri|RegExp|DateFormat|NumberFormat'
  r'|FlutterErrorDetails|ErrorDescription|ErrorSummary|ErrorHint|Diagnostics\w*)$',
);
final RegExp kNotShownSinkTarget = RegExp(
  r'^(_?log(ger)?|_?logger|Logger|developer|AppLogger|_?talker|Talker)$',
);
final RegExp kUiSinkCall = RegExp(r'^(show[A-Z]\w*|userFacingErrorMessage)$');
final RegExp kTextSinkWidget = RegExp(
  r'^(Text|SelectableText|TextSpan|Tooltip)$',
);

String _findMobileRepoRoot() {
  Directory dir = Directory.current.absolute;
  while (true) {
    if (File('${dir.path}/pubspec.yaml').existsSync() &&
        Directory('${dir.path}/lib').existsSync()) {
      return dir.path;
    }
    final Directory parent = dir.parent;
    if (parent.path == dir.path) {
      return Directory.current.absolute.path;
    }
    dir = parent;
  }
}

bool _isValidDartSdkDir(String? path) {
  if (path == null || path.isEmpty) {
    return false;
  }
  return File('$path/version').existsSync() &&
      Directory('$path/lib').existsSync();
}

String? _resolveDartSdkPath() {
  final String? dartSdkEnv = Platform.environment['DART_SDK'];
  if (_isValidDartSdkDir(dartSdkEnv)) {
    return dartSdkEnv;
  }
  final String? flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot != null && flutterRoot.isNotEmpty) {
    final String candidate = '$flutterRoot/bin/cache/dart-sdk';
    if (_isValidDartSdkDir(candidate)) {
      return candidate;
    }
  }
  Directory dir = File(Platform.resolvedExecutable).parent.absolute;
  for (int i = 0; i < 8; i++) {
    for (final String candidate in <String>[
      dir.path,
      '${dir.path}/dart-sdk',
      '${dir.path}/bin/cache/dart-sdk',
    ]) {
      if (_isValidDartSdkDir(candidate)) {
        return candidate;
      }
    }
    final Directory parent = dir.parent;
    if (parent.path == dir.path) {
      break;
    }
    dir = parent;
  }
  return null;
}

/// Lazy workspace-scoped `AnalysisContextCollection` + `OverlayResourceProvider`
/// shared across resolved-type linter invocations in one process.
class MobileAnalyzerSession {
  MobileAnalyzerSession._(this.repoRoot);

  static MobileAnalyzerSession? _instance;
  // ignore: prefer_constructors_over_static_methods // Fork: lazy workspace singleton
  static MobileAnalyzerSession get instance =>
      _instance ??= MobileAnalyzerSession._(_findMobileRepoRoot());

  final String repoRoot;
  final OverlayResourceProvider _overlay = OverlayResourceProvider(
    PhysicalResourceProvider.INSTANCE,
  );
  AnalysisContextCollection? _collection;
  final Set<String> _overlaidPaths = <String>{};
  final Set<AnalysisContext> _dirtyContexts = <AnalysisContext>{};
  int _stamp = 1;

  AnalysisContextCollection _ensureCollection() =>
      _collection ??= AnalysisContextCollection(
        includedPaths: <String>['$repoRoot/lib'],
        resourceProvider: _overlay,
        sdkPath: _resolveDartSdkPath(),
      );

  /// [path]'s content as the analysis reads it: an overlay when one is set,
  /// otherwise the file on disk; null when there is neither.
  String? readSource(String path) {
    try {
      return _overlay.getFile(_toAbsolutePath(path)).readAsStringSync();
    } on Exception {
      return null;
    }
  }

  /// Test hook: [source] stands for [file] (under `lib/`) in the analysis
  /// until [removeTestOverlay], so a test can lint a call into another file
  /// without writing to the tree (tyne-chat/tyne#1230).
  void setTestOverlay(String file, String source) {
    final String abs = _toAbsolutePath(file);
    _overlay.setOverlay(abs, content: source, modificationStamp: ++_stamp);
    final AnalysisContext ctx = _ensureCollection().contextFor(abs)
      ..changeFile(abs);
    _dirtyContexts.add(ctx);
  }

  /// Removes an overlay set by [setTestOverlay].
  void removeTestOverlay(String file) {
    final String abs = _toAbsolutePath(file);
    _overlay.removeOverlay(abs);
    final AnalysisContext ctx = _ensureCollection().contextFor(abs)
      ..changeFile(abs);
    _dirtyContexts.add(ctx);
  }

  String _toAbsolutePath(String file) {
    String norm = file.replaceAll(r'\', '/');
    if (norm.startsWith('./')) {
      norm = norm.substring(2);
    }
    if (norm.startsWith('/')) {
      return norm;
    }
    return '$repoRoot/$norm';
  }

  /// Resolves [file] using its on-disk copy when unmodified, or via a
  /// temporary in-memory overlay under `lib/` when [forceOverlay] is set or
  /// [file] is a virtual/unsaved path (e.g. unit test snippet or merge-base).
  Future<({CompilationUnit? unit, LineInfo? lineInfo})> resolveUnit(
    String file,
    String source, {
    bool forceOverlay = false,
  }) async {
    final String abs = _toAbsolutePath(file);
    final bool existsOnDisk = File(abs).existsSync();
    final bool insideLib = abs.startsWith('$repoRoot/lib/');
    final String targetPath;
    if (insideLib && (existsOnDisk || !forceOverlay)) {
      targetPath = abs;
    } else {
      final String sanitized = file
          .replaceAll(r'\', '/')
          .replaceAll(RegExp('[^A-Za-z0-9._/]'), '_')
          .replaceAll('..', '_');
      final String baseName = sanitized.endsWith('.dart')
          ? sanitized.substring(0, sanitized.length - '.dart'.length)
          : sanitized;
      targetPath =
          '$repoRoot/lib/__fork_lint_virtual__/$baseName.__virtual__.dart';
    }

    final AnalysisContextCollection col = _ensureCollection();
    final AnalysisContext libCtx = col.contextFor('$repoRoot/lib/main.dart');
    if (insideLib && !libCtx.contextRoot.isAnalyzed(targetPath)) {
      // Excluded paths in analysis_options.yaml (e.g. *.billing.dart, *.fcm.dart)
      // have no analyzer context; fall back cleanly to parsed AST.
      return (unit: null, lineInfo: null);
    }
    final AnalysisContext ctx = insideLib ? col.contextFor(targetPath) : libCtx;
    final String effectivePath = insideLib
        ? targetPath
        : '$repoRoot/lib/__fork_lint_virtual__/external.__virtual__.dart';

    final bool needsOverlay =
        forceOverlay || !existsOnDisk || !insideLib || effectivePath != abs;

    Future<({CompilationUnit? unit, LineInfo? lineInfo})>
    readSessionResult() async {
      final SomeResolvedUnitResult res = await ctx.currentSession
          .getResolvedUnit(effectivePath);
      if (res is ResolvedUnitResult) {
        return (unit: res.unit, lineInfo: res.lineInfo);
      }
      return (unit: null, lineInfo: null);
    }

    if (needsOverlay) {
      _overlay.setOverlay(
        effectivePath,
        content: source,
        modificationStamp: ++_stamp,
      );
      _overlaidPaths.add(effectivePath);
      ctx.changeFile(effectivePath);
      _dirtyContexts.add(ctx);
      if (_dirtyContexts.remove(ctx)) {
        await ctx.applyPendingFileChanges();
      }
      try {
        return await readSessionResult();
      } finally {
        _overlay.removeOverlay(effectivePath);
        _overlaidPaths.remove(effectivePath);
        ctx.changeFile(effectivePath);
        _dirtyContexts.add(ctx);
      }
    }

    if (_overlaidPaths.remove(effectivePath)) {
      _overlay.removeOverlay(effectivePath);
      ctx.changeFile(effectivePath);
      _dirtyContexts.add(ctx);
    }
    if (_dirtyContexts.remove(ctx)) {
      await ctx.applyPendingFileChanges();
    }
    return await readSessionResult();
  }
}

/// Returns whether a resolved `DartType` is Riverpod's `WidgetRef`.
bool isResolvedWidgetRefType(DartType? type) {
  if (type == null || type is InvalidType) {
    return false;
  }
  final Element? el = type.element;
  if (el != null && el.name == 'WidgetRef') {
    return true;
  }
  final String display = type.getDisplayString();
  return display == 'WidgetRef' ||
      display == 'WidgetRef?' ||
      display.startsWith('WidgetRef<');
}

/// Returns whether a resolved `DartType` is Flutter's `BuildContext`.
bool isResolvedBuildContextType(DartType? type) {
  if (type == null || type is InvalidType) {
    return false;
  }
  return type.element?.name == 'BuildContext';
}

/// Tracks mutable-field mutation sites across a class for `keepalive-reset`.
class ClassFieldUsage {
  int increments = 0;
  int decrements = 0;
  int methodResets = 0;
  bool hasNonFenceRead = false;
  final List<AssignmentExpression> assignments = <AssignmentExpression>[];
}

class _PatternVarFinder extends RecursiveAstVisitor<void> {
  final List<String> names = <String>[];

  @override
  void visitDeclaredVariablePattern(DeclaredVariablePattern node) {
    names.add(node.name.lexeme);
    super.visitDeclaredVariablePattern(node);
  }
}

class _ClassFieldUsageCollector extends RecursiveAstVisitor<void> {
  _ClassFieldUsageCollector(this._methodsByName);

  static const String _paramTokenPrefix = '@p:';

  final Map<String, MethodDeclaration> _methodsByName;
  final Map<String, ClassFieldUsage> byField = <String, ClassFieldUsage>{};
  final Map<String, Set<String>> _directParamMay = <String, Set<String>>{};
  final Map<String, Set<String>> _paramMayEdges = <String, Set<String>>{};
  final Map<String, Set<String>> _directParamMust = <String, Set<String>>{};
  final Map<String, Set<String>> _paramMustEdges = <String, Set<String>>{};
  final Set<String> _paramMustPoisoned = <String>{};

  Map<String, Set<String>> _methodParamMayAliases = <String, Set<String>>{};
  Map<String, String?> _methodParamMustAliases = <String, String?>{};
  Map<String, Set<String>> _mayFieldAliases = <String, Set<String>>{};
  Map<String, String?> _mustFieldAliases = <String, String?>{};
  Set<String> _shadowedInMethod = <String>{};
  Set<String> _declaredInCurrentScope = <String>{};
  bool _countMutations = true;
  bool _recordReads = false;
  bool _inLoopPrepass = false;

  void collect(ClassDeclaration classNode) {
    _directParamMay.clear();
    _paramMayEdges.clear();
    _directParamMust.clear();
    _paramMustEdges.clear();
    _paramMustPoisoned.clear();

    // Pass 0: count mutations once and collect direct + parameter-forwarding
    // call-graph constraints across all methods/constructors.
    _countMutations = true;
    _recordReads = false;
    classNode.accept(this);
    _solveMethodParamAliases();

    // Pass 1: evaluate reads against stabilized interprocedural parameter aliases.
    _countMutations = false;
    _recordReads = true;
    classNode.accept(this);
  }

  void _solveMethodParamAliases() {
    // Propagate may-aliases forward across forwarding edges.
    final Map<String, Set<String>> solvedMay = <String, Set<String>>{
      for (final MapEntry<String, Set<String>> e in _directParamMay.entries)
        e.key: Set<String>.of(e.value),
    };
    final List<({String dst, String field})> mayQueue =
        <({String dst, String field})>[
          for (final MapEntry<String, Set<String>> e in solvedMay.entries)
            for (final String f in e.value) (dst: e.key, field: f),
        ];
    for (int qi = 0; qi < mayQueue.length; qi++) {
      final ({String dst, String field}) item = mayQueue[qi];
      for (final String next in _paramMayEdges[item.dst] ?? const <String>{}) {
        if ((solvedMay[next] ??= <String>{}).add(item.field)) {
          mayQueue.add((dst: next, field: item.field));
        }
      }
    }
    _methodParamMayAliases = solvedMay;

    // Propagate must-alias conflicts (non-field args, conflicting fields) forward.
    final Set<String> poisoned = Set<String>.of(_paramMustPoisoned);
    for (final MapEntry<String, Set<String>> e in _directParamMust.entries) {
      if (e.value.length > 1) {
        poisoned.add(e.key);
      }
    }
    final List<String> poisonQueue = poisoned.toList();
    for (int qi = 0; qi < poisonQueue.length; qi++) {
      final String u = poisonQueue[qi];
      for (final String v in _paramMustEdges[u] ?? const <String>{}) {
        if (poisoned.add(v)) {
          poisonQueue.add(v);
        }
      }
    }

    // Propagate direct field sources forward over non-poisoned forwarding edges.
    final Map<String, String> solvedMust = <String, String>{};
    final List<({String dst, String field})> mustQueue =
        <({String dst, String field})>[];
    for (final MapEntry<String, Set<String>> e in _directParamMust.entries) {
      if (!poisoned.contains(e.key) && e.value.length == 1) {
        final String field = e.value.first;
        solvedMust[e.key] = field;
        mustQueue.add((dst: e.key, field: field));
      }
    }
    for (int qi = 0; qi < mustQueue.length; qi++) {
      final ({String dst, String field}) item = mustQueue[qi];
      if (poisoned.contains(item.dst)) {
        continue;
      }
      for (final String next in _paramMustEdges[item.dst] ?? const <String>{}) {
        if (poisoned.contains(next)) {
          continue;
        }
        final String? existing = solvedMust[next];
        if (existing == null) {
          solvedMust[next] = item.field;
          mustQueue.add((dst: next, field: item.field));
        } else if (existing != item.field) {
          poisoned.add(next);
          poisonQueue.add(next);
          while (poisonQueue.isNotEmpty) {
            final String p = poisonQueue.removeLast();
            solvedMust.remove(p);
            for (final String dep in _paramMustEdges[p] ?? const <String>{}) {
              if (poisoned.add(dep)) {
                poisonQueue.add(dep);
              }
            }
          }
        }
      }
    }
    for (final String p in poisoned) {
      solvedMust.remove(p);
    }
    _methodParamMustAliases = <String, String?>{
      for (final MapEntry<String, String> e in solvedMust.entries)
        e.key: e.value,
    };
  }

  static bool _mapsSetEqual(
    Map<String, Set<String>> a,
    Map<String, Set<String>> b,
  ) {
    if (a.length != b.length) {
      return false;
    }
    for (final MapEntry<String, Set<String>> e in a.entries) {
      final Set<String>? other = b[e.key];
      if (other == null ||
          other.length != e.value.length ||
          !other.containsAll(e.value)) {
        return false;
      }
    }
    return true;
  }

  static bool _mapsMustEqual(Map<String, String?> a, Map<String, String?> b) {
    if (a.length != b.length) {
      return false;
    }
    for (final MapEntry<String, String?> e in a.entries) {
      if (!b.containsKey(e.key) || b[e.key] != e.value) {
        return false;
      }
    }
    return true;
  }

  ClassFieldUsage _usage(String name) =>
      byField.putIfAbsent(name, ClassFieldUsage.new);

  Map<String, Set<String>> _cloneMay(Map<String, Set<String>> src) =>
      <String, Set<String>>{
        for (final MapEntry<String, Set<String>> e in src.entries)
          e.key: Set<String>.of(e.value),
      };

  ({Map<String, Set<String>> may, Map<String, String?> must})
  _snapshotState() => (
    may: _cloneMay(_mayFieldAliases),
    must: Map<String, String?>.of(_mustFieldAliases),
  );

  void _restoreState(
    ({Map<String, Set<String>> may, Map<String, String?> must}) snap,
  ) {
    _mayFieldAliases = _cloneMay(snap.may);
    _mustFieldAliases = Map<String, String?>.of(snap.must);
  }

  ({Map<String, Set<String>> may, Map<String, String?> must}) _joinBranchStates(
    List<({Map<String, Set<String>> may, Map<String, String?> must})> branches,
  ) {
    final Map<String, Set<String>> outMay = <String, Set<String>>{};
    final Map<String, String?> outMust = <String, String?>{};
    for (final branch in branches) {
      for (final MapEntry<String, Set<String>> e in branch.may.entries) {
        if (e.value.isNotEmpty) {
          (outMay[e.key] ??= <String>{}).addAll(e.value);
        }
      }
    }
    if (branches.isNotEmpty) {
      for (final String key in _shadowedInMethod) {
        final String? first = branches.first.must[key];
        if (first != null && branches.every((b) => b.must[key] == first)) {
          outMust[key] = first;
        }
      }
    }
    return (may: outMay, must: outMust);
  }

  void _withInnerScope(void Function() body) {
    final Map<String, Set<String>> entryMay = _cloneMay(_mayFieldAliases);
    final Map<String, String?> entryMust = Map<String, String?>.of(
      _mustFieldAliases,
    );
    final Set<String> entryShadows = Set<String>.of(_shadowedInMethod);
    final Set<String> prevDeclared = _declaredInCurrentScope;
    final Set<String> hereDeclared = <String>{};
    _declaredInCurrentScope = hereDeclared;
    try {
      body();
    } finally {
      for (final String name in hereDeclared) {
        if (entryMay.containsKey(name)) {
          _mayFieldAliases[name] = entryMay[name]!;
        } else {
          _mayFieldAliases.remove(name);
        }
        if (entryMust.containsKey(name)) {
          _mustFieldAliases[name] = entryMust[name];
        } else {
          _mustFieldAliases.remove(name);
        }
      }
      _shadowedInMethod = entryShadows;
      _declaredInCurrentScope = prevDeclared;
    }
  }

  Set<String> _mayExprFields(Expression expr) {
    final Expression u = expr.unParenthesized;
    final String? direct = DartFileIR.fieldTargetName(u);
    if (direct != null) {
      if (u is SimpleIdentifier && _shadowedInMethod.contains(u.name)) {
        return _mayFieldAliases[u.name] ?? const <String>{};
      }
      return <String>{direct};
    }
    if (u is PrefixExpression && u.operator.lexeme == '++') {
      return _mayExprFields(u.operand);
    }
    if (u is PostfixExpression && u.operator.lexeme == '++') {
      return _mayExprFields(u.operand);
    }
    if (u is ConditionalExpression) {
      return <String>{
        ..._mayExprFields(u.thenExpression),
        ..._mayExprFields(u.elseExpression),
      };
    }
    if (u is BinaryExpression &&
        u.operator.type == TokenType.QUESTION_QUESTION) {
      return <String>{
        ..._mayExprFields(u.leftOperand),
        ..._mayExprFields(u.rightOperand),
      };
    }
    return const <String>{};
  }

  String? _mustExprField(Expression expr) {
    final Expression u = expr.unParenthesized;
    final String? direct = DartFileIR.fieldTargetName(u);
    if (direct != null) {
      if (u is SimpleIdentifier && _shadowedInMethod.contains(u.name)) {
        return _mustFieldAliases[u.name];
      }
      return direct;
    }
    if (u is PrefixExpression && u.operator.lexeme == '++') {
      return _mustExprField(u.operand);
    }
    if (u is PostfixExpression && u.operator.lexeme == '++') {
      return _mustExprField(u.operand);
    }
    if (u is ConditionalExpression) {
      final String? t = _mustExprField(u.thenExpression);
      if (t != null && t == _mustExprField(u.elseExpression)) {
        return t;
      }
    }
    return null;
  }

  bool _isExpressionStatementWrapper(AstNode node) {
    AstNode outer = node;
    while (outer.parent is ParenthesizedExpression) {
      outer = outer.parent!;
    }
    return outer.parent is ExpressionStatement;
  }

  bool _isDirectLocalAliasCapture(AstNode expr) {
    final AstNode? parent = expr.parent;
    if (parent is VariableDeclaration &&
        identical(parent.initializer, expr) &&
        parent.parent?.parent is! FieldDeclaration &&
        parent.parent?.parent is! TopLevelVariableDeclaration) {
      return true;
    }
    if (parent is AssignmentExpression &&
        parent.operator.type == TokenType.EQ &&
        identical(parent.rightHandSide, expr) &&
        parent.leftHandSide is SimpleIdentifier &&
        _shadowedInMethod.contains(
          (parent.leftHandSide as SimpleIdentifier).name,
        ) &&
        _isExpressionStatementWrapper(parent)) {
      return true;
    }
    return false;
  }

  bool _isStandaloneOrLocalAliasTarget(AstNode inc) {
    AstNode outer = inc;
    while (outer.parent is ParenthesizedExpression) {
      outer = outer.parent!;
    }
    if (outer.parent is ExpressionStatement) {
      return true;
    }
    return _isDirectLocalAliasCapture(outer);
  }

  bool _isSameClassHelperCallArg(AstNode argExpr) {
    final AstNode? argParent = argExpr.parent;
    ArgumentList? args;
    String? namedArgName;
    Argument? argSlot;
    if (argParent is ArgumentList) {
      args = argParent;
      argSlot = argExpr as Argument;
    } else if (argParent is NamedArgument &&
        identical(argParent.argumentExpression, argExpr) &&
        argParent.parent is ArgumentList) {
      args = argParent.parent! as ArgumentList;
      namedArgName = argParent.name.lexeme;
      argSlot = argParent;
    } else {
      return false;
    }

    final AstNode? callNode = args.parent;
    if (callNode is! MethodInvocation) {
      return false;
    }
    final Expression? target = callNode.target?.unParenthesized;
    final String methodName = callNode.methodName.name;
    if (!((target == null && !_shadowedInMethod.contains(methodName)) ||
        target is ThisExpression)) {
      return false;
    }

    final MethodDeclaration? targetMethod = _methodsByName[methodName];
    if (targetMethod == null ||
        targetMethod.isGetter ||
        targetMethod.isSetter ||
        targetMethod.isOperator) {
      return false;
    }

    final List<FormalParameter> targetParams =
        targetMethod.parameters?.parameters ?? const <FormalParameter>[];
    if (namedArgName != null) {
      return targetParams.any(
        (FormalParameter p) => p.isNamed && p.name?.lexeme == namedArgName,
      );
    }
    int posIdx = 0;
    for (final Argument a in args.arguments) {
      if (identical(a, argSlot)) {
        break;
      }
      if (a is! NamedArgument) {
        posIdx++;
      }
    }
    int curPos = 0;
    for (final FormalParameter p in targetParams) {
      if (!p.isNamed) {
        if (curPos == posIdx) {
          return true;
        }
        curPos++;
      }
    }
    return false;
  }

  void _recordMethodCallParams(MethodInvocation callNode) {
    final Expression? target = callNode.target?.unParenthesized;
    final String methodName = callNode.methodName.name;
    if (!((target == null && !_shadowedInMethod.contains(methodName)) ||
        target is ThisExpression)) {
      return;
    }
    final MethodDeclaration? targetMethod = _methodsByName[methodName];
    if (targetMethod == null ||
        targetMethod.isGetter ||
        targetMethod.isSetter ||
        targetMethod.isOperator) {
      return;
    }
    final List<FormalParameter> targetParams =
        targetMethod.parameters?.parameters ?? const <FormalParameter>[];
    final Map<String, Expression> namedArgs = <String, Expression>{};
    final List<Expression> posArgs = <Expression>[];
    for (final Argument arg in callNode.argumentList.arguments) {
      if (arg is NamedArgument) {
        namedArgs[arg.name.lexeme] = arg.argumentExpression;
      } else if (arg is Expression) {
        posArgs.add(arg);
      }
    }
    int posIdx = 0;
    for (final FormalParameter p in targetParams) {
      final String? paramName = p.name?.lexeme;
      if (paramName == null || paramName.isEmpty) {
        if (!p.isNamed) {
          posIdx++;
        }
        continue;
      }
      final Expression? argExpr = p.isNamed
          ? namedArgs[paramName]
          : (posIdx < posArgs.length ? posArgs[posIdx++] : null);
      final String calleeKey = '$methodName::$paramName';
      if (!_recordReads) {
        final Set<String> mayTokens = argExpr == null
            ? const <String>{}
            : _mayExprFields(argExpr);
        for (final String tok in mayTokens) {
          if (tok.startsWith(_paramTokenPrefix)) {
            (_paramMayEdges[tok.substring(_paramTokenPrefix.length)] ??=
                    <String>{})
                .add(calleeKey);
          } else {
            (_directParamMay[calleeKey] ??= <String>{}).add(tok);
          }
        }
        final String? mustToken = argExpr == null
            ? null
            : _mustExprField(argExpr);
        if (mustToken == null) {
          _paramMustPoisoned.add(calleeKey);
        } else if (mustToken.startsWith(_paramTokenPrefix)) {
          (_paramMustEdges[mustToken.substring(_paramTokenPrefix.length)] ??=
                  <String>{})
              .add(calleeKey);
        } else {
          (_directParamMust[calleeKey] ??= <String>{}).add(mustToken);
        }
      }
    }
  }

  bool _isValidFencePair(Expression a, Expression b, String fieldName) =>
      _mustExprField(a) == fieldName && _mustExprField(b) == fieldName;

  void _checkReadContext(Expression readExpr, String fieldName) {
    if (!_recordReads) {
      return;
    }
    AstNode cur = readExpr;
    while (cur.parent is ParenthesizedExpression) {
      cur = cur.parent!;
    }
    final AstNode? parent = cur.parent;

    if ((parent is PrefixExpression &&
            parent.operator.lexeme == '++' &&
            identical(parent.operand, cur)) ||
        (parent is PostfixExpression &&
            parent.operator.lexeme == '++' &&
            identical(parent.operand, cur))) {
      if (_isStandaloneOrLocalAliasTarget(parent!)) {
        return;
      }
      AstNode incOuter = parent;
      while (incOuter.parent is ParenthesizedExpression) {
        incOuter = incOuter.parent!;
      }
      if (incOuter is Expression && _isSameClassHelperCallArg(incOuter)) {
        return;
      }
      _usage(fieldName).hasNonFenceRead = true;
      return;
    }

    if (parent is AssignmentExpression &&
        parent.operator.type == TokenType.PLUS_EQ &&
        identical(parent.leftHandSide, cur)) {
      final Expression rhs = parent.rightHandSide.unParenthesized;
      if (rhs is IntegerLiteral &&
          rhs.value == 1 &&
          _isExpressionStatementWrapper(parent)) {
        return;
      }
      _usage(fieldName).hasNonFenceRead = true;
      return;
    }

    if (_isDirectLocalAliasCapture(cur)) {
      return;
    }

    if (parent is BinaryExpression &&
        (parent.operator.type == TokenType.EQ_EQ ||
            parent.operator.type == TokenType.BANG_EQ) &&
        cur is Expression) {
      final Expression other = identical(parent.leftOperand, cur)
          ? parent.rightOperand
          : parent.leftOperand;
      if (_isValidFencePair(cur, other, fieldName)) {
        return;
      }
    }

    if (parent is ArgumentList &&
        parent.arguments.length == 2 &&
        parent.parent is MethodInvocation &&
        cur is Expression) {
      final MethodInvocation call = parent.parent! as MethodInvocation;
      if (call.target == null && call.methodName.name == 'identical') {
        final int idx = identical(parent.arguments[0], cur) ? 1 : 0;
        final Argument arg = parent.arguments[idx];
        if (arg is Expression && _isValidFencePair(cur, arg, fieldName)) {
          return;
        }
      }
    }

    if (_isSameClassHelperCallArg(cur)) {
      return;
    }

    _usage(fieldName).hasNonFenceRead = true;
  }

  @override
  void visitConstructorDeclaration(ConstructorDeclaration node) {
    final Map<String, Set<String>> prevMay = _cloneMay(_mayFieldAliases);
    final Map<String, String?> prevMust = Map<String, String?>.of(
      _mustFieldAliases,
    );
    final Set<String> prevShadows = Set<String>.of(_shadowedInMethod);
    final Set<String> prevDeclared = _declaredInCurrentScope;
    _mayFieldAliases = <String, Set<String>>{};
    _mustFieldAliases = <String, String?>{};
    _shadowedInMethod = <String>{};
    _declaredInCurrentScope = <String>{};
    for (final FormalParameter p in node.parameters.parameters) {
      if (p is! FieldFormalParameter && p is! SuperFormalParameter) {
        final String? n = p.name?.lexeme;
        if (n != null) {
          _shadowedInMethod.add(n);
          _declaredInCurrentScope.add(n);
        }
      }
    }
    try {
      super.visitConstructorDeclaration(node);
    } finally {
      _mayFieldAliases = prevMay;
      _mustFieldAliases = prevMust;
      _shadowedInMethod = prevShadows;
      _declaredInCurrentScope = prevDeclared;
    }
  }

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    final Map<String, Set<String>> prevMay = _cloneMay(_mayFieldAliases);
    final Map<String, String?> prevMust = Map<String, String?>.of(
      _mustFieldAliases,
    );
    final Set<String> prevShadows = Set<String>.of(_shadowedInMethod);
    final Set<String> prevDeclared = _declaredInCurrentScope;
    _mayFieldAliases = <String, Set<String>>{};
    _mustFieldAliases = <String, String?>{};
    _shadowedInMethod = <String>{};
    _declaredInCurrentScope = <String>{};
    final String methodName = node.name.lexeme;
    for (final FormalParameter p
        in node.parameters?.parameters ?? const <FormalParameter>[]) {
      final String? n = p.name?.lexeme;
      if (n != null) {
        _shadowedInMethod.add(n);
        _declaredInCurrentScope.add(n);
        final String key = '$methodName::$n';
        if (!_recordReads) {
          final String paramToken = '$_paramTokenPrefix$key';
          _mayFieldAliases[n] = <String>{paramToken};
          _mustFieldAliases[n] = paramToken;
        } else {
          final Set<String>? mayInherited = _methodParamMayAliases[key];
          if (mayInherited != null && mayInherited.isNotEmpty) {
            _mayFieldAliases[n] = Set<String>.of(mayInherited);
          }
          final String? mustInherited = _methodParamMustAliases[key];
          if (mustInherited != null) {
            _mustFieldAliases[n] = mustInherited;
          }
        }
      }
    }
    try {
      super.visitMethodDeclaration(node);
    } finally {
      _mayFieldAliases = prevMay;
      _mustFieldAliases = prevMust;
      _shadowedInMethod = prevShadows;
      _declaredInCurrentScope = prevDeclared;
    }
  }

  @override
  void visitBlock(Block node) {
    _withInnerScope(() => super.visitBlock(node));
  }

  List<String> _acceptGuardedPattern(GuardedPattern gp) {
    final _PatternVarFinder finder = _PatternVarFinder();
    gp.pattern.accept(finder);
    for (final String n in finder.names) {
      _shadowedInMethod.add(n);
      _declaredInCurrentScope.add(n);
      _mayFieldAliases.remove(n);
      _mustFieldAliases.remove(n);
    }
    gp.accept(this);
    return finder.names;
  }

  @override
  void visitIfStatement(IfStatement node) {
    node.expression.accept(this);
    final CaseClause? caseClause = node.caseClause;
    final entry = _snapshotState();
    _withInnerScope(() {
      if (caseClause != null) {
        _acceptGuardedPattern(caseClause.guardedPattern);
      }
      node.thenStatement.accept(this);
    });
    final thenState = _snapshotState();
    if (node.elseStatement != null) {
      _restoreState(entry);
      _withInnerScope(() => node.elseStatement!.accept(this));
      final elseState = _snapshotState();
      _restoreState(
        _joinBranchStates(
          <({Map<String, Set<String>> may, Map<String, String?> must})>[
            thenState,
            elseState,
          ],
        ),
      );
    } else {
      _restoreState(
        _joinBranchStates(
          <({Map<String, Set<String>> may, Map<String, String?> must})>[
            entry,
            thenState,
          ],
        ),
      );
    }
  }

  @override
  void visitSwitchStatement(SwitchStatement node) {
    node.expression.accept(this);
    final entry = _snapshotState();
    final List<({Map<String, Set<String>> may, Map<String, String?> must})>
    armStates = <({Map<String, Set<String>> may, Map<String, String?> must})>[];
    bool hasDefaultOrWildcard = false;
    bool groupDefault = false;
    final List<SwitchCase> pendingLegacyCases = <SwitchCase>[];
    final List<GuardedPattern> pendingPatternCases = <GuardedPattern>[];
    for (final SwitchMember m in node.members) {
      if (m is SwitchDefault) {
        groupDefault = true;
      } else if (m is SwitchCase) {
        pendingLegacyCases.add(m);
      } else if (m is SwitchPatternCase) {
        pendingPatternCases.add(m.guardedPattern);
        if (m.guardedPattern.pattern is WildcardPattern &&
            (m.guardedPattern.pattern as WildcardPattern).type == null &&
            m.guardedPattern.whenClause == null) {
          groupDefault = true;
        }
      }
      if (m.statements.isEmpty) {
        continue;
      }
      final bool armHasDefault = groupDefault;
      if (armHasDefault) {
        hasDefaultOrWildcard = true;
      }
      groupDefault = false;
      _restoreState(entry);
      if (pendingLegacyCases.isEmpty && pendingPatternCases.isEmpty) {
        _withInnerScope(() {
          for (final Statement s in m.statements) {
            s.accept(this);
          }
        });
      } else {
        final List<({Map<String, Set<String>> may, Map<String, String?> must})>
        caseEntryStates =
            <({Map<String, Set<String>> may, Map<String, String?> must})>[];
        if (armHasDefault) {
          caseEntryStates.add(entry);
        }
        for (final SwitchCase sc in pendingLegacyCases) {
          _restoreState(entry);
          _withInnerScope(() => sc.expression.accept(this));
          caseEntryStates.add(_snapshotState());
        }
        Set<String>? commonPatternVars;
        for (final GuardedPattern gp in pendingPatternCases) {
          _restoreState(entry);
          late List<String> boundHere;
          _withInnerScope(() {
            boundHere = _acceptGuardedPattern(gp);
          });
          caseEntryStates.add(_snapshotState());
          final Set<String> boundSet = boundHere.toSet();
          commonPatternVars = commonPatternVars == null
              ? boundSet
              : commonPatternVars.intersection(boundSet);
        }
        final Set<String> sharedVars =
            (!armHasDefault && pendingLegacyCases.isEmpty)
            ? (commonPatternVars ?? const <String>{})
            : const <String>{};
        _restoreState(
          caseEntryStates.isEmpty ? entry : _joinBranchStates(caseEntryStates),
        );
        _withInnerScope(() {
          for (final String v in sharedVars) {
            _shadowedInMethod.add(v);
            _declaredInCurrentScope.add(v);
            _mayFieldAliases.remove(v);
            _mustFieldAliases.remove(v);
          }
          for (final Statement s in m.statements) {
            s.accept(this);
          }
        });
      }
      pendingLegacyCases.clear();
      pendingPatternCases.clear();
      armStates.add(_snapshotState());
    }
    if (pendingLegacyCases.isNotEmpty || pendingPatternCases.isNotEmpty) {
      for (final SwitchCase sc in pendingLegacyCases) {
        _restoreState(entry);
        _withInnerScope(() => sc.expression.accept(this));
        armStates.add(_snapshotState());
      }
      for (final GuardedPattern gp in pendingPatternCases) {
        _restoreState(entry);
        _withInnerScope(() {
          _acceptGuardedPattern(gp);
        });
        armStates.add(_snapshotState());
      }
    }
    if (!hasDefaultOrWildcard || armStates.isEmpty) {
      armStates.add(entry);
    }
    _restoreState(_joinBranchStates(armStates));
  }

  @override
  void visitSwitchExpression(SwitchExpression node) {
    node.expression.accept(this);
    final entry = _snapshotState();
    final List<({Map<String, Set<String>> may, Map<String, String?> must})>
    armStates = <({Map<String, Set<String>> may, Map<String, String?> must})>[];
    for (final SwitchExpressionCase c in node.cases) {
      _restoreState(entry);
      _withInnerScope(() {
        _acceptGuardedPattern(c.guardedPattern);
        c.expression.accept(this);
      });
      armStates.add(_snapshotState());
    }
    _restoreState(armStates.isEmpty ? entry : _joinBranchStates(armStates));
  }

  @override
  void visitTryStatement(TryStatement node) {
    final entry = _snapshotState();
    _withInnerScope(() => node.body.accept(this));
    final tryState = _snapshotState();
    final List<({Map<String, Set<String>> may, Map<String, String?> must})>
    outcomes = <({Map<String, Set<String>> may, Map<String, String?> must})>[
      tryState,
    ];
    final catchEntry = _joinBranchStates(
      <({Map<String, Set<String>> may, Map<String, String?> must})>[
        entry,
        tryState,
      ],
    );
    for (final CatchClause clause in node.catchClauses) {
      _restoreState(catchEntry);
      _withInnerScope(() {
        final String? exc = clause.exceptionParameter?.name.lexeme;
        if (exc != null) {
          _shadowedInMethod.add(exc);
          _declaredInCurrentScope.add(exc);
          _mayFieldAliases.remove(exc);
          _mustFieldAliases.remove(exc);
        }
        final String? st = clause.stackTraceParameter?.name.lexeme;
        if (st != null) {
          _shadowedInMethod.add(st);
          _declaredInCurrentScope.add(st);
          _mayFieldAliases.remove(st);
          _mustFieldAliases.remove(st);
        }
        clause.body.accept(this);
      });
      outcomes.add(_snapshotState());
    }
    final beforeFinally = _joinBranchStates(outcomes);
    if (node.finallyBlock != null) {
      _restoreState(
        _joinBranchStates(
          <({Map<String, Set<String>> may, Map<String, String?> must})>[
            entry,
            ...outcomes,
          ],
        ),
      );
      _withInnerScope(() => node.finallyBlock!.accept(this));
    } else {
      _restoreState(beforeFinally);
    }
  }

  ({Map<String, Set<String>> may, Map<String, String?> must})
  _stabilizeLoopEntry(
    void Function() step,
    ({Map<String, Set<String>> may, Map<String, String?> must}) entry,
  ) {
    var current = entry;
    if (_inLoopPrepass) {
      return current;
    }
    final bool prevMut = _countMutations;
    final bool prevRead = _recordReads;
    _inLoopPrepass = true;
    _countMutations = false;
    _recordReads = false;
    try {
      for (int i = 0; i < 2; i++) {
        _restoreState(current);
        _withInnerScope(step);
        final after = _snapshotState();
        final joined = _joinBranchStates(
          <({Map<String, Set<String>> may, Map<String, String?> must})>[
            entry,
            after,
          ],
        );
        if (_mapsSetEqual(current.may, joined.may) &&
            _mapsMustEqual(current.must, joined.must)) {
          current = joined;
          break;
        }
        current = joined;
      }
    } finally {
      _inLoopPrepass = false;
      _countMutations = prevMut;
      _recordReads = prevRead;
    }
    _restoreState(current);
    return current;
  }

  @override
  void visitWhileStatement(WhileStatement node) {
    final entry = _snapshotState();
    final stable = _stabilizeLoopEntry(() {
      node.condition.accept(this);
      node.body.accept(this);
    }, entry);
    _restoreState(stable);
    _withInnerScope(() {
      node.condition.accept(this);
      node.body.accept(this);
    });
    final after = _snapshotState();
    _restoreState(
      _joinBranchStates(
        <({Map<String, Set<String>> may, Map<String, String?> must})>[
          entry,
          after,
        ],
      ),
    );
  }

  @override
  void visitDoStatement(DoStatement node) {
    final entry = _snapshotState();
    final stable = _stabilizeLoopEntry(() {
      node.body.accept(this);
      node.condition.accept(this);
    }, entry);
    _restoreState(stable);
    _withInnerScope(() {
      node.body.accept(this);
      node.condition.accept(this);
    });
  }

  @override
  void visitForStatement(ForStatement node) {
    _withInnerScope(() {
      final ForLoopParts parts = node.forLoopParts;
      if (parts is ForPartsWithDeclarations) {
        parts.variables.accept(this);
      } else if (parts is ForPartsWithExpression) {
        parts.initialization?.accept(this);
      } else if (parts is ForPartsWithPattern) {
        parts.variables.accept(this);
      } else if (parts is ForEachPartsWithDeclaration) {
        parts.iterable.accept(this);
        final String loopVar = parts.loopVariable.name.lexeme;
        _shadowedInMethod.add(loopVar);
        _declaredInCurrentScope.add(loopVar);
        _mayFieldAliases.remove(loopVar);
        _mustFieldAliases.remove(loopVar);
      } else if (parts is ForEachPartsWithIdentifier) {
        parts.iterable.accept(this);
        final String loopVar = parts.identifier.name;
        if (_shadowedInMethod.contains(loopVar)) {
          _mayFieldAliases.remove(loopVar);
          _mustFieldAliases.remove(loopVar);
        }
      } else if (parts is ForEachPartsWithPattern) {
        parts.iterable.accept(this);
      }

      void visitLoopTail() {
        if (parts is ForParts) {
          parts.condition?.accept(this);
          node.body.accept(this);
          parts.updaters.accept(this);
        } else {
          node.body.accept(this);
        }
      }

      final entry = _snapshotState();
      final stable = _stabilizeLoopEntry(visitLoopTail, entry);
      _restoreState(stable);
      _withInnerScope(visitLoopTail);
      final after = _snapshotState();
      _restoreState(
        _joinBranchStates(
          <({Map<String, Set<String>> may, Map<String, String?> must})>[
            entry,
            after,
          ],
        ),
      );
    });
  }

  @override
  void visitFunctionExpression(FunctionExpression node) {
    final outerEntry = _snapshotState();
    _withInnerScope(() {
      for (final FormalParameter p
          in node.parameters?.parameters ?? const <FormalParameter>[]) {
        final String? n = p.name?.lexeme;
        if (n != null) {
          _shadowedInMethod.add(n);
          _declaredInCurrentScope.add(n);
          _mayFieldAliases.remove(n);
          _mustFieldAliases.remove(n);
        }
      }
      final closureEntry = _snapshotState();
      final stable = _stabilizeLoopEntry(
        () => node.body.accept(this),
        closureEntry,
      );
      _restoreState(stable);
      super.visitFunctionExpression(node);
    });
    final after = _snapshotState();
    _restoreState(
      _joinBranchStates(
        <({Map<String, Set<String>> may, Map<String, String?> must})>[
          outerEntry,
          after,
        ],
      ),
    );
  }

  @override
  void visitConditionalExpression(ConditionalExpression node) {
    node.condition.accept(this);
    final entry = _snapshotState();
    node.thenExpression.accept(this);
    final thenState = _snapshotState();
    _restoreState(entry);
    node.elseExpression.accept(this);
    final elseState = _snapshotState();
    _restoreState(
      _joinBranchStates(
        <({Map<String, Set<String>> may, Map<String, String?> must})>[
          thenState,
          elseState,
        ],
      ),
    );
  }

  @override
  void visitBinaryExpression(BinaryExpression node) {
    final TokenType op = node.operator.type;
    if (op == TokenType.AMPERSAND_AMPERSAND ||
        op == TokenType.BAR_BAR ||
        op == TokenType.QUESTION_QUESTION) {
      node.leftOperand.accept(this);
      final entry = _snapshotState();
      node.rightOperand.accept(this);
      final after = _snapshotState();
      _restoreState(
        _joinBranchStates(
          <({Map<String, Set<String>> may, Map<String, String?> must})>[
            entry,
            after,
          ],
        ),
      );
      return;
    }
    super.visitBinaryExpression(node);
  }

  @override
  void visitVariableDeclaration(VariableDeclaration node) {
    final Expression? init = node.initializer;
    init?.accept(this);
    if (node.parent?.parent is FieldDeclaration ||
        node.parent?.parent is TopLevelVariableDeclaration) {
      return;
    }
    final String localName = node.name.lexeme;
    _shadowedInMethod.add(localName);
    _declaredInCurrentScope.add(localName);
    if (init != null) {
      final Set<String> mayFields = _mayExprFields(init);
      if (mayFields.isNotEmpty) {
        _mayFieldAliases[localName] = Set<String>.of(mayFields);
      } else {
        _mayFieldAliases.remove(localName);
      }
      final String? mustField = _mustExprField(init);
      if (mustField != null) {
        _mustFieldAliases[localName] = mustField;
      } else {
        _mustFieldAliases.remove(localName);
      }
    } else {
      _mayFieldAliases.remove(localName);
      _mustFieldAliases.remove(localName);
    }
  }

  @override
  void visitAssignmentExpression(AssignmentExpression node) {
    node.rightHandSide.accept(this);
    final String? name = DartFileIR.fieldTargetName(node.leftHandSide);
    final bool isPlainLocal =
        node.leftHandSide is SimpleIdentifier &&
        _shadowedInMethod.contains(
          (node.leftHandSide as SimpleIdentifier).name,
        );
    if (name != null && !isPlainLocal) {
      final Expression rhs = node.rightHandSide.unParenthesized;
      if (node.operator.type == TokenType.PLUS_EQ &&
          rhs is IntegerLiteral &&
          rhs.value == 1) {
        if (_countMutations) {
          _usage(name).increments++;
        }
      } else if (_countMutations) {
        _usage(name).assignments.add(node);
      }
    } else if (isPlainLocal) {
      final String localName = (node.leftHandSide as SimpleIdentifier).name;
      if (node.operator.type == TokenType.EQ) {
        final Set<String> rhsMay = _mayExprFields(node.rightHandSide);
        if (rhsMay.isNotEmpty) {
          _mayFieldAliases[localName] = Set<String>.of(rhsMay);
        } else {
          _mayFieldAliases.remove(localName);
        }
        final String? rhsMust = _mustExprField(node.rightHandSide);
        if (rhsMust != null) {
          _mustFieldAliases[localName] = rhsMust;
        } else {
          _mustFieldAliases.remove(localName);
        }
      } else if (node.operator.type == TokenType.QUESTION_QUESTION_EQ) {
        final Set<String> combinedMay = <String>{
          ...?_mayFieldAliases[localName],
          ..._mayExprFields(node.rightHandSide),
        };
        if (combinedMay.isNotEmpty) {
          _mayFieldAliases[localName] = combinedMay;
        } else {
          _mayFieldAliases.remove(localName);
        }
        final String? curMust = _mustFieldAliases[localName];
        final String? rhsMust = _mustExprField(node.rightHandSide);
        if (curMust == null || rhsMust != curMust) {
          _mustFieldAliases.remove(localName);
        }
      } else {
        _mustFieldAliases.remove(localName);
      }
    }
    node.leftHandSide.accept(this);
  }

  @override
  void visitPrefixExpression(PrefixExpression node) {
    final String op = node.operator.lexeme;
    final String? name = DartFileIR.fieldTargetName(node.operand);
    final bool isLocal =
        node.operand is SimpleIdentifier &&
        _shadowedInMethod.contains((node.operand as SimpleIdentifier).name);
    if (name != null && !isLocal && _countMutations) {
      if (op == '++') {
        _usage(name).increments++;
      } else if (op == '--') {
        _usage(name).decrements++;
      }
    }
    super.visitPrefixExpression(node);
  }

  @override
  void visitPostfixExpression(PostfixExpression node) {
    final String op = node.operator.lexeme;
    final String? name = DartFileIR.fieldTargetName(node.operand);
    final bool isLocal =
        node.operand is SimpleIdentifier &&
        _shadowedInMethod.contains((node.operand as SimpleIdentifier).name);
    if (name != null && !isLocal && _countMutations) {
      if (op == '++') {
        _usage(name).increments++;
      } else if (op == '--') {
        _usage(name).decrements++;
      }
    }
    super.visitPostfixExpression(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final String method = node.methodName.name;
    if (_countMutations &&
        (method == 'clear' || method == 'reset' || method == 'cancel')) {
      final String? name = DartFileIR.fieldTargetName(node.target);
      if (name != null) {
        _usage(name).methodResets++;
      }
    }
    if (!_inLoopPrepass) {
      _recordMethodCallParams(node);
    }
    super.visitMethodInvocation(node);
  }

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    final AstNode? parent = node.parent;
    if (parent is PropertyAccess &&
        parent.target is ThisExpression &&
        identical(parent.propertyName, node)) {
      if (!(parent.parent is AssignmentExpression &&
          identical(
            (parent.parent! as AssignmentExpression).leftHandSide,
            parent,
          ) &&
          (parent.parent! as AssignmentExpression).operator.type ==
              TokenType.EQ)) {
        _checkReadContext(parent, node.name);
      }
    } else if (parent is PrefixedIdentifier &&
        parent.prefix.name == 'this' &&
        identical(parent.identifier, node)) {
      if (!(parent.parent is AssignmentExpression &&
          identical(
            (parent.parent! as AssignmentExpression).leftHandSide,
            parent,
          ) &&
          (parent.parent! as AssignmentExpression).operator.type ==
              TokenType.EQ)) {
        _checkReadContext(parent, node.name);
      }
    } else if (DartFileIR.isValueRead(
      node,
      excludePlainAssignmentTarget: true,
    )) {
      if (_shadowedInMethod.contains(node.name)) {
        final Set<String>? aliased = _mayFieldAliases[node.name];
        if (aliased != null) {
          for (final String fieldName in aliased) {
            _checkReadContext(node, fieldName);
          }
        }
      } else {
        _checkReadContext(node, node.name);
      }
    }
    super.visitSimpleIdentifier(node);
  }
}

bool _hasKeepAliveRiverpodAnnotation(Annotation annotation) {
  if (annotation.name.name != 'Riverpod') {
    return false;
  }
  final ArgumentList? args = annotation.arguments;
  if (args == null) {
    return false;
  }
  for (final Argument arg in args.arguments) {
    if (arg is NamedArgument &&
        arg.name.lexeme == 'keepAlive' &&
        arg.argumentExpression is BooleanLiteral &&
        (arg.argumentExpression as BooleanLiteral).value) {
      return true;
    }
  }
  return false;
}

class _DirectResetFinder extends RecursiveAstVisitor<void> {
  _DirectResetFinder({
    required this.onReset,
    required this.onHelperCall,
    required this.shadowed,
    this.declaredFields,
    this.setterNames = const <String>{},
  });

  final void Function(String field) onReset;
  final void Function(String helper) onHelperCall;
  final Set<String> shadowed;
  final Set<String>? declaredFields;
  final Set<String> setterNames;

  bool _isDeclaredFieldTarget(Expression target, String name) {
    if (target.unParenthesized is SimpleIdentifier && shadowed.contains(name)) {
      return false;
    }
    if (setterNames.contains(name)) {
      return false;
    }
    return declaredFields == null || declaredFields!.contains(name);
  }

  @override
  void visitFunctionExpression(FunctionExpression node) {}

  @override
  void visitConditionalExpression(ConditionalExpression node) {
    // Only condition executes unconditionally; branches diverge.
    node.condition.accept(this);
  }

  @override
  void visitBinaryExpression(BinaryExpression node) {
    final String op = node.operator.lexeme;
    if (op == '&&' || op == '||' || op == '??') {
      node.leftOperand.accept(this);
      return;
    }
    super.visitBinaryExpression(node);
  }

  @override
  void visitAssignmentExpression(AssignmentExpression node) {
    // Only plain `=` counts as a reset (not `+=`, `-=`, `??=`, etc.).
    if (node.operator.lexeme == '=') {
      final String? name = DartFileIR.fieldTargetName(node.leftHandSide);
      if (name != null && _isDeclaredFieldTarget(node.leftHandSide, name)) {
        onReset(name);
      }
    }
    node.rightHandSide.accept(this);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final String method = node.methodName.name;
    final Expression? target = node.target;
    if (method == 'clear' || method == 'reset' || method == 'cancel') {
      final String? name = DartFileIR.fieldTargetName(target);
      if (name != null &&
          target != null &&
          _isDeclaredFieldTarget(target, name)) {
        onReset(name);
      }
    }
    if ((target == null && !shadowed.contains(method)) ||
        target is ThisExpression) {
      onHelperCall(method);
    }
    super.visitMethodInvocation(node);
  }
}

enum _TryExprKind {
  intType,
  doubleType,
  numType,
  boolType,
  stringType,
  nullType,
  nonNullObject,
  nullableObject,
  anyValue,
}

typedef _FieldVarSpec = ({
  TypeAnnotation? type,
  bool hasInitializer,
  _TryExprKind? initKind,
  String? typeSource,
});

_TryExprKind? _tryKindFromType(TypeAnnotation? type) {
  if (type is! NamedType || type.question != null) {
    return null;
  }
  switch (type.name.lexeme) {
    case 'int':
      return _TryExprKind.intType;
    case 'double':
      return _TryExprKind.doubleType;
    case 'num':
      return _TryExprKind.numType;
    case 'bool':
      return _TryExprKind.boolType;
    case 'String':
      return _TryExprKind.stringType;
    case 'Null':
      return _TryExprKind.nullType;
    default:
      return null;
  }
}

Map<String, TypeAnnotation?> _enclosingTypeParameterBounds(AstNode node) {
  final Map<String, TypeAnnotation?> bounds = <String, TypeAnnotation?>{};
  void addList(TypeParameterList? list) {
    if (list == null) {
      return;
    }
    for (final TypeParameter tp in list.typeParameters) {
      bounds.putIfAbsent(tp.name.lexeme, () => tp.bound);
    }
  }

  AstNode? cur = node;
  while (cur != null) {
    if (cur is MethodDeclaration) {
      addList(cur.typeParameters);
    } else if (cur is FunctionExpression) {
      addList(cur.typeParameters);
    } else if (cur is ClassDeclaration) {
      addList(cur.namePart.typeParameters);
    } else if (cur is EnumDeclaration) {
      addList(cur.namePart.typeParameters);
    } else if (cur is ExtensionTypeDeclaration) {
      addList(cur.namePart.typeParameters);
    } else if (cur is MixinDeclaration) {
      addList(cur.typeParameters);
    } else if (cur is ExtensionDeclaration) {
      addList(cur.typeParameters);
    }
    cur = cur.parent;
  }
  return bounds;
}

_TryExprKind _tryValueKindFromType(
  TypeAnnotation? type, [
  Map<String, TypeAnnotation?> typeParamBounds =
      const <String, TypeAnnotation?>{},
  Set<String>? visiting,
]) {
  if (type == null) {
    return _TryExprKind.anyValue;
  }
  if (type is NamedType) {
    final String name = type.name.lexeme;
    final bool nullable = type.question != null;
    if (name == 'dynamic' || name == 'void' || (name == 'Object' && nullable)) {
      return _TryExprKind.anyValue;
    }
    if (typeParamBounds.containsKey(name)) {
      final Set<String> seen = visiting ?? <String>{};
      if (!seen.add(name)) {
        return _TryExprKind.anyValue;
      }
      final TypeAnnotation? bound = typeParamBounds[name];
      if (bound == null) {
        seen.remove(name);
        return _TryExprKind.anyValue;
      }
      final _TryExprKind boundKind = _tryValueKindFromType(
        bound,
        typeParamBounds,
        seen,
      );
      seen.remove(name);
      if (!nullable) {
        return boundKind;
      }
      return boundKind == _TryExprKind.anyValue
          ? _TryExprKind.anyValue
          : _TryExprKind.nullableObject;
    }
    if (!nullable) {
      return _tryKindFromType(type) ?? _TryExprKind.nonNullObject;
    }
    return _TryExprKind.nullableObject;
  }
  return type.question != null
      ? _TryExprKind.nullableObject
      : _TryExprKind.nonNullObject;
}

bool _isNumericTryKind(_TryExprKind? k) =>
    k == _TryExprKind.intType ||
    k == _TryExprKind.doubleType ||
    k == _TryExprKind.numType;

bool _isPrimitiveScalarKind(_TryExprKind? k) =>
    k != null &&
    k != _TryExprKind.nonNullObject &&
    k != _TryExprKind.nullableObject &&
    k != _TryExprKind.anyValue;

_TryExprKind _numericBinaryKind(_TryExprKind left, _TryExprKind right) {
  if (left == _TryExprKind.intType && right == _TryExprKind.intType) {
    return _TryExprKind.intType;
  }
  if (left == _TryExprKind.doubleType ||
      (left == _TryExprKind.intType && right == _TryExprKind.doubleType)) {
    return _TryExprKind.doubleType;
  }
  return _TryExprKind.numType;
}

_TryExprKind? _joinBranchKinds(_TryExprKind? a, _TryExprKind? b) {
  if (a == null || b == null) {
    return null;
  }
  if (a == b) {
    return a;
  }
  if (_isNumericTryKind(a) && _isNumericTryKind(b)) {
    return _TryExprKind.numType;
  }
  if (a == _TryExprKind.anyValue || b == _TryExprKind.anyValue) {
    return _TryExprKind.anyValue;
  }
  if (a == _TryExprKind.nullType ||
      b == _TryExprKind.nullType ||
      a == _TryExprKind.nullableObject ||
      b == _TryExprKind.nullableObject) {
    return _TryExprKind.nullableObject;
  }
  return _TryExprKind.nonNullObject;
}

String? _exprStaticTypeSource(
  Expression? expr,
  Map<String, String?> typeSources,
) {
  final Expression? u = expr?.unParenthesized;
  if (u is SimpleIdentifier) {
    return typeSources[u.name];
  }
  if (u is ThisExpression) {
    AstNode? cur = u.parent;
    while (cur != null && cur is! ClassDeclaration) {
      cur = cur.parent;
    }
    if (cur is ClassDeclaration) {
      return cur.classKeyword.next?.lexeme;
    }
  }
  if (u is ListLiteral && u.isConst && u.typeArguments != null) {
    return 'List${u.typeArguments!.toSource()}';
  }
  if (u is SetOrMapLiteral && u.isConst && u.typeArguments != null) {
    final String prefix = u.isMap ? 'Map' : 'Set';
    return '$prefix${u.typeArguments!.toSource()}';
  }
  return null;
}

bool _isAssignableWithoutImplicitDowncast({
  required _TryExprKind? rhsKind,
  required TypeAnnotation? targetType,
  required bool targetHasInitializer,
  Expression? rhsExpr,
  String? rhsTypeSource,
  _TryExprKind? targetInitKind,
}) {
  if (rhsKind == null) {
    return false;
  }
  if (targetType == null) {
    if (!targetHasInitializer) {
      return true;
    }
    return targetInitKind != null &&
        rhsKind == targetInitKind &&
        (targetInitKind == _TryExprKind.boolType ||
            targetInitKind == _TryExprKind.intType ||
            targetInitKind == _TryExprKind.doubleType ||
            targetInitKind == _TryExprKind.stringType ||
            targetInitKind == _TryExprKind.nullType);
  }
  if (targetType is NamedType) {
    final String tName = targetType.name.lexeme;
    final bool nullable = targetType.question != null;
    if (tName == 'dynamic' ||
        tName == 'void' ||
        (tName == 'Object' && nullable)) {
      return true;
    }
    if (tName == 'Object' && !nullable) {
      return rhsKind != _TryExprKind.nullType &&
          rhsKind != _TryExprKind.nullableObject &&
          rhsKind != _TryExprKind.anyValue;
    }
    if (rhsKind == _TryExprKind.nullType) {
      return nullable || tName == 'Null';
    }
    if (rhsTypeSource != null) {
      final String targetSource = targetType.toSource();
      if (rhsTypeSource == targetSource ||
          (nullable &&
              !rhsTypeSource.endsWith('?') &&
              '$rhsTypeSource?' == targetSource)) {
        return true;
      }
      if (tName == 'num' &&
          nullable &&
          (rhsTypeSource == 'int?' || rhsTypeSource == 'double?')) {
        return true;
      }
    }
    if (tName == 'int') {
      return rhsKind == _TryExprKind.intType;
    }
    if (tName == 'double') {
      return rhsKind == _TryExprKind.doubleType;
    }
    if (tName == 'num') {
      return _isNumericTryKind(rhsKind);
    }
    if (tName == 'bool') {
      return rhsKind == _TryExprKind.boolType;
    }
    if (tName == 'String') {
      return rhsKind == _TryExprKind.stringType;
    }
    final Expression? uRhs = rhsExpr?.unParenthesized;
    if (uRhs is ListLiteral &&
        uRhs.isConst &&
        uRhs.elements.isEmpty &&
        uRhs.typeArguments == null &&
        (tName == 'List' || tName == 'Iterable')) {
      return true;
    }
    if (uRhs is SetOrMapLiteral &&
        uRhs.isConst &&
        uRhs.elements.isEmpty &&
        uRhs.typeArguments == null &&
        (tName == 'Set' || tName == 'Map')) {
      return true;
    }
    return false;
  }
  return rhsKind == _TryExprKind.nullType && targetType.question != null;
}

class _MutatedIdentifierFinder extends RecursiveAstVisitor<void> {
  final Set<String> names = <String>{};

  @override
  void visitAssignmentExpression(AssignmentExpression node) {
    final Expression lhs = node.leftHandSide.unParenthesized;
    if (lhs is SimpleIdentifier) {
      names.add(lhs.name);
    }
    super.visitAssignmentExpression(node);
  }

  @override
  void visitPrefixExpression(PrefixExpression node) {
    if (node.operator.type == TokenType.PLUS_PLUS ||
        node.operator.type == TokenType.MINUS_MINUS) {
      final Expression operand = node.operand.unParenthesized;
      if (operand is SimpleIdentifier) {
        names.add(operand.name);
      }
    }
    super.visitPrefixExpression(node);
  }

  @override
  void visitPostfixExpression(PostfixExpression node) {
    if (node.operator.type == TokenType.PLUS_PLUS ||
        node.operator.type == TokenType.MINUS_MINUS) {
      final Expression operand = node.operand.unParenthesized;
      if (operand is SimpleIdentifier) {
        names.add(operand.name);
      }
    }
    super.visitPostfixExpression(node);
  }

  @override
  void visitAssignedVariablePattern(AssignedVariablePattern node) {
    names.add(node.name.lexeme);
    super.visitAssignedVariablePattern(node);
  }

  @override
  void visitForEachPartsWithIdentifier(ForEachPartsWithIdentifier node) {
    names.add(node.identifier.name);
    super.visitForEachPartsWithIdentifier(node);
  }
}

Set<String> _collectMutatedIdentifierNames(AstNode node) {
  final _MutatedIdentifierFinder finder = _MutatedIdentifierFinder();
  node.accept(finder);
  return finder.names;
}

Map<String, _FieldVarSpec> _enclosingFieldSpecs(FunctionBody body) {
  AstNode? cur = body.parent;
  while (cur != null && cur is! ClassDeclaration) {
    cur = cur.parent;
  }
  if (cur is! ClassDeclaration) {
    return const <String, _FieldVarSpec>{};
  }
  final Map<String, _FieldVarSpec> specs = <String, _FieldVarSpec>{};
  for (final FieldDeclaration fd
      in cur.body.childEntities.whereType<FieldDeclaration>()) {
    final TypeAnnotation? type = fd.fields.type;
    final String? typeSource = type?.toSource();
    for (final VariableDeclaration v in fd.fields.variables) {
      final bool hasInit = v.initializer != null;
      final _TryExprKind? initKind = hasInit
          ? _tryExprKind(v.initializer, const <String, _TryExprKind>{})
          : null;
      specs[v.name.lexeme] = (
        type: type,
        hasInitializer: hasInit,
        initKind: initKind,
        typeSource: typeSource,
      );
    }
  }
  return specs;
}

_TryExprKind? _tryExprKind(
  Expression? expr,
  Map<String, _TryExprKind> safeLocals,
) {
  final Expression? u = expr?.unParenthesized;
  if (u == null) {
    return null;
  }
  if (u is BooleanLiteral) {
    return _TryExprKind.boolType;
  }
  if (u is IntegerLiteral) {
    return _TryExprKind.intType;
  }
  if (u is DoubleLiteral) {
    return _TryExprKind.doubleType;
  }
  if (u is SimpleStringLiteral) {
    return _TryExprKind.stringType;
  }
  if (u is NullLiteral) {
    return _TryExprKind.nullType;
  }
  if (u is SymbolLiteral || u is ThisExpression) {
    return _TryExprKind.nonNullObject;
  }
  if (u is ListLiteral && u.isConst) {
    return _TryExprKind.nonNullObject;
  }
  if (u is SetOrMapLiteral && u.isConst) {
    return _TryExprKind.nonNullObject;
  }
  if (u is SimpleIdentifier) {
    return safeLocals[u.name];
  }
  if (u is PrefixExpression) {
    final TokenType op = u.operator.type;
    final _TryExprKind? opKind = _tryExprKind(u.operand, safeLocals);
    if (op == TokenType.BANG) {
      return opKind == _TryExprKind.boolType ? _TryExprKind.boolType : null;
    }
    if (op == TokenType.MINUS) {
      return _isNumericTryKind(opKind) ? opKind : null;
    }
    if (op == TokenType.TILDE) {
      return opKind == _TryExprKind.intType ? _TryExprKind.intType : null;
    }
    return null;
  }
  if (u is BinaryExpression) {
    final TokenType op = u.operator.type;
    final _TryExprKind? left = _tryExprKind(u.leftOperand, safeLocals);
    final _TryExprKind? right = _tryExprKind(u.rightOperand, safeLocals);
    if (left == null || right == null) {
      return null;
    }
    if (op == TokenType.PLUS) {
      if (left == _TryExprKind.stringType && right == _TryExprKind.stringType) {
        return _TryExprKind.stringType;
      }
      if (_isNumericTryKind(left) && _isNumericTryKind(right)) {
        return _numericBinaryKind(left, right);
      }
      return null;
    }
    if (op == TokenType.MINUS || op == TokenType.STAR) {
      return (_isNumericTryKind(left) && _isNumericTryKind(right))
          ? _numericBinaryKind(left, right)
          : null;
    }
    if (op == TokenType.LT ||
        op == TokenType.LT_EQ ||
        op == TokenType.GT ||
        op == TokenType.GT_EQ) {
      return (_isNumericTryKind(left) && _isNumericTryKind(right))
          ? _TryExprKind.boolType
          : null;
    }
    if (op == TokenType.AMPERSAND ||
        op == TokenType.BAR ||
        op == TokenType.CARET) {
      if (left == _TryExprKind.intType && right == _TryExprKind.intType) {
        return _TryExprKind.intType;
      }
      if (left == _TryExprKind.boolType && right == _TryExprKind.boolType) {
        return _TryExprKind.boolType;
      }
      return null;
    }
    if (op == TokenType.LT_LT ||
        op == TokenType.GT_GT ||
        op == TokenType.GT_GT_GT) {
      final Expression rightUnwrapped = u.rightOperand.unParenthesized;
      if (left == _TryExprKind.intType &&
          right == _TryExprKind.intType &&
          rightUnwrapped is IntegerLiteral &&
          (rightUnwrapped.value ?? -1) >= 0) {
        return _TryExprKind.intType;
      }
      return null;
    }
    if (op == TokenType.EQ_EQ || op == TokenType.BANG_EQ) {
      if (left == _TryExprKind.nullType || right == _TryExprKind.nullType) {
        return _TryExprKind.boolType;
      }
      if (_isPrimitiveScalarKind(left) && _isPrimitiveScalarKind(right)) {
        return _TryExprKind.boolType;
      }
      return null;
    }
    if (op == TokenType.AMPERSAND_AMPERSAND || op == TokenType.BAR_BAR) {
      return (left == _TryExprKind.boolType && right == _TryExprKind.boolType)
          ? _TryExprKind.boolType
          : null;
    }
    if (op == TokenType.QUESTION_QUESTION) {
      return _joinBranchKinds(left, right);
    }
    return null;
  }
  if (u is ConditionalExpression) {
    final _TryExprKind? cond = _tryExprKind(u.condition, safeLocals);
    if (cond != _TryExprKind.boolType) {
      return null;
    }
    return _joinBranchKinds(
      _tryExprKind(u.thenExpression, safeLocals),
      _tryExprKind(u.elseExpression, safeLocals),
    );
  }
  return null;
}

({Set<String> resets, bool mayThrow}) _scanTryPrefixSafety(
  List<Statement> stmts,
  Set<String> entry, {
  Set<String>? declaredFields,
  Map<String, _FieldVarSpec> fieldSpecs = const <String, _FieldVarSpec>{},
  Set<String> setterNames = const <String>{},
  Set<String> initialShadows = const <String>{},
  Map<String, _TryExprKind> initialSafeLocals = const <String, _TryExprKind>{},
  Map<String, _TryExprKind?> initialDeclaredKinds =
      const <String, _TryExprKind?>{},
  Map<String, _FieldVarSpec> initialLocalSpecs =
      const <String, _FieldVarSpec>{},
  Map<String, String?> initialTypeSources = const <String, String?>{},
}) {
  final Set<String> resets = Set<String>.of(entry);
  final Set<String> shadowed = Set<String>.of(initialShadows);
  final Map<String, _TryExprKind> safeLocals = Map<String, _TryExprKind>.of(
    initialSafeLocals,
  );
  final Map<String, _TryExprKind?> declaredKinds =
      Map<String, _TryExprKind?>.of(initialDeclaredKinds);
  final Map<String, _FieldVarSpec> localSpecs = Map<String, _FieldVarSpec>.of(
    initialLocalSpecs,
  );
  final Map<String, String?> typeSources = Map<String, String?>.of(
    initialTypeSources,
  );
  bool prefixOpen = true;
  bool mayThrow = false;
  for (final Statement s in stmts) {
    if (s is VariableDeclarationStatement) {
      final TypeAnnotation? declType = s.variables.type;
      final _TryExprKind? declKind = _tryKindFromType(declType);
      final String? declTypeSource = declType?.toSource();
      for (final VariableDeclaration v in s.variables.variables) {
        final String varName = v.name.lexeme;
        shadowed.add(varName);
        declaredKinds[varName] = declKind;
        typeSources[varName] =
            (declTypeSource != null && declTypeSource != 'dynamic')
            ? declTypeSource
            : null;
        if (s.variables.isLate) {
          localSpecs[varName] = (
            type: declType,
            hasInitializer: v.initializer != null,
            initKind: null,
            typeSource: declTypeSource,
          );
          safeLocals.remove(varName);
          continue;
        }
        final _TryExprKind? initKind = v.initializer == null
            ? (declKind ?? _TryExprKind.nullType)
            : _tryExprKind(v.initializer, safeLocals);
        final String? rhsTypeSource = v.initializer == null
            ? null
            : _exprStaticTypeSource(v.initializer, typeSources);
        final bool initAssignable =
            v.initializer == null ||
            declType == null ||
            _isAssignableWithoutImplicitDowncast(
              rhsKind: initKind,
              rhsExpr: v.initializer,
              rhsTypeSource: rhsTypeSource,
              targetType: declType,
              targetHasInitializer: v.initializer != null,
              targetInitKind: initKind,
            );
        if (declType == null &&
            initKind != null &&
            rhsTypeSource != null &&
            rhsTypeSource != 'dynamic') {
          typeSources[varName] = rhsTypeSource;
        }
        localSpecs[varName] = (
          type: declType,
          hasInitializer: v.initializer != null,
          initKind: initKind,
          typeSource: declTypeSource,
        );
        if (initKind == null || !initAssignable) {
          prefixOpen = false;
          mayThrow = true;
          safeLocals.remove(varName);
        } else if (prefixOpen) {
          safeLocals[varName] = declKind ?? initKind;
        }
      }
      continue;
    }
    if (s is ExpressionStatement) {
      final Expression e = s.expression.unParenthesized;
      if (e is AssignmentExpression &&
          e.operator.type == TokenType.EQ &&
          e.leftHandSide is! IndexExpression) {
        final Expression lhs = e.leftHandSide.unParenthesized;
        final String? field = DartFileIR.fieldTargetName(lhs);
        if (field != null) {
          final bool isLocalTarget =
              lhs is SimpleIdentifier && shadowed.contains(lhs.name);
          final _TryExprKind? rhsKind = _tryExprKind(
            e.rightHandSide,
            safeLocals,
          );
          final String? rhsTypeSource = _exprStaticTypeSource(
            e.rightHandSide,
            typeSources,
          );
          if (isLocalTarget) {
            final _FieldVarSpec? localSpec = localSpecs[lhs.name];
            final bool assignable =
                rhsKind != null &&
                (localSpec == null ||
                    _isAssignableWithoutImplicitDowncast(
                      rhsKind: rhsKind,
                      rhsExpr: e.rightHandSide,
                      rhsTypeSource: rhsTypeSource,
                      targetType: localSpec.type,
                      targetHasInitializer: localSpec.hasInitializer,
                      targetInitKind: localSpec.initKind,
                    ));
            if (!assignable) {
              prefixOpen = false;
              mayThrow = true;
              safeLocals.remove(lhs.name);
              if (localSpec?.typeSource == null ||
                  localSpec?.typeSource == 'dynamic') {
                typeSources.remove(lhs.name);
              }
            } else if (prefixOpen) {
              safeLocals[lhs.name] = declaredKinds[lhs.name] ?? rhsKind;
              if (localSpec?.typeSource == null ||
                  localSpec?.typeSource == 'dynamic') {
                typeSources[lhs.name] = rhsTypeSource;
              }
            }
            continue;
          }
          final bool isValidField =
              !setterNames.contains(field) &&
              (declaredFields == null || declaredFields.contains(field));
          final _FieldVarSpec? spec = fieldSpecs[field];
          final bool assignable = spec != null
              ? _isAssignableWithoutImplicitDowncast(
                  rhsKind: rhsKind,
                  rhsExpr: e.rightHandSide,
                  rhsTypeSource: rhsTypeSource,
                  targetType: spec.type,
                  targetHasInitializer: spec.hasInitializer,
                  targetInitKind: spec.initKind,
                )
              : (rhsKind != null &&
                    rhsKind != _TryExprKind.anyValue &&
                    rhsKind != _TryExprKind.nullableObject);
          if (isValidField && assignable) {
            if (prefixOpen) {
              resets.add(field);
            }
            continue;
          }
        }
      }
      prefixOpen = false;
      mayThrow = true;
      continue;
    }
    if (s is ReturnStatement &&
        (s.expression == null ||
            _tryExprKind(s.expression, safeLocals) != null)) {
      prefixOpen = false;
      continue;
    }
    if (s is EmptyStatement || s is BreakStatement || s is ContinueStatement) {
      prefixOpen = false;
      continue;
    }
    prefixOpen = false;
    mayThrow = true;
  }
  return (resets: resets, mayThrow: mayThrow);
}

typedef _PathResetResult = ({
  Set<String> fallthrough,
  List<Set<String>> returns,
  List<({String? label, Set<String> resets})> breaks,
  List<({String? label, Set<String> resets})> continues,
  bool alwaysExits,
});

Set<String> _intersectResetSets(List<Set<String>> sets) {
  if (sets.isEmpty) {
    return <String>{};
  }
  Set<String> common = Set<String>.of(sets.first);
  for (int i = 1; i < sets.length; i++) {
    common = common.intersection(sets[i]);
  }
  return common;
}

/// Computes fields definitely reset along ALL normal return paths of a
/// `build()` / helper method body (`keepalive-reset` path sensitivity).
Set<String> definitelyResetFieldsInBody(
  FunctionBody body,
  Map<String, MethodDeclaration> methodsByName, [
  Set<String>? visitedHelpers,
  Set<String>? declaredFields,
  Set<String> initialShadowed = const <String>{},
]) => _definitelyResetFieldsInBodyImpl(
  body,
  methodsByName,
  visitedHelpers ?? const <String>{},
  <String, Set<String>>{},
  declaredFields,
  initialShadowed,
);

Set<String> _enclosingSetterNames(FunctionBody body) {
  AstNode? cur = body.parent;
  while (cur != null && cur is! ClassDeclaration) {
    cur = cur.parent;
  }
  if (cur is! ClassDeclaration) {
    return const <String>{};
  }
  return <String>{
    for (final MethodDeclaration m
        in cur.body.childEntities.whereType<MethodDeclaration>())
      if (m.isSetter) m.name.lexeme,
  };
}

({
  Set<String> shadows,
  Map<String, _TryExprKind> safeLocals,
  Map<String, _TryExprKind?> declKinds,
  Map<String, _FieldVarSpec> specs,
  Map<String, String?> typeSources,
})
_seedFormalParamState(
  FunctionBody body, [
  Map<String, TypeAnnotation?> typeParamBounds =
      const <String, TypeAnnotation?>{},
]) {
  final Set<String> shadows = <String>{};
  final Map<String, _TryExprKind> safeLocals = <String, _TryExprKind>{};
  final Map<String, _TryExprKind?> declKinds = <String, _TryExprKind?>{};
  final Map<String, _FieldVarSpec> specs = <String, _FieldVarSpec>{};
  final Map<String, String?> typeSources = <String, String?>{};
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
        final TypeAnnotation? pType = p.type;
        final _TryExprKind? dk = _tryKindFromType(pType);
        final String? tSource = pType?.toSource();
        shadows.add(n);
        declKinds[n] = dk;
        safeLocals[n] = _tryValueKindFromType(pType, typeParamBounds);
        typeSources[n] = tSource;
        specs[n] = (
          type: pType,
          hasInitializer: false,
          initKind: null,
          typeSource: tSource,
        );
      }
    }
  }
  return (
    shadows: shadows,
    safeLocals: safeLocals,
    declKinds: declKinds,
    specs: specs,
    typeSources: typeSources,
  );
}

Set<String> _definitelyResetFieldsInBodyImpl(
  FunctionBody body,
  Map<String, MethodDeclaration> methodsByName,
  Set<String> activeStack,
  Map<String, Set<String>> helperCache,
  Set<String>? declaredFields, [
  Set<String> initialShadowed = const <String>{},
]) {
  final Set<String> setterNames = _enclosingSetterNames(body);
  final Map<String, _FieldVarSpec> fieldSpecs = _enclosingFieldSpecs(body);
  final Map<String, TypeAnnotation?> typeParamBounds =
      _enclosingTypeParameterBounds(body);
  final paramSeed = _seedFormalParamState(body, typeParamBounds);

  Set<String> collectNodeDirectResets(
    AstNode node, [
    Set<String> shadowed = const <String>{},
  ]) {
    final Set<String> out = <String>{};
    node.accept(
      _DirectResetFinder(
        shadowed: shadowed,
        declaredFields: declaredFields,
        setterNames: setterNames,
        onReset: out.add,
        onHelperCall: (String helper) {
          if (activeStack.contains(helper)) {
            return;
          }
          final Set<String>? cached = helperCache[helper];
          if (cached != null) {
            out.addAll(cached);
            return;
          }
          final MethodDeclaration? m = methodsByName[helper];
          if (m != null) {
            final Set<String> computed = _definitelyResetFieldsInBodyImpl(
              m.body,
              methodsByName,
              <String>{...activeStack, helper},
              helperCache,
              declaredFields,
            );
            if (activeStack.isEmpty) {
              helperCache[helper] = computed;
            }
            out.addAll(computed);
          }
        },
      ),
    );
    return out;
  }

  _PathResetResult analyzeStatements(
    List<Statement> stmts,
    Set<String> incoming, {
    Set<String> shadowed = const <String>{},
    Map<String, _TryExprKind> safeLocals = const <String, _TryExprKind>{},
    Map<String, _TryExprKind?> declKinds = const <String, _TryExprKind?>{},
    Map<String, _FieldVarSpec> localSpecs = const <String, _FieldVarSpec>{},
    Map<String, String?> typeSources = const <String, String?>{},
  }) {
    Set<String> cur = Set<String>.of(incoming);
    final Set<String> blockShadows = Set<String>.of(shadowed);
    final Map<String, _TryExprKind> blockSafe = Map<String, _TryExprKind>.of(
      safeLocals,
    );
    final Map<String, _TryExprKind?> blockDecl = Map<String, _TryExprKind?>.of(
      declKinds,
    );
    final Map<String, _FieldVarSpec> blockSpecs = Map<String, _FieldVarSpec>.of(
      localSpecs,
    );
    final Map<String, String?> blockTypeSources = Map<String, String?>.of(
      typeSources,
    );
    final List<Set<String>> returns = <Set<String>>[];
    final List<({String? label, Set<String> resets})> breaks =
        <({String? label, Set<String> resets})>[];
    final List<({String? label, Set<String> resets})> continues =
        <({String? label, Set<String> resets})>[];
    bool alwaysExits = false;

    _PathResetResult analyzeSingle(
      Statement stmt,
      Set<String> entry, {
      Set<String> scopedShadows = const <String>{},
      Map<String, _TryExprKind> scopedSafe = const <String, _TryExprKind>{},
      Map<String, _TryExprKind?> scopedDecl = const <String, _TryExprKind?>{},
      Map<String, _FieldVarSpec> scopedSpecs = const <String, _FieldVarSpec>{},
      Map<String, String?> scopedTypeSources = const <String, String?>{},
    }) {
      if (stmt is Block) {
        return analyzeStatements(
          stmt.statements,
          entry,
          shadowed: scopedShadows,
          safeLocals: scopedSafe,
          declKinds: scopedDecl,
          localSpecs: scopedSpecs,
          typeSources: scopedTypeSources,
        );
      }
      if (stmt is ReturnStatement) {
        final Set<String> next = Set<String>.of(entry);
        if (stmt.expression != null) {
          next.addAll(collectNodeDirectResets(stmt.expression!, scopedShadows));
        }
        return (
          fallthrough: next,
          returns: <Set<String>>[next],
          breaks: const <({String? label, Set<String> resets})>[],
          continues: const <({String? label, Set<String> resets})>[],
          alwaysExits: true,
        );
      }
      if (stmt is ExpressionStatement) {
        if (stmt.expression is ThrowExpression) {
          return (
            fallthrough: Set<String>.of(entry),
            returns: const <Set<String>>[],
            breaks: const <({String? label, Set<String> resets})>[],
            continues: const <({String? label, Set<String> resets})>[],
            alwaysExits: true,
          );
        }
        final Set<String> next = Set<String>.of(entry)
          ..addAll(collectNodeDirectResets(stmt.expression, scopedShadows));
        return (
          fallthrough: next,
          returns: const <Set<String>>[],
          breaks: const <({String? label, Set<String> resets})>[],
          continues: const <({String? label, Set<String> resets})>[],
          alwaysExits: false,
        );
      }
      if (stmt is VariableDeclarationStatement) {
        final Set<String> next = Set<String>.of(entry)
          ..addAll(collectNodeDirectResets(stmt.variables, scopedShadows));
        return (
          fallthrough: next,
          returns: const <Set<String>>[],
          breaks: const <({String? label, Set<String> resets})>[],
          continues: const <({String? label, Set<String> resets})>[],
          alwaysExits: false,
        );
      }
      if (stmt is BreakStatement) {
        return (
          fallthrough: Set<String>.of(entry),
          returns: const <Set<String>>[],
          breaks: <({String? label, Set<String> resets})>[
            (label: stmt.label?.name.lexeme, resets: Set<String>.of(entry)),
          ],
          continues: const <({String? label, Set<String> resets})>[],
          alwaysExits: true,
        );
      }
      if (stmt is ContinueStatement) {
        return (
          fallthrough: Set<String>.of(entry),
          returns: const <Set<String>>[],
          breaks: const <({String? label, Set<String> resets})>[],
          continues: <({String? label, Set<String> resets})>[
            (label: stmt.label?.name.lexeme, resets: Set<String>.of(entry)),
          ],
          alwaysExits: true,
        );
      }
      if (stmt is IfStatement) {
        final Set<String> base = Set<String>.of(entry)
          ..addAll(collectNodeDirectResets(stmt.expression, scopedShadows));
        final Set<String> thenShadows = Set<String>.of(scopedShadows);
        final Map<String, _TryExprKind> thenSafe = Map<String, _TryExprKind>.of(
          scopedSafe,
        );
        final Map<String, _TryExprKind?> thenDecl =
            Map<String, _TryExprKind?>.of(scopedDecl);
        final Map<String, _FieldVarSpec> thenSpecs =
            Map<String, _FieldVarSpec>.of(scopedSpecs);
        final Map<String, String?> thenTypeSources = Map<String, String?>.of(
          scopedTypeSources,
        );
        if (stmt.caseClause != null) {
          final _PatternVarFinder pFinder = _PatternVarFinder();
          stmt.caseClause!.guardedPattern.pattern.accept(pFinder);
          for (final String n in pFinder.names) {
            thenShadows.add(n);
            thenSafe[n] = _TryExprKind.anyValue;
            thenDecl[n] = null;
            thenSpecs.remove(n);
            thenTypeSources.remove(n);
          }
        }
        final _PathResetResult thenRes = analyzeSingle(
          stmt.thenStatement,
          base,
          scopedShadows: thenShadows,
          scopedSafe: thenSafe,
          scopedDecl: thenDecl,
          scopedSpecs: thenSpecs,
          scopedTypeSources: thenTypeSources,
        );
        final List<Set<String>> mergedReturns = <Set<String>>[
          ...thenRes.returns,
        ];
        final List<({String? label, Set<String> resets})> mergedBreaks =
            <({String? label, Set<String> resets})>[...thenRes.breaks];
        final List<({String? label, Set<String> resets})> mergedContinues =
            <({String? label, Set<String> resets})>[...thenRes.continues];
        if (stmt.elseStatement == null) {
          return (
            fallthrough: base,
            returns: mergedReturns,
            breaks: mergedBreaks,
            continues: mergedContinues,
            alwaysExits: false,
          );
        }
        final _PathResetResult elseRes = analyzeSingle(
          stmt.elseStatement!,
          base,
          scopedShadows: scopedShadows,
          scopedSafe: scopedSafe,
          scopedDecl: scopedDecl,
          scopedSpecs: scopedSpecs,
          scopedTypeSources: scopedTypeSources,
        );
        mergedReturns.addAll(elseRes.returns);
        mergedBreaks.addAll(elseRes.breaks);
        mergedContinues.addAll(elseRes.continues);
        if (thenRes.alwaysExits && elseRes.alwaysExits) {
          return (
            fallthrough: base,
            returns: mergedReturns,
            breaks: mergedBreaks,
            continues: mergedContinues,
            alwaysExits: true,
          );
        }
        if (thenRes.alwaysExits) {
          return (
            fallthrough: elseRes.fallthrough,
            returns: mergedReturns,
            breaks: mergedBreaks,
            continues: mergedContinues,
            alwaysExits: false,
          );
        }
        if (elseRes.alwaysExits) {
          return (
            fallthrough: thenRes.fallthrough,
            returns: mergedReturns,
            breaks: mergedBreaks,
            continues: mergedContinues,
            alwaysExits: false,
          );
        }
        return (
          fallthrough: thenRes.fallthrough.intersection(elseRes.fallthrough),
          returns: mergedReturns,
          breaks: mergedBreaks,
          continues: mergedContinues,
          alwaysExits: false,
        );
      }
      if (stmt is TryStatement) {
        final ({Set<String> resets, bool mayThrow}) trySafety =
            _scanTryPrefixSafety(
              stmt.body.statements,
              entry,
              declaredFields: declaredFields,
              fieldSpecs: fieldSpecs,
              setterNames: setterNames,
              initialShadows: scopedShadows,
              initialSafeLocals: scopedSafe,
              initialDeclaredKinds: scopedDecl,
              initialLocalSpecs: scopedSpecs,
              initialTypeSources: scopedTypeSources,
            );
        final _PathResetResult tryRes = analyzeStatements(
          stmt.body.statements,
          entry,
          shadowed: scopedShadows,
          safeLocals: scopedSafe,
          declKinds: scopedDecl,
          localSpecs: scopedSpecs,
          typeSources: scopedTypeSources,
        );
        final List<Set<String>> preReturns = <Set<String>>[...tryRes.returns];
        final List<({String? label, Set<String> resets})> preBreaks =
            <({String? label, Set<String> resets})>[...tryRes.breaks];
        final List<({String? label, Set<String> resets})> preContinues =
            <({String? label, Set<String> resets})>[...tryRes.continues];
        Set<String>? preFt = tryRes.alwaysExits
            ? null
            : Set<String>.of(tryRes.fallthrough);
        for (final CatchClause clause in stmt.catchClauses) {
          final Set<String> catchShadows = Set<String>.of(scopedShadows);
          final Map<String, _TryExprKind> catchSafe =
              Map<String, _TryExprKind>.of(scopedSafe);
          final Map<String, _TryExprKind?> catchDecl =
              Map<String, _TryExprKind?>.of(scopedDecl);
          final Map<String, _FieldVarSpec> catchSpecs =
              Map<String, _FieldVarSpec>.of(scopedSpecs);
          final Map<String, String?> catchTypeSources = Map<String, String?>.of(
            scopedTypeSources,
          );
          final String? excName = clause.exceptionParameter?.name.lexeme;
          if (excName != null) {
            final TypeAnnotation? excType = clause.exceptionType;
            catchShadows.add(excName);
            catchSafe[excName] = excType != null
                ? _tryValueKindFromType(excType, typeParamBounds)
                : _TryExprKind.nonNullObject;
            catchDecl[excName] = _tryKindFromType(excType);
            catchTypeSources[excName] = excType?.toSource() ?? 'Object';
            catchSpecs[excName] = (
              type: excType,
              hasInitializer: false,
              initKind: null,
              typeSource: catchTypeSources[excName],
            );
          }
          final String? stName = clause.stackTraceParameter?.name.lexeme;
          if (stName != null) {
            catchShadows.add(stName);
            catchSafe[stName] = _TryExprKind.nonNullObject;
            catchDecl[stName] = null;
            catchTypeSources[stName] = 'StackTrace';
            catchSpecs.remove(stName);
          }
          final _PathResetResult catchRes = analyzeStatements(
            clause.body.statements,
            trySafety.resets,
            shadowed: catchShadows,
            safeLocals: catchSafe,
            declKinds: catchDecl,
            localSpecs: catchSpecs,
            typeSources: catchTypeSources,
          );
          preReturns.addAll(catchRes.returns);
          preBreaks.addAll(catchRes.breaks);
          preContinues.addAll(catchRes.continues);
          if (!catchRes.alwaysExits) {
            preFt = preFt == null
                ? Set<String>.of(catchRes.fallthrough)
                : preFt.intersection(catchRes.fallthrough);
          }
        }
        if (stmt.finallyBlock == null) {
          return (
            fallthrough: preFt ?? Set<String>.of(entry),
            returns: preReturns,
            breaks: preBreaks,
            continues: preContinues,
            alwaysExits: preFt == null,
          );
        }

        final _PathResetResult finRes = analyzeStatements(
          stmt.finallyBlock!.statements,
          const <String>{},
          shadowed: scopedShadows,
          safeLocals: scopedSafe,
          declKinds: scopedDecl,
          localSpecs: scopedSpecs,
          typeSources: scopedTypeSources,
        );
        final List<Set<String>> outReturns = <Set<String>>[];
        final Set<String> seenReturnKeys = <String>{};
        void addReturn(Set<String> s) {
          final List<String> sorted = s.toList()..sort();
          if (seenReturnKeys.add(sorted.join('\x00'))) {
            outReturns.add(s);
          }
        }

        final List<({String? label, Set<String> resets})> outBreaks =
            <({String? label, Set<String> resets})>[];
        final Set<String> seenBreakKeys = <String>{};
        void addBreak(({String? label, Set<String> resets}) item) {
          final List<String> sorted = item.resets.toList()..sort();
          if (seenBreakKeys.add(
            '${item.label ?? ''}\x01${sorted.join('\x00')}',
          )) {
            outBreaks.add(item);
          }
        }

        final List<({String? label, Set<String> resets})> outContinues =
            <({String? label, Set<String> resets})>[];
        final Set<String> seenContinueKeys = <String>{};
        void addContinue(({String? label, Set<String> resets}) item) {
          final List<String> sorted = item.resets.toList()..sort();
          if (seenContinueKeys.add(
            '${item.label ?? ''}\x01${sorted.join('\x00')}',
          )) {
            outContinues.add(item);
          }
        }

        final List<Set<String>> baseSets = <Set<String>>[];
        final Set<String> seenBaseKeys = <String>{};
        void addBase(Set<String> s) {
          final List<String> sorted = s.toList()..sort();
          if (seenBaseKeys.add(sorted.join('\x00'))) {
            baseSets.add(s);
          }
        }

        if (preFt != null) {
          addBase(preFt);
        }
        for (final Set<String> r in preReturns) {
          addBase(r);
        }
        for (final b in preBreaks) {
          addBase(b.resets);
        }
        for (final c in preContinues) {
          addBase(c.resets);
        }
        if (trySafety.mayThrow || baseSets.isEmpty) {
          addBase(trySafety.resets);
        }

        if (!finRes.alwaysExits) {
          for (final Set<String> r in preReturns) {
            addReturn(<String>{...r, ...finRes.fallthrough});
          }
          for (final b in preBreaks) {
            addBreak((
              label: b.label,
              resets: <String>{...b.resets, ...finRes.fallthrough},
            ));
          }
          for (final c in preContinues) {
            addContinue((
              label: c.label,
              resets: <String>{...c.resets, ...finRes.fallthrough},
            ));
          }
        }

        for (final Set<String> bSet in baseSets) {
          for (final Set<String> fr in finRes.returns) {
            addReturn(<String>{...bSet, ...fr});
          }
          for (final fb in finRes.breaks) {
            addBreak((
              label: fb.label,
              resets: <String>{...bSet, ...fb.resets},
            ));
          }
          for (final fc in finRes.continues) {
            addContinue((
              label: fc.label,
              resets: <String>{...bSet, ...fc.resets},
            ));
          }
        }

        final bool normalPossible = preFt != null && !finRes.alwaysExits;
        return (
          fallthrough: normalPossible
              ? <String>{...preFt, ...finRes.fallthrough}
              : Set<String>.of(entry),
          returns: outReturns,
          breaks: outBreaks,
          continues: outContinues,
          alwaysExits: !normalPossible,
        );
      }
      if (stmt is DoStatement) {
        final _PathResetResult loopRes = analyzeSingle(
          stmt.body,
          entry,
          scopedShadows: scopedShadows,
          scopedSafe: scopedSafe,
          scopedDecl: scopedDecl,
          scopedSpecs: scopedSpecs,
          scopedTypeSources: scopedTypeSources,
        );
        final Set<String> condResets = collectNodeDirectResets(
          stmt.condition,
          scopedShadows,
        );
        final List<({String? label, Set<String> resets})> outerBreaks =
            <({String? label, Set<String> resets})>[];
        final List<({String? label, Set<String> resets})> outerContinues =
            <({String? label, Set<String> resets})>[];
        final List<Set<String>> exitSets = <Set<String>>[];
        if (!loopRes.alwaysExits) {
          exitSets.add(<String>{...loopRes.fallthrough, ...condResets});
        }
        for (final b in loopRes.breaks) {
          if (b.label == null) {
            exitSets.add(b.resets);
          } else {
            outerBreaks.add(b);
          }
        }
        for (final c in loopRes.continues) {
          if (c.label == null) {
            exitSets.add(<String>{...c.resets, ...condResets});
          } else {
            outerContinues.add(c);
          }
        }
        return (
          fallthrough: exitSets.isEmpty
              ? Set<String>.of(entry)
              : _intersectResetSets(exitSets),
          returns: loopRes.returns,
          breaks: outerBreaks,
          continues: outerContinues,
          alwaysExits: exitSets.isEmpty,
        );
      }
      if (stmt is WhileStatement) {
        final Set<String> afterCond = <String>{
          ...entry,
          ...collectNodeDirectResets(stmt.condition, scopedShadows),
        };
        final _PathResetResult loopRes = analyzeSingle(
          stmt.body,
          afterCond,
          scopedShadows: scopedShadows,
          scopedSafe: scopedSafe,
          scopedDecl: scopedDecl,
          scopedSpecs: scopedSpecs,
          scopedTypeSources: scopedTypeSources,
        );
        final List<({String? label, Set<String> resets})> outerBreaks =
            <({String? label, Set<String> resets})>[
              for (final b in loopRes.breaks)
                if (b.label != null) b,
            ];
        final List<({String? label, Set<String> resets})> outerContinues =
            <({String? label, Set<String> resets})>[
              for (final c in loopRes.continues)
                if (c.label != null) c,
            ];
        return (
          fallthrough: afterCond,
          returns: loopRes.returns,
          breaks: outerBreaks,
          continues: outerContinues,
          alwaysExits: false,
        );
      }
      if (stmt is ForStatement) {
        final Set<String> afterHead = Set<String>.of(entry);
        final Set<String> loopShadows = Set<String>.of(scopedShadows);
        final Map<String, _TryExprKind> loopSafe = Map<String, _TryExprKind>.of(
          scopedSafe,
        );
        final Map<String, _TryExprKind?> loopDecl =
            Map<String, _TryExprKind?>.of(scopedDecl);
        final Map<String, _FieldVarSpec> loopSpecs =
            Map<String, _FieldVarSpec>.of(scopedSpecs);
        final Map<String, String?> loopTypeSources = Map<String, String?>.of(
          scopedTypeSources,
        );
        final ForLoopParts parts = stmt.forLoopParts;
        if (parts is ForParts) {
          if (parts is ForPartsWithDeclarations) {
            final TypeAnnotation? declType = parts.variables.type;
            final _TryExprKind? declKind = _tryKindFromType(declType);
            final String? declTypeSource = declType?.toSource();
            for (final VariableDeclaration v in parts.variables.variables) {
              if (v.initializer != null) {
                afterHead.addAll(
                  collectNodeDirectResets(v.initializer!, loopShadows),
                );
              }
              final String n = v.name.lexeme;
              loopShadows.add(n);
              loopDecl[n] = declKind;
              loopSafe.remove(n);
              loopSpecs[n] = (
                type: declType,
                hasInitializer: v.initializer != null,
                initKind: null,
                typeSource: declTypeSource,
              );
              loopTypeSources[n] = declTypeSource;
            }
          } else if (parts is ForPartsWithExpression &&
              parts.initialization != null) {
            afterHead.addAll(
              collectNodeDirectResets(parts.initialization!, loopShadows),
            );
          } else if (parts is ForPartsWithPattern) {
            afterHead.addAll(
              collectNodeDirectResets(parts.variables.expression, loopShadows),
            );
            final _PatternVarFinder pf = _PatternVarFinder();
            parts.variables.pattern.accept(pf);
            for (final String n in pf.names) {
              loopShadows.add(n);
              loopSafe.remove(n);
              loopDecl[n] = null;
              loopSpecs.remove(n);
              loopTypeSources.remove(n);
            }
          }
          if (parts.condition != null) {
            afterHead.addAll(
              collectNodeDirectResets(parts.condition!, loopShadows),
            );
          }
        } else if (parts is ForEachParts) {
          afterHead.addAll(
            collectNodeDirectResets(parts.iterable, loopShadows),
          );
          if (parts is ForEachPartsWithDeclaration) {
            final String n = parts.loopVariable.name.lexeme;
            loopShadows.add(n);
            loopSafe.remove(n);
            loopDecl[n] = null;
            loopSpecs.remove(n);
            loopTypeSources.remove(n);
          } else if (parts is ForEachPartsWithPattern) {
            final _PatternVarFinder pf = _PatternVarFinder();
            parts.pattern.accept(pf);
            for (final String n in pf.names) {
              loopShadows.add(n);
              loopSafe.remove(n);
              loopDecl[n] = null;
              loopSpecs.remove(n);
              loopTypeSources.remove(n);
            }
          }
        }
        final _PathResetResult loopRes = analyzeSingle(
          stmt.body,
          afterHead,
          scopedShadows: loopShadows,
          scopedSafe: loopSafe,
          scopedDecl: loopDecl,
          scopedSpecs: loopSpecs,
          scopedTypeSources: loopTypeSources,
        );
        final List<({String? label, Set<String> resets})> outerBreaks =
            <({String? label, Set<String> resets})>[
              for (final b in loopRes.breaks)
                if (b.label != null) b,
            ];
        final List<({String? label, Set<String> resets})> outerContinues =
            <({String? label, Set<String> resets})>[
              for (final c in loopRes.continues)
                if (c.label != null) c,
            ];
        return (
          fallthrough: afterHead,
          returns: loopRes.returns,
          breaks: outerBreaks,
          continues: outerContinues,
          alwaysExits: false,
        );
      }
      if (stmt is SwitchStatement) {
        final Set<String> afterExpr = <String>{
          ...entry,
          ...collectNodeDirectResets(stmt.expression, scopedShadows),
        };
        final List<Set<String>> allReturns = <Set<String>>[];
        final List<Set<String>> exitSets = <Set<String>>[];
        final List<({String? label, Set<String> resets})> outerBreaks =
            <({String? label, Set<String> resets})>[];
        final List<({String? label, Set<String> resets})> allContinues =
            <({String? label, Set<String> resets})>[];
        bool hasUnconditionalDefault = false;
        bool groupHasUnconditionalDefault = false;
        final List<Set<String>> pendingPatternVarSets = <Set<String>>[];
        bool hasLegacyInGroup = false;

        for (final SwitchMember m in stmt.members) {
          if (m is SwitchDefault) {
            groupHasUnconditionalDefault = true;
          } else if (m is SwitchCase) {
            hasLegacyInGroup = true;
          } else if (m is SwitchPatternCase) {
            final _PatternVarFinder pf = _PatternVarFinder();
            m.guardedPattern.pattern.accept(pf);
            pendingPatternVarSets.add(pf.names.toSet());
            final DartPattern pattern = m.guardedPattern.pattern;
            if (pattern is WildcardPattern &&
                pattern.type == null &&
                m.guardedPattern.whenClause == null) {
              groupHasUnconditionalDefault = true;
            }
          }
          if (m.statements.isEmpty) {
            continue;
          }
          if (groupHasUnconditionalDefault) {
            hasUnconditionalDefault = true;
          }
          final Set<String> armShadows = Set<String>.of(scopedShadows);
          final Map<String, _TryExprKind> armSafe =
              Map<String, _TryExprKind>.of(scopedSafe);
          final Map<String, _TryExprKind?> armDecl =
              Map<String, _TryExprKind?>.of(scopedDecl);
          final Map<String, _FieldVarSpec> armSpecs =
              Map<String, _FieldVarSpec>.of(scopedSpecs);
          final Map<String, String?> armTypeSources = Map<String, String?>.of(
            scopedTypeSources,
          );
          if (!groupHasUnconditionalDefault &&
              !hasLegacyInGroup &&
              pendingPatternVarSets.isNotEmpty) {
            Set<String> common = Set<String>.of(pendingPatternVarSets.first);
            for (int i = 1; i < pendingPatternVarSets.length; i++) {
              common = common.intersection(pendingPatternVarSets[i]);
            }
            for (final String n in common) {
              armShadows.add(n);
              armSafe[n] = _TryExprKind.anyValue;
              armDecl[n] = null;
              armSpecs.remove(n);
              armTypeSources.remove(n);
            }
          }
          groupHasUnconditionalDefault = false;
          pendingPatternVarSets.clear();
          hasLegacyInGroup = false;

          final _PathResetResult armRes = analyzeStatements(
            m.statements,
            afterExpr,
            shadowed: armShadows,
            safeLocals: armSafe,
            declKinds: armDecl,
            localSpecs: armSpecs,
            typeSources: armTypeSources,
          );
          allReturns.addAll(armRes.returns);
          allContinues.addAll(armRes.continues);
          if (!armRes.alwaysExits) {
            exitSets.add(armRes.fallthrough);
          }
          for (final b in armRes.breaks) {
            if (b.label == null) {
              exitSets.add(b.resets);
            } else {
              outerBreaks.add(b);
            }
          }
        }

        if (!hasUnconditionalDefault) {
          exitSets.add(afterExpr);
        }
        return (
          fallthrough: exitSets.isEmpty
              ? Set<String>.of(afterExpr)
              : _intersectResetSets(exitSets),
          returns: allReturns,
          breaks: outerBreaks,
          continues: allContinues,
          alwaysExits: hasUnconditionalDefault && exitSets.isEmpty,
        );
      }
      if (stmt is LabeledStatement) {
        final String label = stmt.labels.first.name.lexeme;
        final _PathResetResult innerRes = analyzeSingle(
          stmt.statement,
          entry,
          scopedShadows: scopedShadows,
          scopedSafe: scopedSafe,
          scopedDecl: scopedDecl,
          scopedSpecs: scopedSpecs,
          scopedTypeSources: scopedTypeSources,
        );
        final List<Set<String>> exitSets = <Set<String>>[
          if (!innerRes.alwaysExits) innerRes.fallthrough,
        ];
        final List<({String? label, Set<String> resets})> remainingBreaks =
            <({String? label, Set<String> resets})>[];
        for (final b in innerRes.breaks) {
          if (b.label == label) {
            exitSets.add(b.resets);
          } else {
            remainingBreaks.add(b);
          }
        }
        final List<({String? label, Set<String> resets})> remainingContinues =
            <({String? label, Set<String> resets})>[];
        final Statement innerStmt = stmt.statement;
        final Set<String>? doCondResets = innerStmt is DoStatement
            ? collectNodeDirectResets(innerStmt.condition, scopedShadows)
            : null;
        for (final c in innerRes.continues) {
          if (c.label == label &&
              (innerStmt is DoStatement ||
                  innerStmt is WhileStatement ||
                  innerStmt is ForStatement)) {
            if (doCondResets != null) {
              exitSets.add(<String>{...c.resets, ...doCondResets});
            }
          } else {
            remainingContinues.add(c);
          }
        }
        return (
          fallthrough: exitSets.isEmpty
              ? Set<String>.of(entry)
              : _intersectResetSets(exitSets),
          returns: innerRes.returns,
          breaks: remainingBreaks,
          continues: remainingContinues,
          alwaysExits: exitSets.isEmpty,
        );
      }
      return (
        fallthrough: entry,
        returns: const <Set<String>>[],
        breaks: const <({String? label, Set<String> resets})>[],
        continues: const <({String? label, Set<String> resets})>[],
        alwaysExits: false,
      );
    }

    for (final Statement stmt in stmts) {
      if (stmt is VariableDeclarationStatement) {
        final TypeAnnotation? declType = stmt.variables.type;
        final _TryExprKind? declKind = _tryKindFromType(declType);
        final String? declTypeSource = declType?.toSource();
        final Set<String> next = Set<String>.of(cur);
        for (final VariableDeclaration v in stmt.variables.variables) {
          if (v.initializer != null && !stmt.variables.isLate) {
            next.addAll(collectNodeDirectResets(v.initializer!, blockShadows));
            for (final String mutated in _collectMutatedIdentifierNames(
              v.initializer!,
            )) {
              if (blockShadows.contains(mutated) &&
                  blockDecl[mutated] == null) {
                blockSafe.remove(mutated);
                blockTypeSources.remove(mutated);
              }
            }
          }
          final String n = v.name.lexeme;
          blockShadows.add(n);
          blockDecl[n] = declKind;
          blockTypeSources[n] =
              (declTypeSource != null && declTypeSource != 'dynamic')
              ? declTypeSource
              : null;
          if (stmt.variables.isLate) {
            blockSpecs[n] = (
              type: declType,
              hasInitializer: v.initializer != null,
              initKind: null,
              typeSource: declTypeSource,
            );
            blockSafe.remove(n);
          } else {
            final _TryExprKind? initKind = v.initializer == null
                ? (declKind ?? _TryExprKind.nullType)
                : _tryExprKind(v.initializer, blockSafe);
            final String? rhsTypeSource = v.initializer == null
                ? null
                : _exprStaticTypeSource(v.initializer, blockTypeSources);
            final bool initAssignable =
                v.initializer == null ||
                declType == null ||
                _isAssignableWithoutImplicitDowncast(
                  rhsKind: initKind,
                  rhsExpr: v.initializer,
                  rhsTypeSource: rhsTypeSource,
                  targetType: declType,
                  targetHasInitializer: v.initializer != null,
                  targetInitKind: initKind,
                );
            if (declType == null &&
                initKind != null &&
                rhsTypeSource != null &&
                rhsTypeSource != 'dynamic') {
              blockTypeSources[n] = rhsTypeSource;
            }
            blockSpecs[n] = (
              type: declType,
              hasInitializer: v.initializer != null,
              initKind: initKind,
              typeSource: declTypeSource,
            );
            if (initKind == null || !initAssignable) {
              blockSafe.remove(n);
            } else {
              blockSafe[n] = declKind ?? initKind;
            }
          }
        }
        cur = next;
        continue;
      }
      bool handledDirectLocalAssign = false;
      String? directLocalTarget;
      if (stmt is ExpressionStatement) {
        final Expression e = stmt.expression.unParenthesized;
        if (e is AssignmentExpression && e.leftHandSide is SimpleIdentifier) {
          final String targetName = (e.leftHandSide as SimpleIdentifier).name;
          if (blockShadows.contains(targetName) &&
              e.operator.type == TokenType.EQ &&
              !_collectMutatedIdentifierNames(
                e.rightHandSide,
              ).contains(targetName)) {
            handledDirectLocalAssign = true;
            directLocalTarget = targetName;
            final _TryExprKind? rhsKind = _tryExprKind(
              e.rightHandSide,
              blockSafe,
            );
            final String? rhsTypeSource = _exprStaticTypeSource(
              e.rightHandSide,
              blockTypeSources,
            );
            final _FieldVarSpec? localSpec = blockSpecs[targetName];
            if (rhsKind == null ||
                (localSpec != null &&
                    !_isAssignableWithoutImplicitDowncast(
                      rhsKind: rhsKind,
                      rhsExpr: e.rightHandSide,
                      rhsTypeSource: rhsTypeSource,
                      targetType: localSpec.type,
                      targetHasInitializer: localSpec.hasInitializer,
                      targetInitKind: localSpec.initKind,
                    ))) {
              blockSafe.remove(targetName);
              if (blockDecl[targetName] == null) {
                blockTypeSources.remove(targetName);
              }
            } else {
              blockSafe[targetName] = blockDecl[targetName] ?? rhsKind;
              if (blockDecl[targetName] == null) {
                blockTypeSources[targetName] = rhsTypeSource;
              }
            }
          }
        }
      }
      final _PathResetResult res = analyzeSingle(
        stmt,
        cur,
        scopedShadows: blockShadows,
        scopedSafe: blockSafe,
        scopedDecl: blockDecl,
        scopedSpecs: blockSpecs,
        scopedTypeSources: blockTypeSources,
      );
      for (final String mutated in _collectMutatedIdentifierNames(stmt)) {
        if (handledDirectLocalAssign && mutated == directLocalTarget) {
          continue;
        }
        if (blockShadows.contains(mutated) && blockDecl[mutated] == null) {
          blockSafe.remove(mutated);
          blockTypeSources.remove(mutated);
        }
      }
      returns.addAll(res.returns);
      breaks.addAll(res.breaks);
      continues.addAll(res.continues);
      cur = res.fallthrough;
      if (res.alwaysExits) {
        alwaysExits = true;
        break;
      }
    }
    return (
      fallthrough: cur,
      returns: returns,
      breaks: breaks,
      continues: continues,
      alwaysExits: alwaysExits,
    );
  }

  if (body is BlockFunctionBody) {
    final _PathResetResult res = analyzeStatements(
      body.block.statements,
      const <String>{},
      shadowed: <String>{...initialShadowed, ...paramSeed.shadows},
      safeLocals: paramSeed.safeLocals,
      declKinds: paramSeed.declKinds,
      localSpecs: paramSeed.specs,
      typeSources: paramSeed.typeSources,
    );
    final List<Set<String>> outcomes = <Set<String>>[
      ...res.returns,
      if (!res.alwaysExits) res.fallthrough,
    ];
    if (outcomes.isEmpty) {
      return const <String>{};
    }
    return _intersectResetSets(outcomes);
  }
  if (body is ExpressionFunctionBody) {
    return collectNodeDirectResets(body.expression, <String>{
      ...initialShadowed,
      ...paramSeed.shadows,
    });
  }
  return const <String>{};
}

/// Pre-indexed metadata for one [ClassDeclaration], reused by `safety` and `async-ref`.
class ClassIR {
  ClassIR({
    required this.node,
    required this.name,
    required this.superclass,
    required this.isStateClass,
    required this.isConsumerStateClass,
    required this.isWidgetClass,
    required this.isKeepAliveRiverpod,
    required this.methodsByName,
    required this.mutableFields,
    required this.mutableFieldNames,
  });

  factory ClassIR.fromDeclaration(ClassDeclaration node) {
    final String className = node.classKeyword.next?.lexeme ?? '<unnamed>';
    final String? superclass = node.extendsClause?.superclass.name.lexeme;
    final bool isState =
        superclass != null && _stateSuperclass.hasMatch(superclass);
    final bool isConsumerState =
        superclass != null && _consumerStateSuperclass.hasMatch(superclass);
    final bool isWidget =
        isState ||
        (superclass != null && _widgetSuperclass.hasMatch(superclass));
    final bool isKeepAlive = node.metadata.any(_hasKeepAliveRiverpodAnnotation);

    final Map<String, MethodDeclaration> methods =
        <String, MethodDeclaration>{};
    final List<({VariableDeclaration field, String? typeSrc})> mutableFields =
        <({VariableDeclaration field, String? typeSrc})>[];
    final Set<String> mutableFieldNames = <String>{};

    for (final ClassMember member
        in node.body.childEntities.whereType<ClassMember>()) {
      if (member is MethodDeclaration) {
        if (!member.isGetter && !member.isSetter && !member.isOperator) {
          methods[member.name.lexeme] = member;
        }
      } else if (member is FieldDeclaration &&
          !member.isStatic &&
          !member.fields.isFinal &&
          !member.fields.isConst) {
        final String? typeSrc = member.fields.type?.toSource().replaceAll(
          RegExp(r'\s+'),
          '',
        );
        for (final VariableDeclaration variable in member.fields.variables) {
          mutableFields.add((field: variable, typeSrc: typeSrc));
          mutableFieldNames.add(variable.name.lexeme);
        }
      }
    }

    return ClassIR(
      node: node,
      name: className,
      superclass: superclass,
      isStateClass: isState,
      isConsumerStateClass: isConsumerState,
      isWidgetClass: isWidget,
      isKeepAliveRiverpod: isKeepAlive,
      methodsByName: methods,
      mutableFields: mutableFields,
      mutableFieldNames: mutableFieldNames,
    );
  }

  final ClassDeclaration node;
  final String name;
  final String? superclass;
  final bool isStateClass;
  final bool isConsumerStateClass;
  final bool isWidgetClass;
  final bool isKeepAliveRiverpod;
  final Map<String, MethodDeclaration> methodsByName;
  final List<({VariableDeclaration field, String? typeSrc})> mutableFields;
  final Set<String> mutableFieldNames;

  List<({VariableDeclaration field, String? typeSrc})>?
  _mutatedFinalCollections;

  /// `final` instance fields that hold a collection (a `List`, `Map`, `Set`,
  /// `Queue` or one of their variants) the class changes: `add`, `remove`,
  /// `putIfAbsent`, `[]=`, a cascade of those. The field never points elsewhere
  /// but what it holds does, so `keepalive-reset` checks it as it checks a
  /// mutable field, and `clear()` in `build()` resets it (tyne-chat/tyne#1118).
  List<({VariableDeclaration field, String? typeSrc})>
  get mutatedFinalCollections =>
      _mutatedFinalCollections ??= _findMutatedFinalCollections(node);

  Map<String, ClassFieldUsage>? _fieldUsages;

  Map<String, ClassFieldUsage> get fieldUsages {
    if (_fieldUsages == null) {
      final _ClassFieldUsageCollector collector = _ClassFieldUsageCollector(
        methodsByName,
      )..collect(node);
      _fieldUsages = collector.byField;
    }
    return _fieldUsages!;
  }
}

/// Collection types whose contents a `final` field can change (tyne-chat/tyne#1118).
const Set<String> kMutableCollectionTypes = <String>{
  'List',
  'Map',
  'Set',
  'Queue',
  'ListQueue',
  'DoubleLinkedQueue',
  'LinkedHashMap',
  'LinkedHashSet',
  'HashMap',
  'HashSet',
  'SplayTreeMap',
  'SplayTreeSet',
};

/// Methods that change a collection's contents. `clear` is left out: it is the
/// reset, and a collection that is only ever cleared holds nothing to reset.
const Set<String> _kCollectionMutators = <String>{
  'add',
  'addAll',
  'addEntries',
  'addFirst',
  'addLast',
  'insert',
  'insertAll',
  'remove',
  'removeAt',
  'removeFirst',
  'removeLast',
  'removeRange',
  'removeWhere',
  'retainWhere',
  'putIfAbsent',
  'update',
  'updateAll',
  'fillRange',
  'setAll',
  'setRange',
  'replaceRange',
  'sort',
  'shuffle',
};

/// The collection type a field declares, from its type annotation or, without
/// one, from a non-`const` collection literal or constructor it starts with.
String? _collectionTypeOf(FieldDeclaration member, VariableDeclaration v) {
  final TypeAnnotation? type = member.fields.type;
  final Expression? start = v.initializer?.unParenthesized;
  if ((start is TypedLiteral && start.constKeyword != null) ||
      (start is InstanceCreationExpression && start.isConst)) {
    return null;
  }
  if (type is NamedType) {
    final String name = type.name.lexeme;
    return kMutableCollectionTypes.contains(name) ? name : null;
  }
  if (type != null) {
    return null;
  }
  final Expression? init = v.initializer?.unParenthesized;
  if (init is ListLiteral && init.constKeyword == null) {
    return 'List';
  }
  if (init is SetOrMapLiteral && init.constKeyword == null) {
    return init.isMap ? 'Map' : 'Set';
  }
  if (init is InstanceCreationExpression && !init.isConst) {
    final String name = init.constructorName.type.name.lexeme;
    return kMutableCollectionTypes.contains(name) ? name : null;
  }
  return null;
}

List<({VariableDeclaration field, String? typeSrc})>
_findMutatedFinalCollections(ClassDeclaration node) {
  final Map<String, ({VariableDeclaration field, String? typeSrc})> candidates =
      <String, ({VariableDeclaration field, String? typeSrc})>{};
  for (final ClassMember member
      in node.body.childEntities.whereType<ClassMember>()) {
    if (member is! FieldDeclaration ||
        member.isStatic ||
        !member.fields.isFinal ||
        member.fields.isConst) {
      continue;
    }
    for (final VariableDeclaration v in member.fields.variables) {
      if (_collectionTypeOf(member, v) != null) {
        candidates[v.name.lexeme] = (
          field: v,
          typeSrc: member.fields.type?.toSource().replaceAll(
            RegExp(r'\s+'),
            '',
          ),
        );
      }
    }
  }
  if (candidates.isEmpty) {
    return const <({VariableDeclaration field, String? typeSrc})>[];
  }
  final _CollectionMutationFinder finder = _CollectionMutationFinder(
    candidates.keys.toSet(),
  );
  node.accept(finder);
  return <({VariableDeclaration field, String? typeSrc})>[
    for (final MapEntry<String, ({VariableDeclaration field, String? typeSrc})>
        entry
        in candidates.entries)
      if (finder.mutated.contains(entry.key)) entry.value,
  ];
}

/// Finds which of [names] the class changes the contents of.
class _CollectionMutationFinder extends RecursiveAstVisitor<void> {
  _CollectionMutationFinder(this.names);

  final Set<String> names;
  final Set<String> mutated = <String>{};

  void _markIndexTarget(Expression? expr) {
    final Expression? e = expr?.unParenthesized;
    if (e is IndexExpression) {
      final String? name = DartFileIR.fieldTargetName(e.target);
      if (name != null && names.contains(name)) {
        mutated.add(name);
      }
    }
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (_kCollectionMutators.contains(node.methodName.name)) {
      final Expression? target = node.isCascaded
          ? node.thisOrAncestorOfType<CascadeExpression>()?.target
          : node.target;
      final String? name = DartFileIR.fieldTargetName(target?.unParenthesized);
      if (name != null && names.contains(name)) {
        mutated.add(name);
      }
    }
    super.visitMethodInvocation(node);
  }

  @override
  void visitAssignmentExpression(AssignmentExpression node) {
    final Expression lhs = node.leftHandSide;
    if (lhs is IndexExpression && lhs.isCascaded) {
      final String? name = DartFileIR.fieldTargetName(
        lhs.thisOrAncestorOfType<CascadeExpression>()?.target.unParenthesized,
      );
      if (name != null && names.contains(name)) {
        mutated.add(name);
      }
    } else {
      _markIndexTarget(lhs);
    }
    super.visitAssignmentExpression(node);
  }

  @override
  void visitPostfixExpression(PostfixExpression node) {
    _markIndexTarget(node.operand);
    super.visitPostfixExpression(node);
  }

  @override
  void visitPrefixExpression(PrefixExpression node) {
    final TokenType op = node.operator.type;
    if (op == TokenType.PLUS_PLUS || op == TokenType.MINUS_MINUS) {
      _markIndexTarget(node.operand);
    }
    super.visitPrefixExpression(node);
  }
}

/// Scope descriptor passed to [GuardSemantics] helpers.
class AsyncScopeInfo {
  const AsyncScopeInfo({
    required this.inStateClass,
    required this.stateHasContext,
    required this.inConsumerStateClass,
    required this.widgetRefNames,
    required this.contextNames,
  });

  final bool inStateClass;
  final bool stateHasContext;
  final bool inConsumerStateClass;
  final Set<String> widgetRefNames;
  final Set<String> contextNames;
}

class _SyncControlExitOrAwaitFinder extends RecursiveAstVisitor<void> {
  bool found = false;

  @override
  void visitFunctionExpression(FunctionExpression node) {}

  @override
  void visitAwaitExpression(AwaitExpression node) {
    found = true;
  }

  @override
  void visitReturnStatement(ReturnStatement node) {
    found = true;
  }

  @override
  void visitThrowExpression(ThrowExpression node) {
    found = true;
  }

  @override
  void visitBreakStatement(BreakStatement node) {
    found = true;
  }

  @override
  void visitContinueStatement(ContinueStatement node) {
    found = true;
  }
}

/// Shared guard and lifecycle mount semantics used across `safety` and `async-ref`.
class GuardSemantics {
  GuardSemantics._();

  static bool isCheckingMountedProperty(SimpleIdentifier node) {
    final AstNode? parent = node.parent;
    if (parent is PrefixedIdentifier &&
        identical(parent.prefix, node) &&
        parent.identifier.name == 'mounted') {
      return true;
    }
    if (parent is PrefixedIdentifier &&
        identical(parent.prefix, node) &&
        parent.identifier.name == 'context') {
      final AstNode? grand = parent.parent;
      if (grand is PropertyAccess && grand.propertyName.name == 'mounted') {
        return true;
      }
    }
    if (parent is PropertyAccess &&
        identical(parent.target, node) &&
        parent.propertyName.name == 'mounted') {
      return true;
    }
    if (parent is PropertyAccess &&
        identical(parent.target, node) &&
        parent.propertyName.name == 'context') {
      final AstNode? grand = parent.parent;
      if (grand is PropertyAccess && grand.propertyName.name == 'mounted') {
        return true;
      }
    }
    return false;
  }

  static String? _widgetRefTargetName(Expression target, AsyncScopeInfo scope) {
    if (target is SimpleIdentifier) {
      if (scope.widgetRefNames.contains(target.name) ||
          (scope.inConsumerStateClass && target.name == 'ref') ||
          isResolvedWidgetRefType(target.staticType)) {
        return target.name;
      }
    } else if (target is PrefixedIdentifier && target.prefix.name == 'this') {
      final SimpleIdentifier id = target.identifier;
      if (scope.widgetRefNames.contains(id.name) ||
          (scope.inConsumerStateClass && id.name == 'ref') ||
          isResolvedWidgetRefType(id.staticType)) {
        return id.name;
      }
    } else if (target is PropertyAccess && target.target is ThisExpression) {
      final SimpleIdentifier id = target.propertyName;
      if (scope.widgetRefNames.contains(id.name) ||
          (scope.inConsumerStateClass && id.name == 'ref') ||
          isResolvedWidgetRefType(id.staticType)) {
        return id.name;
      }
    }
    return null;
  }

  static Set<String> positivelyGuardedTargets(
    Expression condition,
    AsyncScopeInfo scope,
  ) {
    final Expression unwrapped = condition.unParenthesized;
    if (unwrapped is SimpleIdentifier && unwrapped.name == 'mounted') {
      return scope.inStateClass
          ? const <String>{'__state_mounted__'}
          : const <String>{};
    }
    if (unwrapped is PrefixedIdentifier &&
        unwrapped.identifier.name == 'mounted') {
      final String target = unwrapped.prefix.name;
      if (target == 'this' && scope.inStateClass) {
        return const <String>{'__state_mounted__'};
      }
      if (scope.contextNames.contains(target) ||
          (scope.stateHasContext && target == 'context')) {
        return <String>{target};
      }
    }
    if (unwrapped is PropertyAccess &&
        unwrapped.propertyName.name == 'mounted') {
      final Expression? target = unwrapped.target?.unParenthesized;
      if (target is ThisExpression && scope.inStateClass) {
        return const <String>{'__state_mounted__'};
      }
      if (target is PrefixedIdentifier && target.identifier.name == 'context') {
        final String? refName = _widgetRefTargetName(target.prefix, scope);
        if (refName != null) {
          return <String>{refName};
        }
      }
      if (target is PropertyAccess && target.propertyName.name == 'context') {
        final Expression? inner = target.target?.unParenthesized;
        if (inner != null) {
          final String? refName = _widgetRefTargetName(inner, scope);
          if (refName != null) {
            return <String>{refName};
          }
        }
      }
      if (target is SimpleIdentifier &&
          (scope.contextNames.contains(target.name) ||
              (scope.stateHasContext && target.name == 'context'))) {
        return <String>{target.name};
      }
    }
    if (unwrapped is BinaryExpression &&
        (unwrapped.operator.lexeme == '==' ||
            unwrapped.operator.lexeme == '!=')) {
      final Expression left = unwrapped.leftOperand.unParenthesized;
      final Expression right = unwrapped.rightOperand.unParenthesized;
      if (right is BooleanLiteral) {
        final bool wantTrue = unwrapped.operator.lexeme == '=='
            ? right.value
            : !right.value;
        return wantTrue
            ? positivelyGuardedTargets(left, scope)
            : const <String>{};
      }
      if (left is BooleanLiteral) {
        final bool wantTrue = unwrapped.operator.lexeme == '=='
            ? left.value
            : !left.value;
        return wantTrue
            ? positivelyGuardedTargets(right, scope)
            : const <String>{};
      }
    }
    if (unwrapped is BinaryExpression && unwrapped.operator.lexeme == '&&') {
      return <String>{
        ...positivelyGuardedTargets(unwrapped.leftOperand, scope),
        ...positivelyGuardedTargets(unwrapped.rightOperand, scope),
      };
    }
    return const <String>{};
  }

  static String? _nonNullCheckedIdentifier(Expression expr) {
    final Expression unwrapped = expr.unParenthesized;
    if (unwrapped is BinaryExpression && unwrapped.operator.lexeme == '!=') {
      final Expression left = unwrapped.leftOperand.unParenthesized;
      final Expression right = unwrapped.rightOperand.unParenthesized;
      if (right is NullLiteral && left is SimpleIdentifier) {
        return left.name;
      }
      if (left is NullLiteral && right is SimpleIdentifier) {
        return right.name;
      }
    }
    return null;
  }

  static Set<String> negatedExitGuardedTargets(
    Expression condition,
    AsyncScopeInfo scope,
  ) {
    final Expression unwrapped = condition.unParenthesized;
    if (unwrapped is PrefixExpression && unwrapped.operator.lexeme == '!') {
      return positivelyGuardedTargets(unwrapped.operand, scope);
    }
    if (unwrapped is BinaryExpression &&
        (unwrapped.operator.lexeme == '==' ||
            unwrapped.operator.lexeme == '!=')) {
      final Expression left = unwrapped.leftOperand.unParenthesized;
      final Expression right = unwrapped.rightOperand.unParenthesized;
      if (right is BooleanLiteral) {
        final bool wantFalse = unwrapped.operator.lexeme == '=='
            ? !right.value
            : right.value;
        return wantFalse
            ? positivelyGuardedTargets(left, scope)
            : const <String>{};
      }
      if (left is BooleanLiteral) {
        final bool wantFalse = unwrapped.operator.lexeme == '=='
            ? !left.value
            : left.value;
        return wantFalse
            ? positivelyGuardedTargets(right, scope)
            : const <String>{};
      }
    }
    if (unwrapped is BinaryExpression && unwrapped.operator.lexeme == '||') {
      return <String>{
        ...negatedExitGuardedTargets(unwrapped.leftOperand, scope),
        ...negatedExitGuardedTargets(unwrapped.rightOperand, scope),
      };
    }
    if (unwrapped is BinaryExpression && unwrapped.operator.lexeme == '&&') {
      final Set<String> result = <String>{};
      final String? leftNonNull = _nonNullCheckedIdentifier(
        unwrapped.leftOperand,
      );
      if (leftNonNull != null &&
          negatedExitGuardedTargets(
            unwrapped.rightOperand,
            scope,
          ).contains(leftNonNull)) {
        result.add(leftNonNull);
      }
      final String? rightNonNull = _nonNullCheckedIdentifier(
        unwrapped.rightOperand,
      );
      if (rightNonNull != null &&
          negatedExitGuardedTargets(
            unwrapped.leftOperand,
            scope,
          ).contains(rightNonNull)) {
        result.add(rightNonNull);
      }
      return result;
    }
    if (unwrapped is ConditionalExpression) {
      final Set<String> a = negatedExitGuardedTargets(
        unwrapped.thenExpression,
        scope,
      );
      final Set<String> b = negatedExitGuardedTargets(
        unwrapped.elseExpression,
        scope,
      );
      if (a.isNotEmpty || b.isNotEmpty) {
        return <String>{...a, ...b};
      }
    }
    return const <String>{};
  }
}

class _ScopeVariableCollector extends RecursiveAstVisitor<void> {
  final Set<String> mutatedOrShadowed = <String>{};
  final Map<String, VariableDeclaration> localInits =
      <String, VariableDeclaration>{};
  final Map<String, List<SimpleIdentifier>> readsByVar =
      <String, List<SimpleIdentifier>>{};

  @override
  void visitVariableDeclaration(VariableDeclaration node) {
    final String name = node.name.lexeme;
    if (localInits.containsKey(name)) {
      mutatedOrShadowed.add(name);
    } else if (node.initializer != null) {
      localInits[name] = node;
    }
    super.visitVariableDeclaration(node);
  }

  @override
  void visitRegularFormalParameter(RegularFormalParameter node) {
    final String? name = node.name?.lexeme;
    if (name != null) {
      mutatedOrShadowed.add(name);
    }
    super.visitRegularFormalParameter(node);
  }

  @override
  void visitSuperFormalParameter(SuperFormalParameter node) {
    mutatedOrShadowed.add(node.name.lexeme);
    super.visitSuperFormalParameter(node);
  }

  @override
  void visitFieldFormalParameter(FieldFormalParameter node) {
    mutatedOrShadowed.add(node.name.lexeme);
    super.visitFieldFormalParameter(node);
  }

  @override
  void visitAssignmentExpression(AssignmentExpression node) {
    if (node.leftHandSide is SimpleIdentifier) {
      mutatedOrShadowed.add((node.leftHandSide as SimpleIdentifier).name);
    }
    super.visitAssignmentExpression(node);
  }

  @override
  void visitPrefixExpression(PrefixExpression node) {
    if ((node.operator.lexeme == '++' || node.operator.lexeme == '--') &&
        node.operand is SimpleIdentifier) {
      mutatedOrShadowed.add((node.operand as SimpleIdentifier).name);
    }
    super.visitPrefixExpression(node);
  }

  @override
  void visitPostfixExpression(PostfixExpression node) {
    if ((node.operator.lexeme == '++' || node.operator.lexeme == '--') &&
        node.operand is SimpleIdentifier) {
      mutatedOrShadowed.add((node.operand as SimpleIdentifier).name);
    }
    super.visitPostfixExpression(node);
  }

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    if (DartFileIR.isValueRead(node)) {
      readsByVar.putIfAbsent(node.name, () => <SimpleIdentifier>[]).add(node);
    }
    super.visitSimpleIdentifier(node);
  }
}

bool _isInsideNotShownSink(AstNode start) {
  for (AstNode? node = start.parent; node != null; node = node.parent) {
    if (node is MethodInvocation || node is InstanceCreationExpression) {
      final String callee = DartFileIR.calleeName(node);
      if (kNotShownSinkCall.hasMatch(callee)) {
        return true;
      }
      if (kNotShownSinkTarget.hasMatch(DartFileIR.targetRootName(node))) {
        return true;
      }
      if (kUiSinkCall.hasMatch(callee) || kTextSinkWidget.hasMatch(callee)) {
        return false;
      }
    }
  }
  return false;
}

bool _expressionCarriesReadSafely(
  SimpleIdentifier read,
  Expression initializer,
) {
  if (identical(read, initializer)) {
    return true;
  }
  AstNode child = read;
  for (AstNode? cur = read.parent; cur != null; cur = cur.parent) {
    final bool allowedWrapper =
        cur is StringInterpolation ||
        cur is InterpolationExpression ||
        cur is AdjacentStrings ||
        cur is ParenthesizedExpression ||
        cur is AsExpression ||
        (cur is PostfixExpression && cur.operator.lexeme == '!') ||
        (cur is BinaryExpression &&
            (cur.operator.lexeme == '??' || cur.operator.lexeme == '+')) ||
        (cur is ConditionalExpression && !identical(cur.condition, child));
    if (!allowedWrapper && !identical(cur, initializer)) {
      return false;
    }
    if (identical(cur, initializer)) {
      return cur is SimpleIdentifier || allowedWrapper;
    }
    child = cur;
  }
  return false;
}

/// Def-use analyzer over a single lexical [Block] or [FunctionBody].
class VarFlowAnalyzer {
  VarFlowAnalyzer(AstNode scopeNode) {
    scopeNode.accept(_collector);
  }

  final _ScopeVariableCollector _collector = _ScopeVariableCollector();

  Set<String> get mutatedOrShadowed => _collector.mutatedOrShadowed;

  bool flowsOnlyToNotShown(String varName, {Set<String>? visiting}) {
    final Set<String> seen = visiting ?? <String>{};
    if (!seen.add(varName) || _collector.mutatedOrShadowed.contains(varName)) {
      return false;
    }
    final List<SimpleIdentifier>? reads = _collector.readsByVar[varName];
    if (reads == null || reads.isEmpty) {
      return false;
    }
    for (final SimpleIdentifier read in reads) {
      if (_isInsideNotShownSink(read)) {
        continue;
      }
      final VariableDeclaration? initDecl = read
          .thisOrAncestorOfType<VariableDeclaration>();
      if (initDecl != null &&
          initDecl.initializer != null &&
          identical(_collector.localInits[initDecl.name.lexeme], initDecl) &&
          _expressionCarriesReadSafely(read, initDecl.initializer!) &&
          flowsOnlyToNotShown(
            initDecl.name.lexeme,
            visiting: Set<String>.of(seen),
          )) {
        continue;
      }
      return false;
    }
    return true;
  }
}

class _PaintMethodFinder extends RecursiveAstVisitor<void> {
  bool found = false;

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (node.methodName.name == 'paint') {
      found = true;
      return;
    }
    super.visitMethodInvocation(node);
  }
}

class _UnitPrePass extends RecursiveAstVisitor<void> {
  final Map<ClassDeclaration, ClassIR> classesByNode =
      <ClassDeclaration, ClassIR>{};
  final List<({String name, FormalParameterList? params, FunctionBody body})>
  privateCallables =
      <({String name, FormalParameterList? params, FunctionBody body})>[];

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    classesByNode[node] = ClassIR.fromDeclaration(node);
    super.visitClassDeclaration(node);
  }

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    final String name = node.name.lexeme;
    if (name.startsWith('_') && node.parameters != null) {
      privateCallables.add((
        name: name,
        params: node.parameters,
        body: node.body,
      ));
    }
    super.visitMethodDeclaration(node);
  }

  @override
  void visitFunctionDeclaration(FunctionDeclaration node) {
    final String name = node.name.lexeme;
    if (name.startsWith('_') && node.functionExpression.parameters != null) {
      privateCallables.add((
        name: name,
        params: node.functionExpression.parameters,
        body: node.functionExpression.body,
      ));
    }
    super.visitFunctionDeclaration(node);
  }
}

/// Log-only named parameters of methods in this package, by declaration and
/// parameter, shared across files in one run (tyne-chat/tyne#1230).
final Map<String, bool> _logOnlyNamedParamCache = <String, bool>{};

bool _logOnlyNamedParamOf(
  ExecutableElement el,
  String param,
  CompilationUnit? callerUnit,
) {
  if (!el.library.uri.toString().startsWith('package:fluxer_app/')) {
    return false;
  }
  if (!el.formalParameters.any(
    (FormalParameterElement p) => p.isNamed && p.name == param,
  )) {
    return false;
  }
  final Fragment fragment = el.firstFragment;
  final String? path = fragment.libraryFragment?.source.fullName;
  final int? nameOffset = fragment.nameOffset;
  if (path == null || nameOffset == null) {
    return false;
  }
  // The caller's own file may be an overlay that is not on disk (a unit test,
  // a merge-base version), so read it from the unit being linted.
  if (callerUnit != null &&
      callerUnit.declaredFragment?.source.fullName == path) {
    return _declaredNamedParamIsLogOnly(callerUnit, nameOffset, param);
  }
  return _logOnlyNamedParamCache['$path:$nameOffset:$param'] ??= () {
    final String? content = MobileAnalyzerSession.instance.readSource(path);
    if (content == null) {
      return false;
    }
    return _declaredNamedParamIsLogOnly(
      parseString(content: content, path: path, throwIfDiagnostics: false).unit,
      nameOffset,
      param,
    );
  }();
}

bool _declaredNamedParamIsLogOnly(
  CompilationUnit unit,
  int nameOffset,
  String param,
) {
  final _DeclarationAtNameOffset finder = _DeclarationAtNameOffset(nameOffset);
  unit.accept(finder);
  final FormalParameterList? params = finder.params;
  final FunctionBody? body = finder.body;
  if (params == null || body == null || body is EmptyFunctionBody) {
    return false;
  }
  if (!params.parameters.any(
    (FormalParameter p) => p.isNamed && p.name?.lexeme == param,
  )) {
    return false;
  }
  final _ScopeVariableCollector bodyCollector = _ScopeVariableCollector();
  body.accept(bodyCollector);
  return !bodyCollector.mutatedOrShadowed.contains(param) &&
      VarFlowAnalyzer(body).flowsOnlyToNotShown(param);
}

/// The method or top-level function whose name starts at [nameOffset].
class _DeclarationAtNameOffset extends RecursiveAstVisitor<void> {
  _DeclarationAtNameOffset(this.nameOffset);

  final int nameOffset;
  FormalParameterList? params;
  FunctionBody? body;

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    if (node.name.offset == nameOffset) {
      params = node.parameters;
      body = node.body;
      return;
    }
    super.visitMethodDeclaration(node);
  }

  @override
  void visitFunctionDeclaration(FunctionDeclaration node) {
    if (node.name.offset == nameOffset) {
      params = node.functionExpression.parameters;
      body = node.functionExpression.body;
      return;
    }
    super.visitFunctionDeclaration(node);
  }
}

/// Resolved units by the parsed unit of the same source, for passes that walk
/// the parse (tyne-chat/tyne#976).
final Expando<CompilationUnit> _resolvedByParsed = Expando<CompilationUnit>(
  'resolvedByParsed',
);

/// [node]'s counterpart in its file's resolved unit: the node of the same type
/// over the same range, or [node] itself when it is already resolved; null
/// when the file was not resolved.
T? resolvedTwin<T extends AstNode>(T node) {
  final AstNode root = node.root;
  if (root is! CompilationUnit) {
    return null;
  }
  if (root.declaredFragment != null) {
    return node;
  }
  final CompilationUnit? resolved = _resolvedByParsed[root];
  if (resolved == null) {
    return null;
  }
  final _TwinFinder<T> finder = _TwinFinder<T>(node.offset, node.end);
  resolved.accept(finder);
  return finder.found;
}

class _TwinFinder<T extends AstNode> extends GeneralizingAstVisitor<void> {
  _TwinFinder(this.offset, this.end);

  final int offset;
  final int end;
  T? found;

  @override
  void visitNode(AstNode node) {
    if (found != null || node.end < offset || node.offset > end) {
      return;
    }
    if (node is T && node.offset == offset && node.end == end) {
      found = node;
      return;
    }
    super.visitNode(node);
  }
}

/// Shared Stage 3 IR built once per parsed [DartSourceUnit].
class DartFileIR {
  DartFileIR._(
    this._privateCallables, {
    required this.sourceUnit,
    required this.classesByNode,
    this.resolvedUnit,
    this.resolvedLineInfo,
  });

  factory DartFileIR.build(
    DartSourceUnit sourceUnit, {
    CompilationUnit? resolvedUnit,
    LineInfo? resolvedLineInfo,
  }) {
    final CompilationUnit? ast = resolvedUnit ?? sourceUnit.unit;
    if (sourceUnit.isGenerated || ast == null) {
      return DartFileIR._(
        const <
          ({String name, FormalParameterList? params, FunctionBody body})
        >[],
        sourceUnit: sourceUnit,
        classesByNode: const <ClassDeclaration, ClassIR>{},
      );
    }
    final _UnitPrePass pre = _UnitPrePass();
    ast.accept(pre);
    final CompilationUnit? parsed = sourceUnit.unit;
    if (resolvedUnit != null && parsed != null) {
      _resolvedByParsed[parsed] = resolvedUnit;
    }
    return DartFileIR._(
      pre.privateCallables,
      sourceUnit: sourceUnit,
      classesByNode: pre.classesByNode,
      resolvedUnit: resolvedUnit,
      resolvedLineInfo: resolvedLineInfo,
    );
  }

  final DartSourceUnit sourceUnit;
  final Map<ClassDeclaration, ClassIR> classesByNode;
  final CompilationUnit? resolvedUnit;

  /// Set by the string pass when, without resolution, it would report a
  /// literal passed to a named parameter of a method it cannot follow; the
  /// engine then resolves the file before running the passes
  /// (tyne-chat/tyne#1230).
  bool stringPassWantsResolution = false;
  final LineInfo? resolvedLineInfo;
  final List<({String name, FormalParameterList? params, FunctionBody body})>
  _privateCallables;

  CompilationUnit? get activeUnit => resolvedUnit ?? sourceUnit.unit;
  LineInfo? get activeLineInfo => resolvedLineInfo ?? sourceUnit.lineInfo;

  final Expando<String> _enclosingCache = Expando<String>();
  final Expando<bool> _alwaysExitsCache = Expando<bool>();
  final Expando<bool> _callsPaintCache = Expando<bool>();
  final Expando<VarFlowAnalyzer> _varFlowCache = Expando<VarFlowAnalyzer>();
  Set<String>? _logOnlyPrivateNamedParams;

  /// Memoized `Type.member`, `Type`, or top-level `function` name for [node].
  String enclosingSymbol(AstNode node) {
    final String? cached = _enclosingCache[node];
    if (cached != null) {
      return cached;
    }
    final String computed = enclosingAstSymbol(node);
    _enclosingCache[node] = computed;
    return computed;
  }

  /// Memoized conservative check for whether [stmt] always exits its enclosing block.
  bool statementAlwaysExits(Statement stmt) {
    final bool? cached = _alwaysExitsCache[stmt];
    if (cached != null) {
      return cached;
    }
    bool exits = false;
    if (stmt is ReturnStatement ||
        stmt is BreakStatement ||
        stmt is ContinueStatement) {
      exits = true;
    } else if (stmt is ExpressionStatement &&
        stmt.expression is ThrowExpression) {
      exits = true;
    } else if (stmt is Block) {
      exits = stmt.statements.any(statementAlwaysExits);
    } else if (stmt is IfStatement && stmt.elseStatement != null) {
      exits =
          statementAlwaysExits(stmt.thenStatement) &&
          statementAlwaysExits(stmt.elseStatement!);
    }
    _alwaysExitsCache[stmt] = exits;
    return exits;
  }

  /// Whether [node] contains a direct synchronous return/throw/break/continue or await.
  bool containsSyncControlExitOrAwait(AstNode node) {
    final _SyncControlExitOrAwaitFinder finder =
        _SyncControlExitOrAwaitFinder();
    node.accept(finder);
    return finder.found;
  }

  /// Memoized check for whether a [FunctionBody] invokes `.paint(...)`.
  bool bodyCallsPaint(FunctionBody body) {
    final bool? cached = _callsPaintCache[body];
    if (cached != null) {
      return cached;
    }
    final _PaintMethodFinder finder = _PaintMethodFinder();
    body.accept(finder);
    final bool result = finder.found;
    _callsPaintCache[body] = result;
    return result;
  }

  /// Cached [VarFlowAnalyzer] over a lexical [Block] or [FunctionBody].
  VarFlowAnalyzer varFlowFor(AstNode scopeNode) =>
      _varFlowCache[scopeNode] ??= VarFlowAnalyzer(scopeNode);

  /// Lazy set of `_helper:namedParam` pairs whose values flow solely to excluded sinks.
  Set<String> get logOnlyPrivateNamedParams {
    if (_logOnlyPrivateNamedParams != null) {
      return _logOnlyPrivateNamedParams!;
    }
    final Set<String> allowed = <String>{};
    final Set<String> rejected = <String>{};
    for (final ({String name, FormalParameterList? params, FunctionBody body})
        item
        in _privateCallables) {
      final List<String> namedParams = <String>[
        for (final FormalParameter p
            in item.params?.parameters ?? const <FormalParameter>[])
          if (p.isNamed && p.name != null) p.name!.lexeme,
      ];
      if (namedParams.isEmpty) {
        continue;
      }
      final _ScopeVariableCollector bodyCollector = _ScopeVariableCollector();
      item.body.accept(bodyCollector);
      final VarFlowAnalyzer analyzer = varFlowFor(item.body);
      for (final String param in namedParams) {
        final String key = '${item.name}:$param';
        if (!bodyCollector.mutatedOrShadowed.contains(param) &&
            analyzer.flowsOnlyToNotShown(param)) {
          allowed.add(key);
        } else {
          rejected.add(key);
        }
      }
    }
    _logOnlyPrivateNamedParams = allowed.difference(rejected);
    return _logOnlyPrivateNamedParams!;
  }

  /// Whether named parameter [param] of the method or function [call]
  /// resolves to is log-only by the rule of [logOnlyPrivateNamedParams],
  /// following the callee to its declaration in this package
  /// (tyne-chat/tyne#1230). Null when this file was not resolved. Known gap:
  /// an override in a subclass that shows the value is not seen.
  bool? resolvedCalleeNamedParamIsLogOnly(MethodInvocation call, String param) {
    final MethodInvocation? twin = resolvedTwin<MethodInvocation>(call);
    if (twin == null) {
      return null;
    }
    final Element? el = twin.methodName.element;
    if (el is! MethodElement && el is! TopLevelFunctionElement) {
      return false;
    }
    final AstNode root = twin.root;
    return _logOnlyNamedParamOf(
      el! as ExecutableElement,
      param,
      root is CompilationUnit ? root : null,
    );
  }

  static const Set<String> eagerIterableHofMethods = <String>{
    'forEach',
    'any',
    'every',
    'fold',
    'reduce',
  };

  static const Set<String> lazyIterableHofMethods = <String>{
    'map',
    'where',
    'expand',
  };

  static const Set<String> _immediateConsumerMethods = <String>{
    'toList',
    'toSet',
    'join',
    'firstWhere',
    'lastWhere',
    'singleWhere',
    'elementAt',
    ...eagerIterableHofMethods,
  };

  static const Set<String> _immediateConsumerProperties = <String>{
    'first',
    'last',
    'single',
    'length',
    'isEmpty',
    'isNotEmpty',
    'firstOrNull',
    'lastOrNull',
    'singleOrNull',
  };

  static final RegExp _streamTypeRegExp = RegExp(r'^Stream(?:\b|<|\?)');

  static bool _isStreamDartType(DartType? type) {
    if (type is! InterfaceType) {
      return false;
    }
    if (type.element.name == 'Stream') {
      return true;
    }
    for (final InterfaceType sup in type.allSupertypes) {
      if (sup.element.name == 'Stream') {
        return true;
      }
    }
    return false;
  }

  static bool _isFutureDartType(DartType? type) {
    if (type == null || type is InvalidType) {
      return false;
    }
    return type.isDartAsyncFuture || type.isDartAsyncFutureOr;
  }

  static TypeAnnotation? _declaredTypeAnnotationInScope(
    AstNode start,
    String name,
  ) {
    for (AstNode? cur = start.parent; cur != null; cur = cur.parent) {
      if (cur is Block) {
        for (final Statement stmt in cur.statements) {
          if (stmt.offset >= start.offset) {
            break;
          }
          if (stmt is VariableDeclarationStatement) {
            for (final VariableDeclaration v in stmt.variables.variables) {
              if (v.name.lexeme == name) {
                return stmt.variables.type;
              }
            }
          }
        }
      } else if (cur is ForStatement) {
        final ForLoopParts parts = cur.forLoopParts;
        if (parts is ForPartsWithDeclarations) {
          for (final VariableDeclaration v in parts.variables.variables) {
            if (v.name.lexeme == name) {
              return parts.variables.type;
            }
          }
        } else if (parts is ForEachPartsWithDeclaration &&
            parts.loopVariable.name.lexeme == name) {
          return parts.loopVariable.type;
        }
      } else if (cur is FunctionExpression) {
        for (final FormalParameter p
            in cur.parameters?.parameters ?? const <FormalParameter>[]) {
          if (p.name?.lexeme == name) {
            return p.type;
          }
        }
      } else if (cur is MethodDeclaration) {
        for (final FormalParameter p
            in cur.parameters?.parameters ?? const <FormalParameter>[]) {
          if (p.name?.lexeme == name) {
            return p.type;
          }
        }
      } else if (cur is ConstructorDeclaration) {
        for (final FormalParameter p in cur.parameters.parameters) {
          if (p.name?.lexeme == name) {
            return p.type;
          }
        }
      } else if (cur is ClassDeclaration) {
        final ClassBody body = cur.body;
        if (body is BlockClassBody) {
          for (final ClassMember member in body.members) {
            if (member is FieldDeclaration) {
              for (final VariableDeclaration v in member.fields.variables) {
                if (v.name.lexeme == name) {
                  return member.fields.type;
                }
              }
            } else if (member is MethodDeclaration &&
                member.isGetter &&
                member.name.lexeme == name) {
              return member.returnType;
            }
          }
        }
      } else if (cur is CompilationUnit) {
        for (final CompilationUnitMember decl in cur.declarations) {
          if (decl is TopLevelVariableDeclaration) {
            for (final VariableDeclaration v in decl.variables.variables) {
              if (v.name.lexeme == name) {
                return decl.variables.type;
              }
            }
          } else if (decl is FunctionDeclaration &&
              decl.isGetter &&
              decl.name.lexeme == name) {
            return decl.returnType;
          }
        }
      }
    }
    return null;
  }

  static Expression? _declaredInitializerInScope(AstNode start, String name) {
    for (AstNode? cur = start.parent; cur != null; cur = cur.parent) {
      if (cur is Block) {
        Expression? foundInit;
        bool declaredInBlock = false;
        for (final Statement stmt in cur.statements) {
          if (stmt.offset >= start.offset) {
            break;
          }
          if (stmt is VariableDeclarationStatement) {
            for (final VariableDeclaration v in stmt.variables.variables) {
              if (v.name.lexeme == name) {
                declaredInBlock = true;
                foundInit = v.initializer;
              }
            }
          }
        }
        if (declaredInBlock) {
          return foundInit;
        }
      } else if (cur is ForStatement) {
        final ForLoopParts parts = cur.forLoopParts;
        if (parts is ForPartsWithDeclarations) {
          for (final VariableDeclaration v in parts.variables.variables) {
            if (v.name.lexeme == name) {
              return v.initializer;
            }
          }
        } else if (parts is ForEachPartsWithDeclaration &&
            parts.loopVariable.name.lexeme == name) {
          return null;
        }
      } else if (cur is FunctionExpression) {
        for (final FormalParameter p
            in cur.parameters?.parameters ?? const <FormalParameter>[]) {
          if (p.name?.lexeme == name) {
            return null;
          }
        }
      } else if (cur is MethodDeclaration) {
        for (final FormalParameter p
            in cur.parameters?.parameters ?? const <FormalParameter>[]) {
          if (p.name?.lexeme == name) {
            return null;
          }
        }
      } else if (cur is ConstructorDeclaration) {
        for (final FormalParameter p in cur.parameters.parameters) {
          if (p.name?.lexeme == name) {
            return null;
          }
        }
      } else if (cur is ClassDeclaration) {
        final ClassBody body = cur.body;
        if (body is BlockClassBody) {
          for (final ClassMember member in body.members) {
            if (member is FieldDeclaration) {
              for (final VariableDeclaration v in member.fields.variables) {
                if (v.name.lexeme == name) {
                  return v.initializer;
                }
              }
            } else if (member is MethodDeclaration &&
                member.isGetter &&
                member.name.lexeme == name) {
              final FunctionBody getterBody = member.body;
              return getterBody is ExpressionFunctionBody
                  ? getterBody.expression
                  : null;
            }
          }
        }
      } else if (cur is CompilationUnit) {
        for (final CompilationUnitMember decl in cur.declarations) {
          if (decl is TopLevelVariableDeclaration) {
            for (final VariableDeclaration v in decl.variables.variables) {
              if (v.name.lexeme == name) {
                return v.initializer;
              }
            }
          } else if (decl is FunctionDeclaration &&
              decl.isGetter &&
              decl.name.lexeme == name) {
            final FunctionBody getterBody = decl.functionExpression.body;
            return getterBody is ExpressionFunctionBody
                ? getterBody.expression
                : null;
          }
        }
      }
    }
    return null;
  }

  static bool _callableReturnsStreamInScope(
    AstNode site,
    String name, {
    required bool isGetter,
    Set<int>? visitedOffsets,
  }) {
    for (AstNode? cur = site.parent; cur != null; cur = cur.parent) {
      if (cur is ClassDeclaration) {
        final ClassBody body = cur.body;
        if (body is BlockClassBody) {
          for (final ClassMember member in body.members) {
            if (member is MethodDeclaration &&
                member.isGetter == isGetter &&
                member.name.lexeme == name) {
              final TypeAnnotation? ret = member.returnType;
              if (ret != null) {
                return _streamTypeRegExp.hasMatch(ret.toSource().trim());
              }
              final FunctionBody fnBody = member.body;
              if (fnBody is ExpressionFunctionBody) {
                final Set<int> seen = visitedOffsets ?? <int>{};
                if (!seen.add(member.offset)) {
                  return false;
                }
                return _isSyntacticStreamReceiver(fnBody.expression, seen);
              }
              return false;
            }
          }
        }
      } else if (cur is CompilationUnit) {
        for (final CompilationUnitMember decl in cur.declarations) {
          if (decl is FunctionDeclaration &&
              decl.isGetter == isGetter &&
              decl.name.lexeme == name) {
            final TypeAnnotation? ret = decl.returnType;
            if (ret != null) {
              return _streamTypeRegExp.hasMatch(ret.toSource().trim());
            }
            final FunctionBody fnBody = decl.functionExpression.body;
            if (fnBody is ExpressionFunctionBody) {
              final Set<int> seen = visitedOffsets ?? <int>{};
              if (!seen.add(decl.offset)) {
                return false;
              }
              return _isSyntacticStreamReceiver(fnBody.expression, seen);
            }
            return false;
          }
        }
      }
    }
    return false;
  }

  static bool _isSyntacticStreamReceiver(
    Expression? target, [
    Set<int>? visitedInitOffsets,
  ]) {
    final Expression? u = target?.unParenthesized;
    if (u == null) {
      return false;
    }
    if (u is PostfixExpression && u.operator.type == TokenType.BANG) {
      return _isSyntacticStreamReceiver(u.operand, visitedInitOffsets);
    }
    if (u is AsExpression) {
      return _streamTypeRegExp.hasMatch(u.type.toSource().trim());
    }
    if (u is PropertyAccess) {
      if (u.propertyName.name == 'stream') {
        return true;
      }
      final Expression? propTarget = u.target?.unParenthesized;
      if (propTarget == null || propTarget is ThisExpression) {
        return _callableReturnsStreamInScope(
          u,
          u.propertyName.name,
          isGetter: true,
          visitedOffsets: visitedInitOffsets,
        );
      }
      return false;
    }
    if (u is PrefixedIdentifier) {
      return u.identifier.name == 'stream';
    }
    if (u is InstanceCreationExpression) {
      return u.constructorName.type.name.lexeme == 'Stream';
    }
    if (u is SimpleIdentifier) {
      final TypeAnnotation? typeNode = _declaredTypeAnnotationInScope(
        u,
        u.name,
      );
      if (typeNode != null) {
        return _streamTypeRegExp.hasMatch(typeNode.toSource().trim());
      }
      final Expression? init = _declaredInitializerInScope(u, u.name);
      if (init != null) {
        final Set<int> seen = visitedInitOffsets ?? <int>{};
        if (!seen.add(init.offset)) {
          return false;
        }
        return _isSyntacticStreamReceiver(init, seen);
      }
      return _callableReturnsStreamInScope(
        u,
        u.name,
        isGetter: true,
        visitedOffsets: visitedInitOffsets,
      );
    }
    if (u is MethodInvocation) {
      final Expression? innerTarget = u.target?.unParenthesized;
      if (innerTarget is SimpleIdentifier && innerTarget.name == 'Stream') {
        return true;
      }
      final String method = u.methodName.name;
      if (method == 'asStream' ||
          method == 'asBroadcastStream' ||
          method == 'asyncMap' ||
          method == 'asyncExpand' ||
          method == 'handleError' ||
          method == 'transform') {
        return true;
      }
      if (innerTarget == null || innerTarget is ThisExpression) {
        if (_callableReturnsStreamInScope(
          u,
          method,
          isGetter: false,
          visitedOffsets: visitedInitOffsets,
        )) {
          return true;
        }
      }
      if (method == 'cast' ||
          method == 'distinct' ||
          method == 'timeout' ||
          method == 'take' ||
          method == 'skip' ||
          method == 'takeWhile' ||
          method == 'skipWhile' ||
          lazyIterableHofMethods.contains(method)) {
        return _isSyntacticStreamReceiver(innerTarget, visitedInitOffsets);
      }
    }
    return false;
  }

  static bool _isAsyncResultChain(AstNode expr) {
    AstNode cur = expr;
    while (cur.parent is ParenthesizedExpression) {
      cur = cur.parent!;
    }
    final AstNode? parent = cur.parent;
    if (parent is AwaitExpression && identical(parent.expression, cur)) {
      return true;
    }
    if (parent is ArgumentList &&
        parent.arguments.length == 1 &&
        identical(parent.arguments.first, cur) &&
        parent.parent is MethodInvocation) {
      final MethodInvocation wrapper = parent.parent! as MethodInvocation;
      if (wrapper.target == null && wrapper.methodName.name == 'unawaited') {
        return true;
      }
    }
    if (parent is MethodInvocation && identical(parent.target, cur)) {
      final String next = parent.methodName.name;
      if (next == 'then' || next == 'catchError' || next == 'whenComplete') {
        return true;
      }
    }
    return false;
  }

  /// Whether a collection HOF call (`forEach`, `map`, `where`, `expand`, etc.)
  /// executes synchronously inside the enclosing call expression.
  static bool isSynchronousHofInvocation(MethodInvocation node) {
    final String method = node.methodName.name;
    if (!eagerIterableHofMethods.contains(method) &&
        !lazyIterableHofMethods.contains(method)) {
      return false;
    }
    if (_isStreamDartType(node.target?.staticType) ||
        _isSyntacticStreamReceiver(node.target) ||
        _isFutureDartType(node.staticType) ||
        _isAsyncResultChain(node)) {
      return false;
    }
    if (eagerIterableHofMethods.contains(method)) {
      return true;
    }
    AstNode cur = node;
    while (cur.parent is ParenthesizedExpression) {
      cur = cur.parent!;
    }
    final AstNode? parent = cur.parent;
    if (parent is MethodInvocation && identical(parent.target, cur)) {
      final String parentMethod = parent.methodName.name;
      if (_immediateConsumerMethods.contains(parentMethod)) {
        return !_isFutureDartType(parent.staticType) &&
            !_isStreamDartType(parent.target?.staticType) &&
            !_isAsyncResultChain(parent);
      }
      if (lazyIterableHofMethods.contains(parentMethod)) {
        return isSynchronousHofInvocation(parent);
      }
      return false;
    }
    if (parent is PropertyAccess && identical(parent.target, cur)) {
      return _immediateConsumerProperties.contains(parent.propertyName.name) &&
          !_isFutureDartType(parent.staticType) &&
          !_isAsyncResultChain(parent);
    }
    if (parent is ForEachParts && identical(parent.iterable, cur)) {
      final AstNode forStmt = parent.parent;
      return forStmt is! ForStatement || forStmt.awaitKeyword == null;
    }
    if (parent is SpreadElement && identical(parent.expression, cur)) {
      return true;
    }
    return false;
  }

  /// Whether [node] is a `forEach`/`map`/`where`/`expand`/etc. callback
  /// attached directly to a `Stream` (executing asynchronously across events).
  static bool isAsyncStreamHofCallback(MethodInvocation node) {
    final String method = node.methodName.name;
    if (!eagerIterableHofMethods.contains(method) &&
        !lazyIterableHofMethods.contains(method)) {
      return false;
    }
    if (isSynchronousHofInvocation(node)) {
      return false;
    }
    return _isStreamDartType(node.target?.staticType) ||
        _isSyntacticStreamReceiver(node.target);
  }

  /// Shared identifier read predicate across `safety`, `async-ref`, and `string`.
  static bool isValueRead(
    SimpleIdentifier node, {
    bool excludePlainAssignmentTarget = false,
  }) {
    if (node.inDeclarationContext()) {
      return false;
    }
    final AstNode? parent = node.parent;
    if (parent is Label) {
      return false;
    }
    if (excludePlainAssignmentTarget &&
        parent is AssignmentExpression &&
        identical(parent.leftHandSide, node) &&
        parent.operator.lexeme == '=') {
      return false;
    }
    if (parent is PropertyAccess && identical(parent.propertyName, node)) {
      return parent.target is ThisExpression;
    }
    if (parent is PrefixedIdentifier && identical(parent.identifier, node)) {
      return parent.prefix.name == 'this';
    }
    if (parent is MethodInvocation &&
        identical(parent.methodName, node) &&
        parent.target != null &&
        parent.target is! ThisExpression) {
      return false;
    }
    return true;
  }

  static String? fieldTargetName(Expression? expr) {
    if (expr is SimpleIdentifier) {
      return expr.name;
    }
    if (expr is PropertyAccess && expr.target is ThisExpression) {
      return expr.propertyName.name;
    }
    if (expr is PrefixedIdentifier && expr.prefix.name == 'this') {
      return expr.identifier.name;
    }
    return null;
  }

  static String calleeName(AstNode node) {
    if (node is MethodInvocation) {
      return node.methodName.name;
    }
    if (node is InstanceCreationExpression) {
      final String source = node.constructorName.toSource().split('<').first;
      final List<String> parts = source.split('.');
      return parts.length > 1 && RegExp('^[a-z]').hasMatch(parts.last)
          ? parts[parts.length - 2]
          : parts.last;
    }
    if (node is FunctionExpressionInvocation) {
      return node.function.toSource();
    }
    return '';
  }

  static String targetRootName(AstNode node) {
    if (node is MethodInvocation) {
      Expression? target = node.target;
      while (target is MethodInvocation || target is PropertyAccess) {
        target = target is MethodInvocation
            ? target.target
            : (target! as PropertyAccess).target;
      }
      return target?.toSource() ?? '';
    }
    return '';
  }
}
