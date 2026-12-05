import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/fork_lint/engine.dart';
import '../../tool/fork_lint/keepalive_reset_fix.dart';

// Fork: `keepalive-reset` checks `final` collections a notifier changes, and
// `--fix` writes the resets it asks for where they are mechanical
// (tyne-chat/tyne#1118). The pipeline fixtures are written under lib/ and
// linted from disk with types resolved, as the sweep lints them.

const String _dir = 'lib/__fork_lint_virtual__/keepalive_fix';

Future<DartPipelineResult> _lint(String name, String source) {
  Directory(_dir).createSync(recursive: true);
  File('$_dir/$name').writeAsStringSync(source);
  return lintDartFileWithPipeline(
    '$_dir/$name',
    source,
    null,
    linters: const <String>['safety'],
    safetyRules: const <String>{'keepalive-reset'},
  );
}

Set<int> _reportedLines(String fixture) => <int>{
  for (final (int index, String line) in fixture.split('\n').indexed)
    if (line.trimRight().endsWith('// reported')) index + 1,
};

Set<int> _problemLines(DartPipelineResult result) => <int>{
  for (final String problem in result.problems)
    int.parse(problem.split(':')[1]),
};

/// Plans the fixes for one in-memory file named `case.dart`.
KeepAliveResetFixPlan _plan(String source, List<String> symbols) =>
    planKeepAliveResetFixes(<KeepAliveResetFinding>[
      for (final String symbol in symbols)
        (id: symbol, file: 'case.dart', symbol: symbol),
    ], (_) => source);

