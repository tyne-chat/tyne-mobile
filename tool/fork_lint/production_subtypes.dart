// Fork: which production classes could override a member at run time
// (tyne-chat/tyne#990, tyne-chat/tyne#976). Shared by the onDispose Future
// prover and `keepalive-reset`, which follow a member's body only while no
// subtype can replace it. Matching is by class name over every production file
// (`lib/`, `dart_sdk/lib/`, `packages/*/lib/`), so it over-approximates;
// test doubles are not production code, and neither is the lint's own
// `lib/__fork_lint_virtual__/`: other tests' fixtures come and go there while
// a test runs, so scanning it raced with their cleanup (tyne-chat/tyne#1085).
// A test that needs its own fixtures there scanned adds them for its process
// (`scannedVirtualDirs`).
// Fork: CLI linter imports analyzer from transitive SDK deps.
// ignore_for_file: depend_on_referenced_packages

import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';

/// The parts of a class-like declaration the scan needs.
typedef _Shape = ({
  String name,
  List<String> extendsOrOn,
  List<String> interfaces,
  List<String> mixins,
  List<ClassMember> members,
});

class ProductionSubtypes {
  ProductionSubtypes({required this.repoRoot});

  /// One scan per run, rooted at the working directory (the app repository).
  static final ProductionSubtypes shared = ProductionSubtypes(
    repoRoot: Directory.current.absolute.path,
  );

  /// Absolute path of the app repository.
  final String repoRoot;

  /// Folders under [lintVirtualDir] (relative to [repoRoot]) that this process
  /// scans anyway: a test whose fixture files there stand in for production
  /// code adds its own folder before its first lint. Other test processes never
  /// read them, so they cannot race with its cleanup (tyne-chat/tyne#1085).
  final Set<String> scannedVirtualDirs = <String>{};

  final Map<String, List<CompilationUnitMember>> _declarationsByName =
      <String, List<CompilationUnitMember>>{};
  final Map<String, CompilationUnit> _parsedFiles = <String, CompilationUnit>{};
  final Map<String, String> _fileText = <String, String>{};
  List<File>? _productionFiles;

  /// Whether [path] (absolute) is production code of the app repository.
  bool isProductionPath(String path) {
    if (!path.startsWith(repoRoot)) {
      return false;
    }
    final String rel = path.substring(repoRoot.length);
    return rel.startsWith('/lib/') ||
        rel.startsWith('/dart_sdk/lib/') ||
        RegExp('^/packages/[^/]+/lib/').hasMatch(rel);
  }

  /// Whether any production subtype of the class named [className] may
  /// override [member]: one that declares it, and anything that implements or
  /// mixes in a class on the way, since such a class can inherit another
  /// implementation. [current] is the unit being linted, which may differ
  /// from its file on disk.
  bool mayOverride(
    String className,
    String member, {
    CompilationUnit? current,
  }) {
    final Set<String> seen = <String>{className};
    final List<String> queue = <String>[className];
    while (queue.isNotEmpty) {
      final String name = queue.removeLast();
      for (final CompilationUnitMember decl in <CompilationUnitMember>[
        ..._declarationsNaming(name),
        ...?current?.declarations,
      ]) {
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

  /// Top-level declarations of every production file mentioning [name].
  List<CompilationUnitMember> _declarationsNaming(String name) =>
      _declarationsByName.putIfAbsent(name, () {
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
      });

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
                  _scanned(f.path) &&
                  (root != 'packages' || f.path.contains('/lib/')),
            ),
  ];

  /// Whether the subtype scan reads [path]: everything but [lintVirtualDir],
  /// unless one of [scannedVirtualDirs] holds it.
  bool _scanned(String path) =>
      !path.startsWith('$repoRoot/$lintVirtualDir/') ||
      scannedVirtualDirs.any(
        (String dir) => path.startsWith('$repoRoot/$dir/'),
      );
}

/// The lint's virtual files (`tool/fork_lint/ir.dart`) and test fixtures, never
/// production code for the subtype scan (tyne-chat/tyne#1085).
const String lintVirtualDir = 'lib/__fork_lint_virtual__';
