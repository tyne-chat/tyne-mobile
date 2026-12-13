// Fork: Shared AST compiler-pipeline engine orchestrating discovery, source
// parsing, lazy resolved IR construction, rule-scoped passes, merge-base diff
// subtraction, directive validation, and reviewed-catalogue accounting.
// Fork: CLI linter imports analyzer from transitive SDK deps.
// ignore_for_file: depend_on_referenced_packages

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/source/line_info.dart';

import '../fork_lint_reviewed.dart';
import 'context_hash.dart';
import 'discovery.dart';
import 'ir.dart';
import 'keepalive_reset_fix.dart';
import 'passes/async_ref_pass.dart';
import 'passes/safety_pass.dart';
import 'passes/safety_roadmap_rules.dart' show safetyNeedsSemanticResolution;
import 'passes/string_pass.dart';
import 'rules.dart';
import 'source_unit.dart';

export 'discovery.dart';
export 'rules.dart';

/// Structured diagnostic emitted by any pass or directive validator.
class MobileLintDiagnostic {
  const MobileLintDiagnostic({
    required this.linter,
    required this.rule,
    required this.file,
    required this.line,
    required this.col,
    required this.seq,
    required this.message,
    required this.formatted,
    this.enclosing = '',
    this.symbol,
    this.target,
    this.sourceLine = '',
    this.contextHash = '',
    this.isForkLine = false,
  });

  final String linter;
  final String rule;
  final String file;
  final int line;
  final int col;
  final int seq;
  final String message;
  final String formatted;
  final String enclosing;
  final String? symbol;
  final String? target;
  final String sourceLine;

  /// Hash of the code the finding is reviewed against (`context_hash.dart`).
  final String contextHash;
  final bool isForkLine;

  String get diffFingerprint =>
      '$linter\x00$rule\x00$enclosing\x00${target ?? symbol ?? ''}\x00$message';
}

int compareMobileDiagnostics(MobileLintDiagnostic a, MobileLintDiagnostic b) {
  final int byFile = a.file.compareTo(b.file);
  if (byFile != 0) {
    return byFile;
  }
  final int byLine = a.line.compareTo(b.line);
  if (byLine != 0) {
    return byLine;
  }
  final int byCol = a.col.compareTo(b.col);
  if (byCol != 0) {
    return byCol;
  }
  final int byLinter = a.linter.compareTo(b.linter);
  if (byLinter != 0) {
    return byLinter;
  }
  final int byRule = a.rule.compareTo(b.rule);
  if (byRule != 0) {
    return byRule;
  }
  return a.seq.compareTo(b.seq);
}

/// Output of linting a single file through the pipeline.
class DartPipelineResult {
  const DartPipelineResult({
    required this.problemsByLinter,
    required this.diagnostics,
    required this.parseCount,
    this.ir,
  });

  final Map<String, List<String>> problemsByLinter;
  final List<MobileLintDiagnostic> diagnostics;
  final int parseCount;
  final DartFileIR? ir;

  List<String> get problems => <String>[
    for (final MobileLintDiagnostic d in diagnostics) d.formatted,
  ];
}

/// Lints [file] synchronously using non-resolved passes (`string`, `safety`).
///
/// Throws a [StateError] if `'async-ref'` is included; use
/// [lintDartFileWithPipeline] for resolved `async-ref` CFG analysis.
DartPipelineResult lintDartFileSync(
  String file,
  String source,
  Set<int>? lines, {
  Iterable<String> linters = const <String>['string', 'safety'],
  Set<String> safetyRules = kAllSafetyRules,
  Set<int>? forkLines,
  bool allForkLines = false,
  bool explicitRules = false,
  ReviewedLintCatalog? reviewed,
  void Function(String file)? onParse,
}) {
  final Set<String> active = linters.toSet();
  if (active.contains('async-ref')) {
    throw StateError(
      'async-ref requires analyzer resolution; call lintDartFileWithPipeline',
    );
  }
  return _lintSingleVersion(
    file: file,
    source: source,
    lines: lines,
    directiveEnabledLines: lines,
    active: active,
    safetyRules: safetyRules,
    asyncRefRules: const <String>{},
    forkLines: forkLines ?? (lines != null ? Set<int>.from(lines) : null),
    allForkLines: allForkLines,
    explicitRules: explicitRules,
    reviewed: reviewed,
    onParse: onParse,
  );
}

const Set<String> _directiveProblemRules = <String>{
  'unused-ignore',
  'unscoped-ignore',
  'invalid-ignore',
};

Set<String> _nonDirectiveLinters(
  List<MobileLintDiagnostic> diagnostics, {
  Set<int>? effectiveForkLines,
}) => <String>{
  for (final MobileLintDiagnostic d in diagnostics)
    if (!_directiveProblemRules.contains(d.rule) &&
        (effectiveForkLines == null || !effectiveForkLines.contains(d.line)))
      d.linter,
};

void _matchLineGapLcs(
  List<String> baseLines,
  int bStart,
  int bEnd,
  List<int> headNonForkIndices,
  List<String> headLines,
  Map<int, int> outMap,
) {
  int bLo = bStart;
  int bHi = bEnd;
  int hLo = 0;
  int hHi = headNonForkIndices.length;
  while (bLo < bHi &&
      hLo < hHi &&
      baseLines[bLo] == headLines[headNonForkIndices[hLo]]) {
    outMap[headNonForkIndices[hLo] + 1] = bLo + 1;
    bLo++;
    hLo++;
  }
  while (bLo < bHi &&
      hLo < hHi &&
      baseLines[bHi - 1] == headLines[headNonForkIndices[hHi - 1]]) {
    hHi--;
    bHi--;
    outMap[headNonForkIndices[hHi] + 1] = bHi + 1;
  }
  final int m = bHi - bLo;
  final int n = hHi - hLo;
  if (m <= 0 || n <= 0) {
    return;
  }
  if (m * n > 2500000) {
    final Map<String, List<int>> nextBaseByText = <String, List<int>>{};
    for (int b = bHi - 1; b >= bLo; b--) {
      (nextBaseByText[baseLines[b]] ??= <int>[]).add(b);
    }
    int cursor = bLo;
    for (int hi = hLo; hi < hHi; hi++) {
      final List<int>? list = nextBaseByText[headLines[headNonForkIndices[hi]]];
      if (list == null) {
        continue;
      }
      while (list.isNotEmpty && list.last < cursor) {
        list.removeLast();
      }
      if (list.isNotEmpty) {
        final int b = list.removeLast();
        outMap[headNonForkIndices[hi] + 1] = b + 1;
        cursor = b + 1;
      }
    }
    return;
  }
  final int cols = n + 1;
  final Uint32List dp = Uint32List((m + 1) * cols);
  for (int i = m - 1; i >= 0; i--) {
    final String bTxt = baseLines[bLo + i];
    final int rowOffset = i * cols;
    final int nextRowOffset = (i + 1) * cols;
    for (int j = n - 1; j >= 0; j--) {
      if (bTxt == headLines[headNonForkIndices[hLo + j]]) {
        dp[rowOffset + j] = dp[nextRowOffset + j + 1] + 1;
      } else {
        final int a = dp[nextRowOffset + j];
        final int b = dp[rowOffset + j + 1];
        dp[rowOffset + j] = a >= b ? a : b;
      }
    }
  }
  int i = 0;
  int j = 0;
  while (i < m && j < n) {
    if (baseLines[bLo + i] == headLines[headNonForkIndices[hLo + j]]) {
      outMap[headNonForkIndices[hLo + j] + 1] = bLo + i + 1;
      i++;
      j++;
    } else if (dp[(i + 1) * cols + j] >= dp[i * cols + j + 1]) {
      i++;
    } else {
      j++;
    }
  }
}

