// Fork: Stage 4 roadmap `safety` rules (tyne-chat/tyne#983) consuming shared
// `DartFileIR`, `ClassIR`, `GuardSemantics`, and lazy `MobileAnalyzerSession`
// resolution where semantic return/receiver types improve precision.
// Fork: CLI linter imports analyzer from transitive SDK deps.
// ignore_for_file: depend_on_referenced_packages

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/source/line_info.dart';

import '../ir.dart';
import '../rules.dart' show kAllSafetyRules;
import 'db_read_then_write_rule.dart';
import 'dispose_future_prover.dart';
import 'emoji_glyph_tap_rule.dart';
import 'fork_test_sleep_rule.dart';
import 'real_time_stopwatch_rule.dart';
import 'safety_pass.dart' show SafetyEmit;
import 'single_slot_registry_rule.dart';
import 'upstream_brand_string_rule.dart';
import 'upstream_branding_rule.dart';

const Set<String> _kMotionDurationGetters = <String>{
  'hover',
  'fast',
  'normal',
  'panel',
  'slow',
  'push',
  'pop',
  'sheet',
};

const Set<String> _kDisposableCtorTypes = <String>{
  'Timer',
  'StreamController',
  'TextEditingController',
  'EmojiTextEditingController',
  'ComposerMentionController',
  'ScrollController',
  'FocusNode',
  'AnimationController',
  'TabController',
  'PageController',
  'ValueNotifier',
  'Ticker',
  'AppLifecycleListener',
};

const Set<String> _kRowModalOpeners = <String>{
  'showMessageBottomSheet',
  'showMessageContextMenu',
  'showFluxerActionSheet',
  'showFluxerBottomSheet',
  'showFluxerModalBottomSheet',
  'showModalBottomSheet',
  'showDialog',
  'showPersonaReactionSheet',
  'showForwardMessageSheet',
  'showChangePersonaSheet',
  'showEmojiPickerSheet',
};

const Set<String> _kInternalHostCapableOpeners = <String>{
  'showMessageBottomSheet',
  'showMessageContextMenu',
};

const int _kBoundedBatchLimit = 10;

final RegExp _kDirectHttpVerb = RegExp(
  r'^(get|post|put|patch|delete|head|fetch|request|download|upload|probe)$',
);

final RegExp _kRepoNetworkVerb = RegExp(
  '^(fetch|get|list|load|create|update|delete|remove|send|upload|probe|classify|refresh|sync)[A-Z]',
);

final RegExp _kPersonaChannelScopePath = RegExp(
  '(^|/)lib/features/(chat|signal_bar|threads|forum|guild_commands)/',
);

/// Returns whether [source] can benefit from `MobileAnalyzerSession` resolution
/// for the active [safetyRules]. Keeps full-repo scans fast by only resolving
/// the small subset of files containing matching syntactic markers.
bool safetyNeedsSemanticResolution(String source, Set<String> safetyRules) {
  if (safetyRules.contains('unhandled-async-ondispose') &&
      source.contains('onDispose')) {
    return true;
  }
  if (safetyRules.contains('reduced-motion-animated-size') &&
      source.contains('AnimatedSize(')) {
    return true;
  }
  if (safetyRules.contains('unbounded-parallel-io') &&
      source.contains('Future.wait')) {
    return true;
  }
  // `keepalive-reset` judges onDispose prologues, teardown calls and
  // subclasses by their elements (tyne-chat/tyne#976).
  if (safetyRules.contains('keepalive-reset') &&
      source.contains('keepAlive: true') &&
      source.contains('onDispose')) {
    return true;
  }
  if (safetyRules.contains('sdk-shallow-tojson-roundtrip') &&
      source.contains('toJson') &&
      source.contains('fromJson')) {
    return true;
  }
  return false;
}

/// Runs all `tyne-chat/tyne#983` `safety` rules over [ir].
void runSafetyRoadmapPass(
  DartFileIR ir,
  SafetyEmit emit, {
  Set<String> rules = kAllSafetyRules,
}) {
  final CompilationUnit? unit = ir.activeUnit;
  final LineInfo? lineInfo = ir.activeLineInfo;
  if (ir.sourceUnit.isGenerated || unit == null || lineInfo == null) {
    return;
  }
  final _RoadmapSafetyVisitor visitor = _RoadmapSafetyVisitor(
    ir: ir,
    unit: unit,
    lineInfo: lineInfo,
    emit: emit,
    enabledRules: rules,
  );
  unit.accept(visitor);
  if (rules.contains('upstream-branding')) {
    runUpstreamBrandingRule(ir, unit, lineInfo, emit);
  }
  if (rules.contains('upstream-brand-string')) {
    runUpstreamBrandStringRule(ir, unit, lineInfo, emit);
  }
  if (rules.contains('fork-test-sleep')) {
    runForkTestSleepRule(ir, unit, lineInfo, emit);
  }
  if (rules.contains('single-slot-registry')) {
    runSingleSlotRegistryRule(ir, unit, lineInfo, emit);
  }
  if (rules.contains('real-time-stopwatch')) {
    runRealTimeStopwatchRule(ir, unit, lineInfo, emit);
  }
  if (rules.contains('db-read-then-write')) {
    runDbReadThenWriteRule(ir, unit, lineInfo, emit);
  }
  if (rules.contains('emoji-glyph-tap')) {
    runEmojiGlyphTapRule(ir, unit, lineInfo, emit);
  }
}

Expression _unwrapExpr(Expression expr) {
  Expression cur = expr.unParenthesized;
  while (cur is AsExpression ||
      (cur is PostfixExpression && cur.operator.lexeme == '!')) {
    cur =
        (cur is AsExpression
                ? cur.expression
                : (cur as PostfixExpression).operand)
            .unParenthesized;
  }
  return cur;
}

class _LocalBindingResolver extends RecursiveAstVisitor<void> {
  _LocalBindingResolver(this.name, this.beforeOffset);

  final String name;
  final int beforeOffset;
  Expression? initializer;
  bool reassigned = false;

  @override
  void visitVariableDeclaration(VariableDeclaration node) {
    if (node.name.lexeme == name &&
        node.offset < beforeOffset &&
        node.initializer != null) {
      initializer = node.initializer;
    }
    super.visitVariableDeclaration(node);
  }

  @override
  void visitAssignmentExpression(AssignmentExpression node) {
    final Expression lhs = node.leftHandSide.unParenthesized;
    if (lhs is SimpleIdentifier && lhs.name == name) {
      reassigned = true;
    }
    super.visitAssignmentExpression(node);
  }
}

Expression? _resolveImmutableLocalInit(
  SimpleIdentifier ident,
  AstNode scopeRoot,
) {
  final _LocalBindingResolver finder = _LocalBindingResolver(
    ident.name,
    ident.offset,
  );
  scopeRoot.accept(finder);
  return finder.reassigned ? null : finder.initializer;
}

AstNode _enclosingExecutableRoot(AstNode node) {
  for (AstNode? cur = node.parent; cur != null; cur = cur.parent) {
    if (cur is MethodDeclaration ||
        cur is FunctionDeclaration ||
        cur is ConstructorDeclaration) {
      return cur;
    }
  }
  return node.root;
}

AstNode _innermostCallableRoot(AstNode node) {
  for (AstNode? cur = node.parent; cur != null; cur = cur.parent) {
    if (cur is FunctionExpression ||
        cur is MethodDeclaration ||
        cur is FunctionDeclaration ||
        cur is ConstructorDeclaration) {
      return cur;
    }
  }
  return node.root;
}

// ---------------------------------------------------------------------------
// 1. reduced-motion-animated-size (polarity-aware branch guard evaluation)
// ---------------------------------------------------------------------------

bool _exprIsZeroOrMotionDuration(Expression expr, AstNode scopeRoot) {
  final Expression unwrapped = expr.unParenthesized;
  if (unwrapped is PrefixedIdentifier) {
    if (unwrapped.prefix.name == 'Duration' &&
        unwrapped.identifier.name == 'zero') {
      return true;
    }
    if (_kMotionDurationGetters.contains(unwrapped.identifier.name) &&
        (unwrapped.prefix.name == 'motion' ||
            unwrapped.prefix.staticType?.element?.name ==
                'FluxerMotionTheme')) {
      return true;
    }
  }
  if (unwrapped is PropertyAccess) {
    final String prop = unwrapped.propertyName.name;
    final Expression? target = unwrapped.target?.unParenthesized;
    if (prop == 'zero' &&
        target is SimpleIdentifier &&
        target.name == 'Duration') {
      return true;
    }
    if (_kMotionDurationGetters.contains(prop) && target != null) {
      final String targetSrc = target.toSource();
      final String? typeName = target.staticType?.element?.name;
      if (typeName == 'FluxerMotionTheme' ||
          targetSrc == 'motion' ||
          targetSrc.endsWith('.motion')) {
        return true;
      }
    }
  }
  if (unwrapped is ConditionalExpression) {
    return _exprIsZeroOrMotionDuration(unwrapped.thenExpression, scopeRoot) ||
        _exprIsZeroOrMotionDuration(unwrapped.elseExpression, scopeRoot);
  }
  if (unwrapped is SimpleIdentifier) {
    final Expression? init = _resolveImmutableLocalInit(unwrapped, scopeRoot);
    if (init != null && !identical(init, expr)) {
      return _exprIsZeroOrMotionDuration(init, scopeRoot);
    }
  }
  return false;
}

typedef _ReducedMotionBranchEval = ({
  bool reducedFalseInThen,
  bool reducedFalseInElse,
});

_ReducedMotionBranchEval _evalReducedMotionCond(
  Expression cond,
  AstNode scopeRoot, {
  Set<String>? seenVars,
}) {
  final Set<String> seen = seenVars ?? <String>{};
  final Expression u = cond.unParenthesized;
  if (u is PrefixExpression && u.operator.lexeme == '!') {
    final inner = _evalReducedMotionCond(u.operand, scopeRoot, seenVars: seen);
    return (
      reducedFalseInThen: inner.reducedFalseInElse,
      reducedFalseInElse: inner.reducedFalseInThen,
    );
  }
  if (u is BinaryExpression) {
    final String op = u.operator.lexeme;
    if (op == '&&') {
      final l = _evalReducedMotionCond(
        u.leftOperand,
        scopeRoot,
        seenVars: seen,
      );
      final r = _evalReducedMotionCond(
        u.rightOperand,
        scopeRoot,
        seenVars: seen,
      );
      return (
        reducedFalseInThen: l.reducedFalseInThen || r.reducedFalseInThen,
        reducedFalseInElse: l.reducedFalseInElse && r.reducedFalseInElse,
      );
    }
    if (op == '||') {
      final l = _evalReducedMotionCond(
        u.leftOperand,
        scopeRoot,
        seenVars: seen,
      );
      final r = _evalReducedMotionCond(
        u.rightOperand,
        scopeRoot,
        seenVars: seen,
      );
      return (
        reducedFalseInThen: l.reducedFalseInThen && r.reducedFalseInThen,
        reducedFalseInElse: l.reducedFalseInElse || r.reducedFalseInElse,
      );
    }
    if (op == '==' || op == '!=') {
      final Expression l = u.leftOperand.unParenthesized;
      final Expression r = u.rightOperand.unParenthesized;
      bool? boolLit;
      Expression? target;
      if (r is BooleanLiteral) {
        boolLit = r.value;
        target = l;
      } else if (l is BooleanLiteral) {
        boolLit = l.value;
        target = r;
      }
      if (boolLit != null && target != null) {
        final inner = _evalReducedMotionCond(target, scopeRoot, seenVars: seen);
        final bool flip = (op == '==' && !boolLit) || (op == '!=' && boolLit);
        return flip
            ? (
                reducedFalseInThen: inner.reducedFalseInElse,
                reducedFalseInElse: inner.reducedFalseInThen,
              )
            : inner;
      }
    }
  }
  if (u is ConditionalExpression) {
    final condEv = _evalReducedMotionCond(
      u.condition,
      scopeRoot,
      seenVars: seen,
    );
    final thenEv = _evalReducedMotionCond(
      u.thenExpression,
      scopeRoot,
      seenVars: seen,
    );
    final elseEv = _evalReducedMotionCond(
      u.elseExpression,
      scopeRoot,
      seenVars: seen,
    );
    return (
      reducedFalseInThen:
          (condEv.reducedFalseInThen || thenEv.reducedFalseInThen) &&
          (condEv.reducedFalseInElse || elseEv.reducedFalseInThen),
      reducedFalseInElse:
          (condEv.reducedFalseInThen || thenEv.reducedFalseInElse) &&
          (condEv.reducedFalseInElse || elseEv.reducedFalseInElse),
    );
  }
  final String src = u.toSource();
  final bool directMotionMention =
      u is! PrefixExpression &&
      u is! BinaryExpression &&
      u is! ConditionalExpression &&
      (src.contains('disableAnimations') ||
          src.contains('reducedMotion') ||
          src.contains('ReducedMotion') ||
          src.contains('reduceMotion'));
  if (directMotionMention && u is! SimpleIdentifier) {
    // Direct truthy expression (`MediaQuery.disableAnimationsOf(context)`, `context.reduceMotion`):
    // true means animations ARE disabled, so false (`else`) guarantees reduced motion is false.
    return (reducedFalseInThen: false, reducedFalseInElse: true);
  }
  if (u is SimpleIdentifier) {
    if (seen.add(u.name)) {
      final Expression? init = _resolveImmutableLocalInit(u, scopeRoot);
      if (init != null && !identical(init, cond)) {
        return _evalReducedMotionCond(init, scopeRoot, seenVars: seen);
      }
    }
    if (src.contains('disableAnimations') ||
        src.contains('reducedMotion') ||
        src.contains('ReducedMotion') ||
        src.contains('reduceMotion')) {
      return (reducedFalseInThen: false, reducedFalseInElse: true);
    }
  }
  return (reducedFalseInThen: false, reducedFalseInElse: false);
}

bool _isGuardedAgainstReducedMotion(DartFileIR ir, AstNode node) {
  final AstNode scopeRoot = _enclosingExecutableRoot(node);
  for (AstNode? cur = node; cur != null; cur = cur.parent) {
    final AstNode? parent = cur.parent;
    if (parent is FunctionBody ||
        parent is MethodDeclaration ||
        parent is FunctionDeclaration) {
      break;
    }
    if (parent is ConditionalExpression) {
      final ev = _evalReducedMotionCond(parent.condition, scopeRoot);
      if (identical(cur, parent.thenExpression) && ev.reducedFalseInThen) {
        return true;
      }
      if (identical(cur, parent.elseExpression) && ev.reducedFalseInElse) {
        return true;
      }
    }
    if (parent is IfStatement) {
      final ev = _evalReducedMotionCond(parent.expression, scopeRoot);
      if (identical(cur, parent.thenStatement) && ev.reducedFalseInThen) {
        return true;
      }
      if (identical(cur, parent.elseStatement) && ev.reducedFalseInElse) {
        return true;
      }
    }
    if (parent is Block && cur is Statement) {
      for (final Statement stmt in parent.statements) {
        if (identical(stmt, cur)) {
          break;
        }
        if (stmt is IfStatement) {
          final ev = _evalReducedMotionCond(stmt.expression, scopeRoot);
          if (stmt.elseStatement == null &&
              ir.statementAlwaysExits(stmt.thenStatement) &&
              ev.reducedFalseInElse) {
            return true;
          }
          if (stmt.elseStatement != null &&
              ir.statementAlwaysExits(stmt.elseStatement!) &&
              ev.reducedFalseInThen) {
            return true;
          }
        }
      }
    }
  }
  return false;
}

bool _isRiverpodNotifierClass(ClassDeclaration node) {
  for (final Annotation meta in node.metadata) {
    final String name = meta.name.name;
    if (name == 'riverpod' || name == 'Riverpod') {
      return true;
    }
  }
  final String? sup = node.extendsClause?.superclass.name.lexeme;
  if (sup == null) {
    return false;
  }
  return sup.startsWith(r'_$') ||
      sup == 'Notifier' ||
      sup == 'AsyncNotifier' ||
      sup == 'AutoDisposeNotifier' ||
      sup == 'AutoDisposeAsyncNotifier' ||
      sup == 'FamilyNotifier' ||
      sup == 'FamilyAsyncNotifier';
}

bool _isStateSubclassName(String? sup) =>
    sup != null &&
    !sup.startsWith(r'_$') &&
    (sup == 'State' || sup == 'ConsumerState' || sup.endsWith('State'));

bool _isChangeNotifierClass(ClassDeclaration node) {
  if (node.abstractKeyword != null) {
    return false;
  }
  final String? sup = node.extendsClause?.superclass.name.lexeme;
  if (sup == 'ChangeNotifier') {
    return true;
  }
  final InterfaceElement? el = node.declaredFragment?.element;
  if (el != null) {
    for (final InterfaceType t in el.allSupertypes) {
      if (t.element.name == 'ChangeNotifier' &&
          !el.allSupertypes.any(
            (InterfaceType s) =>
                s.element.name == 'State' ||
                s.element.name == 'ValueNotifier' ||
                s.element.name == 'TextEditingController' ||
                s.element.name == 'ScrollController' ||
                s.element.name == 'FocusNode' ||
                s.element.name == 'AnimationController',
          )) {
        return true;
      }
    }
  }
  return false;
}

// ---------------------------------------------------------------------------
// 2. notifier-rebuild-mounted (per-site guard / request-abort correlation)
// ---------------------------------------------------------------------------

class _NotifierBuildInspector extends RecursiveAstVisitor<void> {
  _NotifierBuildInspector(this.ir);

  final DartFileIR ir;
  bool hasWatch = false;
  bool afterAwait = false;
  final Set<String> cancelFlagNames = <String>{};
  final Set<String> epochVarNames = <String>{};
  final Set<String> abortTokenNames = <String>{};
  final List<AstNode> postAwaitRefMountedNodes = <AstNode>[];
  final List<MethodInvocation> postAwaitSelfCalls = <MethodInvocation>[];
  bool sawCancelledAwait = false;

  bool _isRefMountedExpr(Expression node) {
    final Expression u = node.unParenthesized;
    if (u is PrefixedIdentifier) {
      return u.prefix.name == 'ref' && u.identifier.name == 'mounted';
    }
    if (u is PropertyAccess) {
      return u.propertyName.name == 'mounted' &&
          (u.target?.toSource() == 'ref' || u.target?.toSource() == 'this.ref');
    }
    return false;
  }

  void _recordOnDisposeArg(Expression rawArg) {
    final Expression cb = rawArg.unParenthesized;
    // Scan the closure body for `cancelled = true` or `cancelToken.cancel()` / `client.close()` / `controller.abort()`.
    final _CancelActionFinder finder = _CancelActionFinder();
    cb.accept(finder);
    cancelFlagNames.addAll(finder.assignedFlagNames);
    epochVarNames.addAll(finder.epochVarNames);
    abortTokenNames.addAll(finder.abortedTokenNames);
  }

