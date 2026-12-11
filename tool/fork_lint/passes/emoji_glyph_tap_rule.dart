// Fork: a widget test that taps an emoji glyph instead of the button around it
// is flaky (tyne-chat/tyne#1165, #1202). Until the glyph's asset load settles
// (real async, which advances only in `runAsync` turns), the glyph paints an
// empty placeholder that takes no hits, so on a loaded machine the tap's hit
// check fails with "would not receive pointer events".
// Fork: CLI linter imports analyzer from transitive SDK deps.
// ignore_for_file: depend_on_referenced_packages

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';

import '../ir.dart';
import '../rules.dart' show isForkTestFile;
import 'safety_pass.dart' show SafetyEmit;

/// Widgets that paint an emoji from an asset or image loaded asynchronously,
/// with no gesture handling of their own: an empty placeholder until the load
/// settles (`CachedEmojiAssetImage`; `CachedEmojiImage`, for custom emoji,
/// stays empty if it fails too), or present only after it fails
/// (`SystemEmojiFallback`). Widgets that wrap a glyph in their own tap target
/// (`SignalEmoji`, `ForumEmoji`) are not listed: tapping those is fine.
/// `FluxerEmojiWidget` is not listed either: the markdown renderer may wrap
/// it in an interaction handler.
const Set<String> kLatePaintingEmojiGlyphs = <String>{
  'UnicodeEmojiWidget',
  'CachedEmojiAssetImage',
  'CachedEmojiImage',
  'EmojiAssetImage',
  'SystemEmojiFallback',
  'QuickReactionGlyph',
  'ReactionEmojiGlyph',
  'SpriteEmoji',
  'FluxerAnimatedEmojiImage',
};

/// `WidgetController` gestures that find the target's centre and check that a
/// hit there reaches it.
const Set<String> _checkedGestures = <String>{
  'tap',
  'longPress',
  'press',
  'drag',
  'fling',
  'timedDrag',
};

/// Reports `emoji-glyph-tap` in fork test files: a checked gesture whose
/// finder resolves to a late-painting emoji glyph.
///
/// The finder is followed through `.first`, `.last`, `.at()`,
/// `.hitTestable()`, `find.descendant` (a glyph as `of:` or `matching:`),
/// `find.ancestor(matching:)`, `find.byWidgetPredicate` predicates with an
/// `is <Glyph>` test (inline, or a local or top-level function), local and
/// top-level variables (every value assigned before the gesture), and
/// same-file functions and getters returning a finder (every `return`). A
/// finder that climbs from the glyph to something else (`find.ancestor(of:
/// glyph, matching: find.byType(GestureDetector))`) is the fix and passes; so
/// does `warnIfMissed: false`, an explicit opt-out of the hit check that
/// `test/flutter_test_config.dart` makes fatal.
/// Static gaps: finders built in another file, passed in as parameters or held
/// in fields; `find.text`/`find.byKey` on a glyph's contents; and other widgets
/// that paint late (avatars, network images, `FluxerEmojiWidget` without an
/// interaction handler).
void runEmojiGlyphTapRule(
  DartFileIR ir,
  CompilationUnit unit,
  LineInfo lineInfo,
  SafetyEmit emit,
) {
  final String file = ir.sourceUnit.file;
  if (!isForkTestFile(file)) {
    return;
  }
  unit.accept(_GlyphTapVisitor(ir, unit, lineInfo, emit, file));
}

class _GlyphTapVisitor extends RecursiveAstVisitor<void> {
  _GlyphTapVisitor(this.ir, this.unit, this.lineInfo, this.emit, this.file);

