// Fork: Stage 2 of the mobile custom compiler-pipeline linter — single
// `parseString` pass, shared `DartSourceUnit`, and rule-scoped `DirectiveTable`
// with unused/unscoped directive tracking (tyne-chat/tyne#953, tyne-chat/tyne#955).
// Fork: CLI linter imports analyzer from transitive SDK deps.
// ignore_for_file: depend_on_referenced_packages

import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';

import 'rules.dart';

final RegExp _generatedHeader = RegExp(
  'GENERATED CODE - DO NOT MODIFY BY HAND|This is a generated file|@generated',
);
final RegExp _directiveRe = RegExp(
  r'\b(safety-lint-ignore|async-ref-ignore|i18n-ignore)(?:\[([^\]]*)\])?(?:\s*:(.*))?$',
);

typedef _DirectiveMeta = ({
  String linter,
  bool requiresRuleScope,
  Set<String> allowedRules,
  Set<String> defaultRules,
});

final Set<String> _safetyDirectiveAllowedRules = <String>{
  ...kAllSafetyRules,
  ...kAllAsyncRefRules,
};

final Map<String, _DirectiveMeta> _directiveMeta = <String, _DirectiveMeta>{
  'safety-lint-ignore': (
    linter: 'safety',
    requiresRuleScope: true,
    allowedRules: _safetyDirectiveAllowedRules,
    defaultRules: const <String>{},
  ),
  'async-ref-ignore': (
    linter: 'async-ref',
    requiresRuleScope: false,
    allowedRules: kAllAsyncRefRules,
    defaultRules: kAllAsyncRefRules,
  ),
  'i18n-ignore': (
    linter: 'string',
    requiresRuleScope: false,
    allowedRules: kAllStringRules,
    defaultRules: kAllStringRules,
  ),
};

class DirectiveRecord {
  DirectiveRecord({
    required this.kind,
    required this.linter,
    required this.requiresRuleScope,
    required this.targetRules,
    required this.invalidRules,
    required this.missingScope,
    required this.missingReason,
    required this.reason,
    required this.commentLine,
    int? commentEndLine,
  }) : commentEndLine = commentEndLine ?? commentLine,
       coveredLines = <int>{
         for (
           int ln = commentLine;
           ln <= (commentEndLine ?? commentLine) + 1;
           ln++
         )
           ln,
       };

  final String kind;
  final String linter;
  final bool requiresRuleScope;
  final Set<String> targetRules;
  final List<String> invalidRules;
  final bool missingScope;
  final bool missingReason;
  final String reason;
  final int commentLine;
  final int commentEndLine;
  final Set<int> coveredLines;
  final Set<String> consumedByRules = <String>{};

  bool get isValid => !missingReason && !missingScope && invalidRules.isEmpty;
}

typedef DirectiveProblem = ({
  String linter,
  String rule,
  int line,
  int col,
  String target,
  String message,
});

String _reportLinterForDirective(DirectiveRecord d, Set<String> activeLinters) {
  if (d.kind == 'safety-lint-ignore' &&
      d.targetRules.isNotEmpty &&
      d.targetRules.every(kAllAsyncRefRules.contains) &&
      !activeLinters.contains('safety')) {
    return 'async-ref';
  }
  return d.linter;
}

/// Rule-scoped suppression directive table with consumption and staleness tracking.
class DirectiveTable {
  DirectiveTable(this.directives);

  factory DirectiveTable.empty() => DirectiveTable(const <DirectiveRecord>[]);