  ({bool safeInThen, bool safeInElse}) _evalCancelGuard(
    Expression expr,
    AstNode scopeRoot,
  ) {
    final Expression u = expr.unParenthesized;
    if (u is PrefixExpression && u.operator.lexeme == '!') {
      final inner = _evalCancelGuard(u.operand, scopeRoot);
      return (safeInThen: inner.safeInElse, safeInElse: inner.safeInThen);
    }
    if (u is BinaryExpression) {
      final String op = u.operator.lexeme;
      if (op == '&&') {
        final l = _evalCancelGuard(u.leftOperand, scopeRoot);
        final r = _evalCancelGuard(u.rightOperand, scopeRoot);
        return (safeInThen: l.safeInThen || r.safeInThen, safeInElse: false);
      }
      if (op == '||') {
        final l = _evalCancelGuard(u.leftOperand, scopeRoot);
        final r = _evalCancelGuard(u.rightOperand, scopeRoot);
        return (safeInThen: false, safeInElse: l.safeInElse || r.safeInElse);
      }
      if (op == '==' || op == '!=') {
        final Expression l = u.leftOperand.unParenthesized;
        final Expression r = u.rightOperand.unParenthesized;
        if (r is BooleanLiteral || l is BooleanLiteral) {
          final Expression sub = r is BooleanLiteral ? l : r;
          final bool b = (r is BooleanLiteral ? r : l as BooleanLiteral).value;
          final inner = _evalCancelGuard(sub, scopeRoot);
          final bool flip = (op == '==' && !b) || (op == '!=' && b);
          return flip
              ? (safeInThen: inner.safeInElse, safeInElse: inner.safeInThen)
              : inner;
        }
        final String combined = '${l.toSource()} ${r.toSource()}';
        final bool isEpochComparison =
            combined.contains('epoch') ||
            combined.contains('Epoch') ||
            combined.contains('generation') ||
            combined.contains('Generation') ||
            combined.contains('serial') ||
            combined.contains('Serial') ||
            combined.contains('ref.read(') ||
            (l is SimpleIdentifier && epochVarNames.contains(l.name)) ||
            (r is SimpleIdentifier && epochVarNames.contains(r.name));
        if (isEpochComparison) {
          return op == '=='
              ? (safeInThen: true, safeInElse: false)
              : (safeInThen: false, safeInElse: true);
        }
      }
    }
    if (u is MethodInvocation && u.methodName.name == 'identical') {
      final List<Expression> args = u.argumentList.arguments
          .whereType<Expression>()
          .toList();
      if (args.length == 2) {
        final RegExp epochIdentRe = RegExp(
          r'(?:epoch|generation|serial|token|snapshot|initial|prev)|ref\.read\(',
          caseSensitive: false,
        );
        final bool hasEpochNameOrSnapshot = args.any((Expression arg) {
          final Expression au = arg.unParenthesized;
          if (epochIdentRe.hasMatch(au.toSource())) {
            return true;
          }
          if (au is SimpleIdentifier && epochVarNames.contains(au.name)) {
            return true;
          }
          return false;
        });
        if (hasEpochNameOrSnapshot) {
          return (safeInThen: true, safeInElse: false);
        }
      }
    }
    if (u is SimpleIdentifier && cancelFlagNames.contains(u.name)) {
      return (safeInThen: false, safeInElse: true);
    }
    if ((u is PrefixedIdentifier || u is PropertyAccess) &&
        abortTokenNames.isNotEmpty) {
      final String s = u.toSource();
      for (final String t in abortTokenNames) {
        if (s == '$t.isCancelled' || s == '$t.aborted') {
          return (safeInThen: false, safeInElse: true);
        }
      }
    }
    return (safeInThen: false, safeInElse: false);
  }

  bool _hasAwaitBetween(AstNode scopeRoot, int afterOffset, int beforeOffset) {
    final AstNode searchRoot = switch (scopeRoot) {
      MethodDeclaration m => m.body,
      FunctionDeclaration f => f.functionExpression.body,
      ConstructorDeclaration c => c.body,
      _ => scopeRoot,
    };
    final _AwaitRangeFinder finder = _AwaitRangeFinder(
      ir,
      afterOffset,
      beforeOffset,
    );
    searchRoot.accept(finder);
    return finder.found;
  }

  bool _isGuardedPostAwaitNode(AstNode node) {
    if (sawCancelledAwait) {
      return true;
    }
    final AstNode scopeRoot = _enclosingExecutableRoot(node);
    for (AstNode? cur = node; cur != null; cur = cur.parent) {
      final AstNode? parent = cur.parent;
      if (parent is FunctionBody ||
          parent is MethodDeclaration ||
          parent is FunctionDeclaration) {
        break;
      }
      if (parent is IfStatement) {
        final ev = _evalCancelGuard(parent.expression, scopeRoot);
        if (identical(cur, parent.expression)) {
          if (parent.elseStatement == null &&
              ir.statementAlwaysExits(parent.thenStatement) &&
              ev.safeInElse &&
              !_hasAwaitBetween(scopeRoot, parent.end, node.offset)) {
            return true;
          }
          if (parent.elseStatement != null &&
              ir.statementAlwaysExits(parent.elseStatement!) &&
              ev.safeInThen &&
              !_hasAwaitBetween(scopeRoot, parent.end, node.offset)) {
            return true;
          }
        }
        if (identical(cur, parent.thenStatement) &&
            ev.safeInThen &&
            !_hasAwaitBetween(scopeRoot, parent.expression.end, node.offset)) {
          return true;
        }
        if (identical(cur, parent.elseStatement) &&
            ev.safeInElse &&
            !_hasAwaitBetween(scopeRoot, parent.expression.end, node.offset)) {
          return true;
        }
      }
      if (parent is ConditionalExpression) {
        final ev = _evalCancelGuard(parent.condition, scopeRoot);
        if (identical(cur, parent.thenExpression) &&
            ev.safeInThen &&
            !_hasAwaitBetween(scopeRoot, parent.condition.end, node.offset)) {
          return true;
        }
        if (identical(cur, parent.elseExpression) &&
            ev.safeInElse &&
            !_hasAwaitBetween(scopeRoot, parent.condition.end, node.offset)) {
          return true;
        }
      }
      if (parent is Block && cur is Statement) {
        for (final Statement stmt in parent.statements) {
          if (identical(stmt, cur)) {
            break;
          }
          if (stmt is IfStatement &&
              !_hasAwaitBetween(scopeRoot, stmt.end, node.offset)) {
            final ev = _evalCancelGuard(stmt.expression, scopeRoot);
            if (stmt.elseStatement == null &&
                ir.statementAlwaysExits(stmt.thenStatement) &&
                ev.safeInElse) {
              return true;
            }
            if (stmt.elseStatement != null &&
                ir.statementAlwaysExits(stmt.elseStatement!) &&
                ev.safeInThen) {
              return true;
            }
          }
        }
      }
    }
    return false;
  }

  @override
  void visitFunctionExpression(FunctionExpression node) {
    // Skip nested closures (onDispose arguments are inspected directly in visitMethodInvocation).
  }

  @override
  void visitAwaitExpression(AwaitExpression node) {
    node.expression.accept(this);
    afterAwait = true;
    bool usesAbortToken = false;
    if (abortTokenNames.isNotEmpty) {
      final String exprSrc = node.expression.toSource();
      for (final String t in abortTokenNames) {
        if (exprSrc.contains(t)) {
          usesAbortToken = true;
          break;
        }
      }
    }
    // Reset per await so an earlier cancelled await never shields a later uncancellable await.
    sawCancelledAwait = usesAbortToken;
  }

  @override
  void visitWhileStatement(WhileStatement node) {
    final bool hasAwaitInLoop = _subtreeContainsAwait(node);
    final bool prev = afterAwait;
    if (hasAwaitInLoop) {
      afterAwait = true;
    }
    node.condition.accept(this);
    node.body.accept(this);
    afterAwait = prev || hasAwaitInLoop;
  }

  @override
  void visitForStatement(ForStatement node) {
    final bool hasAwaitInLoop = _subtreeContainsAwait(node);
    final bool prev = afterAwait;
    if (hasAwaitInLoop) {
      afterAwait = true;
    }
    super.visitForStatement(node);
    afterAwait = prev || hasAwaitInLoop;
  }

  @override
  void visitDoStatement(DoStatement node) {
    final bool hasAwaitInLoop = _subtreeContainsAwait(node);
    final bool prev = afterAwait;
    if (hasAwaitInLoop) {
      afterAwait = true;
    }
    node.body.accept(this);
    node.condition.accept(this);
    afterAwait = prev || hasAwaitInLoop;
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final String targetSrc = node.target?.toSource() ?? '';
    final String name = node.methodName.name;
    final bool isRefTarget =
        targetSrc == 'ref' ||
        targetSrc == 'this.ref' ||
        (node.isCascaded &&
            node.parent is CascadeExpression &&
            (node.parent! as CascadeExpression).target.toSource() == 'ref');
    if (isRefTarget && (name == 'watch' || name == 'listen')) {
      hasWatch = true;
    }
    if (isRefTarget && name == 'onDispose') {
      final List<Expression> args = node.argumentList.arguments
          .whereType<Expression>()
          .toList();
      if (args.isNotEmpty) {
        _recordOnDisposeArg(args.first);
      }
    }
    node.target?.accept(this);
    node.argumentList.accept(this);
    if (afterAwait &&
        (node.target == null || node.target is ThisExpression) &&
        name.startsWith('_') &&
        !_isGuardedPostAwaitNode(node)) {
      postAwaitSelfCalls.add(node);
    }
  }

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    if (_isRefMountedExpr(node) &&
        afterAwait &&
        !_isGuardedPostAwaitNode(node)) {
      postAwaitRefMountedNodes.add(node);
    }
    super.visitPrefixedIdentifier(node);
  }

  @override
  void visitPropertyAccess(PropertyAccess node) {
    if (_isRefMountedExpr(node) &&
        afterAwait &&
        !_isGuardedPostAwaitNode(node)) {
      postAwaitRefMountedNodes.add(node);
    }
    super.visitPropertyAccess(node);
  }
}

class _CancelActionFinder extends RecursiveAstVisitor<void> {
  final Set<String> assignedFlagNames = <String>{};
  final Set<String> epochVarNames = <String>{};
  final Set<String> abortedTokenNames = <String>{};

  @override
  void visitAssignmentExpression(AssignmentExpression node) {
    final Expression lhs = node.leftHandSide.unParenthesized;
    if (lhs is SimpleIdentifier &&
        (lhs.name.toLowerCase().contains('cancel') ||
            lhs.name.toLowerCase().contains('dispos') ||
            lhs.name.toLowerCase().contains('aborted'))) {
      assignedFlagNames.add(lhs.name);
    }
    super.visitAssignmentExpression(node);
  }

  @override
  void visitPrefixExpression(PrefixExpression node) {
    if (node.operator.lexeme == '++') {
      final Expression op = node.operand.unParenthesized;
      if (op is SimpleIdentifier) {
        epochVarNames.add(op.name);
      }
    }
    super.visitPrefixExpression(node);
  }

  @override
  void visitPostfixExpression(PostfixExpression node) {
    if (node.operator.lexeme == '++') {
      final Expression op = node.operand.unParenthesized;
      if (op is SimpleIdentifier) {
        epochVarNames.add(op.name);
      }
    }
    super.visitPostfixExpression(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final String m = node.methodName.name;
    final Expression? t = node.target?.unParenthesized;
    if (t != null && (m == 'abort' || m == 'cancel' || m == 'close')) {
      final String tSrc = t.toSource();
      // Ignore Timer/StreamSubscription cancellation, which does not cancel arbitrary awaited Future work.
      if (!RegExp(
            r'(?:timer|subscription|sub)\b',
            caseSensitive: false,
          ).hasMatch(tSrc) &&
          RegExp(
            r'(?:cancelToken|abort|controller|client|request)\b',
            caseSensitive: false,
          ).hasMatch(tSrc)) {
        abortedTokenNames.add(tSrc);
      }
    }
    super.visitMethodInvocation(node);
  }
}

bool _subtreeContainsAwait(AstNode root) {
  final _AwaitScanner s = _AwaitScanner(root);
  root.accept(s);
  return s.found;
}

class _AwaitScanner extends RecursiveAstVisitor<void> {
  _AwaitScanner(this.root);

  final AstNode root;
  bool found = false;

  @override
  void visitFunctionExpression(FunctionExpression node) {
    if (!identical(node, root)) {
      return;
    }
    super.visitFunctionExpression(node);
  }

  @override
  void visitAwaitExpression(AwaitExpression node) {
    found = true;
  }
}

class _HelperRefMountedFinder extends RecursiveAstVisitor<void> {
  _HelperRefMountedFinder(this.cancelFlagNames);

  final Set<String> cancelFlagNames;
  bool usesRefMounted = false;
  bool hasUnguardedRefMounted = false;

  bool _isGuardedExpr(AstNode node) {
    for (AstNode? cur = node; cur != null; cur = cur.parent) {
      if (cur is FunctionBody || cur is MethodDeclaration) {
        break;
      }
      final AstNode? p = cur.parent;
      final String? condSrc = p is IfStatement
          ? p.expression.toSource()
          : (p is ConditionalExpression ? p.condition.toSource() : null);
      if (condSrc != null &&
          (condSrc.contains('epoch') ||
              condSrc.contains('Epoch') ||
              condSrc.contains('generation') ||
              condSrc.contains('Generation') ||
              condSrc.contains('serial') ||
              condSrc.contains('ref.read(') ||
              cancelFlagNames.any(condSrc.contains))) {
        return true;
      }
    }
    return false;
  }

  @override
  void visitFunctionExpression(FunctionExpression node) {}

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    if (node.prefix.name == 'ref' && node.identifier.name == 'mounted') {
      usesRefMounted = true;
      if (!_isGuardedExpr(node)) {
        hasUnguardedRefMounted = true;
      }
    }
    super.visitPrefixedIdentifier(node);
  }

  @override
  void visitPropertyAccess(PropertyAccess node) {
    if (node.propertyName.name == 'mounted' &&
        (node.target?.toSource() == 'ref' ||
            node.target?.toSource() == 'this.ref')) {
      usesRefMounted = true;
      if (!_isGuardedExpr(node)) {
        hasUnguardedRefMounted = true;
      }
    }
    super.visitPropertyAccess(node);
  }
}

// ---------------------------------------------------------------------------
// 3. unbounded-parallel-io (local array vars, tear-offs, bounded length checks)
// ---------------------------------------------------------------------------

class _DirectNetworkInLoopInspector extends RecursiveAstVisitor<void> {
  _DirectNetworkInLoopInspector(
    this.methodsByName,
    this.topFunctionsByName, [
    AstNode? scopeRoot,
  ]) : localFunctionsByName = _collectLocalFunctions(scopeRoot);

  final Map<String, MethodDeclaration> methodsByName;
  final Map<String, FunctionDeclaration> topFunctionsByName;
  final Map<String, FunctionDeclaration> localFunctionsByName;
  final Set<String> _visitedFns = <String>{};
  MethodInvocation? firstNetworkCall;

  String? firstNetworkTearOffDesc;

  static Map<String, FunctionDeclaration> _collectLocalFunctions(
    AstNode? callOrScopeNode,
  ) {
    final Map<String, FunctionDeclaration> map =
        <String, FunctionDeclaration>{};
    for (AstNode? cur = callOrScopeNode; cur != null; cur = cur.parent) {
      if (cur is Block) {
        for (final Statement s in cur.statements) {
          if (s is FunctionDeclarationStatement) {
            map.putIfAbsent(
              s.functionDeclaration.name.lexeme,
              () => s.functionDeclaration,
            );
          }
        }
      } else if (cur is SwitchMember) {
        for (final Statement s in cur.statements) {
          if (s is FunctionDeclarationStatement) {
            map.putIfAbsent(
              s.functionDeclaration.name.lexeme,
              () => s.functionDeclaration,
            );
          }
        }
      }
      if (cur is MethodDeclaration ||
          cur is ConstructorDeclaration ||
          (cur is FunctionDeclaration && cur.parent is CompilationUnit)) {
        break;
      }
    }
    return map;
  }

  void registerBodyLocalFunctions(FunctionBody body) {
    if (body is BlockFunctionBody) {
      for (final Statement s in body.block.statements) {
        if (s is FunctionDeclarationStatement) {
          localFunctionsByName.putIfAbsent(
            s.functionDeclaration.name.lexeme,
            () => s.functionDeclaration,
          );
        }
      }
    }
  }

  @override
  void visitFunctionExpression(FunctionExpression node) {
    // Do not descend into unrelated nested closures.
  }

  /// [returnsFuture] is the resolved call's verdict: `true` when its static
  /// type is a `Future`, `null` when unresolved (then only the verb list
  /// counts).
  static bool isNetworkTargetMethod(
    Expression target,
    String method, {
    bool? returnsFuture,
  }) {
    final String targetSrc = target.toSource();
    final String? targetType = target.staticType?.element?.name;

    if (targetSrc.contains('Dao') ||
        (targetType != null && targetType.endsWith('Dao'))) {
      return false;
    }
    if (_kDirectHttpVerb.hasMatch(method) &&
        (RegExp(
              r'(^|\.)_?(dio|http|httpClient|client)$',
              caseSensitive: false,
            ).hasMatch(targetSrc) ||
            targetSrc.contains('DioProvider') ||
            targetType == 'Dio' ||
            (targetType != null && targetType.endsWith('Api')))) {
      return true;
    }
    if (targetSrc.contains('fluxerClientProvider') ||
        (targetType != null && targetType.endsWith('Api'))) {
      return true;
    }
    // A resolved Future-returning repository call counts whatever its name
    // (tyne-chat/tyne#994: `deactivate`, a bare `delete`); the verb list stays
    // the fallback for unresolved code.
    if ((targetSrc.endsWith('Repository') ||
            targetSrc.contains('RepositoryProvider)') ||
            (targetType != null && targetType.endsWith('Repository'))) &&
        ((returnsFuture ?? false) || _kRepoNetworkVerb.hasMatch(method))) {
      return true;
    }
    return false;
  }

  /// Whether a resolved call or tear-off returns a `Future`; `null` when its
  /// type is unknown.
  static bool? resolvedReturnsFuture(DartType? type) {
    if (type == null || type is InvalidType || type is DynamicType) {
      return null;
    }
    final DartType ret = type is FunctionType ? type.returnType : type;
    return ret.isDartAsyncFuture || ret.isDartAsyncFutureOr;
  }

  bool _isNetworkCall(MethodInvocation node) {
    final Expression? target = node.target;
    if (target == null) {
      return false;
    }
    return isNetworkTargetMethod(
      target,
      node.methodName.name,
      returnsFuture: resolvedReturnsFuture(node.staticType),
    );
  }

  void inspectCallableName(String name) {
    if (!_visitedFns.add(name)) {
      return;
    }
    final FunctionDeclaration? localFn = localFunctionsByName[name];
    if (localFn != null) {
      registerBodyLocalFunctions(localFn.functionExpression.body);
      localFn.functionExpression.body.accept(this);
      return;
    }
    final MethodDeclaration? m = methodsByName[name];
    if (m != null) {
      registerBodyLocalFunctions(m.body);
      m.body.accept(this);
      return;
    }
    final FunctionDeclaration? f = topFunctionsByName[name];
    if (f != null) {
      registerBodyLocalFunctions(f.functionExpression.body);
      f.functionExpression.body.accept(this);
    }
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (firstNetworkCall != null) {
      return;
    }
    if (_isNetworkCall(node)) {
      firstNetworkCall = node;
      return;
    }
    final Expression? t = node.target;
    if ((t == null || t is ThisExpression) &&
        (localFunctionsByName.containsKey(node.methodName.name) ||
            methodsByName.containsKey(node.methodName.name) ||
            topFunctionsByName.containsKey(node.methodName.name))) {
      node.argumentList.accept(this);
      inspectCallableName(node.methodName.name);
      return;
    }
    super.visitMethodInvocation(node);
  }
}

