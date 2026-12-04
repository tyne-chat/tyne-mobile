// Fork: reads of upstream's localized strings whose English text names Fluxer
// show Tyne users the wrong app's name (tyne-chat/tyne#1067). The fork reads its
// own string instead (`l10n.fork.<key>Tyne`, see `l10n_fork/README.md`); the
// strings Tyne users never see on a Tyne instance (Plutonium, Fluxer Labs, the
// age range, the push relay) are catalogued in `tool/fork_lint_reviewed.json`.
// Known gap: strings that only name a Fluxer host in lower case (`fluxer.com`)
// are not checked.
// Fork: CLI linter imports analyzer from transitive SDK deps.
// ignore_for_file: depend_on_referenced_packages

import 'dart:convert';
import 'dart:io';

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';

import '../ir.dart';
import 'safety_pass.dart' show SafetyEmit;

/// Upstream's English catalogue, relative to the repository root (the
/// linter's working directory).
const String upstreamEnglishCatalogue = 'lib/l10n/fluxer_en.arb';

final RegExp _namesFluxer = RegExp(r'\bFluxer\b');

final Map<String, Set<String>> _keysByCatalogue = <String, Set<String>>{};

/// Message keys of the upstream catalogue at [path] whose English text names
/// Fluxer. Empty when there is no catalogue (a repository other than the app,
/// such as the lint tests' scratch repositories); the rule's unit test checks
/// that the app's own catalogue is found. Throws if the catalogue exists but
/// cannot be read or names Fluxer nowhere, so the rule never passes silently
/// on a broken catalogue.
Set<String> upstreamKeysNamingFluxer({
  String path = upstreamEnglishCatalogue,
}) => _keysByCatalogue[path] ??= _readKeys(path);

Set<String> _readKeys(String path) {
  final File file = File(path);
  if (!file.existsSync()) {
    return const <String>{};
  }
  final Object? decoded = jsonDecode(file.readAsStringSync());
  if (decoded is! Map<String, dynamic>) {
    throw StateError('upstream-brand-string: $path is not an ARB object');
  }
  final Set<String> keys = <String>{
    for (final MapEntry<String, dynamic> entry in decoded.entries)
      if (!entry.key.startsWith('@') &&
          entry.value is String &&
          _namesFluxer.hasMatch(entry.value as String))
        entry.key,
  };
  if (keys.isEmpty) {
    throw StateError(
      'upstream-brand-string: no string in $path names Fluxer; check the '
      'catalogue path',
    );
  }
  return keys;
}

/// Reports `upstream-brand-string` in production code under `lib/`.
void runUpstreamBrandStringRule(
  DartFileIR ir,
  CompilationUnit unit,
  LineInfo lineInfo,
  SafetyEmit emit, {
  Set<String>? keys,
}) {
  final String file = ir.sourceUnit.file;
  if (!file.startsWith('lib/') ||
      file.endsWith('_test.dart') ||
      file.startsWith('lib/l10n/') ||
      file.startsWith('lib/l10n_fork/')) {
    return;
  }
  unit.accept(
    _BrandStringVisitor(
      ir,
      lineInfo,
      emit,
      file,
      keys ?? upstreamKeysNamingFluxer(),
    ),
  );
}

class _BrandStringVisitor extends RecursiveAstVisitor<void> {
  _BrandStringVisitor(this.ir, this.lineInfo, this.emit, this.file, this.keys);

  final DartFileIR ir;
  final LineInfo lineInfo;
  final SafetyEmit emit;
  final String file;
  final Set<String> keys;

  // `l10n.key` and `strings.key`, also as a tear-off or a call's target.
  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    _check(node.identifier);
    super.visitPrefixedIdentifier(node);
  }

  // `FluxerLocalizations.of(context).key` and `context.l10n.key`.
  @override
  void visitPropertyAccess(PropertyAccess node) {
    _check(node.propertyName);
    super.visitPropertyAccess(node);
  }

  // `l10n.key(argument)` for strings with placeholders.
  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (node.target != null) {
      _check(node.methodName);
    }
    super.visitMethodInvocation(node);
  }

  void _check(SimpleIdentifier name) {
    final String key = name.name;
    if (!keys.contains(key)) {
      return;
    }
    final CharacterLocation loc = lineInfo.getLocation(name.offset);
    final String message =
        "`$key` is upstream's string naming Fluxer, so Tyne users would see "
        "the wrong app's name (read a fork string, `l10n.fork.${key}Tyne`, or "
        'record why Tyne users never see it; tyne-chat/tyne#1067)';
    emit(
      linter: 'safety',
      rule: 'upstream-brand-string',
      line: loc.lineNumber,
      col: loc.columnNumber,
      message: message,
      formatted:
          '$file:${loc.lineNumber}:${loc.columnNumber}: '
          '[upstream-brand-string] $message',
      ignoreKinds: const <String>['safety-lint-ignore'],
      enclosing: ir.enclosingSymbol(name),
      symbol: key,
    );
  }
}