/// Maps 1-based unchanged (non-fork) HEAD line numbers to their corresponding
/// 1-based line numbers in [baseSource].
Map<int, int> mapUnchangedHeadToBaseLines(
  String baseSource,
  String headSource,
  Set<int>? forkLines,
) {
  final List<String> baseLines = baseSource.split('\n');
  final List<String> headLines = headSource.split('\n');
  final Map<int, int> outMap = <int, int>{};

  final Map<String, int> baseLineIndex = <String, int>{};
  for (int b = 0; b < baseLines.length; b++) {
    final String txt = baseLines[b];
    baseLineIndex[txt] = baseLineIndex.containsKey(txt) ? -2 : b;
  }
  final Map<String, int> headLineIndex = <String, int>{};
  for (int h = 0; h < headLines.length; h++) {
    if (forkLines != null && forkLines.contains(h + 1)) {
      continue;
    }
    final String txt = headLines[h];
    headLineIndex[txt] = headLineIndex.containsKey(txt) ? -2 : h;
  }

  final List<({int b, int h})> pairs = <({int b, int h})>[];
  for (final MapEntry<String, int> e in headLineIndex.entries) {
    if (e.value < 0) {
      continue;
    }
    final int? b = baseLineIndex[e.key];
    if (b != null && b >= 0) {
      pairs.add((b: b, h: e.value));
    }
  }
  pairs.sort((({int b, int h}) a, ({int b, int h}) b) => a.h.compareTo(b.h));

  final List<({int b, int h})> anchors = <({int b, int h})>[];
  if (pairs.isNotEmpty) {
    final List<int> tailIdx = <int>[];
    final Int32List prevAnchor = Int32List(pairs.length)
      ..fillRange(0, pairs.length, -1);
    for (int i = 0; i < pairs.length; i++) {
      final int bVal = pairs[i].b;
      int lo = 0;
      int hi = tailIdx.length;
      while (lo < hi) {
        final int mid = (lo + hi) >> 1;
        if (pairs[tailIdx[mid]].b < bVal) {
          lo = mid + 1;
        } else {
          hi = mid;
        }
      }
      if (lo > 0) {
        prevAnchor[i] = tailIdx[lo - 1];
      }
      if (lo == tailIdx.length) {
        tailIdx.add(i);
      } else {
        tailIdx[lo] = i;
      }
    }
    int cur = tailIdx.last;
    while (cur != -1) {
      anchors.add(pairs[cur]);
      cur = prevAnchor[cur];
    }
    anchors.setAll(0, anchors.reversed.toList());
  }

  int prevB = -1;
  int prevH = -1;
  for (final ({int b, int h}) anchor in anchors) {
    final List<int> nonForkGap = <int>[];
    for (int k = prevH + 1; k < anchor.h; k++) {
      if (forkLines == null || !forkLines.contains(k + 1)) {
        nonForkGap.add(k);
      }
    }
    _matchLineGapLcs(
      baseLines,
      prevB + 1,
      anchor.b,
      nonForkGap,
      headLines,
      outMap,
    );
    outMap[anchor.h + 1] = anchor.b + 1;
    prevB = anchor.b;
    prevH = anchor.h;
  }
  final List<int> tailNonForkGap = <int>[];
  for (int k = prevH + 1; k < headLines.length; k++) {
    if (forkLines == null || !forkLines.contains(k + 1)) {
      tailNonForkGap.add(k);
    }
  }
  _matchLineGapLcs(
    baseLines,
    prevB + 1,
    baseLines.length,
    tailNonForkGap,
    headLines,
    outMap,
  );
  return outMap;
}

String _baseSiteBudgetKey(int baseLine, MobileLintDiagnostic d) =>
    '$baseLine\x00${d.col}\x00${d.linter}\x00${d.rule}\x00${d.symbol ?? ''}\x00${d.target ?? ''}';

({
  DartPipelineResult result,
  Map<int, int> headToBaseLine,
  Map<String, int> baseRuleCountsByLine,
})
_subtractBaseResult({
  required DartPipelineResult headResult,
  required DartPipelineResult baseResult,
  required String headSource,
  required String baseSource,
  required Set<String> active,
  required Set<int>? effectiveForkLines,
}) {
  final Map<int, int> headToBaseLine = mapUnchangedHeadToBaseLines(
    baseSource,
    headSource,
    effectiveForkLines,
  );
  final Map<String, int> baseCounts = <String, int>{};
  final Map<String, int> baseRuleCountsByLine = <String, int>{};
  for (final MobileLintDiagnostic d in baseResult.diagnostics) {
    final String key = '${d.line}\x00${d.col}\x00${d.diffFingerprint}';
    baseCounts[key] = (baseCounts[key] ?? 0) + 1;
    if (!_directiveProblemRules.contains(d.rule)) {
      final String ruleKey = _baseSiteBudgetKey(d.line, d);
      baseRuleCountsByLine[ruleKey] = (baseRuleCountsByLine[ruleKey] ?? 0) + 1;
    }
  }

  final List<MobileLintDiagnostic> headNonDirectives = <MobileLintDiagnostic>[];
  final List<MobileLintDiagnostic> headDirectives = <MobileLintDiagnostic>[];
  for (final MobileLintDiagnostic d in headResult.diagnostics) {
    if (_directiveProblemRules.contains(d.rule)) {
      headDirectives.add(d);
    } else {
      headNonDirectives.add(d);
    }
  }

  // Subtract baseline matches only from mapped unchanged lines so fork regressions
  // on unedited lines (and newly introduced same-fingerprint bugs) are not excused.
  final Set<int> dropIndices = <int>{};
  for (int i = 0; i < headNonDirectives.length; i++) {
    final MobileLintDiagnostic d = headNonDirectives[i];
    if (effectiveForkLines != null && effectiveForkLines.contains(d.line)) {
      continue;
    }
    final int? baseLine = headToBaseLine[d.line];
    if (baseLine == null) {
      continue;
    }
    final String key = '$baseLine\x00${d.col}\x00${d.diffFingerprint}';
    final int remaining = baseCounts[key] ?? 0;
    if (remaining > 0) {
      baseCounts[key] = remaining - 1;
      final String ruleKey = _baseSiteBudgetKey(baseLine, d);
      final int ruleRemaining = baseRuleCountsByLine[ruleKey] ?? 0;
      if (ruleRemaining > 0) {
        baseRuleCountsByLine[ruleKey] = ruleRemaining - 1;
      }
      dropIndices.add(i);
    }
  }

  final List<MobileLintDiagnostic> merged = <MobileLintDiagnostic>[
    for (int i = 0; i < headNonDirectives.length; i++)
      if (!dropIndices.contains(i)) headNonDirectives[i],
    ...headDirectives,
  ]..sort(compareMobileDiagnostics);

  final Map<String, List<String>> byLinter = <String, List<String>>{
    for (final String l in kAllMobileLinters)
      if (active.contains(l)) l: <String>[],
  };
  for (final MobileLintDiagnostic d in merged) {
    byLinter[d.linter]?.add(d.formatted);
  }

  return (
    result: DartPipelineResult(
      problemsByLinter: byLinter,
      diagnostics: merged,
      parseCount: headResult.parseCount,
      ir: headResult.ir,
    ),
    headToBaseLine: headToBaseLine,
    baseRuleCountsByLine: baseRuleCountsByLine,
  );
}