int? _evalSmallIntBoundExpr(
  Expression expr,
  AstNode scopeRoot,
  Map<String, Expression?> classConstFields,
) {
  final Expression u = expr.unParenthesized;
  if (u is IntegerLiteral) {
    return u.value;
  }
  if (u is SimpleIdentifier) {
    if (classConstFields.containsKey(u.name) &&
        classConstFields[u.name] != null) {
      final Expression init = classConstFields[u.name]!.unParenthesized;
      if (init is IntegerLiteral) {
        return init.value;
      }
    }
    final Expression? localInit = _resolveImmutableLocalInit(u, scopeRoot);
    if (localInit != null && localInit.unParenthesized is IntegerLiteral) {
      return (localInit.unParenthesized as IntegerLiteral).value;
    }
    // A `const` the analyzer resolved, such as a top-level
    // `const int _maxGuildRefreshes = 3;` (tyne-chat/tyne#990). The resolved
    // element is whatever the name means here, so a local or field shadowing
    // the constant is not taken for it; unresolved, nothing is assumed.
    final Element? element = u.element;
    final VariableElement? variable = element is PropertyAccessorElement
        ? element.variable
        : (element is VariableElement ? element : null);
    if (variable != null && variable.isConst) {
      return variable.computeConstantValue()?.toIntValue();
    }
  }
  return null;
}

bool _condEnforcesBoundedLength(
  Expression cond,
  String collExprSrc,
  AstNode scopeRoot,
  Map<String, Expression?> classConstFields, {
  required bool mustBeTrueToProceed,
}) {
  final Expression u = cond.unParenthesized;
  if (u is PrefixExpression && u.operator.lexeme == '!') {
    return _condEnforcesBoundedLength(
      u.operand,
      collExprSrc,
      scopeRoot,
      classConstFields,
      mustBeTrueToProceed: !mustBeTrueToProceed,
    );
  }
  if (u is BinaryExpression) {
    final String op = u.operator.lexeme;
    if (op == '||' && !mustBeTrueToProceed) {
      return _condEnforcesBoundedLength(
            u.leftOperand,
            collExprSrc,
            scopeRoot,
            classConstFields,
            mustBeTrueToProceed: false,
          ) ||
          _condEnforcesBoundedLength(
            u.rightOperand,
            collExprSrc,
            scopeRoot,
            classConstFields,
            mustBeTrueToProceed: false,
          );
    }
    if (op == '&&' && mustBeTrueToProceed) {
      return _condEnforcesBoundedLength(
            u.leftOperand,
            collExprSrc,
            scopeRoot,
            classConstFields,
            mustBeTrueToProceed: true,
          ) ||
          _condEnforcesBoundedLength(
            u.rightOperand,
            collExprSrc,
            scopeRoot,
            classConstFields,
            mustBeTrueToProceed: true,
          );
    }
    final String lSrc = u.leftOperand.toSource();
    final String expectedLen = '$collExprSrc.length';
    if (lSrc == expectedLen) {
      final int? n = _evalSmallIntBoundExpr(
        u.rightOperand,
        scopeRoot,
        classConstFields,
      );
      if (n != null && n >= 0 && n <= _kBoundedBatchLimit) {
        if (!mustBeTrueToProceed && (op == '>' || op == '>=')) {
          return true;
        }
        if (mustBeTrueToProceed && (op == '<=' || op == '<' || op == '==')) {
          return true;
        }
      }
    }
  }
  return false;
}

// ---------------------------------------------------------------------------
// 4. state-and-notifier-dispose (path-aware teardown without read credit)
// ---------------------------------------------------------------------------

String? _ownedDisposableKindFromExpr(Expression? expr) {
  if (expr == null) {
    return null;
  }
  final Expression u = expr.unParenthesized;
  if (u is InstanceCreationExpression) {
    final String typeName = u.constructorName.type.name.lexeme;
    if (_kDisposableCtorTypes.contains(typeName)) {
      return typeName;
    }
  }
  if (u is MethodInvocation) {
    final String method = u.methodName.name;
    final String? targetSrc = u.target?.toSource();
    if (targetSrc == null && _kDisposableCtorTypes.contains(method)) {
      return method;
    }
    if (targetSrc != null && _kDisposableCtorTypes.contains(targetSrc)) {
      return targetSrc;
    }
    if (method == 'listen' && targetSrc != 'ref' && targetSrc != 'this.ref') {
      return 'StreamSubscription';
    }
    if (method == 'listenManual' &&
        (targetSrc == 'ref' || targetSrc == 'this.ref')) {
      return 'ProviderSubscription';
    }
  }
  return null;
}

class _ClassAssignmentAndCollectionScanner extends RecursiveAstVisitor<void> {
  final Map<String, String> ownedFieldKinds = <String, String>{};
  final Map<String, Set<String>> collectionMembers = <String, Set<String>>{};

  @override
  void visitAssignmentExpression(AssignmentExpression node) {
    final Expression lhs = node.leftHandSide.unParenthesized;
    String? fieldName;
    if (lhs is SimpleIdentifier && lhs.name.startsWith('_')) {
      fieldName = lhs.name;
    } else if (lhs is PropertyAccess &&
        lhs.target is ThisExpression &&
        lhs.propertyName.name.startsWith('_')) {
      fieldName = lhs.propertyName.name;
    }
    if (fieldName != null && !ownedFieldKinds.containsKey(fieldName)) {
      final String? kind = _ownedDisposableKindFromExpr(node.rightHandSide);
      if (kind != null) {
        ownedFieldKinds[fieldName] = kind;
      }
    }
    super.visitAssignmentExpression(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (node.methodName.name == 'add' && node.target != null) {
      final Expression? coll = _unwrapCollectionTarget(node.target!);
      final List<Expression> args = node.argumentList.arguments
          .whereType<Expression>()
          .toList();
      if (coll is SimpleIdentifier && args.length == 1) {
        final String? elemName = _extractPrivateFieldName(args.first);
        if (elemName != null) {
          (collectionMembers[coll.name] ??= <String>{}).add(elemName);
        }
      }
    }
    super.visitMethodInvocation(node);
  }

  static Expression? _unwrapCollectionTarget(Expression target) {
    final Expression u = target.unParenthesized;
    if (u is PropertyAccess && u.target is ThisExpression) {
      return u.propertyName;
    }
    return u;
  }

  static String? _extractPrivateFieldName(Expression e) {
    final Expression u = _unwrapExpr(e);
    if (u is SimpleIdentifier && u.name.startsWith('_')) {
      return u.name;
    }
    if (u is PropertyAccess &&
        u.target is ThisExpression &&
        u.propertyName.name.startsWith('_')) {
      return u.propertyName.name;
    }
    return null;
  }
}

class _TeardownPathAnalyzer {
  _TeardownPathAnalyzer(this.methodsByName, this.collectionMembers);

  final Map<String, MethodDeclaration> methodsByName;
  final Map<String, Set<String>> collectionMembers;
  final Set<String> _activeMethods = <String>{};
  final Set<String> cleanedFields = <String>{};
  bool callsSuperDispose = false;

  static const Set<String> _teardownVerbs = <String>{
    'dispose',
    'cancel',
    'close',
    'release',
  };

  void analyzeDispose(MethodDeclaration disposeDecl) {
    cleanedFields.addAll(
      _analyzeBlockOrBody(disposeDecl.body, const <String, String>{}),
    );
  }

  static final RegExp _idempotencyGuardRe = RegExp(
    r'^(?:\s*(?:this\.)?_?(?:is)?(?:[Dd]isposed|[Dd]isposing|[Cc]losed|[Dd]estroyed)\s*|!\s*(?:this\.)?_?(?:is)?(?:[Mm]ounted|[Ii]nitialized|[Aa]ctive|[Oo]pen)\s*)$',
  );

  bool _isIdempotencyGuard(Expression cond) =>
      _idempotencyGuardRe.hasMatch(cond.unParenthesized.toSource());

  String? _resolvePrivateTarget(Expression? expr, Map<String, String> aliases) {
    if (expr == null) {
      return null;
    }
    final Expression u = _unwrapExpr(expr);
    if (u is SimpleIdentifier) {
      if (aliases.containsKey(u.name)) {
        return aliases[u.name];
      }
      if (u.name.startsWith('_')) {
        return u.name;
      }
    }
    if (u is PropertyAccess &&
        u.target is ThisExpression &&
        u.propertyName.name.startsWith('_')) {
      return u.propertyName.name;
    }
    return null;
  }

  String? _nullCheckedPrivateField(
    Expression cond,
    Map<String, String> aliases,
  ) {
    final Expression u = cond.unParenthesized;
    if (u is BinaryExpression && u.operator.lexeme == '!=') {
      final Expression l = u.leftOperand.unParenthesized;
      final Expression r = u.rightOperand.unParenthesized;
      if (r is NullLiteral) {
        return _resolvePrivateTarget(l, aliases);
      }
      if (l is NullLiteral) {
        return _resolvePrivateTarget(r, aliases);
      }
    }
    return null;
  }

  String? _nullEqPrivateField(Expression cond, Map<String, String> aliases) {
    final Expression u = cond.unParenthesized;
    if (u is BinaryExpression && u.operator.lexeme == '==') {
      final Expression l = u.leftOperand.unParenthesized;
      final Expression r = u.rightOperand.unParenthesized;
      if (r is NullLiteral) {
        return _resolvePrivateTarget(l, aliases);
      }
      if (l is NullLiteral) {
        return _resolvePrivateTarget(r, aliases);
      }
    }
    return null;
  }

  Set<String> _analyzeBlockOrBody(AstNode node, Map<String, String> aliasesIn) {
    final flow = _analyzeStmtFlow(node, aliasesIn);
    final List<Set<String>> outcomes = <Set<String>>[
      if (flow.fallsThrough) flow.fallCleaned,
      ...flow.earlyExits,
    ];
    if (outcomes.isEmpty) {
      return <String>{};
    }
    Set<String> out = Set<String>.of(outcomes.first);
    for (int i = 1; i < outcomes.length; i++) {
      out = out.intersection(outcomes[i]);
    }
    return out;
  }

  ({bool fallsThrough, Set<String> fallCleaned, List<Set<String>> earlyExits})
  _analyzeStmtFlow(AstNode node, Map<String, String> aliasesIn) {
    final Map<String, String> aliases = Map<String, String>.of(aliasesIn);
    if (node is BlockFunctionBody) {
      return _analyzeStatementListFlow(node.block.statements, aliases);
    }
    if (node is ExpressionFunctionBody) {
      return (
        fallsThrough: true,
        fallCleaned: _analyzeExpr(node.expression, aliases),
        earlyExits: const <Set<String>>[],
      );
    }
    if (node is Block) {
      return _analyzeStatementListFlow(node.statements, aliases);
    }
    if (node is ExpressionStatement) {
      if (node.expression is ThrowExpression) {
        return (
          fallsThrough: false,
          fallCleaned: const <String>{},
          earlyExits: <Set<String>>[_analyzeExpr(node.expression, aliases)],
        );
      }
      return (
        fallsThrough: true,
        fallCleaned: _analyzeExpr(node.expression, aliases),
        earlyExits: const <Set<String>>[],
      );
    }
    if (node is ReturnStatement) {
      final Set<String> retCleaned = node.expression != null
          ? _analyzeExpr(node.expression!, aliases)
          : <String>{};
      return (
        fallsThrough: false,
        fallCleaned: const <String>{},
        earlyExits: <Set<String>>[retCleaned],
      );
    }
    if (node is IfStatement) {
      final Set<String> condCleaned = _analyzeExpr(node.expression, aliases);
      final thenFlow = _analyzeStmtFlow(node.thenStatement, aliases);
      if (node.elseStatement != null) {
        final elseFlow = _analyzeStmtFlow(node.elseStatement!, aliases);
        final List<Set<String>> exits = <Set<String>>[
          for (final Set<String> ex in thenFlow.earlyExits)
            <String>{...condCleaned, ...ex},
          for (final Set<String> ex in elseFlow.earlyExits)
            <String>{...condCleaned, ...ex},
        ];
        if (!thenFlow.fallsThrough && !elseFlow.fallsThrough) {
          return (
            fallsThrough: false,
            fallCleaned: const <String>{},
            earlyExits: exits,
          );
        }
        if (thenFlow.fallsThrough && elseFlow.fallsThrough) {
          return (
            fallsThrough: true,
            fallCleaned: <String>{
              ...condCleaned,
              ...thenFlow.fallCleaned.intersection(elseFlow.fallCleaned),
            },
            earlyExits: exits,
          );
        }
        return (
          fallsThrough: true,
          fallCleaned: <String>{
            ...condCleaned,
            ...(thenFlow.fallsThrough
                ? thenFlow.fallCleaned
                : elseFlow.fallCleaned),
          },
          earlyExits: exits,
        );
      }

      // Single-branch `if`: handle exiting early returns and null-checked cleanup.
      final List<Set<String>> exits = <Set<String>>[];
      if (thenFlow.earlyExits.isNotEmpty) {
        if (thenFlow.fallsThrough || !_isIdempotencyGuard(node.expression)) {
          final String? eqNullField = !thenFlow.fallsThrough
              ? _nullEqPrivateField(node.expression, aliases)
              : null;
          for (final Set<String> ex in thenFlow.earlyExits) {
            exits.add(<String>{...condCleaned, ...ex, ?eqNullField});
          }
        }
      }
      final Set<String> fallCleaned = <String>{...condCleaned};
      if (thenFlow.fallsThrough) {
        final String? checkedField = _nullCheckedPrivateField(
          node.expression,
          aliases,
        );
        if (checkedField != null &&
            thenFlow.fallCleaned.contains(checkedField)) {
          fallCleaned.add(checkedField);
        }
      }
      return (fallsThrough: true, fallCleaned: fallCleaned, earlyExits: exits);
    }
    if (node is TryStatement) {
      final bodyFlow = _analyzeStmtFlow(node.body, aliases);
      final Set<String> finCleaned = node.finallyBlock != null
          ? _analyzeBlockOrBody(node.finallyBlock!, aliases)
          : const <String>{};
      return (
        fallsThrough: bodyFlow.fallsThrough,
        fallCleaned: bodyFlow.fallsThrough
            ? <String>{...bodyFlow.fallCleaned, ...finCleaned}
            : const <String>{},
        earlyExits: <Set<String>>[
          for (final Set<String> ex in bodyFlow.earlyExits)
            <String>{...ex, ...finCleaned},
        ],
      );
    }
    if (node is ForStatement) {
      final ForLoopParts parts = node.forLoopParts;
      final Set<String> cleaned = <String>{};
      if (parts is ForEachPartsWithDeclaration) {
        final String? collName = _resolvePrivateTarget(parts.iterable, aliases);
        final String varName = parts.loopVariable.name.lexeme;
        if (collName != null && collectionMembers.containsKey(collName)) {
          final Set<String> bodyCleaned = _analyzeBlockOrBody(
            node.body,
            <String, String>{...aliases, varName: '__ELEMENT_OF_$collName'},
          );
          if (bodyCleaned.contains('__ELEMENT_OF_$collName')) {
            cleaned.addAll(collectionMembers[collName]!);
          }
        }
      }
      return (
        fallsThrough: true,
        fallCleaned: cleaned,
        earlyExits: const <Set<String>>[],
      );
    }
    return const (
      fallsThrough: true,
      fallCleaned: <String>{},
      earlyExits: <Set<String>>[],
    );
  }

  ({bool fallsThrough, Set<String> fallCleaned, List<Set<String>> earlyExits})
  _analyzeStatementListFlow(
    NodeList<Statement> stmts,
    Map<String, String> aliases,
  ) {
    final Set<String> curCleaned = <String>{};
    final List<Set<String>> exits = <Set<String>>[];
    for (final Statement s in stmts) {
      if (s is VariableDeclarationStatement) {
        for (final VariableDeclaration v in s.variables.variables) {
          if (v.initializer != null) {
            curCleaned.addAll(_analyzeExpr(v.initializer!, aliases));
            final String? target = _resolvePrivateTarget(
              v.initializer,
              aliases,
            );
            if (target != null) {
              aliases[v.name.lexeme] = target;
            }
          }
        }
        continue;
      }
      final res = _analyzeStmtFlow(s, aliases);
      for (final Set<String> ex in res.earlyExits) {
        exits.add(<String>{...curCleaned, ...ex});
      }
      curCleaned.addAll(res.fallCleaned);
      if (!res.fallsThrough) {
        return (
          fallsThrough: false,
          fallCleaned: const <String>{},
          earlyExits: exits,
        );
      }
    }
    return (fallsThrough: true, fallCleaned: curCleaned, earlyExits: exits);
  }

  Set<String> _analyzeExpr(Expression expr, Map<String, String> aliases) {
    final Set<String> cleaned = <String>{};
    final Expression u = expr.unParenthesized;
    if (u is CascadeExpression) {
      final String? rootField = _resolvePrivateTarget(u.target, aliases);
      for (final Expression sec in u.cascadeSections) {
        if (sec is MethodInvocation &&
            _teardownVerbs.contains(sec.methodName.name) &&
            rootField != null) {
          cleaned.add(rootField);
        } else {
          cleaned.addAll(_analyzeExpr(sec, aliases));
        }
      }
      return cleaned;
    }
    if (u is AssignmentExpression) {
      cleaned.addAll(_analyzeExpr(u.rightHandSide, aliases));
      return cleaned;
    }
    if (u is PostfixExpression ||
        u is PrefixExpression ||
        u is AwaitExpression) {
      final Expression inner = u is PostfixExpression
          ? u.operand
          : (u is PrefixExpression
                ? u.operand
                : (u as AwaitExpression).expression);
      return _analyzeExpr(inner, aliases);
    }
    if (u is MethodInvocation) {
      final String name = u.methodName.name;
      final List<Expression> posArgs = u.argumentList.arguments
          .whereType<Expression>()
          .toList();
      if (u.target is SuperExpression && name == 'dispose') {
        callsSuperDispose = true;
      }
      if (name == 'unawaited' && u.target == null && posArgs.length == 1) {
        cleaned.addAll(_analyzeExpr(posArgs.first, aliases));
        return cleaned;
      }
      if (_teardownVerbs.contains(name)) {
        if (u.target != null) {
          final String? root = _resolvePrivateTarget(u.target, aliases);
          if (root != null) {
            cleaned.add(root);
          }
        }
      }
      if (name == 'disposeAll') {
        final String? coll = _resolvePrivateTarget(u.target, aliases);
        if (coll != null && collectionMembers.containsKey(coll)) {
          cleaned.addAll(collectionMembers[coll]!);
        }
      }
      if ((name == 'disposeSafe' || name == 'cancelSafe') &&
          posArgs.length == 1) {
        final String? root = _resolvePrivateTarget(posArgs.first, aliases);
        if (root != null) {
          cleaned.add(root);
        }
      }
      if ((u.target == null || u.target is ThisExpression) &&
          methodsByName.containsKey(name) &&
          _activeMethods.add(name)) {
        final MethodDeclaration m = methodsByName[name]!;
        final Map<String, String> calleeAliases = <String, String>{};
        final NodeList<FormalParameter>? params = m.parameters?.parameters;
        if (params != null) {
          for (int i = 0; i < params.length && i < posArgs.length; i++) {
            final String? pName = params[i].name?.lexeme;
            final String? argField = _resolvePrivateTarget(posArgs[i], aliases);
            if (pName != null && argField != null) {
              calleeAliases[pName] = argField;
            }
          }
        }
        cleaned.addAll(_analyzeBlockOrBody(m.body, calleeAliases));
        _activeMethods.remove(name);
      }
      if (u.target != null && name != 'unawaited') {
        cleaned.addAll(_analyzeExpr(u.target!, aliases));
      }
      for (final Argument arg in u.argumentList.arguments) {
        final Expression? e = arg is NamedArgument
            ? arg.argumentExpression
            : (arg is Expression ? arg : null);
        if (e != null) {
          cleaned.addAll(_analyzeExpr(e, aliases));
        }
      }
      return cleaned;
    }
    return cleaned;
  }
}

// ---------------------------------------------------------------------------
// 5. synced-field-adapter-wholesale (wire type & dataflow from wireSubMessage)
// ---------------------------------------------------------------------------

bool _blockPassesVarToMergeFromMessage(
  FunctionBody body,
  String wireParamName,
  Map<String, MethodDeclaration> methods,
  Map<String, FunctionDeclaration> topFunctions, {
  Set<String>? visitedHelpers,
}) {
  final _MergeFlowInspector insp = _MergeFlowInspector(
    body,
    <String>{wireParamName},
    methods,
    topFunctions,
    visitedHelpers ?? <String>{},
  );
  body.accept(insp);
  return insp.mergedAllPaths;
}

class _MergeFlowInspector extends RecursiveAstVisitor<void> {
  _MergeFlowInspector(
    this.rootBody,
    this.taintedVars,
    this.methods,
    this.topFunctions,
    this.visitedHelpers,
  );