  factory DirectiveTable.fromCompilationUnit(
    CompilationUnit unit,
    LineInfo lineInfo,
  ) {
    final List<DirectiveRecord> records = <DirectiveRecord>[];
    for (
      Token? tok = unit.beginToken;
      tok != null;
      tok = tok.isEof ? null : tok.next
    ) {
      for (
        Token? comment = tok.precedingComments;
        comment != null;
        comment = comment.next
      ) {
        final String lexeme = comment.lexeme;
        final int startLine = lineInfo.getLocation(comment.offset).lineNumber;
        final int endOffset = comment.end > comment.offset
            ? comment.end - 1
            : comment.offset;
        final int endLine = lineInfo.getLocation(endOffset).lineNumber;
        final bool isBlockComment = lexeme.startsWith('/*');
        final List<String> subLines = lexeme.split('\n');
        for (int i = 0; i < subLines.length; i++) {
          String lineText = subLines[i];
          if (isBlockComment && i == subLines.length - 1) {
            lineText = lineText.replaceFirst(RegExp(r'\s*\*/\s*$'), '');
          }
          final RegExpMatch? match = _directiveRe.firstMatch(lineText);
          if (match == null) {
            continue;
          }
          final String kind = match[1]!;
          final String? rawBracket = match[2];
          final String? afterColon = match[3];
          // Plain prose mentioning a directive keyword without `[...]` or `:` is ignored.
          if (afterColon == null && rawBracket == null) {
            continue;
          }
          final String reason = (afterColon ?? '').trim();
          final bool missingReason = afterColon == null || reason.isEmpty;

          final _DirectiveMeta meta = _directiveMeta[kind]!;
          bool missingScope = false;
          final List<String> invalidRules = <String>[];
          final Set<String> targetRules = <String>{};

          if (rawBracket != null) {
            final List<String> parsedRules = rawBracket
                .split(',')
                .map((String s) => s.trim())
                .where((String s) => s.isNotEmpty)
                .toList();
            if (parsedRules.isEmpty) {
              invalidRules.add('');
            }
            for (final String r in parsedRules) {
              if (meta.allowedRules.contains(r)) {
                targetRules.add(r);
              } else {
                invalidRules.add(r);
              }
            }
          } else if (meta.requiresRuleScope) {
            missingScope = true;
          } else {
            targetRules.addAll(meta.defaultRules);
          }

          records.add(
            DirectiveRecord(
              kind: kind,
              linter: meta.linter,
              requiresRuleScope: meta.requiresRuleScope,
              targetRules: targetRules,
              invalidRules: invalidRules,
              missingScope: missingScope,
              missingReason: missingReason,
              reason: reason,
              commentLine: startLine + i,
              commentEndLine: endLine,
            ),
          );
        }
      }
    }
    return DirectiveTable(records);
  }

  final List<DirectiveRecord> directives;

  /// Legacy view for compatibility with callers inspecting line sets.
  Set<int> get safetyIgnoredLines => _linesForKind('safety-lint-ignore');
  Set<int> get asyncRefIgnoredLines => _linesForKind('async-ref-ignore');
  Set<int> get i18nIgnoredLines => _linesForKind('i18n-ignore');

  Set<int> _linesForKind(String kind) {
    final Set<int> out = <int>{};
    for (final DirectiveRecord d in directives) {
      if (d.kind == kind && d.isValid) {
        out.addAll(d.coveredLines);
      }
    }
    return out;
  }

  /// Checks whether any valid directive of [kinds] covers `(rule)` on any of [lines]
  /// and marks matched directives consumed for [rule].
  bool consume(List<String> kinds, String rule, List<int> lines) {
    bool matched = false;
    for (final DirectiveRecord d in directives) {
      if (!kinds.contains(d.kind) ||
          !d.isValid ||
          !d.targetRules.contains(rule)) {
        continue;
      }
      final bool coversLine = lines.any(
        (int ln) => ln > 0 && d.coveredLines.contains(ln),
      );
      if (coversLine) {
        d.consumedByRules.add(rule);
        matched = true;
      }
    }
    return matched;
  }

  /// Collects `[unscoped-ignore]`, `[invalid-ignore]`, and `[unused-ignore]` diagnostics.
  List<DirectiveProblem> collectDirectiveProblems({
    required bool Function(int line) isLineEnabled,
    required Set<String> activeLinters,
    required Map<String, Set<String>> ranRulesByLinter,
    required bool explicitRules,
  }) {
    final List<DirectiveProblem> problems = <DirectiveProblem>[];
    for (final DirectiveRecord d in directives) {
      final bool anyLineEnabled =
          isLineEnabled(d.commentLine) || d.coveredLines.any(isLineEnabled);
      if (!anyLineEnabled) {
        continue;
      }

      if (d.missingScope || d.invalidRules.isNotEmpty) {
        final bool ownerActive =
            activeLinters.contains(d.linter) ||
            (d.kind == 'safety-lint-ignore' &&
                activeLinters.contains('async-ref'));
        if (!ownerActive || explicitRules) {
          continue;
        }
        final String validNames = _directiveMeta[d.kind]!.allowedRules.join(
          ', ',
        );
        final String exampleRule = _directiveMeta[d.kind]!.allowedRules.first;
        final String detail = d.missingScope
            ? '`${d.kind}` must specify a rule scope `[$exampleRule]`'
            : '`${d.kind}` references invalid rule(s) [${d.invalidRules.join(', ')}] (valid: $validNames)';
        problems.add((
          linter: d.linter,
          rule: 'unscoped-ignore',
          line: d.commentLine,
          col: 1,
          target: d.kind,
          message: detail,
        ));
        continue;
      }

      if (d.missingReason) {
        final String reportLinter = _reportLinterForDirective(d, activeLinters);
        final bool ownerActive =
            activeLinters.contains(reportLinter) ||
            (d.kind == 'safety-lint-ignore' &&
                d.targetRules.isEmpty &&
                activeLinters.contains('async-ref'));
        if (!ownerActive || explicitRules) {
          continue;
        }
        problems.add((
          linter: reportLinter,
          rule: 'invalid-ignore',
          line: d.commentLine,
          col: 1,
          target: d.kind,
          message:
              '`${d.kind}` directive must include a non-empty reason after `:`',
        ));
        continue;
      }

      final Set<String> availableRan = <String>{
        ...?ranRulesByLinter[d.linter],
        if (d.kind == 'safety-lint-ignore') ...?ranRulesByLinter['async-ref'],
      };
      if (availableRan.isEmpty) {
        continue;
      }

      if (d.kind == 'i18n-ignore' || d.kind == 'async-ref-ignore') {
        if (d.consumedByRules.isNotEmpty) {
          continue;
        }
        final String ruleName = d.kind == 'i18n-ignore'
            ? 'string-lint'
            : 'async-ref';
        if (availableRan.contains(ruleName)) {
          problems.add((
            linter: d.linter,
            rule: 'unused-ignore',
            line: d.commentLine,
            col: 1,
            target: d.kind,
            message:
                'unused `${d.kind}` directive (no matching $ruleName violation suppressed)',
          ));
        }
        continue;
      }

      final List<String> missingConsumption = <String>[
        for (final String targetRule in d.targetRules)
          if (availableRan.contains(targetRule) &&
              !d.consumedByRules.contains(targetRule))
            targetRule,
      ];
      if (missingConsumption.isNotEmpty &&
          d.consumedByRules.length < d.targetRules.length &&
          d.targetRules.every(availableRan.contains)) {
        final String reportLinter =
            d.targetRules.every(kAllAsyncRefRules.contains) &&
                !activeLinters.contains('safety')
            ? 'async-ref'
            : d.linter;
        problems.add((
          linter: reportLinter,
          rule: 'unused-ignore',
          line: d.commentLine,
          col: 1,
          target: '${d.kind}[${missingConsumption.join(',')}]',
          message:
              'unused `${d.kind}` for rule(s) [${missingConsumption.join(', ')}] (no matching violation suppressed)',
        ));
      }
    }
    return problems;
  }
}