DartPipelineResult _applyReviewedPostSubtraction({
  required DartPipelineResult result,
  required Set<String> active,
  required ReviewedLintCatalog? reviewed,
  required bool unknownProvenance,
  Map<int, int>? headToBaseLine,
  Map<String, int>? baseRuleCountsByLine,
}) {
  if (reviewed == null || unknownProvenance) {
    return result;
  }
  final List<MobileLintDiagnostic> kept = <MobileLintDiagnostic>[];
  for (final MobileLintDiagnostic d in result.diagnostics) {
    bool eligible = !_directiveProblemRules.contains(d.rule) && !d.isForkLine;
    String? baseRuleKey;
    if (eligible && headToBaseLine != null && baseRuleCountsByLine != null) {
      final int? baseLine = headToBaseLine[d.line];
      if (baseLine == null) {
        eligible = false;
      } else {
        baseRuleKey = _baseSiteBudgetKey(baseLine, d);
        if ((baseRuleCountsByLine[baseRuleKey] ?? 0) <= 0) {
          eligible = false;
        }
      }
    }
    if (eligible &&
        reviewed.matches(
          ReviewedLintCandidate(
            linter: d.linter,
            rule: d.rule,
            file: d.file,
            enclosing: d.enclosing,
            symbol: d.symbol,
            target: d.target,
            sourceLine: d.sourceLine,
            contextHash: d.contextHash,
            isForkLine: d.isForkLine,
          ),
        )) {
      if (baseRuleKey != null) {
        final int remaining = baseRuleCountsByLine![baseRuleKey] ?? 0;
        baseRuleCountsByLine[baseRuleKey] = remaining - 1;
      }
      continue;
    }
    kept.add(d);
  }
  if (kept.length == result.diagnostics.length) {
    return result;
  }
  final Map<String, List<String>> byLinter = <String, List<String>>{
    for (final String l in kAllMobileLinters)
      if (active.contains(l)) l: <String>[],
  };
  for (final MobileLintDiagnostic d in kept) {
    byLinter[d.linter]?.add(d.formatted);
  }
  return DartPipelineResult(
    problemsByLinter: byLinter,
    diagnostics: kept,
    parseCount: result.parseCount,
    ir: result.ir,
  );
}

/// Lints [file] asynchronously using the full 4-stage pipeline, lazily
/// resolving the compilation unit with `MobileAnalyzerSession` when `async-ref`
/// is active and the source contains `await`.
///
/// When [mergeBaseSource] is provided (modified upstream files in `--upstream`
/// gate mode), lints current [source] first and only resolves [mergeBaseSource]
/// when HEAD produced non-directive findings to subtract against.
Future<DartPipelineResult> lintDartFileWithPipeline(
  String file,
  String source,
  Set<int>? lines, {
  Iterable<String> linters = kAllMobileLinters,
  Set<String> safetyRules = kAllSafetyRules,
  Set<String> asyncRefRules = kAllAsyncRefRules,
  Set<int>? forkLines,
  bool allForkLines = false,
  bool explicitRules = false,
  bool resolveWithAnalyzer = true,
  bool? forceOverlay,
  ReviewedLintCatalog? reviewed,
  String? mergeBaseSource,
  void Function(String file)? onParse,
}) async {
  final Set<String> active = linters.toSet();
  final Set<int>? effectiveForkLines =
      forkLines ?? (lines != null ? Set<int>.from(lines) : null);

  if (mergeBaseSource == null) {
    return await _lintVersionAsync(
      file: file,
      source: source,
      lines: lines,
      directiveEnabledLines: lines,
      active: active,
      safetyRules: safetyRules,
      asyncRefRules: asyncRefRules,
      forkLines: effectiveForkLines,
      allForkLines: allForkLines,
      isModifiedFile: lines != null && lines.isEmpty,
      explicitRules: explicitRules,
      resolveWithAnalyzer: resolveWithAnalyzer,
      forceOverlay: forceOverlay,
      reviewed: reviewed,
      onParse: onParse,
    );
  }

  // Compare unsuppressed HEAD vs merge-base findings on non-fork lines so
  // catalogue entries cannot shift baseline counts onto fork-edited lines.
  final DartPipelineResult headResult = await _lintVersionAsync(
    file: file,
    source: source,
    lines: null,
    directiveEnabledLines: lines,
    active: active,
    safetyRules: safetyRules,
    asyncRefRules: asyncRefRules,
    forkLines: effectiveForkLines,
    allForkLines: allForkLines,
    isModifiedFile: true,
    explicitRules: explicitRules,
    resolveWithAnalyzer: resolveWithAnalyzer,
    forceOverlay: forceOverlay,
    reviewed: null,
    onParse: onParse,
  );

  final Set<String> baseLinters = _nonDirectiveLinters(
    headResult.diagnostics,
    effectiveForkLines: effectiveForkLines,
  );
  if (baseLinters.isEmpty) {
    return _applyReviewedPostSubtraction(
      result: headResult,
      active: active,
      reviewed: reviewed,
      unknownProvenance: false,
    );
  }

  // Whole-file scan on merge-base (never touching `reviewed` counters) for only
  // the linters that surfaced non-directive findings on non-fork lines in HEAD.
  final DartPipelineResult baseResult = await _lintVersionAsync(
    file: file,
    source: mergeBaseSource,
    lines: null,
    directiveEnabledLines: null,
    active: baseLinters,
    safetyRules: safetyRules,
    asyncRefRules: asyncRefRules,
    forkLines: null,
    allForkLines: false,
    explicitRules: explicitRules,
    resolveWithAnalyzer: resolveWithAnalyzer,
    forceOverlay: true,
    reviewed: null,
    checkDirectives: false,
  );

  final sub = _subtractBaseResult(
    headResult: headResult,
    baseResult: baseResult,
    headSource: source,
    baseSource: mergeBaseSource,
    active: active,
    effectiveForkLines: effectiveForkLines,
  );
  return _applyReviewedPostSubtraction(
    result: sub.result,
    active: active,
    reviewed: reviewed,
    unknownProvenance: false,
    headToBaseLine: sub.headToBaseLine,
    baseRuleCountsByLine: sub.baseRuleCountsByLine,
  );
}

