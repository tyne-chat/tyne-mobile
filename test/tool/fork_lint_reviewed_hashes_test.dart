import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/fork_lint/context_hash.dart';
import '../../tool/fork_lint/engine.dart';
import '../../tool/fork_lint_reviewed.dart';

// Fork: a reviewed entry records the hash of the code it was reviewed against,
// so a later change to that code brings the finding back for review
// (tyne-chat/tyne#990).

const String _reviewed = '''
class _SampleState extends ConsumerState<SampleWidget> {
  @override
  void dispose() {
    ref.read(coordProvider).cleanup();
    super.dispose();
  }

  void other() {}
}
''';

ReviewedLintEntry _entry({List<String>? hashes}) => ReviewedLintEntry(
  linter: 'safety',
  rule: 'dispose-ref',
  file: 'lib/sample.dart',
  enclosing: '_SampleState.dispose',
  reason: 'reviewed fixture',
  hashes: hashes,
);

List<String> _lint(String source, ReviewedLintCatalog catalog) =>
    lintDartFileSync(
      'lib/sample.dart',
      source,
      null,
      linters: const <String>['safety'],
      safetyRules: const <String>{'dispose-ref'},
      reviewed: catalog,
    ).problems;

/// The hash `--update-reviewed-hashes` would record for the entry.
String _recordedHash(String source) {
  final ReviewedLintCatalog catalog = ReviewedLintCatalog.fromEntries(
    <ReviewedLintEntry>[_entry()],
  );
  _lint(source, catalog);
  final Map<String, Object?> written =
      jsonDecode(catalog.withUpdatedHashes().text) as Map<String, Object?>;
  final List<Object?> entries = written['entries']! as List<Object?>;
  return (entries.first! as Map<String, Object?>)['hash']! as String;
}

void main() {
  test('contextHash is 16 hex digits and ignores whitespace', () {
    expect(contextHash('a  b\n c'), matches(RegExp(r'^[0-9a-f]{16}$')));
    expect(contextHash('a  b\n c'), contextHash('a b c'));
    expect(contextHash('a b c'), isNot(contextHash('a b d')));
  });

  test('suppresses a finding while its member is unchanged', () {
    final String hash = _recordedHash(_reviewed);
    expect(
      _lint(
        _reviewed,
        ReviewedLintCatalog.fromEntries(<ReviewedLintEntry>[
          _entry(hashes: <String>[hash]),
        ]),
      ),
      isEmpty,
    );
  });

  test('keeps suppressing when only another member changes', () {
    final String hash = _recordedHash(_reviewed);
    final String otherChanged = _reviewed.replaceFirst(
      'void other() {}',
      'void other() {\n    print(1);\n  }',
    );
    expect(
      _lint(
        otherChanged,
        ReviewedLintCatalog.fromEntries(<ReviewedLintEntry>[
          _entry(hashes: <String>[hash]),
        ]),
      ),
      isEmpty,
    );
  });

  test('brings the finding back when its member changes, and says so', () {
    final String hash = _recordedHash(_reviewed);
    final String changed = _reviewed.replaceFirst(
      '    super.dispose();',
      '    debugPrint("closing");\n    super.dispose();',
    );
    final ReviewedLintCatalog catalog = ReviewedLintCatalog.fromEntries(
      <ReviewedLintEntry>[
        _entry(hashes: <String>[hash]),
      ],
    );

    expect(_lint(changed, catalog), isNotEmpty);
    expect(
      catalog.staleDescriptions('safety').join('\n'),
      contains('code changed since review'),
    );
  });

  test(
    'reports an entry without a hash when hashes are required, and records one',
    () {
      final ReviewedLintCatalog catalog = ReviewedLintCatalog.fromEntries(
        <ReviewedLintEntry>[_entry()],
      )..requireHashes = true;
      _lint(_reviewed, catalog);

      expect(
        catalog.staleDescriptions('safety').join('\n'),
        contains('no hash'),
      );
      expect(catalog.withUpdatedHashes().updated, 1);
    },
  );

  test('rejects a malformed hash in the catalogue file', () {
    String raw(Object? hash) => jsonEncode(<String, Object?>{
      'version': 1,
      'entries': <Object?>[
        <String, Object?>{
          'linter': 'safety',
          'rule': 'dispose-ref',
          'file': 'lib/sample.dart',
          'enclosing': '_SampleState.dispose',
          'reason': 'r',
          'hash': hash,
        },
      ],
    });
    expect(
      () => ReviewedLintCatalog.fromJsonString(raw('-129fe0d83e24c890')),
      throwsFormatException,
    );
    expect(
      () => ReviewedLintCatalog.fromJsonString(raw(<String>[])),
      throwsFormatException,
    );
    expect(
      ReviewedLintCatalog.fromJsonString(
        raw('0123456789abcdef'),
      ).entries.first.hashes,
      <String>['0123456789abcdef'],
    );
  });
}