  final DartFileIR ir;
  final CompilationUnit unit;
  final LineInfo lineInfo;
  final SafetyEmit emit;
  final String file;

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (node.target != null &&
        _checkedGestures.contains(node.methodName.name) &&
        !_skipsHitCheck(node.argumentList)) {
      final Expression? finder = _firstPositional(node.argumentList);
      if (finder != null) {
        final String? glyph = _glyphOf(finder, node, 0);
        if (glyph != null) {
          _report(node, glyph);
        }
      }
    }
    super.visitMethodInvocation(node);
  }

  bool _skipsHitCheck(ArgumentList args) => args.arguments.any(
    (Argument a) =>
        a is NamedArgument &&
        a.name.lexeme == 'warnIfMissed' &&
        a.argumentExpression.unParenthesized is BooleanLiteral &&
        !(a.argumentExpression.unParenthesized as BooleanLiteral).value,
  );

  Expression? _firstPositional(ArgumentList args) {
    for (final Argument a in args.arguments) {
      if (a is Expression) {
        return a;
      }
    }
    return null;
  }

  Expression? _named(ArgumentList args, String name) {
    for (final Argument a in args.arguments) {
      if (a is NamedArgument && a.name.lexeme == name) {
        return a.argumentExpression;
      }
    }
    return null;
  }

  /// The glyph type [e] finds, or null when it finds something else or
  /// cannot be followed.
  String? _glyphOf(Expression e, AstNode useSite, int depth) {
    if (depth > 8) {
      return null;
    }
    final Expression u = e.unParenthesized;
    switch (u) {
      case PropertyAccess(
            :final Expression? target,
            :final SimpleIdentifier propertyName,
          )
          when target != null && _passThrough(propertyName.name):
        return _glyphOf(target, useSite, depth + 1);
      case PrefixedIdentifier(
            :final SimpleIdentifier prefix,
            :final SimpleIdentifier identifier,
          )
          when _passThrough(identifier.name):
        return _glyphOf(prefix, useSite, depth + 1);
      case MethodInvocation():
        return _glyphOfCall(u, useSite, depth);
      case SimpleIdentifier():
        final List<Expression>? values = _valuesOf(u.name, useSite);
        if (values == null) {
          final List<Expression> returned = _returnedBy(u.name, getter: true);
          return _firstGlyph(returned, depth);
        }
        return _firstGlyph(values, depth);
      default:
        return null;
    }
  }

  bool _passThrough(String name) => name == 'first' || name == 'last';

  String? _firstGlyph(List<Expression> values, int depth) {
    for (final Expression value in values) {
      final String? glyph = _glyphOf(value, value, depth + 1);
      if (glyph != null) {
        return glyph;
      }
    }
    return null;
  }

  String? _glyphOfCall(MethodInvocation call, AstNode useSite, int depth) {
    final Expression? target = call.target;
    final String name = call.methodName.name;
    if (target is SimpleIdentifier && target.name == 'find') {
      switch (name) {
        case 'byType':
          final Expression? type = _firstPositional(call.argumentList);
          final String source = type?.toSource() ?? '';
          final String bare = source.contains('<')
              ? source.substring(0, source.indexOf('<'))
              : source;
          return kLatePaintingEmojiGlyphs.contains(bare) ? bare : null;
        case 'byWidgetPredicate':
          final Expression? predicate = _firstPositional(call.argumentList);
          return predicate == null ? null : _glyphTestedIn(predicate, call);
        case 'descendant':
          // Anything inside a glyph paints late with it.
          final Expression? of = _named(call.argumentList, 'of');
          final String? outer = of == null
              ? null
              : _glyphOf(of, useSite, depth + 1);
          if (outer != null) {
            return outer;
          }
          final Expression? matching = _named(call.argumentList, 'matching');
          return matching == null
              ? null
              : _glyphOf(matching, useSite, depth + 1);
        case 'ancestor':
          final Expression? matching = _named(call.argumentList, 'matching');
          return matching == null
              ? null
              : _glyphOf(matching, useSite, depth + 1);
        default:
          return null;
      }
    }
    if (target != null && (name == 'at' || name == 'hitTestable')) {
      return _glyphOf(target, useSite, depth + 1);
    }
    if (target == null) {
      return _firstGlyph(_returnedBy(name, getter: false), depth);
    }
    return null;
  }

  /// The first late-painting glyph type an `is` test in [predicate] names:
  /// an inline closure, or a local variable or same-file function holding one.
  String? _glyphTestedIn(Expression predicate, AstNode useSite) {
    final Expression u = predicate.unParenthesized;
    final List<AstNode> bodies = <AstNode>[];
    if (u is FunctionExpression) {
      bodies.add(u.body);
    } else if (u is SimpleIdentifier) {
      for (final Expression value
          in _valuesOf(u.name, useSite) ?? const <Expression>[]) {
        if (value.unParenthesized is FunctionExpression) {
          bodies.add((value.unParenthesized as FunctionExpression).body);
        }
      }
      final FunctionDeclaration? function = _function(u.name, getter: false);
      if (function != null) {
        bodies.add(function.functionExpression.body);
      }
    }
    for (final AstNode body in bodies) {
      final _IsTypeCollector collector = _IsTypeCollector();
      body.accept(collector);
      for (final String type in collector.types) {
        if (kLatePaintingEmojiGlyphs.contains(type)) {
          return type;
        }
      }
    }
    return null;
  }

  /// Every value the nearest variable called [name] can hold at [useSite]:
  /// its initializer and each assignment to it before [useSite], for a
  /// variable declared earlier in an enclosing block, or at the top level.
  /// Null when no such variable is found.
  List<Expression>? _valuesOf(String name, AstNode useSite) {
    for (AstNode? cur = useSite.parent; cur != null; cur = cur.parent) {
      if (cur is Block) {
        VariableDeclaration? found;
        for (final Statement statement in cur.statements) {
          if (statement.offset >= useSite.offset) {
            break;
          }
          if (statement is VariableDeclarationStatement) {
            for (final VariableDeclaration v in statement.variables.variables) {
              if (v.name.lexeme == name) {
                found = v;
              }
            }
          }
        }
        if (found != null) {
          final _AssignmentCollector assignments = _AssignmentCollector(
            name,
            found.end,
            useSite.offset,
          );
          cur.accept(assignments);
          return <Expression>[
            if (found.initializer != null) found.initializer!,
            ...assignments.values,
          ];
        }
      }
    }
    for (final CompilationUnitMember member in unit.declarations) {
      if (member is TopLevelVariableDeclaration) {
        for (final VariableDeclaration v in member.variables.variables) {
          if (v.name.lexeme == name) {
            return <Expression>[if (v.initializer != null) v.initializer!];
          }
        }
      }
    }
    return null;
  }

  FunctionDeclaration? _function(String name, {required bool getter}) {
    for (final CompilationUnitMember member in unit.declarations) {
      if (member is FunctionDeclaration &&
          member.name.lexeme == name &&
          member.isGetter == getter) {
        return member;
      }
    }
    return null;
  }

  /// What a same-file top-level function (or getter) called [name] can
  /// return: its arrow body, or every `return` in its block body.
  List<Expression> _returnedBy(String name, {required bool getter}) {
    final FunctionDeclaration? function = _function(name, getter: getter);
    if (function == null) {
      return const <Expression>[];
    }
    final FunctionBody body = function.functionExpression.body;
    if (body is ExpressionFunctionBody) {
      return <Expression>[body.expression];
    }
    final _ReturnCollector returns = _ReturnCollector();
    body.accept(returns);
    return returns.values;
  }

  void _report(MethodInvocation node, String glyph) {
    final CharacterLocation loc = lineInfo.getLocation(node.offset);
    final String gesture = node.methodName.name;
    final String message =
        '`$gesture` on an emoji glyph (`$glyph`) in a fork test: the glyph '
        'paints an empty placeholder that takes no hits until its asset load '
        'settles, so the hit check fails under load; use the button around '
        'it (`find.ancestor(of: <glyph>, matching: '
        'find.byType(GestureDetector)).first`; tyne-chat/tyne#1202)';
    emit(
      linter: 'safety',
      rule: 'emoji-glyph-tap',
      line: loc.lineNumber,
      col: loc.columnNumber,
      message: message,
      formatted:
          '$file:${loc.lineNumber}:${loc.columnNumber}: '
          '[emoji-glyph-tap] $message',
      ignoreKinds: const <String>['safety-lint-ignore'],
      enclosing: ir.enclosingSymbol(node),
      symbol: glyph,
    );
  }
}