void main() {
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

  test('keepalive_reset_collections.dart.fixture: reports final collections '
      'that are changed and not cleared in build()', () async {
    final String fixture = File(
      'tool/fork_lint/fixtures/keepalive_reset_collections.dart.fixture',
    ).readAsStringSync();
    final DartPipelineResult result = await _lint('collections.dart', fixture);
    expect(_reportedLines(fixture), hasLength(6));
    expect(_problemLines(result), _reportedLines(fixture));
    expect(
      result.problems.where((String p) => p.contains('collection field')),
      hasLength(6),
    );
  });

  test('keepalive_reset_fix_voice.dart.fixture: --fix leaves nothing to '
      'report in the code the 2026-12-05 rebase left', () async {
    final String fixture = File(
      'tool/fork_lint/fixtures/keepalive_reset_fix_voice.dart.fixture',
    ).readAsStringSync();
    final DartPipelineResult before = await _lint('voice.dart', fixture);
    expect(_problemLines(before), _reportedLines(fixture));

    final KeepAliveResetFixPlan plan =
        planKeepAliveResetFixes(<KeepAliveResetFinding>[
          for (final MobileLintDiagnostic d in before.diagnostics)
            (id: '${d.seq}', file: d.file, symbol: d.symbol!),
        ], (String file) => File(file).readAsStringSync());
    expect(plan.unfixed, isEmpty);
    expect(plan.fixed.values.toSet(), <String>{
      'the resets at the start of build()',
    });
    final String fixed = plan.sources.values.single;
    expect(
      fixed,
      contains(
        '    _rosterKey = null;\n'
        '    _pendingMedia.clear();\n'
        '    _repeatTimer?.cancel();\n'
        '    _repeatTimer = null;\n'
        '    _poorAnnounced = false;\n'
        '    _poorAnnouncedAt = null;\n'
        '    ref\n',
      ),
    );
    final DartPipelineResult after = await _lint('voice.dart', fixed);
    expect(after.problems, isEmpty);
  });

  group('the reset written for each kind of field', () {
    const String source = r'''
import 'dart:async';

const int _kStart = 3;

enum Mode { a, b }

class Box {
  const Box();
}

@Riverpod(keepAlive: true)
class Kinds extends _$Kinds {
  Timer? _timer;
  StreamSubscription<int>? _sub;
  String? _name;
  int _count = 0;
  bool _on = true;
  String _label = 'x';
  double _ratio = -1.5;
  Box _box = const Box();
  List<int> _list = <int>[];
  Map<String, int> _constMap = const <String, int>{};
  int _start = _kStart;
  Mode _mode = Mode.a;
  final Map<String, int> _seen = <String, int>{};
  DateTime _when = DateTime.now();
  late String _late;
  List<int> _full = <int>[1];
  final Map<String, Timer> _retryTimers = <String, Timer>{};
  List<StreamSubscription<int>?> _subs = <StreamSubscription<int>?>[];
  final Map _raw = {};

  @override
  int build() {
    ref.watch(accountProvider);
    return 0;
  }
}
''';

    test('mechanical resets, in field order, under a Fork comment at the '
        'start of build()', () {
      final KeepAliveResetFixPlan plan = _plan(source, <String>[
        'Kinds._seen',
        'Kinds._timer',
        'Kinds._sub',
        'Kinds._name',
        'Kinds._count',
        'Kinds._on',
        'Kinds._label',
        'Kinds._ratio',
        'Kinds._box',
        'Kinds._list',
        'Kinds._constMap',
        'Kinds._start',
        'Kinds._mode',
      ]);
      expect(plan.unfixed, isEmpty);
      expect(
        plan.sources['case.dart'],
        contains(
          '  int build() {\n'
          '    // Fork: reset what an earlier build() left (keepalive-reset, '
          'tyne-chat/tyne#946).\n'
          '    _timer?.cancel();\n'
          '    _timer = null;\n'
          '    _sub?.cancel();\n'
          '    _sub = null;\n'
          '    _name = null;\n'
          '    _count = 0;\n'
          '    _on = true;\n'
          "    _label = 'x';\n"
          '    _ratio = -1.5;\n'
          '    _box = const Box();\n'
          '    _list = <int>[];\n'
          '    _constMap = const <String, int>{};\n'
          '    _start = _kStart;\n'
          '    _mode = Mode.a;\n'
          '    _seen.clear();\n'
          '    ref.watch(accountProvider);\n',
        ),
      );
      expect(plan.fixed.values.toSet(), <String>{'the start of build()'});
    });

    test('timers and subscriptions a collection holds are cancelled before '
        'it is cleared or replaced', () {
      final KeepAliveResetFixPlan plan = _plan(source, <String>[
        'Kinds._retryTimers',
        'Kinds._subs',
      ]);
      expect(plan.unfixed, isEmpty);
      expect(
        plan.sources['case.dart'],
        contains(
          '    for (final Timer held in _retryTimers.values) {\n'
          '      held.cancel();\n'
          '    }\n'
          '    _retryTimers.clear();\n'
          '    for (final StreamSubscription<int>? held in _subs) {\n'
          '      held?.cancel();\n'
          '    }\n'
          '    _subs = <StreamSubscription<int>?>[];\n',
        ),
      );
    });

    test('a starting value that is not a constant is left for a person', () {
      final KeepAliveResetFixPlan plan = _plan(source, <String>[
        'Kinds._when',
        'Kinds._late',
        'Kinds._full',
        'Kinds._raw',
      ]);
      expect(plan.sources, isEmpty);
      expect(plan.unfixed.keys, <String>[
        'Kinds._when',
        'Kinds._late',
        'Kinds._full',
        'Kinds._raw',
      ]);
      expect(plan.unfixed['Kinds._raw'], contains('not written out'));
      expect(plan.unfixed['Kinds._when'], contains('`DateTime.now()`'));
      expect(plan.unfixed['Kinds._late'], contains('late'));
      expect(plan.unfixed['Kinds._full'], contains('`<int>[1]`'));
    });
  });

  test("the reset goes at the end of the notifier's _fork…Reset… helper "
      'that build() reaches through another helper', () {
    const String source = r'''
@Riverpod(keepAlive: true)
class Chat extends _$Chat {
  bool _atTail = false;
  String? _modeMessageId;
  final Set<String> _keys = <String>{};

  @override
  int build() {
    _resetAccountLocalState();
    ref.watch(accountProvider);
    return 0;
  }

  void _resetAccountLocalState() {
    _keys.clear();
    _forkResetAdditionalState();
  }

  void _forkResetAdditionalState() {
    _atTail = false;
  }
}
''';
    final KeepAliveResetFixPlan plan = _plan(source, <String>[
      'Chat._modeMessageId',
    ]);
    expect(plan.fixed, <String, String>{
      'Chat._modeMessageId': '_forkResetAdditionalState()',
    });
    expect(
      plan.sources['case.dart'],
      contains(
        '  void _forkResetAdditionalState() {\n'
        '    _atTail = false;\n'
        '    _modeMessageId = null;\n'
        '  }\n',
      ),
    );
  });

  test('nothing to write into is reported, not guessed', () {
    const String source = r'''
@Riverpod(keepAlive: true)
class Arrow extends _$Arrow {
  bool _flag = false;

  @override
  int build() => ref.watch(accountProvider);
}
''';
    final KeepAliveResetFixPlan plan = _plan(source, <String>[
      'Arrow._flag',
      'Arrow._missing',
      'Gone._flag',
    ]);
    expect(plan.sources, isEmpty);
    expect(plan.unfixed['Arrow._flag'], contains('no block body'));
    expect(plan.unfixed['Arrow._missing'], contains('no block body'));
    expect(plan.unfixed['Gone._flag'], contains('not found'));
  });
}
