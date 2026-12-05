import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/fork_lint/engine.dart';
import '../../tool/fork_lint/passes/keepalive_build_once.dart';
import '../../tool/fork_lint/production_subtypes.dart';
import '../../tool/fork_lint/provider_invalidations.dart';

// Fork: `keepalive-reset` skips a notifier whose build() runs once per
// instance: it cannot throw (so it is never retried) and nothing invalidates or
// refreshes it (tyne-chat/tyne#1101). The fixture and the rest of the app it is
// checked against are written under lib/ for the run and linted from disk, as
// the sweep lints them; their folder is scanned in this process only
// (tyne-chat/tyne#1085).

const String _dir = 'lib/__fork_lint_virtual__/keepalive_once';

// A reset helper the rule cannot follow: it may invalidate any provider.
const String _mayRebuild = '''

void resetAnyProvider(Ref ref, ProviderOrFamily provider) =>
    ref.invalidate(provider);
''';

Set<int> _marked(String source, String mark) => <int>{
  for (final (int index, String line) in source.split('\n').indexed)
    if (line.trimRight().endsWith('// $mark')) index + 1,
};

Future<Set<int>> _reported(String source) async {
  File('$_dir/case.dart').writeAsStringSync(source);
  ProviderInvalidations.shared.reset();
  final DartPipelineResult result = await lintDartFileWithPipeline(
    '$_dir/case.dart',
    source,
    null,
    linters: const <String>['safety'],
    safetyRules: const <String>{'keepalive-reset'},
  );
  return <int>{
    for (final String problem in result.problems)
      int.parse(problem.split(':')[1]),
  };
}

void main() {
  final String fixture = File(
    'tool/fork_lint/fixtures/keepalive_build_once.dart.fixture',
  ).readAsStringSync();

  setUpAll(() {
    ProductionSubtypes.shared.scannedVirtualDirs.add(_dir);
    ProviderInvalidations.shared.scannedVirtualDirs.add(_dir);
    Directory(_dir).createSync(recursive: true);
    File('$_dir/dep.dart').writeAsStringSync(
      File(
        'tool/fork_lint/fixtures/keepalive_build_once_dep.dart.fixture',
      ).readAsStringSync(),
    );
  });

  tearDownAll(() {
    final Directory dir = Directory(_dir);
    if (dir.existsSync()) {
      dir.deleteSync(recursive: true);
    }
    final Directory parent = dir.parent;
    if (parent.existsSync() && parent.listSync().isEmpty) {
      try {
        parent.deleteSync();
      } on FileSystemException {
        // Another lint test put its fixture there meanwhile; it removes the
        // folder itself (tyne-chat/tyne#1085).
      }
    }
  });

  test(
    'keepalive_build_once.dart.fixture: skips a build() that runs once, reports each way it may run again',
    () async {
      final Set<int> reported = _marked(fixture, 'reported');
      expect(reported, hasLength(15));
      expect(await _reported(fixture), reported);
    },
  );

  test(
    'the skipped notifiers are reported once anything may rebuild them',
    () async {
      final Set<int> skipped = _marked(fixture, 'skipped');
      expect(skipped, hasLength(5));
      expect(await _reported(fixture + _mayRebuild), <int>{
        ..._marked(fixture, 'reported'),
        ...skipped,
      });
    },
  );

  group('ProviderInvalidations', () {
    late Directory root;
    late ProviderInvalidations index;

    setUp(() {
      root = Directory.systemTemp.createTempSync('provider_invalidations');
      index = ProviderInvalidations(repoRoot: root.path);
    });

    tearDown(() => root.deleteSync(recursive: true));

    void write(String path, String source) => File('${root.path}/$path')
      ..createSync(recursive: true)
      ..writeAsStringSync(source);

    test('names the providers invalidated or refreshed, in any form', () {
      write('lib/a.dart', '''
void a(WidgetRef ref, ProviderContainer container) {
  ref
    ..invalidate(aProvider)
    ..refresh(bProvider(1).future);
  container.invalidate(prefix.cProvider);
  ProviderScope.containerOf(context).refresh(dProvider.select((int v) => v));
}
''');
      for (final String name in <String>[
        'aProvider',
        'bProvider',
        'cProvider',
        'dProvider',
      ]) {
        expect(index.mayInvalidate(<String>{name}), isTrue, reason: name);
      }
      expect(index.mayInvalidate(<String>{'eProvider'}), isFalse);
    });

    test("calls on objects that are not Riverpod's are ignored", () {
      write('lib/a.dart', '''
void a(Cache cache, ListView view) {
  cache.invalidate(key);
  ChannelCache.instance.invalidate(guildId);
  view.refresh(items());
  controller.refresh();
}
''');
      expect(index.mayInvalidate(<String>{'eProvider'}), isFalse);
    });

    test('an unknown target on a Ref or container may be any provider', () {
      for (final String call in <String>[
        'ref.invalidate(provider)',
        '_ref.refresh(provider)',
        'widgetRef.invalidate(providers.first)',
        'container.invalidate(provider)',
        '_container.refresh(provider)',
        'ProviderScope.containerOf(context).invalidate(provider)',
        'invalidate(provider)',
      ]) {
        write('lib/a.dart', 'void a() => $call;\n');
        index.reset();
        expect(
          index.mayInvalidate(<String>{'eProvider'}),
          isTrue,
          reason: call,
        );
      }
    });

    test('files outside production code are not read', () {
      write('test/a_test.dart', 'void a() => ref.invalidate(eProvider);\n');
      write(
        'lib/__fork_lint_virtual__/x/a.dart',
        'void a() => ref.invalidate(eProvider);\n',
      );
      expect(index.mayInvalidate(<String>{'eProvider'}), isFalse);
      index
        ..scannedVirtualDirs.add('lib/__fork_lint_virtual__/x')
        ..reset();
      expect(index.mayInvalidate(<String>{'eProvider'}), isTrue);
    });
  });

  test(
    'provider names follow riverpod_generator, with and without Notifier',
    () {
      expect(providerNamesFor('StageAudience'), <String>{
        'stageAudienceProvider',
      });
      expect(providerNamesFor('QuietNotifier'), <String>{
        'quietNotifierProvider',
        'quietProvider',
      });
      expect(providerNamesFor('Notifier'), <String>{'notifierProvider'});
    },
  );
}