  final FunctionBody rootBody;
  final Set<String> taintedVars;
  final Set<String> mergedVars = <String>{};
  final Map<String, MethodDeclaration> methods;
  final Map<String, FunctionDeclaration> topFunctions;
  final Set<String> visitedHelpers;
  final Map<String, bool> _delegatingMergeCache = <String, bool>{};
  bool sawMergeFromMessage = false;
  bool sawUnmergedPushReturn = false;

  @override
  void visitFunctionExpression(FunctionExpression node) {
    if (!identical(node.body, rootBody)) {
      return;
    }
    super.visitFunctionExpression(node);
  }

  @override
  void visitFunctionDeclarationStatement(FunctionDeclarationStatement node) {}

  bool get mergedAllPaths => sawMergeFromMessage && !sawUnmergedPushReturn;

  String? _rootIdentName(Expression e) {
    final Expression u = _unwrapExpr(e);
    if (u is SimpleIdentifier) {
      return u.name;
    }
    if (u is AsExpression) {
      return _rootIdentName(u.expression);
    }
    if (u is PostfixExpression && u.operator.lexeme == '!') {
      return _rootIdentName(u.operand);
    }
    if (u is CascadeExpression) {
      return _rootIdentName(u.target);
    }
    return null;
  }

  bool _isPureWireGuardForArm(Expression cond, {required bool isThenArm}) {
    final Expression c = cond.unParenthesized;
    if (c is BinaryExpression &&
        (c.operator.lexeme == '!=' || c.operator.lexeme == '==')) {
      final Expression l = c.leftOperand.unParenthesized;
      final Expression r = c.rightOperand.unParenthesized;
      final bool hasCheckedVar =
          (l is SimpleIdentifier &&
              taintedVars.contains(l.name) &&
              r is NullLiteral) ||
          (r is SimpleIdentifier &&
              taintedVars.contains(r.name) &&
              l is NullLiteral);
      if (hasCheckedVar) {
        return isThenArm
            ? c.operator.lexeme == '!='
            : c.operator.lexeme == '==';
      }
    } else if (c is IsExpression) {
      final Expression target = c.expression.unParenthesized;
      if (target is SimpleIdentifier && taintedVars.contains(target.name)) {
        final bool matchThen = c.notOperator == null;
        return isThenArm ? matchThen : !matchThen;
      }
    }
    return false;
  }

  bool _isUnconditionalOrPureWireGuardBranch(AstNode node) {
    for (AstNode? cur = node; cur != null; cur = cur.parent) {
      if (identical(cur, rootBody)) {
        break;
      }
      final AstNode? p = cur.parent;
      if (p is ConditionalExpression) {
        if (identical(cur, p.thenExpression) &&
            !_isPureWireGuardForArm(p.condition, isThenArm: true)) {
          return false;
        }
        if (identical(cur, p.elseExpression) &&
            !_isPureWireGuardForArm(p.condition, isThenArm: false)) {
          return false;
        }
      } else if (p is IfStatement) {
        if (identical(cur, p.thenStatement) &&
            !_isPureWireGuardForArm(p.expression, isThenArm: true)) {
          return false;
        }
        if (identical(cur, p.elseStatement) &&
            !_isPureWireGuardForArm(p.expression, isThenArm: false)) {
          return false;
        }
      }
    }
    return true;
  }

  bool _exprIsMergedCascade(Expression e) {
    final Expression u = _unwrapExpr(e);
    if (u is! CascadeExpression) {
      return false;
    }
    for (final Expression sec in u.cascadeSections) {
      if (sec is MethodInvocation &&
          sec.methodName.name == 'mergeFromMessage') {
        final List<Expression> args = sec.argumentList.arguments
            .whereType<Expression>()
            .toList();
        if (_exprUsesTaintedVar(u.target) ||
            (args.isNotEmpty && _exprUsesTaintedVar(args.first))) {
          return true;
        }
      }
    }
    return false;
  }

  bool _exprIsMergedResult(Expression e) {
    final Expression u = _unwrapExpr(e);
    if (u is SimpleIdentifier) {
      return mergedVars.contains(u.name);
    }
    if (u is AsExpression) {
      return _exprIsMergedResult(u.expression);
    }
    if (u is PostfixExpression && u.operator.lexeme == '!') {
      return _exprIsMergedResult(u.operand);
    }
    if (u is BinaryExpression && u.operator.lexeme == '??') {
      return _exprIsMergedResult(u.leftOperand);
    }
    if (u is CascadeExpression) {
      return _exprIsMergedCascade(u) || _exprIsMergedResult(u.target);
    }
    if (u is ConditionalExpression) {
      if (_isPureWireGuardForArm(u.condition, isThenArm: true)) {
        return _exprIsMergedResult(u.thenExpression);
      }
      if (_isPureWireGuardForArm(u.condition, isThenArm: false)) {
        return _exprIsMergedResult(u.elseExpression);
      }
      return _exprIsMergedResult(u.thenExpression) &&
          _exprIsMergedResult(u.elseExpression);
    }
    if (u is MethodInvocation &&
        (u.target == null || u.target is ThisExpression)) {
      return _delegatingCallMergesTaintedArg(u) ||
          _delegatingCallReturnsMergedArg(u);
    }
    return false;
  }

  bool _delegatingCallReturnsMergedArg(MethodInvocation node) {
    final String mName = node.methodName.name;
    FunctionBody? calleeBody;
    NodeList<FormalParameter>? params;
    if (methods.containsKey(mName)) {
      calleeBody = methods[mName]!.body;
      params = methods[mName]!.parameters?.parameters;
    } else if (topFunctions.containsKey(mName)) {
      calleeBody = topFunctions[mName]!.functionExpression.body;
      params = topFunctions[mName]!.functionExpression.parameters?.parameters;
    }
    if (calleeBody == null || params == null) {
      return false;
    }
    final List<FormalParameter> posParams = params
        .where((FormalParameter p) => !p.isNamed)
        .toList();
    int posIdx = 0;
    for (final Argument rawArg in node.argumentList.arguments) {
      Expression? argExpr;
      String? paramName;
      if (rawArg is NamedArgument) {
        argExpr = rawArg.argumentExpression;
        final String argName = rawArg.name.lexeme;
        for (final FormalParameter p in params) {
          if (p.isNamed && p.name?.lexeme == argName) {
            paramName = argName;
            break;
          }
        }
      } else if (rawArg is Expression) {
        argExpr = rawArg;
        if (posIdx < posParams.length) {
          paramName = posParams[posIdx].name?.lexeme;
        }
        posIdx++;
      }
      if (argExpr == null || paramName == null) {
        continue;
      }
      if (!_exprIsMergedResult(argExpr)) {
        continue;
      }
      final _HelperReturnsParamInspector retInsp = _HelperReturnsParamInspector(
        calleeBody,
        paramName,
      );
      calleeBody.accept(retInsp);
      if (retInsp.alwaysReturnsParam) {
        return true;
      }
    }
    return false;
  }

  bool _delegatingCallMergesTaintedArg(MethodInvocation node) {
    final String mName = node.methodName.name;
    FunctionBody? calleeBody;
    NodeList<FormalParameter>? params;
    if (methods.containsKey(mName)) {
      calleeBody = methods[mName]!.body;
      params = methods[mName]!.parameters?.parameters;
    } else if (topFunctions.containsKey(mName)) {
      calleeBody = topFunctions[mName]!.functionExpression.body;
      params = topFunctions[mName]!.functionExpression.parameters?.parameters;
    }
    if (calleeBody == null || params == null) {
      return false;
    }
    final List<FormalParameter> posParams = params
        .where((FormalParameter p) => !p.isNamed)
        .toList();
    int posIdx = 0;
    for (final Argument rawArg in node.argumentList.arguments) {
      Expression? argExpr;
      String? paramName;
      if (rawArg is NamedArgument) {
        argExpr = rawArg.argumentExpression;
        final String argName = rawArg.name.lexeme;
        for (final FormalParameter p in params) {
          if (p.isNamed && p.name?.lexeme == argName) {
            paramName = argName;
            break;
          }
        }
      } else if (rawArg is Expression) {
        argExpr = rawArg;
        if (posIdx < posParams.length) {
          paramName = posParams[posIdx].name?.lexeme;
        }
        posIdx++;
      }
      if (argExpr == null || paramName == null) {
        continue;
      }
      if (!_exprUsesTaintedVar(argExpr)) {
        continue;
      }
      final String cacheKey = '$mName:$paramName';
      final bool? cached = _delegatingMergeCache[cacheKey];
      if (cached != null) {
        if (cached) {
          return true;
        }
        continue;
      }
      if (!visitedHelpers.add(cacheKey)) {
        continue;
      }
      final bool merged = _blockPassesVarToMergeFromMessage(
        calleeBody,
        paramName,
        methods,
        topFunctions,
        visitedHelpers: visitedHelpers,
      );
      _delegatingMergeCache[cacheKey] = merged;
      if (merged) {
        return true;
      }
    }
    return false;
  }

  bool _exprUsesTaintedVar(Expression e) {
    final Expression u = _unwrapExpr(e);
    if (u is SimpleIdentifier) {
      return taintedVars.contains(u.name);
    }
    if (u is AsExpression) {
      return _exprUsesTaintedVar(u.expression);
    }
    if (u is PostfixExpression) {
      return _exprUsesTaintedVar(u.operand);
    }
    if (u is CascadeExpression) {
      return _exprUsesTaintedVar(u.target);
    }
    if (u is ConditionalExpression) {
      return _exprUsesTaintedVar(u.thenExpression) ||
          _exprUsesTaintedVar(u.elseExpression);
    }
    if (u is MethodInvocation) {
      final Expression? t = u.realTarget ?? u.target;
      if (t != null && _exprUsesTaintedVar(t)) {
        return true;
      }
    }
    return false;
  }

  @override
  void visitVariableDeclaration(VariableDeclaration node) {
    if (node.initializer != null) {
      if (_exprUsesTaintedVar(node.initializer!)) {
        taintedVars.add(node.name.lexeme);
      }
      if (_exprIsMergedResult(node.initializer!)) {
        mergedVars.add(node.name.lexeme);
      }
    }
    super.visitVariableDeclaration(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (node.methodName.name == 'mergeFromMessage') {
      final List<Expression> args = node.argumentList.arguments
          .whereType<Expression>()
          .toList();
      final Expression? target = node.realTarget ?? node.target;
      final bool argTainted =
          args.isNotEmpty && _exprUsesTaintedVar(args.first);
      final bool targetTainted = target != null && _exprUsesTaintedVar(target);
      if (argTainted || targetTainted) {
        sawMergeFromMessage = true;
        final String? targetName = target != null
            ? _rootIdentName(target)
            : null;
        if (targetName != null && _isUnconditionalOrPureWireGuardBranch(node)) {
          mergedVars.add(targetName);
        }
      }
    } else if (node.target == null || node.target is ThisExpression) {
      if (_delegatingCallMergesTaintedArg(node)) {
        sawMergeFromMessage = true;
      }
    }
    super.visitMethodInvocation(node);
  }

  bool _isUnderNullWireGuard(AstNode node) {
    for (AstNode? cur = node; cur != null; cur = cur.parent) {
      if (cur is FunctionBody) {
        break;
      }
      final AstNode? p = cur.parent;
      if (p is IfStatement && identical(cur, p.thenStatement)) {
        final String cond = p.expression.toSource();
        if (taintedVars.any((String v) => cond.contains('$v == null'))) {
          return true;
        }
      }
    }
    return false;
  }

  @override
  void visitExpressionFunctionBody(ExpressionFunctionBody node) {
    super.visitExpressionFunctionBody(node);
    if (!_exprIsMergedResult(node.expression)) {
      sawUnmergedPushReturn = true;
    }
  }

  @override
  void visitReturnStatement(ReturnStatement node) {
    super.visitReturnStatement(node);
    if (node.expression == null) {
      return;
    }
    if (_exprIsMergedResult(node.expression!)) {
      return;
    }
    if (!_isUnderNullWireGuard(node)) {
      sawUnmergedPushReturn = true;
    }
  }
}

class _NonNullReturnFinder extends RecursiveAstVisitor<void> {
  _NonNullReturnFinder(this.paramName);

  final String paramName;
  bool hasNonNullWireReturn = false;

  @override
  void visitFunctionExpression(FunctionExpression node) {}

  @override
  void visitExpressionFunctionBody(ExpressionFunctionBody node) {
    final Expression u = node.expression.unParenthesized;
    if (u is! NullLiteral && u.toSource().contains(paramName)) {
      hasNonNullWireReturn = true;
    }
  }