DartPipelineResult? _checkDeadSyncedPrefsProto({
  required String file,
  required Set<int>? lines,
  required Set<String> active,
  required Set<String> safetyRules,
  required Set<int>? forkLines,
  required bool allForkLines,
  bool isModifiedFile = false,
}) {
  if (!file.startsWith('lib/core/synced_preferences/proto/')) {
    return null;
  }
  final List<MobileLintDiagnostic> diags = <MobileLintDiagnostic>[];
  final bool hasForkEdit =
      allForkLines ||
      isModifiedFile ||
      (forkLines != null && forkLines.isNotEmpty);
  final int targetLine = (forkLines != null && forkLines.isNotEmpty)
      ? (forkLines.toList()..sort()).first
      : 1;
  final bool lineEnabled =
      lines == null ||
      lines.contains(targetLine) ||
      (isModifiedFile && lines.isEmpty);
  if (hasForkEdit &&
      lineEnabled &&
      active.contains('safety') &&
      safetyRules.contains('dead-synced-prefs-proto')) {
    const String msg =
        'editing dead `lib/core/synced_preferences/proto/` has no effect '
        '(synced preference protos are generated from `fluxer/fluxer_common/js/fluxer-schema/proto/`; tyne-chat/tyne#822)';
    diags.add(
      MobileLintDiagnostic(
        linter: 'safety',
        rule: 'dead-synced-prefs-proto',
        file: file,
        line: targetLine,
        col: 1,
        seq: 0,
        message: msg,
        formatted: '$file:$targetLine:1: [dead-synced-prefs-proto] $msg',
        symbol: 'proto',
        target: file,
        isForkLine: true,
      ),
    );
  }
  return DartPipelineResult(
    problemsByLinter: <String, List<String>>{
      for (final String l in kAllMobileLinters)
        if (active.contains(l))
          l: <String>[
            for (final MobileLintDiagnostic d in diags)
              if (d.linter == l) d.formatted,
          ],
    },
    diagnostics: diags,
    parseCount: 0,
  );
}

Future<DartPipelineResult> _lintVersionAsync({
  required String file,
  required String source,
  required Set<int>? lines,
  required Set<int>? directiveEnabledLines,
  required Set<String> active,
  required Set<String> safetyRules,
  required Set<String> asyncRefRules,
  required Set<int>? forkLines,
  required bool allForkLines,
  required bool explicitRules,
  required bool resolveWithAnalyzer,
  required bool? forceOverlay,
  required ReviewedLintCatalog? reviewed,
  bool isModifiedFile = false,
  bool checkDirectives = true,
  void Function(String file)? onParse,
}) async {
  final DartPipelineResult? protoRes = _checkDeadSyncedPrefsProto(
    file: file,
    lines: lines,
    active: active,
    safetyRules: safetyRules,
    forkLines: forkLines,
    allForkLines: allForkLines,
    isModifiedFile: isModifiedFile,
  );
  if (protoRes != null) {
    return protoRes;
  }
  int parseCount = 0;
  final DartSourceUnit sourceUnit = DartSourceUnit.parse(
    file,
    source,
    lines: lines,
    forkLines: forkLines,
    allForkLines: allForkLines,
    onParse: (String f) {
      parseCount++;
      onParse?.call(f);
    },
  );
  if (sourceUnit.isGenerated || sourceUnit.unit == null) {
    return DartPipelineResult(
      problemsByLinter: <String, List<String>>{
        for (final String l in kAllMobileLinters)
          if (active.contains(l)) l: const <String>[],
      },
      diagnostics: const <MobileLintDiagnostic>[],
      parseCount: parseCount,
    );
  }

  CompilationUnit? resolvedUnit;
  LineInfo? resolvedLineInfo;
  final bool isAuxRepoTarget =
      file.startsWith('dart_sdk/') ||
      file.startsWith('packages/fluxer_markdown_native/');
  final bool needsAnalyzer =
      !isAuxRepoTarget &&
      !isForkTestFile(file) &&
      ((active.contains('async-ref') && sourceUnit.hasAwait) ||
          (active.contains('safety') &&
              safetyNeedsSemanticResolution(source, safetyRules)));
  if (resolveWithAnalyzer && needsAnalyzer) {
    final bool useOverlay = forceOverlay ?? !_diskMatchesSource(file, source);
    final ({CompilationUnit? unit, LineInfo? lineInfo}) res =
        await MobileAnalyzerSession.instance.resolveUnit(
          file,
          source,
          forceOverlay: useOverlay,
        );
    resolvedUnit = res.unit;
    resolvedLineInfo = res.lineInfo;
  }

  DartFileIR ir = DartFileIR.build(
    sourceUnit,
    resolvedUnit: resolvedUnit,
    resolvedLineInfo: resolvedLineInfo,
  );
  // Fork: a literal passed to another file's method needs that method's
  // declaration to tell a log-only parameter (tyne-chat/tyne#1230); resolve
  // only the files where the unresolved string pass would report one.
  if (resolveWithAnalyzer &&
      resolvedUnit == null &&
      !isAuxRepoTarget &&
      !isForkTestFile(file) &&
      active.contains('string') &&
      stringPassWantsResolution(ir)) {
    final bool useOverlay = forceOverlay ?? !_diskMatchesSource(file, source);
    final ({CompilationUnit? unit, LineInfo? lineInfo}) res =
        await MobileAnalyzerSession.instance.resolveUnit(
          file,
          source,
          forceOverlay: useOverlay,
        );
    if (res.unit != null) {
      ir = DartFileIR.build(
        sourceUnit,
        resolvedUnit: res.unit,
        resolvedLineInfo: res.lineInfo,
      );
    }
  }

  return _runPassesOnIR(
    ir: ir,
    parseCount: parseCount,
    active: active,
    safetyRules: safetyRules,
    asyncRefRules: asyncRefRules,
    directiveEnabledLines: directiveEnabledLines,
    explicitRules: explicitRules,
    reviewed: reviewed,
    checkDirectives: checkDirectives,
  );
}