class _HasAwaitVisitor extends RecursiveAstVisitor<void> {
  bool found = false;

  @override
  void visitAwaitExpression(AwaitExpression node) {
    found = true;
  }

  @override
  void visitForStatement(ForStatement node) {
    if (node.awaitKeyword != null) {
      found = true;
      return;
    }
    super.visitForStatement(node);
  }
}

/// Parsed Dart compilation unit and line metadata shared across all Stage 3/4 passes.
class DartSourceUnit {
  DartSourceUnit._({
    required this.file,
    required this.source,
    required this.lines,
    required this.forkLines,
    required this.allForkLines,
    required this.isGenerated,
    required this.hasAwait,
    required this.unit,
    required this.lineInfo,
    required this.sourceLines,
    required this.directives,
  });

  factory DartSourceUnit.parse(
    String file,
    String source, {
    Set<int>? lines,
    Set<int>? forkLines,
    bool allForkLines = false,
    void Function(String file)? onParse,
  }) {
    final String head = source.substring(0, source.length.clamp(0, 500));
    if (_generatedHeader.hasMatch(head)) {
      return DartSourceUnit._(
        file: file,
        source: source,
        lines: lines,
        forkLines: forkLines,
        allForkLines: allForkLines,
        isGenerated: true,
        hasAwait: false,
        unit: null,
        lineInfo: null,
        sourceLines: const <String>[],
        directives: DirectiveTable.empty(),
      );
    }

    onParse?.call(file);
    final ParseStringResult parsed = parseString(
      content: source,
      path: file,
      throwIfDiagnostics: false,
    );
    final _HasAwaitVisitor awaitCheck = _HasAwaitVisitor();
    parsed.unit.accept(awaitCheck);
    final List<String> sourceLines = source.split('\n');
    return DartSourceUnit._(
      file: file,
      source: source,
      lines: lines,
      forkLines: forkLines,
      allForkLines: allForkLines,
      isGenerated: false,
      hasAwait: awaitCheck.found,
      unit: parsed.unit,
      lineInfo: parsed.lineInfo,
      sourceLines: sourceLines,
      directives: DirectiveTable.fromCompilationUnit(
        parsed.unit,
        parsed.lineInfo,
      ),
    );
  }

  final String file;
  final String source;
  final Set<int>? lines;
  final Set<int>? forkLines;
  final bool allForkLines;
  final bool isGenerated;
  final bool hasAwait;
  final CompilationUnit? unit;
  final LineInfo? lineInfo;
  final List<String> sourceLines;
  final DirectiveTable directives;

  bool isLineEnabled(int line) => lines == null || lines!.contains(line);

  bool isForkLine(int line) =>
      allForkLines || (forkLines != null && forkLines!.contains(line));

  String sourceLineAt(int line) =>
      (line >= 1 && line <= sourceLines.length) ? sourceLines[line - 1] : '';
}