  @override
  void visitReturnStatement(ReturnStatement node) {
    final Expression? e = node.expression?.unParenthesized;
    if (e != null && e is! NullLiteral && e.toSource().contains(paramName)) {
      hasNonNullWireReturn = true;
    }
    super.visitReturnStatement(node);
  }
}

// ---------------------------------------------------------------------------
// 6. gateway-parse-skips-and-isolate (all-path catch analysis)
// ---------------------------------------------------------------------------

({
  bool fallsThrough,
  bool reportedOnFallthrough,
  bool allExitsValid,
  bool mayBreak,
  bool reportedOnBreak,
  bool mayContinue,
  bool reportedOnContinue,
})
_analyzeCatchStmt(
  Statement stmt, {
  required bool reportedIn,
  bool inLoop = false,
  bool inSwitch = false,
}) {
  if (stmt is Block) {
    bool curReported = reportedIn;
    bool mayBreak = false;
    bool reportedOnBreak = true;
    bool mayContinue = false;
    bool reportedOnContinue = true;
    for (final Statement s in stmt.statements) {
      final res = _analyzeCatchStmt(
        s,
        reportedIn: curReported,
        inLoop: inLoop,
        inSwitch: inSwitch,
      );
      if (!res.allExitsValid) {
        return const (
          fallsThrough: false,
          reportedOnFallthrough: false,
          allExitsValid: false,
          mayBreak: false,
          reportedOnBreak: false,
          mayContinue: false,
          reportedOnContinue: false,
        );
      }
      if (res.mayBreak) {
        mayBreak = true;
        reportedOnBreak = reportedOnBreak && res.reportedOnBreak;
      }
      if (res.mayContinue) {
        mayContinue = true;
        reportedOnContinue = reportedOnContinue && res.reportedOnContinue;
      }
      curReported = res.reportedOnFallthrough;
      if (!res.fallsThrough) {
        return (
          fallsThrough: false,
          reportedOnFallthrough: true,
          allExitsValid: true,
          mayBreak: mayBreak,
          reportedOnBreak: reportedOnBreak,
          mayContinue: mayContinue,
          reportedOnContinue: reportedOnContinue,
        );
      }
    }
    return (
      fallsThrough: true,
      reportedOnFallthrough: curReported,
      allExitsValid: true,
      mayBreak: mayBreak,
      reportedOnBreak: reportedOnBreak,
      mayContinue: mayContinue,
      reportedOnContinue: reportedOnContinue,
    );
  }
  if (stmt is IfStatement) {
    final thenRes = _analyzeCatchStmt(
      stmt.thenStatement,
      reportedIn: reportedIn,
      inLoop: inLoop,
      inSwitch: inSwitch,
    );
    if (!thenRes.allExitsValid) {
      return const (
        fallsThrough: false,
        reportedOnFallthrough: false,
        allExitsValid: false,
        mayBreak: false,
        reportedOnBreak: false,
        mayContinue: false,
        reportedOnContinue: false,
      );
    }
    if (stmt.elseStatement == null) {
      return (
        fallsThrough: true,
        reportedOnFallthrough: thenRes.fallsThrough
            ? (reportedIn && thenRes.reportedOnFallthrough)
            : reportedIn,
        allExitsValid: true,
        mayBreak: thenRes.mayBreak,
        reportedOnBreak: thenRes.reportedOnBreak,
        mayContinue: thenRes.mayContinue,
        reportedOnContinue: thenRes.reportedOnContinue,
      );
    }
    final elseRes = _analyzeCatchStmt(
      stmt.elseStatement!,
      reportedIn: reportedIn,
      inLoop: inLoop,
      inSwitch: inSwitch,
    );
    if (!elseRes.allExitsValid) {
      return const (
        fallsThrough: false,
        reportedOnFallthrough: false,
        allExitsValid: false,
        mayBreak: false,
        reportedOnBreak: false,
        mayContinue: false,
        reportedOnContinue: false,
      );
    }
    final bool mayBreak = thenRes.mayBreak || elseRes.mayBreak;
    final bool reportedOnBreak =
        (!thenRes.mayBreak || thenRes.reportedOnBreak) &&
        (!elseRes.mayBreak || elseRes.reportedOnBreak);
    final bool mayContinue = thenRes.mayContinue || elseRes.mayContinue;
    final bool reportedOnContinue =
        (!thenRes.mayContinue || thenRes.reportedOnContinue) &&
        (!elseRes.mayContinue || elseRes.reportedOnContinue);
    final bool fallsThrough = thenRes.fallsThrough || elseRes.fallsThrough;
    if (!fallsThrough) {
      return (
        fallsThrough: false,
        reportedOnFallthrough: true,
        allExitsValid: true,
        mayBreak: mayBreak,
        reportedOnBreak: reportedOnBreak,
        mayContinue: mayContinue,
        reportedOnContinue: reportedOnContinue,
      );
    }
    final bool rep =
        (!thenRes.fallsThrough || thenRes.reportedOnFallthrough) &&
        (!elseRes.fallsThrough || elseRes.reportedOnFallthrough);
    return (
      fallsThrough: true,
      reportedOnFallthrough: rep,
      allExitsValid: true,
      mayBreak: mayBreak,
      reportedOnBreak: reportedOnBreak,
      mayContinue: mayContinue,
      reportedOnContinue: reportedOnContinue,
    );
  }
  if (stmt is SwitchStatement) {
    bool hasCatchAll = false;
    bool anyFallsThrough = false;
    bool allFallthroughReported = true;
    bool mayContinue = false;
    bool reportedOnContinue = true;
    for (final SwitchMember m in stmt.members) {
      if (m is SwitchDefault) {
        hasCatchAll = true;
      } else if (m is SwitchPatternCase &&
          m.guardedPattern.whenClause == null &&
          m.guardedPattern.pattern is WildcardPattern) {
        hasCatchAll = true;
      }
      bool memberReported = reportedIn;
      bool exited = false;
      for (final Statement ms in m.statements) {
        final r = _analyzeCatchStmt(
          ms,
          reportedIn: memberReported,
          inLoop: inLoop,
          inSwitch: true,
        );
        if (!r.allExitsValid) {
          return const (
            fallsThrough: false,
            reportedOnFallthrough: false,
            allExitsValid: false,
            mayBreak: false,
            reportedOnBreak: false,
            mayContinue: false,
            reportedOnContinue: false,
          );
        }
        if (r.mayBreak) {
          anyFallsThrough = true;
          allFallthroughReported = allFallthroughReported && r.reportedOnBreak;
        }
        if (r.mayContinue) {
          mayContinue = true;
          reportedOnContinue = reportedOnContinue && r.reportedOnContinue;
        }
        memberReported = r.reportedOnFallthrough;
        if (!r.fallsThrough) {
          exited = true;
          break;
        }
      }
      if (!exited) {
        anyFallsThrough = true;
        allFallthroughReported = allFallthroughReported && memberReported;
      }
    }
    if (!hasCatchAll) {
      return (
        fallsThrough: true,
        reportedOnFallthrough: reportedIn && allFallthroughReported,
        allExitsValid: true,
        mayBreak: false,
        reportedOnBreak: true,
        mayContinue: mayContinue,
        reportedOnContinue: reportedOnContinue,
      );
    }
    return (
      fallsThrough: anyFallsThrough,
      reportedOnFallthrough: !anyFallsThrough || allFallthroughReported,
      allExitsValid: true,
      mayBreak: false,
      reportedOnBreak: true,
      mayContinue: mayContinue,
      reportedOnContinue: reportedOnContinue,
    );
  }
  if (stmt is ForStatement || stmt is WhileStatement || stmt is DoStatement) {
    final Statement loopBody = stmt is ForStatement
        ? stmt.body
        : (stmt is WhileStatement ? stmt.body : (stmt as DoStatement).body);
    final bodyRes = _analyzeCatchStmt(
      loopBody,
      reportedIn: reportedIn,
      inLoop: true,
    );
    if (!bodyRes.allExitsValid) {
      return const (
        fallsThrough: false,
        reportedOnFallthrough: false,
        allExitsValid: false,
        mayBreak: false,
        reportedOnBreak: false,
        mayContinue: false,
        reportedOnContinue: false,
      );
    }
    final bool postLoopReported =
        reportedIn &&
        (!bodyRes.fallsThrough || bodyRes.reportedOnFallthrough) &&
        (!bodyRes.mayBreak || bodyRes.reportedOnBreak) &&
        (!bodyRes.mayContinue || bodyRes.reportedOnContinue);
    return (
      fallsThrough: true,
      reportedOnFallthrough: postLoopReported,
      allExitsValid: true,
      mayBreak: false,
      reportedOnBreak: true,
      mayContinue: false,
      reportedOnContinue: true,
    );
  }
  if (stmt is ExpressionStatement) {
    if (stmt.expression is ThrowExpression ||
        stmt.expression is RethrowExpression) {
      return const (
        fallsThrough: false,
        reportedOnFallthrough: true,
        allExitsValid: true,
        mayBreak: false,
        reportedOnBreak: true,
        mayContinue: false,
        reportedOnContinue: true,
      );
    }
    final bool nowReported =
        reportedIn ||
        stmt.expression.toSource().contains('ForkGatewayParseSkips.report(');
    return (
      fallsThrough: true,
      reportedOnFallthrough: nowReported,
      allExitsValid: true,
      mayBreak: false,
      reportedOnBreak: true,
      mayContinue: false,
      reportedOnContinue: true,
    );
  }
  if (stmt is ReturnStatement) {
    final bool ok = reportedIn || stmt.toSource().contains('parseError:');
    return (
      fallsThrough: false,
      reportedOnFallthrough: ok,
      allExitsValid: ok,
      mayBreak: false,
      reportedOnBreak: true,
      mayContinue: false,
      reportedOnContinue: true,
    );
  }
  if (stmt is BreakStatement) {
    if (stmt.label == null && (inLoop || inSwitch)) {
      return (
        fallsThrough: false,
        reportedOnFallthrough: true,
        allExitsValid: true,
        mayBreak: true,
        reportedOnBreak: reportedIn,
        mayContinue: false,
        reportedOnContinue: true,
      );
    }
    return (
      fallsThrough: false,
      reportedOnFallthrough: reportedIn,
      allExitsValid: reportedIn,
      mayBreak: false,
      reportedOnBreak: true,
      mayContinue: false,
      reportedOnContinue: true,
    );
  }
  if (stmt is ContinueStatement) {
    if (stmt.label == null && inLoop) {
      return (
        fallsThrough: false,
        reportedOnFallthrough: true,
        allExitsValid: true,
        mayBreak: false,
        reportedOnBreak: true,
        mayContinue: true,
        reportedOnContinue: reportedIn,
      );
    }
    return (
      fallsThrough: false,
      reportedOnFallthrough: reportedIn,
      allExitsValid: reportedIn,
      mayBreak: false,
      reportedOnBreak: true,
      mayContinue: false,
      reportedOnContinue: true,
    );
  }
  return (
    fallsThrough: true,
    reportedOnFallthrough: reportedIn,
    allExitsValid: true,
    mayBreak: false,
    reportedOnBreak: true,
    mayContinue: false,
    reportedOnContinue: true,
  );
}

bool _stmtThrowsOrReportsOnAllExits(
  Statement stmt, {
  required bool alreadyReported,
}) {
  final res = _analyzeCatchStmt(stmt, reportedIn: alreadyReported);
  if (!res.allExitsValid) {
    return false;
  }
  if (res.fallsThrough && !res.reportedOnFallthrough) {
    return false;
  }
  return true;
}

class _RoadmapSafetyVisitor extends RecursiveAstVisitor<void> {
  _RoadmapSafetyVisitor({
    required this.ir,
    required this.unit,
    required this.lineInfo,
    required this.emit,
    required this.enabledRules,
  }) : _topFunctions = <String, FunctionDeclaration>{
         for (final CompilationUnitMember m in unit.declarations)
           if (m is FunctionDeclaration) m.name.lexeme: m,
       };

  final DartFileIR ir;
  final CompilationUnit unit;
  final LineInfo lineInfo;
  final SafetyEmit emit;
  final Set<String> enabledRules;
  final Map<String, FunctionDeclaration> _topFunctions;

  bool _inStateClass = false;
  Map<String, MethodDeclaration> _currentClassMethods =
      const <String, MethodDeclaration>{};
  Map<String, Expression?> _currentClassConstFields =
      const <String, Expression?>{};

  void _report(
    AstNode node,
    String rule,
    String message, {
    Token? token,
    String? symbol,
    String? target,
  }) {
    final CharacterLocation loc = lineInfo.getLocation((token ?? node).offset);
    final int line = loc.lineNumber;
    final int col = loc.columnNumber;
    final String file = ir.sourceUnit.file;
    emit(
      linter: 'safety',
      rule: rule,
      line: line,
      col: col,
      message: message,
      formatted: '$file:$line:$col: [$rule] $message',
      ignoreKinds: const <String>['safety-lint-ignore'],
      enclosing: ir.enclosingSymbol(node),
      symbol: symbol,
      target: target,
    );
  }

  void _checkNotifierRebuildMounted(
    ClassDeclaration node,
    Map<String, MethodDeclaration> methods,
  ) {
    if (!enabledRules.contains('notifier-rebuild-mounted') ||
        !_isRiverpodNotifierClass(node)) {
      return;
    }
    final MethodDeclaration? buildMethod = methods['build'];
    if (buildMethod == null) {
      return;
    }
    final _NotifierBuildInspector inspector = _NotifierBuildInspector(ir);
    buildMethod.body.accept(inspector);
    if (!inspector.hasWatch || !inspector.afterAwait) {
      return;
    }

    if (inspector.postAwaitRefMountedNodes.isNotEmpty) {
      final AstNode targetNode = inspector.postAwaitRefMountedNodes.first;
      _report(
        targetNode,
        'notifier-rebuild-mounted',
        '`ref.mounted` after `await` in watched Notifier `build()` stays true '
            'across rebuilds without a dominating epoch check or cancellation token (tyne-chat/tyne#909, #912)',
        symbol: 'ref.mounted',
        target: 'build',
      );
      return;
    }

    for (final MethodInvocation helperCall in inspector.postAwaitSelfCalls) {
      final String helperName = helperCall.methodName.name;
      final MethodDeclaration? helperDecl = methods[helperName];
      if (helperDecl == null) {
        continue;
      }
      final _HelperRefMountedFinder finder = _HelperRefMountedFinder(
        inspector.cancelFlagNames,
      );
      helperDecl.body.accept(finder);
      if (finder.usesRefMounted && finder.hasUnguardedRefMounted) {
        _report(
          helperCall,
          'notifier-rebuild-mounted',
          '`$helperName()` after `await` in watched Notifier `build()` gates on '
              '`ref.mounted` without `ref.onDispose` cancellation token or epoch check (tyne-chat/tyne#912)',
          symbol: helperName,
          target: 'build',
        );
        return;
      }
    }
  }

  void _checkStateAndNotifierDispose(
    ClassDeclaration node,
    Map<String, MethodDeclaration> methods,
    bool isState,
    bool isChangeNotifier,
  ) {
    if (!enabledRules.contains('state-and-notifier-dispose') ||
        (!isState && !isChangeNotifier) ||
        node.abstractKeyword != null) {
      return;
    }

    final String className = node.namePart.typeName.lexeme;
    final _ClassAssignmentAndCollectionScanner assignScanner =
        _ClassAssignmentAndCollectionScanner();
    node.body.accept(assignScanner);

    final List<({VariableDeclaration decl, String name, String kind})>
    ownedFields = <({VariableDeclaration decl, String name, String kind})>[];

    for (final ClassMember member
        in node.body.childEntities.whereType<ClassMember>()) {
      if (member is! FieldDeclaration || member.isStatic) {
        continue;
      }
      for (final VariableDeclaration v in member.fields.variables) {
        final String name = v.name.lexeme;
        if (!name.startsWith('_')) {
          continue;
        }
        final String? kind =
            _ownedDisposableKindFromExpr(v.initializer) ??
            assignScanner.ownedFieldKinds[name];
        if (kind != null) {
          ownedFields.add((decl: v, name: name, kind: kind));
        }
      }
    }

    final MethodDeclaration? disposeDecl = methods['dispose'];
    final _TeardownPathAnalyzer teardown = _TeardownPathAnalyzer(
      methods,
      assignScanner.collectionMembers,
    );
    if (disposeDecl != null) {
      teardown.analyzeDispose(disposeDecl);
    }

    if (isChangeNotifier) {
      final bool hasCustomCloseOrDiscard =
          methods.containsKey('close') || methods.containsKey('_discard');
      if (disposeDecl == null &&
          (ownedFields.isNotEmpty || hasCustomCloseOrDiscard)) {
        _report(
          node,
          'state-and-notifier-dispose',
          '`ChangeNotifier` subclass `$className` owns disposable resources / '
              'custom teardown without overriding `dispose()` and calling `super.dispose()`',
          token: node.namePart.typeName,
          symbol: className,
          target: 'dispose',
        );
        return;
      }
      if (disposeDecl != null && !teardown.callsSuperDispose) {
        _report(
          disposeDecl,
          'state-and-notifier-dispose',
          '`$className.dispose()` does not call `super.dispose()` on `ChangeNotifier`',
          token: disposeDecl.name,
          symbol: '$className.dispose',
          target: 'super.dispose',
        );
      }
    }

    for (final ({VariableDeclaration decl, String name, String kind}) f
        in ownedFields) {
      if (!teardown.cleanedFields.contains(f.name)) {
        _report(
          f.decl,
          'state-and-notifier-dispose',
          'owned `${f.kind}` field `${f.name}` on `$className` is not unconditionally disposed/cancelled in `dispose()`',
          symbol: '$className.${f.name}',
          target: f.name,
        );
      }
    }
  }

  void _checkSyncedFieldAdapterWholesale(
    ClassDeclaration node,
    Map<String, MethodDeclaration> methods,
  ) {
    if (!enabledRules.contains('synced-field-adapter-wholesale') ||
        node.abstractKeyword != null) {
      return;
    }
    final String file = ir.sourceUnit.file;
    if (!file.startsWith('lib/core/synced_preferences/') ||
        file.contains('/engine/')) {
      return;
    }
    final String? sup = node.extendsClause?.superclass.name.lexeme;
    if (sup != 'SyncedFieldAdapter') {
      return;
    }

    // Only exempt scalar overrides of `fieldPushWireType` (`!= 2`).
    for (final ClassMember m
        in node.body.childEntities.whereType<ClassMember>()) {
      if (m is MethodDeclaration && m.name.lexeme == 'fieldPushWireType') {
        final FunctionBody b = m.body;
        if (b is ExpressionFunctionBody) {
          final Expression ret = b.expression.unParenthesized;
          if (ret is IntegerLiteral && ret.value != 2) {
            return;
          }
        } else if (b is BlockFunctionBody &&
            b.block.statements.length == 1 &&
            b.block.statements.first is ReturnStatement) {
          final Expression? ret = (b.block.statements.first as ReturnStatement)
              .expression
              ?.unParenthesized;
          if (ret is IntegerLiteral && ret.value != 2) {
            return;
          }
        }
      }
    }

    final MethodDeclaration? readWireMethod = methods['readWireSubMessage'];
    final MethodDeclaration? pushMethod = methods['toProtoMessageForPush'];
    bool hasValidReadWire = false;
    if (readWireMethod != null) {
      final List<FormalParameter>? rParams =
          readWireMethod.parameters?.parameters;
      if (rParams != null && rParams.isNotEmpty) {
        final String? wireName = rParams.first.name?.lexeme;
        if (wireName != null) {
          final _NonNullReturnFinder rf = _NonNullReturnFinder(wireName);
          readWireMethod.body.accept(rf);
          hasValidReadWire = rf.hasNonNullWireReturn;
        }
      }
    }

    bool hasValidMergePush = false;
    if (pushMethod != null) {
      final NodeList<FormalParameter>? pParams =
          pushMethod.parameters?.parameters;
      if (pParams != null) {
        String? wireSubParamName;
        for (final FormalParameter p in pParams) {
          if (p.name?.lexeme == 'wireSubMessage') {
            wireSubParamName = p.name!.lexeme;
            break;
          }
        }
        if (wireSubParamName != null) {
          hasValidMergePush = _blockPassesVarToMergeFromMessage(
            pushMethod.body,
            wireSubParamName,
            methods,
            _topFunctions,
          );
        }
      }
    }

    if (!hasValidReadWire || !hasValidMergePush) {
      final String className = node.namePart.typeName.lexeme;
      _report(
        node,
        'synced-field-adapter-wholesale',
        '`$className` extends `SyncedFieldAdapter` for a sub-message without '
            'reading `readWireSubMessage` and preserving unknown fields via `mergeFromMessage` on push (tyne-chat/tyne#341)',
        token: node.namePart.typeName,
        symbol: className,
        target: 'SyncedFieldAdapter',
      );
    }
  }

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final String? sup = node.extendsClause?.superclass.name.lexeme;
    final bool isState = _isStateSubclassName(sup);
    final bool isChangeNotifier = _isChangeNotifierClass(node);

    final Map<String, MethodDeclaration> methods = <String, MethodDeclaration>{
      for (final ClassMember m
          in node.body.childEntities.whereType<ClassMember>())
        if (m is MethodDeclaration &&
            !m.isGetter &&
            !m.isSetter &&
            !m.isOperator)
          m.name.lexeme: m,
    };
    final Map<String, Expression?> constFields = <String, Expression?>{
      for (final ClassMember m
          in node.body.childEntities.whereType<ClassMember>())
        if (m is FieldDeclaration)
          for (final VariableDeclaration v in m.fields.variables)
            if (m.fields.isConst || m.fields.isFinal)
              v.name.lexeme: v.initializer,
    };

    _checkNotifierRebuildMounted(node, methods);
    _checkStateAndNotifierDispose(node, methods, isState, isChangeNotifier);
    _checkSyncedFieldAdapterWholesale(node, methods);

    final bool prevState = _inStateClass;
    final Map<String, MethodDeclaration> prevMethods = _currentClassMethods;
    final Map<String, Expression?> prevConstFields = _currentClassConstFields;
    _inStateClass = isState;
    _currentClassMethods = methods;
    _currentClassConstFields = constFields;
    super.visitClassDeclaration(node);
    _inStateClass = prevState;
    _currentClassMethods = prevMethods;
    _currentClassConstFields = prevConstFields;
  }

  void _checkAnimatedSizeArguments(AstNode reportNode, ArgumentList argList) {
    if (!enabledRules.contains('reduced-motion-animated-size')) {
      return;
    }
    Expression? durationExpr;
    for (final Argument arg in argList.arguments) {
      if (arg is NamedArgument && arg.name.lexeme == 'duration') {
        durationExpr = arg.argumentExpression;
        break;
      }
    }
    if (durationExpr == null) {
      return;
    }
    final AstNode scopeRoot = _enclosingExecutableRoot(reportNode);
    if (_exprIsZeroOrMotionDuration(durationExpr, scopeRoot) &&
        !_isGuardedAgainstReducedMotion(ir, reportNode)) {
      _report(
        reportNode,
        'reduced-motion-animated-size',
        '`AnimatedSize(duration: ${durationExpr.toSource()})` evaluates to '
            '`Duration.zero` under Reduced Motion and mutates `RenderAnimatedSize` '
            'during `performLayout` (use `ForkAnimatedSize` from `lib/shared/widgets/`, '
            'or bypass `AnimatedSize` when `disableAnimations` is true; tyne-chat/tyne#944)',
        symbol: 'AnimatedSize',
        target: durationExpr.toSource(),
      );
    }
  }

  bool _stmtUnconditionallyAwaitsEnsureForkSchema(Statement stmt) {
    if (stmt is Block) {
      return stmt.statements.any(_stmtUnconditionallyAwaitsEnsureForkSchema);
    }
    if (stmt is ExpressionStatement) {
      final Expression u = stmt.expression.unParenthesized;
      if (u is AwaitExpression) {
        final Expression inner = u.expression.unParenthesized;
        return inner is MethodInvocation &&
            inner.methodName.name == 'ensureForkSchema';
      }
      return false;
    }
    if (stmt is IfStatement && stmt.elseStatement != null) {
      return _stmtUnconditionallyAwaitsEnsureForkSchema(stmt.thenStatement) &&
          _stmtUnconditionallyAwaitsEnsureForkSchema(stmt.elseStatement!);
    }
    return false;
  }

