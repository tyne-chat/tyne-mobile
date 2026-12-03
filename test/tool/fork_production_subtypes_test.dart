import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/fork_lint/production_subtypes.dart';

// Fork: the production subtype scan (tool/fork_lint/production_subtypes.dart)
// reads every production file; the lint's own lib/__fork_lint_virtual__/ is not
// production code. Other tests write fixtures there while they run and delete
// them at the end, so scanning it raced with them (tyne-chat/tyne#1085).

void main() {
  late Directory repo;

  setUp(() {
    repo = Directory.systemTemp.createTempSync('fork_production_subtypes_');
    File('${repo.path}/lib/base.dart')
      ..createSync(recursive: true)
      ..writeAsStringSync('class Base {\n  void close() {}\n}\n');
  });

  tearDown(() => repo.deleteSync(recursive: true));

  void write(String path, String source) => File('${repo.path}/$path')
    ..createSync(recursive: true)
    ..writeAsStringSync(source);

  test('a production subclass that overrides the member counts', () {
    write(
      'lib/sub.dart',
      'class Sub extends Base {\n  @override\n  void close() {}\n}\n',
    );
    expect(
      ProductionSubtypes(repoRoot: repo.path).mayOverride('Base', 'close'),
      isTrue,
    );
  });

  test("a subclass in the lint's virtual folder is not production code", () {
    write(
      'lib/__fork_lint_virtual__/fixture/sub.dart',
      'class Sub extends Base {\n  @override\n  void close() {}\n}\n',
    );
    expect(
      ProductionSubtypes(repoRoot: repo.path).mayOverride('Base', 'close'),
      isFalse,
    );
  });
  test('a test can have its own virtual folder scanned, in its process', () {
    write(
      'lib/__fork_lint_virtual__/fixture/sub.dart',
      'class Sub extends Base {\n  @override\n  void close() {}\n}\n',
    );
    final ProductionSubtypes subtypes = ProductionSubtypes(repoRoot: repo.path)
      ..scannedVirtualDirs.add('lib/__fork_lint_virtual__/fixture');
    expect(subtypes.mayOverride('Base', 'close'), isTrue);
  });
}
