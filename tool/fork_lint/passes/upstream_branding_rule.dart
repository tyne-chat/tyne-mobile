// Fork: string literals naming an upstream (Fluxer) host or app ID send Tyne
// users to Fluxer. #541, #546, #558, #737, #875 and #1013 each came in with
// upstream code (tyne-chat/tyne#1018). The same patterns as the monorepo's
// `upstream-branding` (`scripts/fork-lint/passes/upstream-branding.mjs`).
// Fork: CLI linter imports analyzer from transitive SDK deps.
// ignore_for_file: depend_on_referenced_packages

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';

import '../ir.dart';
import 'safety_pass.dart' show SafetyEmit;

/// Upstream hosts with any subdomain, app IDs under `app.fluxer.`, the
/// upstream GitHub org, and Fluxer's Google Play and App Store listings.
final RegExp _upstreamBranding = RegExp(
  r'(?<![a-z0-9-])(?:[a-z0-9-]+\.)*fluxer(?:status|static|usercontent)?\.(?:app|gg|dev|com|media|gift|tools)(?![a-z0-9-])'
  r'|(?<![a-z0-9.-])app\.fluxer(?:\.[a-z0-9-]+)+'
  r'|github\.com/fluxerapp(?![a-z0-9-])'
  r'|[?&]id=com\.fluxer(?:\.[a-z0-9_]+)*(?![a-z0-9_.])'
  r'|apps\.apple\.com/[^\s\x27"]*id6761338365',
  caseSensitive: false,
);

/// The distinct upstream hosts or IDs [text] names, lowercased.
List<String> upstreamBrandingMatches(String text) {
  final String lower = text.toLowerCase();
  if (!lower.contains('fluxer') && !lower.contains('id6761338365')) {
    return const <String>[];
  }
  return <String>{
    for (final RegExpMatch m in _upstreamBranding.allMatches(text))
      m[0]!.toLowerCase().replaceFirst(RegExp('^[?&]id='), ''),
  }.toList();
}

/// Reports `upstream-branding` in production code under `lib/`.
void runUpstreamBrandingRule(
  DartFileIR ir,
  CompilationUnit unit,
  LineInfo lineInfo,
  SafetyEmit emit,
) {
  final String file = ir.sourceUnit.file;
  if (!file.startsWith('lib/') || file.endsWith('_test.dart')) {
    return;
  }
  unit.accept(_BrandingVisitor(ir, lineInfo, emit, file));
}

class _BrandingVisitor extends RecursiveAstVisitor<void> {
  _BrandingVisitor(this.ir, this.lineInfo, this.emit, this.file);

  final DartFileIR ir;
  final LineInfo lineInfo;
  final SafetyEmit emit;
  final String file;

  @override
  void visitSimpleStringLiteral(SimpleStringLiteral node) {
    final AstNode? parent = node.parent;
    // Import, export and part URIs name packages, not hosts.
    if (parent is! UriBasedDirective && parent is! Configuration) {
      _check(node, node.value);
    }
    super.visitSimpleStringLiteral(node);
  }

  @override
  void visitInterpolationString(InterpolationString node) {
    _check(node, node.value);
    super.visitInterpolationString(node);
  }

  void _check(AstNode node, String text) {
    for (final String host in upstreamBrandingMatches(text)) {
      final CharacterLocation loc = lineInfo.getLocation(node.offset);
      final String message =
          '`$host` names an upstream (Fluxer) host or ID, so it can send '
          "Tyne users to Fluxer (use the instance's own endpoints or Tyne's, "
          'or record why it is right; tyne-chat/tyne#1018)';
      emit(
        linter: 'safety',
        rule: 'upstream-branding',
        line: loc.lineNumber,
        col: loc.columnNumber,
        message: message,
        formatted:
            '$file:${loc.lineNumber}:${loc.columnNumber}: '
            '[upstream-branding] $message',
        ignoreKinds: const <String>['safety-lint-ignore'],
        enclosing: ir.enclosingSymbol(node),
        symbol: host,
      );
    }
  }
}