  void _checkTableMigration(AstNode node) {
    if (!enabledRules.contains('drift-table-migration-fork-schema')) {
      return;
    }
    final String file = ir.sourceUnit.file;
    if (!file.startsWith('lib/core/database/')) {
      return;
    }
    bool dominatedByAwaitedRepair = false;
    for (AstNode? cur = node; cur != null; cur = cur.parent) {
      final AstNode? parent = cur.parent;
      if (parent is Block && cur is Statement) {
        for (final Statement stmt in parent.statements) {
          if (identical(stmt, cur)) {
            break;
          }
          if (_stmtUnconditionallyAwaitsEnsureForkSchema(stmt)) {
            dominatedByAwaitedRepair = true;
            break;
          }
        }
        if (dominatedByAwaitedRepair) {
          break;
        }
      }
      if (cur is MethodDeclaration || cur is FunctionDeclaration) {
        break;
      }
    }
    if (!dominatedByAwaitedRepair) {
      _report(
        node,
        'drift-table-migration-fork-schema',
        '`TableMigration(...)` without dominating `await ensureForkSchema(...)` in the '
            'migration block drops or fails on fork columns (`lib/core/database/AGENTS.md`)',
        symbol: 'TableMigration',
        target: 'TableMigration',
      );
    }
  }

  static bool _isSdkPackageType(DartType? type) {
    if (type == null || type is InvalidType) {
      return false;
    }
    final Element? el = type.element;
    final Uri? uri = el?.library?.uri;
    return uri != null &&
        uri.isScheme('package') &&
        uri.pathSegments.isNotEmpty &&
        uri.pathSegments.first == 'fluxer_dart';
  }

  static bool _sdkModelHasNestedModelField(DartType receiverType) {
    if (!_isSdkPackageType(receiverType)) {
      return false;
    }
    if (receiverType is! InterfaceType) {
      return false;
    }
    final InterfaceElement el = receiverType.element;
    if (el is EnumElement) {
      return false;
    }

    bool isNestedSdkClassType(DartType? t) {
      if (t == null || t is VoidType || t is DynamicType) {
        return false;
      }
      if (t is InterfaceType) {
        if (t.isDartCoreList || t.isDartCoreSet || t.isDartCoreIterable) {
          return t.typeArguments.any(isNestedSdkClassType);
        }
        if (t.isDartCoreMap) {
          return t.typeArguments.any(isNestedSdkClassType);
        }
        if (_isSdkPackageType(t) && t.element is! EnumElement) {
          return true;
        }
      }
      return false;
    }

    for (final FieldElement field in el.fields) {
      if (!field.isStatic && isNestedSdkClassType(field.type)) {
        return true;
      }
    }
    for (final GetterElement getter in el.getters) {
      if (!getter.isStatic && isNestedSdkClassType(getter.returnType)) {
        return true;
      }
    }
    return false;
  }

  static String _declaredVarTypeSource(SimpleIdentifier id, AstNode scopeRoot) {
    final String targetName = id.name;
    for (AstNode? cur = id.parent; cur != null; cur = cur.parent) {
      if (cur is MethodDeclaration || cur is FunctionDeclaration) {
        final FormalParameterList? plist = cur is MethodDeclaration
            ? cur.parameters
            : (cur as FunctionDeclaration).functionExpression.parameters;
        for (final FormalParameter p
            in plist?.parameters ?? const <FormalParameter>[]) {
          if (p.name?.lexeme == targetName) {
            return p.toSource();
          }
        }
        break;
      }
      if (cur is Block) {
        for (final Statement s in cur.statements) {
          if (s is VariableDeclarationStatement) {
            final String typeSrc = s.variables.type?.toSource() ?? '';
            if (typeSrc.isEmpty) {
              continue;
            }
            for (final VariableDeclaration v in s.variables.variables) {
              if (v.name.lexeme == targetName) {
                return typeSrc;
              }
            }
          }
        }
      }
      if (identical(cur, scopeRoot)) {
        break;
      }
    }
    return '';
  }

  Expression? _resolveImmutableInitAcrossClosures(SimpleIdentifier ident) {
    final String name = ident.name;
    for (AstNode? cur = ident.parent; cur != null; cur = cur.parent) {
      if (cur is FunctionExpression || cur is FunctionDeclaration) {
        final FormalParameterList? params = cur is FunctionExpression
            ? cur.parameters
            : (cur as FunctionDeclaration).functionExpression.parameters;
        if (params != null &&
            params.parameters.any((p) => p.name?.lexeme == name)) {
          return null;
        }
        final Expression? init = _resolveImmutableLocalInit(ident, cur);
        if (init != null) {
          return init;
        }
        if (cur is FunctionDeclaration && cur.parent is CompilationUnit) {
          break;
        }
      } else if (cur is MethodDeclaration || cur is ConstructorDeclaration) {
        final FormalParameterList? params = cur is MethodDeclaration
            ? cur.parameters
            : (cur as ConstructorDeclaration).parameters;
        if (params != null &&
            params.parameters.any((p) => p.name?.lexeme == name)) {
          return null;
        }
        return _resolveImmutableLocalInit(ident, cur);
      }
    }
    return null;
  }

  void _checkFromJsonArg(
    AstNode reportNode,
    ArgumentList argList, {
    String? factoryTargetSrc,
  }) {
    if (!enabledRules.contains('sdk-shallow-tojson-roundtrip')) {
      return;
    }
    final List<Expression> posArgs = argList.arguments
        .whereType<Expression>()
        .toList();
    if (posArgs.isEmpty) {
      return;
    }
    final AstNode execRoot = _enclosingExecutableRoot(reportNode);
    Expression cur = _unwrapExpr(posArgs.first);

    // Follow immutable local variables across enclosing closure boundaries (`final json = msg.toJson(); ... () => Schema.fromJson(json)`).
    for (int hop = 0; hop < 3 && cur is SimpleIdentifier; hop++) {
      final Expression? init = _resolveImmutableInitAcrossClosures(cur);
      if (init == null || identical(init, cur)) {
        break;
      }
      cur = _unwrapExpr(init);
    }

    if (cur is MethodInvocation &&
        cur.methodName.name == 'from' &&
        (cur.target?.toSource().startsWith('Map') ?? false)) {
      final List<Expression> innerArgs = cur.argumentList.arguments
          .whereType<Expression>()
          .toList();
      if (innerArgs.isNotEmpty) {
        cur = _unwrapExpr(innerArgs.first);
      }
    } else if (cur is InstanceCreationExpression &&
        cur.constructorName.type.name.lexeme == 'Map' &&
        cur.constructorName.name?.name == 'from') {
      final List<Expression> innerArgs = cur.argumentList.arguments
          .whereType<Expression>()
          .toList();
      if (innerArgs.isNotEmpty) {
        cur = _unwrapExpr(innerArgs.first);
      }
    }

    for (int hop = 0; hop < 3 && cur is SimpleIdentifier; hop++) {
      final Expression? init = _resolveImmutableInitAcrossClosures(cur);
      if (init == null || identical(init, cur)) {
        break;
      }
      cur = _unwrapExpr(init);
    }

    if (cur is MethodInvocation &&
        cur.methodName.name == 'toJson' &&
        cur.argumentList.arguments.isEmpty) {
      final Expression? recv = cur.realTarget ?? cur.target;
      final DartType? recvType = recv?.staticType;
      if (recvType != null && recvType is! InvalidType) {
        if (!_sdkModelHasNestedModelField(recvType)) {
          return;
        }
      } else {
        // Syntactic fallback when semantic SDK types are unavailable (e.g. unit test snippets).
        final String recvSrc = recv?.toSource() ?? '';
        final String ctorSrc =
            '${factoryTargetSrc ?? ''} ${reportNode.toSource()}';
        final String declTypeSrc = recv is SimpleIdentifier
            ? _declaredVarTypeSource(recv, execRoot)
            : '';
        final String combined = '$recvSrc $declTypeSrc $ctorSrc';
        if (combined.contains('Persona') ||
            combined.contains('ServerListButtons')) {
          return;
        }
        if (!RegExp(
          '(Message|Guild|Channel|Member|Webhook|Invite|User|Response|Schema)',
        ).hasMatch(combined)) {
          return;
        }
      }
      _report(
        reportNode,
        'sdk-shallow-tojson-roundtrip',
        'passing `${cur.toSource()}` directly into `fromJson(...)` leaves nested '
            'SDK models unserialized as Dart objects and throws `TypeError` at runtime (tyne-chat/tyne#193)',
        symbol: 'toJson',
        target: 'fromJson',
      );
    }
  }

  void _checkUncapturedStateResource(AstNode callNode, String desc) {
    if (!enabledRules.contains('state-and-notifier-dispose') ||
        !_inStateClass) {
      return;
    }
    AstNode? parent = callNode.parent;
    if (parent is MethodInvocation &&
        parent.methodName.name == 'unawaited' &&
        parent.target == null) {
      parent = parent.parent;
    }
    if (parent is ExpressionStatement) {
      _report(
        callNode,
        'state-and-notifier-dispose',
        'uncaptured `$desc` inside `State` cannot be cancelled on `dispose()`',
        symbol: desc,
        target: desc,
      );
    }
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final String typeName = node.constructorName.type.name.lexeme;
    final String? ctorName = node.constructorName.name?.name;
    if (typeName == 'AnimatedSize') {
      _checkAnimatedSizeArguments(node.constructorName, node.argumentList);
    }
    if (typeName == 'TableMigration') {
      _checkTableMigration(node.constructorName);
    }
    if (ctorName == 'fromJson') {
      _checkFromJsonArg(
        node.constructorName,
        node.argumentList,
        factoryTargetSrc: node.constructorName.type.toSource(),
      );
    }
    if (typeName == 'Timer') {
      _checkUncapturedStateResource(
        node,
        ctorName == 'periodic' ? 'Timer.periodic' : 'Timer',
      );
    }
    super.visitInstanceCreationExpression(node);
  }

  static bool _stmtMutatesCollection(Statement stmt, String collName) {
    if (!RegExp(r'^(?:[A-Za-z_][A-Za-z0-9_]*)$').hasMatch(collName)) {
      return true;
    }
    final _CollectionMutationFinder finder = _CollectionMutationFinder(
      collName,
    );
    stmt.accept(finder);
    return finder.mutated;
  }

  bool _futureWaitIsBoundedAtCall(
    MethodInvocation node,
    String collSrc,
    AstNode scopeRoot,
  ) {
    if (collSrc.isEmpty) {
      return false;
    }
    // Strip trailing `.toList()` or `.take(...)` already handled before checking `.length` guards.
    String baseColl = collSrc;
    if (baseColl.endsWith('.toList()')) {
      baseColl = baseColl.substring(0, baseColl.length - '.toList()'.length);
    }
    for (AstNode? cur = node; cur != null; cur = cur.parent) {
      if (cur is MethodDeclaration || cur is FunctionDeclaration) {
        break;
      }
      final AstNode? p = cur.parent;
      if (p is IfStatement &&
          identical(cur, p.thenStatement) &&
          _condEnforcesBoundedLength(
            p.expression,
            baseColl,
            scopeRoot,
            _currentClassConstFields,
            mustBeTrueToProceed: true,
          )) {
        if (RegExp(r'^(?:[A-Za-z_][A-Za-z0-9_]*)$').hasMatch(baseColl)) {
          final _CollectionMutationFinder mutFinder = _CollectionMutationFinder(
            baseColl,
            beforeOffset: node.offset,
          );
          p.thenStatement.accept(mutFinder);
          if (!mutFinder.mutated) {
            return true;
          }
        } else {
          return true;
        }
      }
      if (p is Block && cur is Statement) {
        bool guarded = false;
        for (final Statement stmt in p.statements) {
          if (identical(stmt, cur)) {
            break;
          }
          if (stmt is IfStatement &&
              stmt.elseStatement == null &&
              ir.statementAlwaysExits(stmt.thenStatement) &&
              _condEnforcesBoundedLength(
                stmt.expression,
                baseColl,
                scopeRoot,
                _currentClassConstFields,
                mustBeTrueToProceed: false,
              )) {
            guarded = true;
            continue;
          }
          if (guarded && _stmtMutatesCollection(stmt, baseColl)) {
            guarded = false;
          }
        }
        if (guarded) {
          return true;
        }
      }
    }
    return false;
  }

  void _checkFutureWait(MethodInvocation node) {
    if (!enabledRules.contains('unbounded-parallel-io')) {
      return;
    }
    if (node.methodName.name != 'wait' || node.target?.toSource() != 'Future') {
      return;
    }
    final List<Expression> posArgs = node.argumentList.arguments
        .whereType<Expression>()
        .toList();
    if (posArgs.isEmpty) {
      return;
    }
    final AstNode scopeRoot = _enclosingExecutableRoot(node);
    Expression arg0 = _unwrapExpr(posArgs.first);
    if (arg0 is SimpleIdentifier) {
      final Expression? init = _resolveImmutableLocalInit(arg0, scopeRoot);
      if (init != null) {
        arg0 = _unwrapExpr(init);
      }
    }
    if (arg0 is MethodInvocation &&
        (arg0.methodName.name == 'toList' ||
            arg0.methodName.name == 'whereType') &&
        arg0.target != null) {
      arg0 = _unwrapExpr(arg0.target!);
    }
    AstNode? loopBody;
    String collSrc = '';
    if (arg0 is MethodInvocation && arg0.methodName.name == 'map') {
      final Expression? mapTarget = arg0.target?.unParenthesized;
      if (mapTarget is MethodInvocation &&
          mapTarget.methodName.name == 'take') {
        final List<Expression> takeArgs = mapTarget.argumentList.arguments
            .whereType<Expression>()
            .toList();
        if (takeArgs.isNotEmpty) {
          final int? n = _evalSmallIntBoundExpr(
            takeArgs.first,
            scopeRoot,
            _currentClassConstFields,
          );
          if (n != null && n >= 0 && n <= _kBoundedBatchLimit) {
            return;
          }
        }
      }
      if (mapTarget != null) {
        collSrc = mapTarget.toSource();
      }
      final List<Expression> mapArgs = arg0.argumentList.arguments
          .whereType<Expression>()
          .toList();
      if (mapArgs.isNotEmpty) {
        loopBody = mapArgs.first;
      }
    } else if (arg0 is ListLiteral) {
      for (final CollectionElement el in arg0.elements) {
        if (el is ForElement) {
          loopBody = el.body;
          break;
        }
      }
    }
    if (loopBody == null) {
      return;
    }
    if (_futureWaitIsBoundedAtCall(node, collSrc, scopeRoot)) {
      return;
    }
    final _DirectNetworkInLoopInspector inspector =
        _DirectNetworkInLoopInspector(
          _currentClassMethods,
          _topFunctions,
          node,
        );
    if (loopBody is FunctionExpression) {
      inspector.registerBodyLocalFunctions(loopBody.body);
      loopBody.body.accept(inspector);
    } else if (loopBody is SimpleIdentifier) {
      inspector.inspectCallableName(loopBody.name);
    } else if (loopBody is PrefixedIdentifier) {
      if (_DirectNetworkInLoopInspector.isNetworkTargetMethod(
        loopBody.prefix,
        loopBody.identifier.name,
        returnsFuture: _DirectNetworkInLoopInspector.resolvedReturnsFuture(
          loopBody.staticType,
        ),
      )) {
        inspector.firstNetworkTearOffDesc =
            '${loopBody.prefix.toSource()}.${loopBody.identifier.name}()';
      }
    } else if (loopBody is PropertyAccess) {
      if (loopBody.target is ThisExpression) {
        inspector.inspectCallableName(loopBody.propertyName.name);
      } else if (loopBody.target != null &&
          _DirectNetworkInLoopInspector.isNetworkTargetMethod(
            loopBody.target!,
            loopBody.propertyName.name,
            returnsFuture: _DirectNetworkInLoopInspector.resolvedReturnsFuture(
              loopBody.staticType,
            ),
          )) {
        inspector.firstNetworkTearOffDesc =
            '${loopBody.target!.toSource()}.${loopBody.propertyName.name}()';
      }
    } else {
      loopBody.accept(inspector);
    }
    final String? callDesc =
        inspector.firstNetworkTearOffDesc ??
        (inspector.firstNetworkCall != null
            ? '${inspector.firstNetworkCall!.target}.${inspector.firstNetworkCall!.methodName.name}()'
            : null);
    if (callDesc != null) {
      _report(
        node,
        'unbounded-parallel-io',
        'unbounded `Future.wait(...map(...))` over `$callDesc` fires concurrent '
            'requests per item (use bounded concurrency or a batch endpoint; tyne-chat/tyne#310, #886)',
        symbol: callDesc,
        target: 'Future.wait',
      );
    }
  }

  static bool _isDiscardableFutureInvocation(Expression callExpr) {
    final Expression u = callExpr.unParenthesized;
    if (u is! MethodInvocation) {
      return false;
    }
    final String m = u.methodName.name;
    if (m == 'ignore' || m == 'catchError') {
      return false;
    }
    final DartType? ret = u.staticType;
    if (ret != null && ret is! InvalidType) {
      return ret.isDartAsyncFuture || ret.isDartAsyncFutureOr;
    }
    if (m == 'close' || m == 'cancel' || m == 'dispose') {
      final String recv = ((u.realTarget ?? u.target)?.toSource() ?? '')
          .toLowerCase();
      if (m == 'cancel' &&
          (recv.contains('sub') || recv.contains('subscription'))) {
        return true;
      }
      if (m == 'close' &&
          (recv == 'db' ||
              recv.endsWith('database') ||
              recv.endsWith('sink') ||
              recv.endsWith('controller') ||
              recv.endsWith('connection'))) {
        return true;
      }
      if (m == 'dispose' &&
          (recv.contains('bus') ||
              recv.contains('connection') ||
              recv.contains('player') ||
              recv.contains('controller') ||
              recv.contains('sfx'))) {
        return true;
      }
    }
    return false;
  }