DartPipelineResult _lintSingleVersion({
  required String file,
  required String source,
  required Set<int>? lines,
  required Set<int>? directiveEnabledLines,
  required Set<String> active,
  required Set<String> safetyRules,
  required Set<String> asyncRefRules,
  required Set<int>? forkLines,
  required bool allForkLines,
  required bool explicitRules,
  required ReviewedLintCatalog? reviewed,
  bool checkDirectives = true,
  void Function(String file)? onParse,
}) {
  final DartPipelineResult? protoRes = _checkDeadSyncedPrefsProto(
    file: file,
    lines: lines,
    active: active,
    safetyRules: safetyRules,
    forkLines: forkLines,
    allForkLines: allForkLines,
    isModifiedFile: lines != null && lines.isEmpty,
  );
  if (protoRes != null) {
    return protoRes;
  }
  int parseCount = 0;
  final DartSourceUnit sourceUnit = DartSourceUnit.parse(
    file,
    source,
    lines: lines,
    forkLines: forkLines,
    allForkLines: allForkLines,
    onParse: (String f) {
      parseCount++;
      onParse?.call(f);
    },
  );
  if (sourceUnit.isGenerated || sourceUnit.unit == null) {
    return DartPipelineResult(
      problemsByLinter: <String, List<String>>{
        for (final String l in kAllMobileLinters)
          if (active.contains(l)) l: const <String>[],
      },
      diagnostics: const <MobileLintDiagnostic>[],
      parseCount: parseCount,
    );
  }
  final DartFileIR ir = DartFileIR.build(sourceUnit);
  return _runPassesOnIR(
    ir: ir,
    parseCount: parseCount,
    active: active,
    safetyRules: safetyRules,
    asyncRefRules: asyncRefRules,
    directiveEnabledLines: directiveEnabledLines,
    explicitRules: explicitRules,
    reviewed: reviewed,
    checkDirectives: checkDirectives,
  );
}

DartPipelineResult _runPassesOnIR({
  required DartFileIR ir,
  required int parseCount,
  required Set<String> active,
  required Set<String> safetyRules,
  required Set<String> asyncRefRules,
  required Set<int>? directiveEnabledLines,
  required bool explicitRules,
  required ReviewedLintCatalog? reviewed,
  required bool checkDirectives,
}) {
  final DartSourceUnit sourceUnit = ir.sourceUnit;
  final String file = sourceUnit.file;
  final List<MobileLintDiagnostic> diagnostics = <MobileLintDiagnostic>[];
  int seq = 0;
  final String Function(int line) contextHashAt = createContextHasher(
    source: sourceUnit.source,
    unit: sourceUnit.unit,
    lineInfo: sourceUnit.lineInfo,
  );

  bool emit({
    required String linter,
    required String rule,
    required int line,
    required int col,
    required String message,
    required String formatted,
    required List<String> ignoreKinds,
    String enclosing = '',
    String? symbol,
    String? target,
    List<int>? ignoreLines,
  }) {
    final List<int> candidateLines = ignoreLines ?? <int>[line];
    if (sourceUnit.directives.consume(ignoreKinds, rule, candidateLines)) {
      return false;
    }
    if (!sourceUnit.isLineEnabled(line)) {
      return false;
    }
    if (reviewed != null) {
      final bool matched = reviewed.matches(
        ReviewedLintCandidate(
          linter: linter,
          rule: rule,
          file: file,
          enclosing: enclosing,
          symbol: symbol,
          target: target,
          sourceLine: sourceUnit.sourceLineAt(line),
          contextHash: contextHashAt(line),
          isForkLine: sourceUnit.isForkLine(line),
        ),
      );
      if (matched) {
        return false;
      }
    }
    diagnostics.add(
      MobileLintDiagnostic(
        linter: linter,
        rule: rule,
        file: file,
        line: line,
        col: col,
        seq: seq++,
        message: message,
        formatted: formatted,
        enclosing: enclosing,
        symbol: symbol,
        target: target,
        sourceLine: sourceUnit.sourceLineAt(line),
        contextHash: contextHashAt(line),
        isForkLine: sourceUnit.isForkLine(line),
      ),
    );
    return true;
  }

  final bool isAuxSafetyOnlyTarget =
      file.startsWith('dart_sdk/') ||
      file.startsWith('packages/fluxer_markdown_native/');
  // Fork test files run only `fork-test-sleep` (tyne-chat/tyne#1019) and
  // `emoji-glyph-tap` (tyne-chat/tyne#1202).
  final bool forkTest = isForkTestFile(file);
  final Set<String> linters = forkTest
      ? active.intersection(const <String>{'safety'})
      : active;
  final Set<String> ranSafetyRules = forkTest
      ? safetyRules.intersection(kForkTestSafetyRules)
      : safetyRules;

  if (linters.contains('string') && !isAuxSafetyOnlyTarget) {
    runStringPass(ir, emit);
  }
  if (linters.contains('async-ref') &&
      asyncRefRules.contains('async-ref') &&
      !isAuxSafetyOnlyTarget) {
    runAsyncRefPass(ir, emit);
  }
  if (linters.contains('safety')) {
    runSafetyPass(ir, emit, rules: ranSafetyRules);
  }

  if (checkDirectives) {
    final Map<String, Set<String>> ranRulesByLinter = <String, Set<String>>{
      if (linters.contains('string')) 'string': kAllStringRules,
      if (linters.contains('async-ref')) 'async-ref': asyncRefRules,
      if (linters.contains('safety')) 'safety': ranSafetyRules,
    };
    final List<DirectiveProblem> dirProblems = sourceUnit.directives
        .collectDirectiveProblems(
          isLineEnabled: directiveEnabledLines != null
              ? directiveEnabledLines.contains
              : sourceUnit.isLineEnabled,
          activeLinters: linters,
          ranRulesByLinter: ranRulesByLinter,
          explicitRules: explicitRules,
        );
    for (final DirectiveProblem dp in dirProblems) {
      diagnostics.add(
        MobileLintDiagnostic(
          linter: dp.linter,
          rule: dp.rule,
          file: file,
          line: dp.line,
          col: dp.col,
          seq: seq++,
          message: dp.message,
          formatted: '$file:${dp.line}:${dp.col}: [${dp.rule}] ${dp.message}',
          target: dp.target,
        ),
      );
    }
  }

  diagnostics.sort(compareMobileDiagnostics);

  final Map<String, List<String>> byLinter = <String, List<String>>{
    for (final String l in kAllMobileLinters)
      if (linters.contains(l)) l: <String>[],
  };
  for (final MobileLintDiagnostic d in diagnostics) {
    byLinter[d.linter]?.add(d.formatted);
  }

  return DartPipelineResult(
    problemsByLinter: byLinter,
    diagnostics: diagnostics,
    parseCount: parseCount,
    ir: ir,
  );
}

