import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/fork_lint/engine.dart';
import '../../tool/fork_lint/passes/upstream_brand_string_rule.dart';

// Fork: `upstream-brand-string` reports reads of upstream's localized strings
// whose English text names Fluxer, which Tyne users would see
// (tyne-chat/tyne#1067).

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
  safetyRules: const <String>{'upstream-brand-string'},
).problems;

void main() {
  final String fixture = File(
    'tool/fork_lint/fixtures/upstream_brand_string.dart.fixture',
  ).readAsStringSync();

  test('reads of upstream strings naming Fluxer, in any form of access', () {
    final Set<int> marked = _marked(fixture);
    expect(marked, hasLength(7));

    final List<String> problems = _lint(
      'lib/features/brand/brand_fixture.dart',
      fixture,
    );
    expect(_lines(problems).toSet(), marked);
    expect(problems, hasLength(marked.length));
    expect(
      problems.join('\n'),
      contains('`l10n.fork.gatewayOfflineToastTyne`'),
    );
  });

  test('tests and the generated localizations are not checked', () {
    expect(
      _lint('test/features/brand/brand_fixture_test.dart', fixture),
      isEmpty,
    );
    expect(
      _lint('lib/l10n/generated/fluxer_localizations_en.dart', fixture),
      isEmpty,
    );
    expect(
      _lint('lib/l10n_fork/generated/fork_localizations.dart', fixture),
      isEmpty,
    );
  });

  test('the keys come from the English catalogue', () {
    final Set<String> keys = upstreamKeysNamingFluxer();
    expect(
      keys,
      containsAll(<String>[
        'gatewayOfflineToast',
        'matureContentAppLockedBody',
        'appLockBiometricReason',
        'userSettingsNavFluxerPlutonium',
      ]),
    );
    expect(keys, isNot(contains('matureChannelTitle')));
    expect(keys.where((String key) => key.startsWith('@')), isEmpty);
  });

  test('outside the app the rule is off; a broken catalogue fails', () {
    expect(
      upstreamKeysNamingFluxer(path: 'lib/l10n/missing_fluxer_en.arb'),
      isEmpty,
    );
    final Directory dir = Directory.systemTemp.createTempSync('brand_string');
    addTearDown(() => dir.deleteSync(recursive: true));
    final File broken = File('${dir.path}/fluxer_en.arb')
      ..writeAsStringSync('["not", "an", "object"]');
    expect(() => upstreamKeysNamingFluxer(path: broken.path), throwsStateError);
    final File noFluxer = File('${dir.path}/other_en.arb')
      ..writeAsStringSync('{"hello": "Hello", "@hello": {}}');
    expect(
      () => upstreamKeysNamingFluxer(path: noFluxer.path),
      throwsStateError,
    );
  });
}