  void _checkOnDisposeAsync(MethodInvocation node) {
    if (!enabledRules.contains('unhandled-async-ondispose')) {
      return;
    }
    if (node.methodName.name != 'onDispose') {
      return;
    }
    bool isRefTarget = false;
    final String targetSrc = node.target?.toSource() ?? '';
    if (targetSrc == 'ref' || targetSrc == 'this.ref') {
      isRefTarget = true;
    } else if (node.isCascaded && node.parent is CascadeExpression) {
      final String cTarget = (node.parent! as CascadeExpression).target
          .toSource();
      if (cTarget == 'ref' || cTarget == 'this.ref') {
        isRefTarget = true;
      }
    }
    if (!isRefTarget) {
      return;
    }
    final List<Expression> posArgs = node.argumentList.arguments
        .whereType<Expression>()
        .toList();
    if (posArgs.isEmpty) {
      return;
    }
    final Expression cb = posArgs.first.unParenthesized;
    bool returnsFuture = false;
    AstNode reportTarget = cb;
    // Every dropped Future in a block callback is reported, not only the first
    // (tyne-chat/tyne#990).
    List<AstNode> reportTargets = <AstNode>[];
    if (cb is FunctionExpression) {
      if (cb.body.isAsynchronous) {
        returnsFuture = true;
      } else {
        final FunctionBody b = cb.body;
        Expression? inspectDiscardedFutureExpr(Expression expr) {
          Expression u = expr.unParenthesized;
          if (u is MethodInvocation &&
              u.methodName.name == 'unawaited' &&
              u.target == null) {
            final args = u.argumentList.arguments
                .whereType<Expression>()
                .toList();
            if (args.isNotEmpty) {
              u = args.first.unParenthesized;
            }
          }
          if (u is BinaryExpression && u.operator.lexeme == '??') {
            return _isDiscardableFutureInvocation(u.leftOperand)
                ? u.leftOperand
                : null;
          }
          return _isDiscardableFutureInvocation(u) ? u : null;
        }

        if (b is ExpressionFunctionBody) {
          final Expression? bad = inspectDiscardedFutureExpr(b.expression);
          if (bad != null) {
            returnsFuture = true;
            reportTarget = bad;
          }
        } else if (b is BlockFunctionBody) {
          final _DiscardedFutureFinder finder = _DiscardedFutureFinder(
            inspectDiscardedFutureExpr,
          );
          b.block.accept(finder);
          if (finder.bad.isNotEmpty) {
            returnsFuture = true;
            reportTargets = finder.bad;
          }
        }
      }
    } else {
      final DartType? cbType = cb.staticType;
      if (cbType is FunctionType) {
        final DartType ret = cbType.returnType;
        if (ret.isDartAsyncFuture || ret.isDartAsyncFutureOr) {
          returnsFuture = true;
        }
      } else if (cb is PrefixedIdentifier && cb.identifier.name == 'close') {
        final String prefix = cb.prefix.name.toLowerCase();
        if (prefix == 'db' ||
            prefix.endsWith('database') ||
            prefix.endsWith('sink') ||
            prefix.endsWith('controller') ||
            prefix.endsWith('subscription')) {
          returnsFuture = true;
        }
      } else if (cb is PropertyAccess && cb.propertyName.name == 'close') {
        final String recv = (cb.target?.toSource() ?? '').toLowerCase();
        if (recv == 'db' ||
            recv.endsWith('database') ||
            recv.endsWith('sink') ||
            recv.endsWith('controller') ||
            recv.endsWith('subscription')) {
          returnsFuture = true;
        }
      }
    }
    if (!returnsFuture) {
      return;
    }
    for (final AstNode target
        in reportTargets.isEmpty ? <AstNode>[reportTarget] : reportTargets) {
      // A Future that provably cannot fail needs no handling.
      if (DisposeFutureProver.shared.provesSafe(target)) {
        continue;
      }
      final String desc = target.toSource();
      _report(
        target,
        'unhandled-async-ondispose',
        identical(target, cb)
            ? '`ref.onDispose($desc)` drops the returned `Future`, leaving '
                  'async close/teardown errors unhandled in the disposing zone (wrap with `unawaited(...catchError(...))`; tyne-chat/tyne#823)'
            : '`ref.onDispose(...)` calls `$desc` which drops the returned `Future`, leaving '
                  'async close/teardown errors unhandled in the disposing zone (wrap with `unawaited(...catchError(...))`; tyne-chat/tyne#823)',
        symbol: desc,
        target: 'ref.onDispose',
      );
    }
  }

  static bool _isHostDerivedContextExpr(Expression expr, AstNode scopeRoot) {
    final Expression u = _unwrapExpr(expr);
    if (u is SimpleIdentifier) {
      for (AstNode? s = scopeRoot; s != null; s = s.parent) {
        if (s is MethodDeclaration ||
            s is FunctionDeclaration ||
            s is FunctionExpression) {
          final Expression? init = _resolveImmutableLocalInit(u, s);
          if (init != null && !identical(init, expr)) {
            return _isHostDerivedContextExpr(init, s);
          }
          if (s is MethodDeclaration) {
            break;
          }
        }
      }
    }
    final String src = u.toSource();
    if (src.contains('forkResolveActionHostContext') ||
        src.contains('.hostContext') ||
        src.contains('hostContext') ||
        src.contains('ForkMessageActionHost')) {
      return true;
    }
    return false;
  }

  static bool _callableCapturesSessionBefore(
    AstNode callableRoot,
    MethodInvocation openerNode,
  ) {
    final AstNode startNode = switch (callableRoot) {
      FunctionExpression fn => fn.body,
      FunctionDeclaration fn => fn.functionExpression.body,
      _ => callableRoot,
    };
    final _SessionCaptureFinder finder = _SessionCaptureFinder(openerNode);
    startNode.accept(finder);
    return finder.captured;
  }

  static bool _openerResultIsUsed(MethodInvocation node) {
    AstNode? cur = node.parent;
    while (cur is AwaitExpression || cur is ParenthesizedExpression) {
      cur = cur!.parent;
    }
    if (cur is MethodInvocation &&
        cur.methodName.name == 'unawaited' &&
        cur.target == null) {
      return false;
    }
    return cur is! ExpressionStatement;
  }

  void _checkMessageRowModalHost(MethodInvocation node) {
    if (!enabledRules.contains('message-row-modal-host')) {
      return;
    }
    final String file = ir.sourceUnit.file;
    if (!file.startsWith('lib/features/chat/presentation/widgets/messages/')) {
      return;
    }
    final String base = file.split('/').last;
    if (base == 'message_list.dart' || base.startsWith('message_list_')) {
      return;
    }
    final String name = node.methodName.name;
    if (!_kRowModalOpeners.contains(name)) {
      return;
    }

    final AstNode callableRoot = _innermostCallableRoot(node);
    Expression? ctxArg;
    for (final Argument arg in node.argumentList.arguments) {
      if (arg is NamedArgument && arg.name.lexeme == 'context') {
        ctxArg = arg.argumentExpression;
        break;
      }
    }
    ctxArg ??= node.argumentList.arguments.whereType<Expression>().firstOrNull;

    if (ctxArg != null && _isHostDerivedContextExpr(ctxArg, callableRoot)) {
      return;
    }
    if (_kInternalHostCapableOpeners.contains(name) &&
        (!_openerResultIsUsed(node) ||
            _callableCapturesSessionBefore(callableRoot, node))) {
      return;
    }

    _report(
      node.methodName,
      'message-row-modal-host',
      '`$name(...)` opened directly from a message-row widget without '
          '`ForkMessageActionHost` breaks or drops actions when `_reanchor` unmounts the row (tyne-chat/tyne#942, #943)',
      symbol: name,
      target: name,
    );
  }

  void _checkSdkIsolateRun(MethodInvocation node) {
    if (!enabledRules.contains('gateway-parse-skips-and-isolate')) {
      return;
    }
    final String file = ir.sourceUnit.file;
    if (!file.startsWith('dart_sdk/lib/gateway_client/') ||
        file.endsWith('/fork_parse_skips.dart')) {
      return;
    }
    if (node.methodName.name == 'run' && node.target?.toSource() == 'Isolate') {
      _report(
        node,
        'gateway-parse-skips-and-isolate',
        'raw `Isolate.run(...)` in `gateway_client` loses `ForkGatewayParseSkips` '
            'reports from worker isolates (use `ForkGatewayParseSkips.isolateRun`; tyne-chat/tyne#957)',
        symbol: 'Isolate.run',
        target: 'Isolate.run',
      );
    }
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final String method = node.methodName.name;
    final String? targetSrc = node.target?.toSource();

    if (method == 'AnimatedSize' && node.target == null) {
      _checkAnimatedSizeArguments(node.methodName, node.argumentList);
    }
    if (method == 'TableMigration' && node.target == null) {
      _checkTableMigration(node.constructorOrMethod ?? node.methodName);
    }
    if (method == 'fromJson') {
      _checkFromJsonArg(
        node.methodName,
        node.argumentList,
        factoryTargetSrc: node.target?.toSource(),
      );
    }
    if (method == 'Timer' && node.target == null) {
      _checkUncapturedStateResource(node, 'Timer');
    } else if (method == 'periodic' && targetSrc == 'Timer') {
      _checkUncapturedStateResource(node, 'Timer.periodic');
    } else if (method == 'listen' &&
        targetSrc != null &&
        targetSrc != 'ref' &&
        targetSrc != 'this.ref' &&
        !node.isCascaded) {
      _checkUncapturedStateResource(node, 'Stream.listen');
    }

    _checkFutureWait(node);
    _checkOnDisposeAsync(node);
    _checkMessageRowModalHost(node);
    _checkSdkIsolateRun(node);

    super.visitMethodInvocation(node);
  }

  @override
  void visitCatchClause(CatchClause node) {
    if (enabledRules.contains('gateway-parse-skips-and-isolate')) {
      final String file = ir.sourceUnit.file;
      if (file == 'dart_sdk/lib/gateway_client/event_parser.dart' ||
          file == 'dart_sdk/lib/gateway_client/gateway_types.dart') {
        if (!_stmtThrowsOrReportsOnAllExits(
          node.body,
          alreadyReported: false,
        )) {
          _report(
            node,
            'gateway-parse-skips-and-isolate',
            '`catch` block in `${file.split('/').last}` has a non-throwing exit path that drops gateway payload/item '
                'without calling `ForkGatewayParseSkips.report(...)` (tyne-chat/tyne#193)',
            token: node.catchKeyword,
            symbol: 'catch',
            target: 'ForkGatewayParseSkips.report',
          );
        }
      }
    }
    super.visitCatchClause(node);
  }

  void _checkActivePersonaIdRead(SimpleIdentifier node) {
    if (!enabledRules.contains('persona-and-markdown-hygiene') ||
        node.name != 'activePersonaId') {
      return;
    }
    final String file = ir.sourceUnit.file;
    if (!_kPersonaChannelScopePath.hasMatch(file)) {
      return;
    }
    if (node.inDeclarationContext()) {
      return;
    }
    final AstNode? parent = node.parent;
    if (parent is AssignmentExpression &&
        identical(parent.leftHandSide, node) &&
        parent.operator.lexeme == '=') {
      return;
    }
    _report(
      node,
      'persona-and-markdown-hygiene',
      'reading `.activePersonaId` in channel/composer/signal path ignores '
          'per-channel scope and unlatched state (use `.latchedIdFor(channelId)` instead)',
      symbol: 'activePersonaId',
      target: 'activePersonaId',
    );
  }

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    _checkActivePersonaIdRead(node.identifier);
    super.visitPrefixedIdentifier(node);
  }

  @override
  void visitPropertyAccess(PropertyAccess node) {
    _checkActivePersonaIdRead(node.propertyName);
    super.visitPropertyAccess(node);
  }

  @override
  void visitStringInterpolation(StringInterpolation node) {
    if (enabledRules.contains('persona-and-markdown-hygiene')) {
      final String file = ir.sourceUnit.file;
      if (!file.endsWith('/persona_image_urls.dart')) {
        final String rawLiterals = node.elements
            .whereType<InterpolationString>()
            .map((InterpolationString e) => e.value)
            .join();
        if (rawLiterals.contains('/avatars/') ||
            rawLiterals.contains('/banners/')) {
          final String exprSrc = node.elements
              .whereType<InterpolationExpression>()
              .map((InterpolationExpression e) => e.expression.toSource())
              .join(' ');
          if (RegExp(
            'persona|subprofile|tagIcon|displayTag',
            caseSensitive: false,
          ).hasMatch(exprSrc)) {
            _report(
              node,
              'persona-and-markdown-hygiene',
              'manual persona media URL interpolation bypasses `PERSONA_ASSET_HASH` '
                  'validation (use `personaAvatarUrl` / `personaBannerUrl` / `personaTagIconUrl`)',
              symbol: 'personaMediaUrl',
              target: rawLiterals.contains('/banners/')
                  ? '/banners/'
                  : '/avatars/',
            );
          }
        }
      }
    }
    super.visitStringInterpolation(node);
  }

  @override
  void visitTopLevelVariableDeclaration(TopLevelVariableDeclaration node) {
    if (enabledRules.contains('persona-and-markdown-hygiene') &&
        ir.sourceUnit.file ==
            'packages/fluxer_markdown_native/lib/src/decode_binary.dart' &&
        node.variables.isConst) {
      for (final VariableDeclaration v in node.variables.variables) {
        final String name = v.name.lexeme;
        final int line = lineInfo.getLocation(v.offset).lineNumber;
        final bool isForkTag =
            name.toLowerCase().contains('fork') ||
            ir.sourceUnit.isForkLine(line);
        final Expression? init = v.initializer?.unParenthesized;
        if (isForkTag && init is IntegerLiteral && init.value != null) {
          final int val = init.value!;
          if (val < 240 || val > 255) {
            _report(
              v,
              'persona-and-markdown-hygiene',
              'fork markdown binary tag/kind `$name = $val` must count down from '
                  '`255` (`240..255`), never taking upstream sequential values (tyne-chat/tyne#135)',
              symbol: name,
              target: '$val',
            );
          }
        }
      }
    }
    super.visitTopLevelVariableDeclaration(node);
  }

  @override
  void visitSwitchExpressionCase(SwitchExpressionCase node) {
    if (enabledRules.contains('persona-and-markdown-hygiene') &&
        ir.sourceUnit.file ==
            'packages/fluxer_markdown_native/lib/src/decode_binary.dart') {
      bool isNestedSwitch = false;
      for (AstNode? anc = node.parent?.parent; anc != null; anc = anc.parent) {
        if (anc is FunctionBody ||
            anc is MethodDeclaration ||
            anc is FunctionDeclaration) {
          break;
        }
        if (anc is SwitchExpression || anc is SwitchStatement) {
          isNestedSwitch = true;
          break;
        }
      }
      final AstNode? enclosingSwitch = node.parent;
      final String switchExprSrc = enclosingSwitch is SwitchExpression
          ? enclosingSwitch.expression.toSource()
          : '';
      if (!isNestedSwitch && !switchExprSrc.contains('readByte(')) {
        final DartPattern pat = node.guardedPattern.pattern;
        if (pat is ConstantPattern) {
          final Expression expr = pat.expression.unParenthesized;
          final int line = lineInfo.getLocation(expr.offset).lineNumber;
          if (expr is IntegerLiteral &&
              expr.value != null &&
              ir.sourceUnit.isForkLine(line)) {
            final int val = expr.value!;
            if (val < 240 || val > 255) {
              _report(
                expr,
                'persona-and-markdown-hygiene',
                'fork markdown binary tag arm `$val` must count down from '
                    '`255` (`240..255`), never taking upstream sequential values (tyne-chat/tyne#135)',
                symbol: '$val',
                target: '$val',
              );
            }
          }
        }
      }
    }
    super.visitSwitchExpressionCase(node);
  }
}

class _AwaitRangeFinder extends RecursiveAstVisitor<void> {
  _AwaitRangeFinder(this.ir, this.afterOffset, this.beforeOffset);

  final DartFileIR ir;
  final int afterOffset;
  final int beforeOffset;
  bool found = false;

  @override
  void visitFunctionExpression(FunctionExpression node) {}

  @override
  void visitFunctionDeclarationStatement(FunctionDeclarationStatement node) {}

  bool _enclosingTryFinallyContainsBefore(IfStatement node) {
    for (AstNode? anc = node.parent; anc != null; anc = anc.parent) {
      if (anc is FunctionBody ||
          anc is MethodDeclaration ||
          anc is FunctionDeclaration) {
        break;
      }
      if (anc is TryStatement &&
          anc.finallyBlock != null &&
          beforeOffset >= anc.finallyBlock!.offset &&
          beforeOffset <= anc.finallyBlock!.end) {
        return true;
      }
    }
    return false;
  }

  @override
  void visitIfStatement(IfStatement node) {
    if (found) {
      return;
    }
    node.expression.accept(this);
    if (found) {
      return;
    }
    final bool inEnclosingFinally = _enclosingTryFinallyContainsBefore(node);
    final bool beforeInsideThen =
        beforeOffset >= node.thenStatement.offset &&
        beforeOffset <= node.thenStatement.end;
    if (beforeInsideThen ||
        inEnclosingFinally ||
        node.offset < afterOffset ||
        !ir.statementAlwaysExits(node.thenStatement)) {
      node.thenStatement.accept(this);
    }
    final Statement? elseStmt = node.elseStatement;
    if (elseStmt != null) {
      final bool beforeInsideElse =
          beforeOffset >= elseStmt.offset && beforeOffset <= elseStmt.end;
      if (beforeInsideElse ||
          inEnclosingFinally ||
          node.offset < afterOffset ||
          !ir.statementAlwaysExits(elseStmt)) {
        elseStmt.accept(this);
      }
    }
  }

  @override
  void visitAwaitExpression(AwaitExpression node) {
    if (node.offset >= afterOffset && node.offset < beforeOffset) {
      found = true;
      return;
    }
    super.visitAwaitExpression(node);
  }
}

class _HelperReturnsParamInspector extends RecursiveAstVisitor<void> {
  _HelperReturnsParamInspector(this.rootBody, this.paramName);

  final FunctionBody rootBody;
  final String paramName;
  bool sawReturn = false;
  bool sawUnsafeReturn = false;

  bool get alwaysReturnsParam => sawReturn && !sawUnsafeReturn;

  bool _scanExprAndPreservesParam(Expression e, Set<String> safeVars) {
    final Expression u = e.unParenthesized;
    if (u is AsExpression) {
      return _scanExprAndPreservesParam(u.expression, safeVars);
    }
    if (u is SimpleIdentifier) {
      return safeVars.contains(u.name);
    }
    if (u is CascadeExpression) {
      final bool targetSafe = _scanExprAndPreservesParam(u.target, safeVars);
      final Expression targetCore = _unwrapExpr(u.target);
      bool clearedTarget = false;
      for (final Expression sec in u.cascadeSections) {
        if (sec is MethodInvocation &&
            sec.methodName.name == 'clear' &&
            targetCore is SimpleIdentifier &&
            safeVars.contains(targetCore.name)) {
          safeVars.clear();
          clearedTarget = true;
        } else {
          _scanExprSideEffects(sec, safeVars);
        }
      }
      return targetSafe && !clearedTarget;
    }
    if (u is AssignmentExpression) {
      final bool rhsSafe = _scanExprAndPreservesParam(
        u.rightHandSide,
        safeVars,
      );
      final Expression lhs = u.leftHandSide.unParenthesized;
      if (lhs is SimpleIdentifier) {
        if (u.operator.lexeme == '=' && rhsSafe) {
          safeVars.add(lhs.name);
        } else {
          safeVars.remove(lhs.name);
        }
        return u.operator.lexeme == '=' && rhsSafe;
      }
      _scanExprSideEffects(lhs, safeVars);
      return false;
    }
    if (u is ConditionalExpression) {
      _scanExprSideEffects(u.condition, safeVars);
      final Set<String> thenVars = Set<String>.of(safeVars);
      final Set<String> elseVars = Set<String>.of(safeVars);
      final bool thenSafe = _scanExprAndPreservesParam(
        u.thenExpression,
        thenVars,
      );
      final bool elseSafe = _scanExprAndPreservesParam(
        u.elseExpression,
        elseVars,
      );
      safeVars
        ..clear()
        ..addAll(thenVars.intersection(elseVars));
      return thenSafe && elseSafe;
    }
    _scanExprSideEffects(u, safeVars);
    return false;
  }

