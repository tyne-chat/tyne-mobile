// Fork: which providers production code invalidates or refreshes
// (tyne-chat/tyne#1101). `keepalive-reset` skips a notifier whose build() runs
// once per instance, which needs to know that nothing invalidates or refreshes
// its provider. Scans the same production files as `ProductionSubtypes`.
// Known gap: a call on a receiver not named like a Ref or a container (`ref`,
// `*Ref`, `container`, `*Container`, `containerOf(...)`) whose argument is not
// a provider expression is taken as unrelated to Riverpod.
// Fork: CLI linter imports analyzer from transitive SDK deps.
// ignore_for_file: depend_on_referenced_packages

import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'production_subtypes.dart' show lintVirtualDir;

/// What production code invalidates or refreshes.
class InvalidationFacts {
  InvalidationFacts();

  /// Provider names passed to `invalidate` or `refresh`, as written
  /// (`fooProvider`, also for `fooProvider(arg)` and `fooProvider.future`).
  final Set<String> targets = <String>{};

  /// Calls on a Ref or container whose argument is not a provider expression:
  /// they may invalidate any provider.
  final List<String> unknown = <String>[];

  /// Adds the calls in [unit] ([path] names it in [unknown]).
  void addUnit(CompilationUnit unit, String path) =>
      unit.accept(_InvalidationVisitor(this, path));
}

class ProviderInvalidations {
  ProviderInvalidations({required this.repoRoot});

  /// One scan per run, rooted at the working directory (the app repository).
  static final ProviderInvalidations shared = ProviderInvalidations(
    repoRoot: Directory.current.absolute.path,
  );

  /// Absolute path of the app repository.
  final String repoRoot;

  /// Folders under [lintVirtualDir] that this process scans anyway, as in
  /// `ProductionSubtypes.scannedVirtualDirs` (tyne-chat/tyne#1085).
  final Set<String> scannedVirtualDirs = <String>{};

  InvalidationFacts? _facts;

  /// Whether production code may invalidate or refresh a provider named in
  /// [names]: a call names one of them, or some call's target is unknown.
  /// [current] is the unit being linted, which may differ from its file on
  /// disk; its calls count too.
  bool mayInvalidate(Set<String> names, {CompilationUnit? current}) {
    final InvalidationFacts facts = _facts ??= _scan();
    if (facts.unknown.isNotEmpty || facts.targets.any(names.contains)) {
      return true;
    }
    if (current == null) {
      return false;
    }
    final InvalidationFacts local = InvalidationFacts()
      ..addUnit(current, '<current>');
    return local.unknown.isNotEmpty || local.targets.any(names.contains);
  }

  /// Drops the scan, so the next query reads the files again (tests).
  void reset() => _facts = null;

  InvalidationFacts _scan() {
    final InvalidationFacts facts = InvalidationFacts();
    for (final String root in <String>['lib', 'dart_sdk/lib', 'packages']) {
      final Directory dir = Directory('$repoRoot/$root');
      if (!dir.existsSync()) {
        continue;
      }
      for (final File file in dir.listSync(recursive: true).whereType<File>()) {
        final String path = file.path;
        if (!path.endsWith('.dart') ||
            (root == 'packages' && !path.contains('/lib/')) ||
            !_scanned(path)) {
          continue;
        }
        final String text = file.readAsStringSync();
        if (!text.contains('invalidate') && !text.contains('refresh')) {
          continue;
        }
        facts.addUnit(
          parseString(content: text, throwIfDiagnostics: false).unit,
          path.substring(repoRoot.length + 1),
        );
      }
    }
    return facts;
  }

  bool _scanned(String path) =>
      !path.startsWith('$repoRoot/$lintVirtualDir/') ||
      scannedVirtualDirs.any(
        (String dir) => path.startsWith('$repoRoot/$dir/'),
      );
}

final RegExp _riverpodReceiver = RegExp(
  r'(?:^|_)(?:ref|container)$|(?:Ref|Container|containerOf)$',
);

/// The provider [expression] names (`fooProvider`, `fooProvider(arg)`,
/// `prefix.fooProvider`, `fooProvider.future`, `fooProvider.select(...)`), or
/// null when it is not a provider expression.
String? providerNameOf(Expression expression) {
  String? named(String name) => name.endsWith('Provider') ? name : null;
  return switch (expression) {
    ParenthesizedExpression(:final Expression expression) => providerNameOf(
      expression,
    ),
    SimpleIdentifier(:final String name) => named(name),
    PrefixedIdentifier(:final SimpleIdentifier identifier, :final prefix) =>
      named(identifier.name) ?? named(prefix.name),
    PropertyAccess(:final SimpleIdentifier propertyName, :final target) =>
      named(propertyName.name) ??
          (target == null ? null : providerNameOf(target)),
    MethodInvocation(:final SimpleIdentifier methodName, :final target) =>
      named(methodName.name) ??
          (target == null ? null : providerNameOf(target)),
    FunctionExpressionInvocation(:final Expression function) => providerNameOf(
      function,
    ),
    _ => null,
  };
}

/// The name a receiver ends in (`ref`, `_container`, `containerOf`), or null.
String? _receiverName(Expression? receiver) => switch (receiver) {
  null => null,
  SimpleIdentifier(:final String name) => name,
  PrefixedIdentifier(:final SimpleIdentifier identifier) => identifier.name,
  PropertyAccess(:final SimpleIdentifier propertyName) => propertyName.name,
  MethodInvocation(:final SimpleIdentifier methodName) => methodName.name,
  ParenthesizedExpression(:final Expression expression) => _receiverName(
    expression,
  ),
  _ => null,
};

class _InvalidationVisitor extends RecursiveAstVisitor<void> {
  _InvalidationVisitor(this.facts, this.path);

  final InvalidationFacts facts;
  final String path;

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final String name = node.methodName.name;
    if (name == 'invalidate' || name == 'refresh') {
      final Expression? first = node.argumentList.arguments
          .where((Argument a) => a is! NamedArgument)
          .whereType<Expression>()
          .firstOrNull;
      if (first != null) {
        final String? provider = providerNameOf(first);
        if (provider != null) {
          facts.targets.add(provider);
        } else {
          // A call with no receiver could be a Ref's own method; fail closed.
          final Expression? receiver = node.realTarget;
          final String? receiverName = _receiverName(receiver);
          if (receiver == null ||
              (receiverName != null &&
                  _riverpodReceiver.hasMatch(receiverName))) {
            facts.unknown.add('$path: ${node.toSource()}');
          }
        }
      }
    }
    super.visitMethodInvocation(node);
  }
}
