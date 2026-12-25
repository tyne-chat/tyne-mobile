import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/fork_lint/engine.dart';

// Fork: `db-read-then-write` reports a DAO method that writes back a value it
// read outside the transaction that writes it: what another write stored in
// between is overwritten (tyne-chat/tyne#1375, #1376).

Set<int> _marked(String source) => <int>{
  for (final (int index, String line) in source.split('\n').indexed)
    if (line.trimRight().endsWith('// reported')) index + 1,
};

List<int> _lines(List<String> problems) => <int>[
  for (final String problem in problems) int.parse(problem.split(':')[1]),
];

List<String> _lint(String file, String source) => lintDartFileSync(
  file,
  source,
  null,
  linters: const <String>['safety'],
  safetyRules: const <String>{'db-read-then-write'},
).problems;

String _dao(String body) =>
    'class D extends DatabaseAccessor<Db> {\n'
    '  Future<Row?> read() => select(rows).getSingleOrNull();\n'
    '$body\n'
    '}\n';

void main() {
  final String fixture = File(
    'tool/fork_lint/fixtures/db_read_then_write.dart.fixture',
  ).readAsStringSync();

  test('db_read_then_write.dart.fixture: values written back, not checks, '
      'row choices, deletions or one transaction', () {
    final Set<int> marked = _marked(fixture);
    expect(marked, hasLength(8));

    final List<String> problems = _lint(
      'lib/core/database/daos/fixture_dao.dart',
      fixture,
    );
    expect(_lines(problems).toSet(), marked, reason: problems.join('\n'));
    expect(problems, hasLength(marked.length));
    expect(
      problems.first,
      contains('`upsertChannel` writes a value it read outside'),
    );
  });

  test('only lib/ is checked', () {
    expect(_lint('test/core/database/fixture_test.dart', fixture), isEmpty);
  });

  final Map<String, (String, bool)> cases = <String, (String, bool)>{
    'try and a later assignment': (
      'Future<void> m() async { Row? row; try { row = await read(); } '
          'catch (_) {} await into(rows).insert(row!); }',
      true,
    ),
    'a chain on a map': (
      'Future<void> m() async { final byId = <String, List<Row>>{}; '
          'for (final r in await select(rows).get()) { '
          'byId.putIfAbsent(r.id, () => []).add(r); } '
          'await batch((b) { b.insertAll(rows, byId.values.first); }); }',
      true,
    ),
    'a recursive method': (
      'Future<void> m(Row row) async { if (row.next) await m(row); '
          'final other = await read(); await m(other!); }',
      false,
    ),
    'a stream is not a read': (
      'Stream<Row> w() => select(rows).watchSingle(); '
          'Future<void> m() async { listen(w()); await into(rows).insert(x); }',
      false,
    ),
    'a read whose result goes nowhere': (
      'Future<void> m(Row row) async { final old = await read(); '
          'log(old); await into(rows).insert(row); }',
      false,
    ),
    'a map read by a key from the database': (
      'Future<void> m(Map<String, Row> all) async { final r = await read(); '
          'await into(rows).insert(all[r!.id]!); }',
      false,
    ),
  };
  for (final MapEntry<String, (String, bool)>(
        key: String name,
        value: (String body, bool reported),
      )
      in cases.entries) {
    test('$name: ${reported ? 'reported' : 'passes'}', () {
      expect(
        _lint('lib/core/database/daos/d.dart', _dao(body)),
        reported ? hasLength(1) : isEmpty,
      );
    });
  }
}