bool _diskMatchesSource(String file, String source) {
  try {
    final File f = File(file);
    if (!f.existsSync()) {
      return false;
    }
    return f.readAsStringSync() == source;
  } on Object {
    return false;
  }
}

typedef LinterRuleSelection = ({
  Set<String> activeLinters,
  Map<String, Set<String>> rulesByLinter,
  Set<String> safetyRules,
  Set<String> asyncRefRules,
  bool explicitRules,
  List<String> remainingArgs,
});

LinterRuleSelection parseLinterAndRuleSelection(
  List<String> args, {
  List<String>? defaultLinters,
}) {
  final Set<String> explicitLinters = <String>{};
  final Set<String> explicitRules = <String>{};
  final List<String> remaining = <String>[];

  for (int i = 0; i < args.length; i++) {
    final String arg = args[i];
    if (arg == '--linter') {
      if (i + 1 >= args.length) {
        stderr.writeln('Missing value for --linter');
        exit(2);
      }
      i++;
      for (final String part in args[i].split(',')) {
        final String name = part.trim();
        if (name.isEmpty) {
          continue;
        }
        if (!kRulesByLinter.containsKey(name)) {
          stderr.writeln(
            'Unknown linter `$name` (valid: ${kAllMobileLinters.join(', ')})',
          );
          exit(2);
        }
        explicitLinters.add(name);
      }
    } else if (arg == '--rule') {
      if (i + 1 >= args.length) {
        stderr.writeln('Missing value for --rule');
        exit(2);
      }
      i++;
      for (final String part in args[i].split(',')) {
        final String rule = part.trim();
        if (rule.isEmpty) {
          continue;
        }
        if (!kRuleOwner.containsKey(rule)) {
          stderr.writeln(
            'Unknown rule `$rule` (valid: ${kRuleOwner.keys.join(', ')})',
          );
          exit(2);
        }
        explicitRules.add(rule);
      }
    } else {
      remaining.add(arg);
    }
  }

  final Set<String> activeLinters = <String>{};
  final Map<String, Set<String>> rulesByLinter = <String, Set<String>>{};

  if (explicitRules.isNotEmpty) {
    for (final String r in explicitRules) {
      final String owner = kRuleOwner[r]!;
      if (explicitLinters.isEmpty || explicitLinters.contains(owner)) {
        activeLinters.add(owner);
        (rulesByLinter[owner] ??= <String>{}).add(r);
      }
    }
    for (final String l in explicitLinters) {
      if (!activeLinters.contains(l)) {
        activeLinters.add(l);
        rulesByLinter[l] = Set<String>.from(kRulesByLinter[l]!);
      }
    }
  } else {
    final Iterable<String> chosen = explicitLinters.isNotEmpty
        ? explicitLinters
        : (defaultLinters ?? kAllMobileLinters);
    for (final String l in chosen) {
      activeLinters.add(l);
      rulesByLinter[l] = Set<String>.from(kRulesByLinter[l]!);
    }
  }

  return (
    activeLinters: activeLinters,
    rulesByLinter: rulesByLinter,
    safetyRules: rulesByLinter['safety'] ?? kAllSafetyRules,
    asyncRefRules: rulesByLinter['async-ref'] ?? kAllAsyncRefRules,
    explicitRules: explicitRules.isNotEmpty,
    remainingArgs: remaining,
  );
}