/// Values assigned to [name] by `=` between [from] and [to].
class _AssignmentCollector extends RecursiveAstVisitor<void> {
  _AssignmentCollector(this.name, this.from, this.to);

  final String name;
  final int from;
  final int to;
  final List<Expression> values = <Expression>[];

  @override
  void visitAssignmentExpression(AssignmentExpression node) {
    final Expression left = node.leftHandSide;
    if (left is SimpleIdentifier &&
        left.name == name &&
        node.offset >= from &&
        node.offset < to) {
      values.add(node.rightHandSide);
    }
    super.visitAssignmentExpression(node);
  }
}

/// The expressions of a function body's own `return` statements, not those
/// of closures inside it.
class _ReturnCollector extends RecursiveAstVisitor<void> {
  final List<Expression> values = <Expression>[];

  @override
  void visitReturnStatement(ReturnStatement node) {
    if (node.expression != null) {
      values.add(node.expression!);
    }
    super.visitReturnStatement(node);
  }

  @override
  void visitFunctionExpression(FunctionExpression node) {}
}

class _IsTypeCollector extends RecursiveAstVisitor<void> {
  final List<String> types = <String>[];

  @override
  void visitIsExpression(IsExpression node) {
    if (node.notOperator == null) {
      final String source = node.type.toSource();
      types.add(
        source.contains('<')
            ? source.substring(0, source.indexOf('<'))
            : source,
      );
    }
    super.visitIsExpression(node);
  }
}