  void _scanExprSideEffects(Expression expr, Set<String> safeVars) {
    final Expression u = expr.unParenthesized;
    if (u is AssignmentExpression ||
        u is CascadeExpression ||
        u is ConditionalExpression) {
      _scanExprAndPreservesParam(u, safeVars);
      return;
    }
    if (u is MethodInvocation) {
      for (final Argument arg in u.argumentList.arguments) {
        final Expression? e = arg is NamedArgument
            ? arg.argumentExpression
            : (arg is Expression ? arg : null);
        if (e != null) {
          _scanExprSideEffects(e, safeVars);
        }
      }
      final Expression? target = u.realTarget ?? u.target;
      if (target != null) {
        _scanExprSideEffects(target, safeVars);
        if (u.methodName.name == 'clear') {
          final Expression base = _unwrapExpr(target);
          if (base is SimpleIdentifier && safeVars.contains(base.name)) {
            safeVars.clear();
          }
        }
      }
      return;
    }
    if (u is ParenthesizedExpression) {
      _scanExprSideEffects(u.expression, safeVars);
    } else if (u is BinaryExpression) {
      _scanExprSideEffects(u.leftOperand, safeVars);
      _scanExprSideEffects(u.rightOperand, safeVars);
    } else if (u is PrefixExpression) {
      _scanExprSideEffects(u.operand, safeVars);
    } else if (u is PostfixExpression) {
      _scanExprSideEffects(u.operand, safeVars);
    }
  }

  ({bool fallsThrough, Set<String> outSafe}) _walkStmt(
    Statement stmt,
    Set<String> safeIn,
  ) {
    final Set<String> cur = Set<String>.of(safeIn);
    if (stmt is Block) {
      for (final Statement s in stmt.statements) {
        final res = _walkStmt(s, cur);
        cur
          ..clear()
          ..addAll(res.outSafe);
        if (!res.fallsThrough) {
          return (fallsThrough: false, outSafe: cur);
        }
      }
      return (fallsThrough: true, outSafe: cur);
    }
    if (stmt is VariableDeclarationStatement) {
      for (final VariableDeclaration v in stmt.variables.variables) {
        if (v.initializer != null) {
          if (_scanExprAndPreservesParam(v.initializer!, cur)) {
            cur.add(v.name.lexeme);
          } else {
            cur.remove(v.name.lexeme);
          }
        } else {
          cur.remove(v.name.lexeme);
        }
      }
      return (fallsThrough: true, outSafe: cur);
    }
    if (stmt is ExpressionStatement) {
      _scanExprSideEffects(stmt.expression, cur);
      if (stmt.expression is ThrowExpression ||
          stmt.expression is RethrowExpression) {
        return (fallsThrough: false, outSafe: cur);
      }
      return (fallsThrough: true, outSafe: cur);
    }
    if (stmt is ReturnStatement) {
      sawReturn = true;
      if (stmt.expression == null) {
        sawUnsafeReturn = true;
      } else if (!_scanExprAndPreservesParam(stmt.expression!, cur)) {
        sawUnsafeReturn = true;
      }
      return (fallsThrough: false, outSafe: cur);
    }
    if (stmt is IfStatement) {
      _scanExprSideEffects(stmt.expression, cur);
      final thenRes = _walkStmt(stmt.thenStatement, cur);
      final elseRes = stmt.elseStatement != null
          ? _walkStmt(stmt.elseStatement!, cur)
          : (fallsThrough: true, outSafe: Set<String>.of(cur));
      if (!thenRes.fallsThrough && !elseRes.fallsThrough) {
        return (fallsThrough: false, outSafe: cur);
      }
      if (!thenRes.fallsThrough) {
        return (fallsThrough: true, outSafe: elseRes.outSafe);
      }
      if (!elseRes.fallsThrough) {
        return (fallsThrough: true, outSafe: thenRes.outSafe);
      }
      return (
        fallsThrough: true,
        outSafe: thenRes.outSafe.intersection(elseRes.outSafe),
      );
    }
    if (stmt is TryStatement) {
      final bodyRes = _walkStmt(stmt.body, cur);
      final List<Set<String>> fallCandidates = <Set<String>>[
        if (bodyRes.fallsThrough) bodyRes.outSafe,
      ];
      for (final CatchClause cc in stmt.catchClauses) {
        final ccRes = _walkStmt(cc.body, cur);
        if (ccRes.fallsThrough) {
          fallCandidates.add(ccRes.outSafe);
        }
      }
      if (fallCandidates.isEmpty) {
        if (stmt.finallyBlock != null) {
          _walkStmt(stmt.finallyBlock!, const <String>{});
        }
        return const (fallsThrough: false, outSafe: <String>{});
      }
      Set<String> post = Set<String>.of(fallCandidates.first);
      for (int i = 1; i < fallCandidates.length; i++) {
        post = post.intersection(fallCandidates[i]);
      }
      if (stmt.finallyBlock != null) {
        final finRes = _walkStmt(stmt.finallyBlock!, post);
        return (fallsThrough: finRes.fallsThrough, outSafe: finRes.outSafe);
      }
      return (fallsThrough: true, outSafe: post);
    }
    if (stmt is ForStatement || stmt is WhileStatement || stmt is DoStatement) {
      final Statement loopBody = stmt is ForStatement
          ? stmt.body
          : (stmt is WhileStatement ? stmt.body : (stmt as DoStatement).body);
      final bodyRes = _walkStmt(loopBody, cur);
      return (fallsThrough: true, outSafe: cur.intersection(bodyRes.outSafe));
    }
    if (stmt is SwitchStatement) {
      _scanExprSideEffects(stmt.expression, cur);
      Set<String>? merged;
      for (final SwitchMember m in stmt.members) {
        Set<String> caseSafe = Set<String>.of(cur);
        bool exited = false;
        for (final Statement ms in m.statements) {
          final r = _walkStmt(ms, caseSafe);
          caseSafe = r.outSafe;
          if (!r.fallsThrough) {
            exited = true;
            break;
          }
        }
        if (!exited) {
          merged = merged == null ? caseSafe : merged.intersection(caseSafe);
        }
      }
      return (fallsThrough: true, outSafe: merged ?? cur);
    }
    return (fallsThrough: true, outSafe: cur);
  }

  @override
  void visitFunctionExpression(FunctionExpression node) {
    if (!identical(node.body, rootBody)) {
      return;
    }
    super.visitFunctionExpression(node);
  }

  @override
  void visitFunctionDeclarationStatement(FunctionDeclarationStatement node) {}

  @override
  void visitExpressionFunctionBody(ExpressionFunctionBody node) {
    if (!identical(node, rootBody)) {
      return;
    }
    sawReturn = true;
    if (!_scanExprAndPreservesParam(node.expression, <String>{paramName})) {
      sawUnsafeReturn = true;
    }
  }

  @override
  void visitBlockFunctionBody(BlockFunctionBody node) {
    if (!identical(node, rootBody)) {
      return;
    }
    _walkStmt(node.block, <String>{paramName});
  }
}

class _SessionCaptureFinder extends RecursiveAstVisitor<void> {
  _SessionCaptureFinder(this.openerNode);

  final MethodInvocation openerNode;
  bool captured = false;

  static bool _stmtAlwaysExits(Statement stmt) {
    if (stmt is ReturnStatement) {
      return true;
    }
    if (stmt is ExpressionStatement) {
      return stmt.expression is ThrowExpression ||
          stmt.expression is RethrowExpression;
    }
    if (stmt is Block) {
      for (final Statement s in stmt.statements) {
        if (_stmtAlwaysExits(s)) {
          return true;
        }
      }
      return false;
    }
    if (stmt is IfStatement && stmt.elseStatement != null) {
      return _stmtAlwaysExits(stmt.thenStatement) &&
          _stmtAlwaysExits(stmt.elseStatement!);
    }
    return false;
  }

  bool _openerInside(AstNode node) =>
      openerNode.offset >= node.offset && openerNode.end <= node.end;

  bool _exprDominatesCapture(Expression expr) {
    if (expr.offset >= openerNode.offset) {
      return false;
    }
    final Expression u = expr.unParenthesized;
    if (u is AsExpression) {
      return _exprDominatesCapture(u.expression);
    }
    if (u is AwaitExpression) {
      return _exprDominatesCapture(u.expression);
    }
    if (u is PrefixExpression) {
      return _exprDominatesCapture(u.operand);
    }
    if (u is PostfixExpression) {
      return _exprDominatesCapture(u.operand);
    }
    if (u is CascadeExpression) {
      if (_exprDominatesCapture(u.target)) {
        return true;
      }
      for (final Expression sec in u.cascadeSections) {
        if (_exprDominatesCapture(sec)) {
          return true;
        }
      }
      return false;
    }
    if (u is AssignmentExpression) {
      if (u.operator.lexeme == '??=') {
        return _exprDominatesCapture(u.leftHandSide);
      }
      return _exprDominatesCapture(u.leftHandSide) ||
          _exprDominatesCapture(u.rightHandSide);
    }
    if (u is BinaryExpression) {
      final String op = u.operator.lexeme;
      if (op == '&&' || op == '||' || op == '??') {
        return _exprDominatesCapture(u.leftOperand);
      }
      return _exprDominatesCapture(u.leftOperand) ||
          _exprDominatesCapture(u.rightOperand);
    }
    if (u is ConditionalExpression) {
      if (_exprDominatesCapture(u.condition)) {
        return true;
      }
      if (_openerInside(u.thenExpression)) {
        return _exprDominatesCapture(u.thenExpression);
      }
      if (_openerInside(u.elseExpression)) {
        return _exprDominatesCapture(u.elseExpression);
      }
      if (u.end <= openerNode.offset) {
        return _exprDominatesCapture(u.thenExpression) &&
            _exprDominatesCapture(u.elseExpression);
      }
      return false;
    }
    if (u is MethodInvocation) {
      if (u.offset < openerNode.offset &&
          (u.methodName.name == '_forkCaptureActionSession' ||
              u.methodName.name == 'captureSession')) {
        return true;
      }
      final Expression? target = u.realTarget ?? u.target;
      if (target != null && _exprDominatesCapture(target)) {
        return true;
      }
      for (final Argument arg in u.argumentList.arguments) {
        final Expression? ae = arg is NamedArgument
            ? arg.argumentExpression
            : (arg is Expression ? arg : null);
        if (ae != null && _exprDominatesCapture(ae)) {
          return true;
        }
      }
      return false;
    }
    if (u is InstanceCreationExpression) {
      for (final Argument arg in u.argumentList.arguments) {
        final Expression? ae = arg is NamedArgument
            ? arg.argumentExpression
            : (arg is Expression ? arg : null);
        if (ae != null && _exprDominatesCapture(ae)) {
          return true;
        }
      }
      return false;
    }
    if (u is FunctionExpressionInvocation) {
      for (final Argument arg in u.argumentList.arguments) {
        final Expression? ae = arg is NamedArgument
            ? arg.argumentExpression
            : (arg is Expression ? arg : null);
        if (ae != null && _exprDominatesCapture(ae)) {
          return true;
        }
      }
      return false;
    }
    if (u is FunctionExpression) {
      return false;
    }
    return false;
  }

  bool _stmtListDominatesCapture(List<Statement> stmts) {
    for (final Statement s in stmts) {
      if (s.offset >= openerNode.offset) {
        return false;
      }
      if (_stmtDominatesCapture(s)) {
        return true;
      }
      if (!_openerInside(s) && _stmtAlwaysExits(s)) {
        return false;
      }
    }
    return false;
  }

  bool _stmtDominatesCapture(Statement stmt) {
    if (stmt.offset >= openerNode.offset) {
      return false;
    }
    if (stmt is Block) {
      return _stmtListDominatesCapture(stmt.statements);
    }
    if (stmt is VariableDeclarationStatement) {
      for (final VariableDeclaration v in stmt.variables.variables) {
        if (v.initializer != null && _exprDominatesCapture(v.initializer!)) {
          return true;
        }
      }
      return false;
    }
    if (stmt is ExpressionStatement) {
      return _exprDominatesCapture(stmt.expression);
    }
    if (stmt is ReturnStatement) {
      return stmt.expression != null && _exprDominatesCapture(stmt.expression!);
    }
    if (stmt is IfStatement) {
      if (_exprDominatesCapture(stmt.expression)) {
        return true;
      }
      if (_openerInside(stmt.thenStatement)) {
        return _stmtDominatesCapture(stmt.thenStatement);
      }
      final Statement? elseStmt = stmt.elseStatement;
      if (elseStmt != null && _openerInside(elseStmt)) {
        return _stmtDominatesCapture(elseStmt);
      }
      if (stmt.end <= openerNode.offset && elseStmt != null) {
        final bool thenExits = _stmtAlwaysExits(stmt.thenStatement);
        final bool elseExits = _stmtAlwaysExits(elseStmt);
        return (!thenExits || !elseExits) &&
            (thenExits || _stmtDominatesCapture(stmt.thenStatement)) &&
            (elseExits || _stmtDominatesCapture(elseStmt));
      }
      return false;
    }
    if (stmt is SwitchStatement) {
      if (_exprDominatesCapture(stmt.expression)) {
        return true;
      }
      for (final SwitchMember m in stmt.members) {
        if (m.statements.any(_openerInside)) {
          return _stmtListDominatesCapture(m.statements);
        }
      }
      if (stmt.end <= openerNode.offset) {
        bool hasCatchAll = false;
        bool hasNonExiting = false;
        for (int i = 0; i < stmt.members.length; i++) {
          final SwitchMember m = stmt.members[i];
          if (m is SwitchDefault) {
            hasCatchAll = true;
          } else if (m is SwitchPatternCase &&
              m.guardedPattern.whenClause == null &&
              m.guardedPattern.pattern is WildcardPattern) {
            hasCatchAll = true;
          }
          // Fallthrough empty label groups share the next non-empty body.
          if (m.statements.isEmpty && i + 1 < stmt.members.length) {
            continue;
          }
          final bool exits = m.statements.any(_stmtAlwaysExits);
          if (!exits) {
            hasNonExiting = true;
            if (!_stmtListDominatesCapture(m.statements)) {
              return false;
            }
          }
        }
        return hasCatchAll && hasNonExiting;
      }
      return false;
    }
    if (stmt is DoStatement) {
      return _stmtDominatesCapture(stmt.body);
    }
    if (stmt is ForStatement) {
      if (_openerInside(stmt.body)) {
        return _stmtDominatesCapture(stmt.body);
      }
      return false;
    }
    if (stmt is WhileStatement) {
      if (_exprDominatesCapture(stmt.condition)) {
        return true;
      }
      if (_openerInside(stmt.body)) {
        return _stmtDominatesCapture(stmt.body);
      }
      return false;
    }
    if (stmt is TryStatement) {
      if (stmt.finallyBlock != null &&
          _stmtDominatesCapture(stmt.finallyBlock!)) {
        return true;
      }
      final bool bodyExits = _stmtAlwaysExits(stmt.body);
      final bool bodyCap = _stmtDominatesCapture(stmt.body);
      final bool catchesOk = stmt.catchClauses.every(
        (c) => _stmtAlwaysExits(c.body) || _stmtDominatesCapture(c.body),
      );
      if (stmt.catchClauses.any((c) => _openerInside(c.body))) {
        for (final CatchClause cc in stmt.catchClauses) {
          if (_openerInside(cc.body)) {
            return _stmtDominatesCapture(cc.body);
          }
        }
      }
      if (_openerInside(stmt.body)) {
        return bodyCap;
      }
      return (!bodyExits || stmt.catchClauses.isNotEmpty) &&
          (bodyExits || bodyCap) &&
          catchesOk;
    }
    return false;
  }

  @override
  void visitBlockFunctionBody(BlockFunctionBody node) {
    if (_stmtDominatesCapture(node.block)) {
      captured = true;
    }
  }

  @override
  void visitExpressionFunctionBody(ExpressionFunctionBody node) {
    if (_exprDominatesCapture(node.expression)) {
      captured = true;
    }
  }
}

class _DiscardedFutureFinder extends RecursiveAstVisitor<void> {
  _DiscardedFutureFinder(this.inspectExpr);

  final Expression? Function(Expression) inspectExpr;

  /// Every statement-level dropped Future, in source order.
  final List<Expression> bad = <Expression>[];

  @override
  void visitFunctionExpression(FunctionExpression node) {}

  @override
  void visitFunctionDeclarationStatement(FunctionDeclarationStatement node) {}

  @override
  void visitExpressionStatement(ExpressionStatement node) {
    final Expression u = node.expression.unParenthesized;
    bool found = false;
    if (u is CascadeExpression) {
      for (final Expression sec in u.cascadeSections) {
        final Expression? dropped = inspectExpr(sec);
        if (dropped != null) {
          bad.add(dropped);
          found = true;
        }
      }
    }
    final Expression? dropped = inspectExpr(node.expression);
    if (dropped != null) {
      bad.add(dropped);
      found = true;
    }
    if (!found) {
      super.visitExpressionStatement(node);
    }
  }
}

class _CollectionMutationFinder extends RecursiveAstVisitor<void> {
  _CollectionMutationFinder(this.collName, {this.beforeOffset});

  static const Set<String> _kMutatingMethods = <String>{
    'add',
    'addAll',
    'insert',
    'insertAll',
    'replaceRange',
    'fillRange',
    'setAll',
    'addEntries',
    'putIfAbsent',
  };

  final String collName;
  final int? beforeOffset;
  bool mutated = false;

  static const Set<String> _kSyncIterMethods = <String>{
    'forEach',
    'map',
    'where',
    'expand',
    'fold',
    'reduce',
    'any',
    'every',
  };

  @override
  void visitFunctionExpression(FunctionExpression node) {
    if (node.body.isAsynchronous) {
      return;
    }
    AstNode? p = node.parent;
    while (p is ParenthesizedExpression) {
      p = p.parent;
    }
    if (p is FunctionExpressionInvocation) {
      super.visitFunctionExpression(node);
      return;
    }
    if (p is NamedArgument) {
      p = p.parent;
    }
    if (p is ArgumentList &&
        p.parent is MethodInvocation &&
        _kSyncIterMethods.contains(
          (p.parent! as MethodInvocation).methodName.name,
        )) {
      super.visitFunctionExpression(node);
    }
  }

  @override
  void visitFunctionDeclarationStatement(FunctionDeclarationStatement node) {}

  @override
  void visitAssignmentExpression(AssignmentExpression node) {
    if (mutated || (beforeOffset != null && node.offset >= beforeOffset!)) {
      return;
    }
    final Expression lhs = node.leftHandSide.unParenthesized;
    if (lhs is SimpleIdentifier && lhs.name == collName) {
      mutated = true;
      return;
    }
    if (lhs is IndexExpression &&
        lhs.target?.unParenthesized.toSource() == collName) {
      mutated = true;
      return;
    }
    super.visitAssignmentExpression(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (mutated || (beforeOffset != null && node.offset >= beforeOffset!)) {
      return;
    }
    final Expression? target = node.realTarget ?? node.target;
    if (target?.unParenthesized.toSource() == collName &&
        _kMutatingMethods.contains(node.methodName.name)) {
      mutated = true;
      return;
    }
    super.visitMethodInvocation(node);
  }
}

extension on MethodInvocation {
  AstNode? get constructorOrMethod => methodName;
}