/// Shared CLI entry point powering `tool/fork_lint.dart` and all 3 individual
/// linter wrappers.
Future<void> runForkLintCli(
  List<String> args, {
  List<String>? defaultLinters,
  String Function(int violationCount)? failureFooter,
}) async {
  String upstream = 'upstream/canary';
  bool all = false;
  bool auditJson = false;
  bool fix = false;
  final List<String> rest = <String>[];

  for (int i = 0; i < args.length; i++) {
    if (args[i] == '--upstream' && i + 1 < args.length) {
      upstream = args[++i];
    } else if (args[i] == '--fix') {
      fix = true;
    } else if (args[i] == '--all') {
      all = true;
    } else if (args[i] == '--audit-json') {
      auditJson = true;
    } else {
      rest.add(args[i]);
    }
  }

  final LinterRuleSelection selection = parseLinterAndRuleSelection(
    rest,
    defaultLinters: defaultLinters,
  );

  final ReviewedCliArgs reviewedArgs = extractReviewedCliArgs(
    selection.remainingArgs,
  );
  final List<String> effectiveArgs = reviewedArgs.restArgs;
  final bool explicitAll = all || auditJson;

  if (reviewedArgs.checkReviewed ||
      reviewedArgs.updateReviewedHashes ||
      auditJson) {
    all = true;
  }

  final List<String> given = <String>[];
  for (int i = 0; i < effectiveArgs.length; i++) {
    final String a = effectiveArgs[i];
    if (a == '--upstream' ||
        a == '--linter' ||
        a == '--rule' ||
        a == '--reviewed' ||
        a == '--rules') {
      i++;
      continue;
    }
    if (!a.startsWith('--') && File(a).existsSync()) {
      given.add(a);
    }
  }

  final ReviewedLintCatalog? catalog = loadReviewedCatalogOrExit(
    reviewedArgs.reviewedPath,
    includeReviewed:
        !auditJson &&
        !reviewedArgs.updateReviewedHashes &&
        reviewedArgs.includeReviewed,
    checkReviewed:
        reviewedArgs.checkReviewed ||
        reviewedArgs.updateReviewedHashes ||
        auditJson,
  );

  final List<MobileTargetDescriptor> descriptors =
      discoverMobileTargetDescriptors(
        upstream: upstream,
        all: all,
        given: given,
      );
  final bool hasUnknownProvenance =
      descriptors.any((MobileTargetDescriptor d) => d.unknownProvenance) ||
      (all &&
          (reviewedArgs.checkReviewed || auditJson) &&
          descriptors.isEmpty &&
          !isUpstreamRefResolvable(upstream));
  if ((reviewedArgs.checkReviewed || auditJson) && hasUnknownProvenance) {
    stderr.writeln(
      'Cannot verify reviewed lint catalog without resolving upstream ref `$upstream`.',
    );
    exit(2);
  }

  final List<String> orderedLinters = <String>[
    for (final String l in kAllMobileLinters)
      if (selection.activeLinters.contains(l)) l,
  ];
  final Set<String> orderedLinterSet = orderedLinters.toSet();
  final Map<String, List<String>> allProblemsByLinter = <String, List<String>>{
    for (final String l in orderedLinters) l: <String>[],
  };
  final List<MobileLintDiagnostic> allDiagnostics = <MobileLintDiagnostic>[];

  // Pass 1: run HEAD across all descriptors without mutating analyzer
  // overlays so the entire HEAD sweep shares one warm analysis session.
  final List<
    ({
      MobileTargetDescriptor desc,
      String source,
      DartPipelineResult headResult,
      Set<String> baseLinters,
    })
  >
  pendingBaseChecks =
      <
        ({
          MobileTargetDescriptor desc,
          String source,
          DartPipelineResult headResult,
          Set<String> baseLinters,
        })
      >[];

  for (final MobileTargetDescriptor desc in descriptors) {
    final String source = File(desc.file).readAsStringSync();
    final bool compareAgainstBase =
        !all &&
        desc.changeKind == MobileChangeKind.modified &&
        desc.mergeBase.isNotEmpty;
    final DartPipelineResult headResult = await _lintVersionAsync(
      file: desc.file,
      source: source,
      lines: compareAgainstBase ? null : desc.lines,
      directiveEnabledLines: desc.lines,
      active: orderedLinterSet,
      safetyRules: selection.safetyRules,
      asyncRefRules: selection.asyncRefRules,
      forkLines: desc.forkLines,
      allForkLines: desc.isWholeFileFork,
      isModifiedFile: desc.changeKind == MobileChangeKind.modified,
      explicitRules: selection.explicitRules,
      resolveWithAnalyzer: true,
      forceOverlay: false,
      reviewed: (compareAgainstBase || desc.unknownProvenance) ? null : catalog,
    );
    if (compareAgainstBase) {
      final Set<String> baseLinters = _nonDirectiveLinters(
        headResult.diagnostics,
        effectiveForkLines: desc.lines,
      );
      if (baseLinters.isNotEmpty) {
        pendingBaseChecks.add((
          desc: desc,
          source: source,
          headResult: headResult,
          baseLinters: baseLinters,
        ));
        continue;
      }
    }
    allDiagnostics.addAll(headResult.diagnostics);
  }

  // Pass 2: batch-read merge-base blobs and subtract baseline findings only
  // for modified files where HEAD surfaced non-directive findings on non-fork lines.
  if (pendingBaseChecks.isNotEmpty) {
    final Map<String, String?> mergeBaseSources = <String, String?>{};
    final Map<({String subdir, String ref}), List<String>> filesByBase =
        <({String subdir, String ref}), List<String>>{};
    for (final entry in pendingBaseChecks) {
      final key = (subdir: entry.desc.repoSubdir, ref: entry.desc.mergeBase);
      (filesByBase[key] ??= <String>[]).add(entry.desc.file);
    }
    for (final MapEntry<({String subdir, String ref}), List<String>> e
        in filesByBase.entries) {
      try {
        mergeBaseSources.addAll(
          await readGitFilesAtRef(e.key.ref, e.value, repoSubdir: e.key.subdir),
        );
      } on Object catch (err) {
        stderr.writeln(err);
        exit(2);
      }
    }
    for (final entry in pendingBaseChecks) {
      final String? baseSrc = mergeBaseSources[entry.desc.file];
      if (baseSrc == null) {
        stderr.writeln(
          'Unable to read baseline blob ${entry.desc.mergeBase}:${entry.desc.file}.',
        );
        exit(2);
      }
      final DartPipelineResult baseResult = await _lintVersionAsync(
        file: entry.desc.file,
        source: baseSrc,
        lines: null,
        directiveEnabledLines: null,
        active: entry.baseLinters,
        safetyRules: selection.safetyRules,
        asyncRefRules: selection.asyncRefRules,
        forkLines: null,
        allForkLines: false,
        explicitRules: selection.explicitRules,
        resolveWithAnalyzer: true,
        forceOverlay: true,
        reviewed: null,
        checkDirectives: false,
      );
      final sub = _subtractBaseResult(
        headResult: entry.headResult,
        baseResult: baseResult,
        headSource: entry.source,
        baseSource: baseSrc,
        active: orderedLinterSet,
        effectiveForkLines: entry.desc.lines,
      );
      allDiagnostics.addAll(
        _applyReviewedPostSubtraction(
          result: sub.result,
          active: orderedLinterSet,
          reviewed: entry.desc.unknownProvenance ? null : catalog,
          unknownProvenance: entry.desc.unknownProvenance,
          headToBaseLine: sub.headToBaseLine,
          baseRuleCountsByLine: sub.baseRuleCountsByLine,
        ).diagnostics,
      );
    }
  }

  allDiagnostics.sort(compareMobileDiagnostics);
  // `--fix`: write the resets `keepalive-reset` asks for where they are
  // mechanical, and report only what is left (tyne-chat/tyne#1118).
  if (fix) {
    allDiagnostics.removeWhere(
      applyKeepAliveResetFixes(allDiagnostics).contains,
    );
  }
  for (final MobileLintDiagnostic d in allDiagnostics) {
    allProblemsByLinter[d.linter]?.add(d.formatted);
  }
  final List<String> allProblems = <String>[
    for (final MobileLintDiagnostic d in allDiagnostics) d.formatted,
  ];

  // `--update-reviewed-hashes`: after re-checking the findings, record the hash
  // of the code each entry now names (tyne-chat/tyne#990). Entries that name
  // nothing keep theirs and stay stale.
  if (reviewedArgs.updateReviewedHashes && catalog != null) {
    final ({String text, int updated}) next = catalog.withUpdatedHashes();
    File(catalog.sourcePath).writeAsStringSync(next.text);
    stdout.writeln(
      '${catalog.sourcePath}: recorded hashes for ${next.updated} '
      'entry/entries.',
    );
    exit(0);
  }

  if (auditJson) {
    final ReviewedMultiSummary summary = evaluateReviewedForLinters(
      catalog,
      orderedLinters,
      rulesByLinter: selection.rulesByLinter,
    );
    final Map<String, Object?> lintersJson = <String, Object?>{
      for (final String l in orderedLinters)
        l: <String, Object?>{
          'violations': allProblemsByLinter[l] ?? const <String>[],
          'staleReviewed':
              summary.byLinter[l]?.staleDescriptions ?? const <String>[],
          'suppressed': summary.byLinter[l]?.suppressed ?? 0,
          'entryCount': summary.byLinter[l]?.entryCount ?? 0,
        },
    };
    stdout.writeln(jsonEncode(<String, Object?>{'linters': lintersJson}));
    exit(0);
  }

  // Legacy `--check-reviewed` without `--all`: validate reviewed catalog only.
  if (reviewedArgs.checkReviewed && !explicitAll) {
    if (orderedLinters.length == 1) {
      final String only = orderedLinters.first;
      finishReviewedCheckOrNotes(
        linter: only,
        catalog: catalog,
        checkReviewed: true,
        reportAllSummary: true,
        allFilesScanned: given.isEmpty,
        rules: selection.rulesByLinter[only],
      );
    } else {
      if (!reviewedCatalogExists(reviewedArgs.reviewedPath)) {
        stderr.writeln(
          'Reviewed lint catalog `${catalog?.sourcePath ?? reviewedArgs.reviewedPath}` does not exist.',
        );
        exit(2);
      }
      final ReviewedMultiSummary summary = evaluateReviewedForLinters(
        catalog,
        orderedLinters,
        rulesByLinter: selection.rulesByLinter,
      );
      if (summary.allStaleDescriptions.isNotEmpty) {
        for (final String desc in summary.allStaleDescriptions) {
          stderr.writeln(desc);
        }
        stderr.writeln(
          '\n${summary.allStaleDescriptions.length} stale or count-mismatched '
          'reviewed entry/entries in `${catalog!.sourcePath}`. Update entries to '
          'match current upstream code.',
        );
        exit(1);
      }
      for (final String l in orderedLinters) {
        final ReviewedLinterStats stats = summary.byLinter[l]!;
        stdout.writeln(
          '${catalog!.sourcePath} ($l): all ${stats.entryCount} reviewed '
          'entry/entries matched (${stats.suppressed} finding(s) suppressed).',
        );
      }
      exit(0);
    }
  }

  bool hasStale = false;
  if (all && catalog != null) {
    if (reviewedArgs.checkReviewed) {
      if (!reviewedCatalogExists(reviewedArgs.reviewedPath)) {
        stderr.writeln(
          'Reviewed lint catalog `${catalog.sourcePath}` does not exist.',
        );
        exit(2);
      }
      final ReviewedMultiSummary summary = evaluateReviewedForLinters(
        catalog,
        orderedLinters,
        rulesByLinter: selection.rulesByLinter,
      );
      if (summary.allStaleDescriptions.isNotEmpty) {
        hasStale = true;
        for (final String desc in summary.allStaleDescriptions) {
          stderr.writeln(desc);
        }
        stderr.writeln(
          '\n${summary.allStaleDescriptions.length} stale or count-mismatched '
          'reviewed entry/entries in `${catalog.sourcePath}`. Update entries to '
          'match current upstream code.',
        );
      } else if (allProblems.isEmpty) {
        for (final String l in orderedLinters) {
          final ReviewedLinterStats stats = summary.byLinter[l]!;
          stdout.writeln(
            '${catalog.sourcePath} ($l): all ${stats.entryCount} reviewed '
            'entry/entries matched (${stats.suppressed} finding(s) suppressed).',
          );
        }
      }
    } else if (orderedLinters.length == 1) {
      final String only = orderedLinters.first;
      finishReviewedCheckOrNotes(
        linter: only,
        catalog: catalog,
        checkReviewed: false,
        reportAllSummary: true,
        allFilesScanned: given.isEmpty,
        rules: selection.rulesByLinter[only],
      );
    } else {
      final ReviewedMultiSummary summary = evaluateReviewedForLinters(
        catalog,
        orderedLinters,
        rulesByLinter: selection.rulesByLinter,
      );
      if (summary.totalSuppressed > 0) {
        stderr.writeln(
          'Suppressed ${summary.totalSuppressed} reviewed upstream '
          'finding(s) via ${catalog.sourcePath} (pass --include-reviewed to '
          'list all).',
        );
      }
      if (given.isEmpty && summary.allStaleDescriptions.isNotEmpty) {
        stderr.writeln(
          'Note: ${summary.allStaleDescriptions.length} reviewed entry/entries '
          'in `${catalog.sourcePath}` matched unexpected counts or 0 findings '
          '(run --check-reviewed to inspect).',
        );
      }
    }
  }

  for (final String line in allProblems) {
    stdout.writeln(line);
  }
  if (allProblems.isNotEmpty) {
    final String footer = failureFooter != null
        ? failureFooter(allProblems.length)
        : '\n${allProblems.length} fork AST lint violation(s). Fix the issue '
              'per AGENTS.md, mark fork lines with the rule ignore comment, '
              'or record reviewed upstream entries in '
              '`$kDefaultReviewedLintPath`.';
    stderr.writeln(footer);
    exit(1);
  }
  if (hasStale) {
    exit(1);
  }
  if (all &&
      !reviewedArgs.checkReviewed &&
      allProblems.isEmpty &&
      descriptors.isNotEmpty) {
    // Success cleanly.
  }
}

/// Fork: `--fix` for `keepalive-reset` (tyne-chat/tyne#1118). Writes the
/// resets [diagnostics] ask for where they are mechanical, formats the files it
/// changed, prints what it did and left, and returns the diagnostics it fixed.
Set<MobileLintDiagnostic> applyKeepAliveResetFixes(
  List<MobileLintDiagnostic> diagnostics,
) {
  final Map<String, MobileLintDiagnostic> byId = <String, MobileLintDiagnostic>{
    for (final MobileLintDiagnostic d in diagnostics)
      if (d.rule == 'keepalive-reset' && d.symbol != null) '${d.seq}': d,
  };
  if (byId.isEmpty) {
    return const <MobileLintDiagnostic>{};
  }
  final KeepAliveResetFixPlan plan =
      planKeepAliveResetFixes(<KeepAliveResetFinding>[
        for (final MapEntry<String, MobileLintDiagnostic> e in byId.entries)
          (id: e.key, file: e.value.file, symbol: e.value.symbol!),
      ], (String file) => File(file).readAsStringSync());
  plan.sources.forEach((String file, String source) {
    File(file).writeAsStringSync(source);
  });
  if (plan.sources.isNotEmpty) {
    final ProcessResult formatted = Process.runSync('dart', <String>[
      'format',
      ...plan.sources.keys,
    ]);
    if (formatted.exitCode != 0) {
      stderr.writeln('dart format failed:\n${formatted.stderr}');
    }
  }
  for (final MapEntry<String, String> e in plan.fixed.entries) {
    final MobileLintDiagnostic d = byId[e.key]!;
    stdout.writeln(
      '${d.file}: [keepalive-reset] fixed: reset `${d.symbol}` in ${e.value}',
    );
  }
  for (final MapEntry<String, String> e in plan.unfixed.entries) {
    final MobileLintDiagnostic d = byId[e.key]!;
    stdout.writeln(
      '${d.file}: [keepalive-reset] not fixed: `${d.symbol}`: ${e.value}',
    );
  }
  return <MobileLintDiagnostic>{
    for (final String id in plan.fixed.keys) byId[id]!,
  };
}
