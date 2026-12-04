// Fork: unit tests for tool/fork_safety_lint.dart (tyne-chat/tyne#945).

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/fork_lint_reviewed.dart';
import '../../tool/fork_safety_lint.dart';
import '../../tool/fork_string_lint.dart' as string_lint;

List<String> _lint(
  String source, {
  String file = 'lib/example.dart',
  Set<int>? lines,
  Set<String> rules = kAllSafetyRules,
}) => lintSafetySource(file, source, lines, rules: rules);

// Fork: a reset helper the lint cannot follow, so every keep-alive notifier in
// a source ending with it may rebuild, as these tests assume
// (tyne-chat/tyne#1101).
const String _mayRebuild = '''

void resetAnyProvider(Ref ref, ProviderOrFamily provider) =>
    ref.invalidate(provider);
''';

void main() {
  test('dispose-ref flags ref and context reads inside State.dispose()', () {
    final List<String> problems = _lint('''
class _ExampleState extends ConsumerState<ExampleWidget> {
  late final SomeCoordinator _coord;

  @override
  void initState() {
    super.initState();
    _coord = ref.read(coordProvider);
  }

  @override
  void dispose() {
    ref.read(coordProvider).cleanup();
    Navigator.of(context);
    _coord.cleanup();
    super.dispose();
  }
}
''');
    expect(problems, <String>[
      'lib/example.dart:12:5: [dispose-ref] `ref` read inside `State.dispose()` (cache the provider/notifier in a field in `initState` instead)',
      'lib/example.dart:13:18: [dispose-ref] `context` read inside `State.dispose()`',
    ]);
  });

  test('unmounted-listener flags unguarded setState/ref in deferred callbacks', () {
    expect(
      _lint(
        '''
class _ExampleState extends ConsumerState<ExampleWidget> {
  void setup(Stream<int> stream) {
    ref.listenManual(activeChannelIdProvider, (prev, next) {
      ref.read(otherProvider);
    });
    stream.listen((value) {
      setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(otherProvider);
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(activeChannelIdProvider, (prev, next) {
      ref.read(otherProvider);
      setState(() {});
    });
    ref
      ..listen(activeChannelIdProvider, (prev, next) {
        ref.read(otherProvider);
      });
    return const SizedBox.shrink();
  }
}
''',
        rules: const <String>{'unmounted-listener'},
      ),
      <String>[
        'lib/example.dart:4:7: [unmounted-listener] `ref` read in `listenManual` callback without `mounted` check',
        'lib/example.dart:7:7: [unmounted-listener] `setState` in `listen` callback without `mounted` check',
      ],
    );
  });

  test(
    'chat-layout flags bare LayoutBuilder in chat panel/list paths and sync layout mutations',
    () {
      final List<String> problems = _lint('''
class _PanelState extends ConsumerState<PanelWidget> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    ref.read(someNotifierProvider.notifier).state = 1;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        setState(() {});
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          setState(() {});
        });
        return const SizedBox.shrink();
      },
    );
  }
}
''', file: 'lib/features/chat/presentation/widgets/channel/example_panel.dart');
      expect(problems, <String>[
        'lib/features/chat/presentation/widgets/channel/example_panel.dart:5:5: [chat-layout] synchronous `ref.read(someNotifierProvider.notifier).state = ...` inside `didChangeDependencies`',
        'lib/features/chat/presentation/widgets/channel/example_panel.dart:10:12: [chat-layout] bare `LayoutBuilder` in chat list/panel path (use `RebuildSafeLayoutBuilder`, or mark `// safety-lint-ignore[chat-layout]: <reason>` if this subtree never holds `MessageList`)',
        'lib/features/chat/presentation/widgets/channel/example_panel.dart:12:9: [chat-layout] synchronous `setState` inside `LayoutBuilder` (defer to `addPostFrameCallback` with a `mounted` check)',
      ]);
    },
  );

  test('build-network flags direct Dio/repository calls in build()', () {
    expect(
      _lint('''
class ExampleTile extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.read(fluxerDioProvider).get('/users/@me');
    return FutureBuilder(
      future: ref.read(memberRepositoryProvider).fetchMember('g1', 'u1'),
      builder: (_, _) => GestureDetector(
        onTap: () => ref.read(fluxerDioProvider).post('/ack'),
      ),
    );
  }
}
'''),
      <String>[
        'lib/example.dart:4:5: [build-network] direct network call `ref.read(fluxerDioProvider).get()` inside `build()` (triggers a request per rebuild; see AGENTS.md "Network calls")',
        'lib/example.dart:6:15: [build-network] direct network call `ref.read(memberRepositoryProvider).fetchMember()` inside `build()` (triggers a request per rebuild; see AGENTS.md "Network calls")',
      ],
    );
  });

  test('keepalive-reset flags mutable fields not reset in keepAlive build()', () {
    expect(
      _lint(r'''
@Riverpod(keepAlive: true)
class MyKeptNotifier extends _$MyKeptNotifier {
  String? _currentGuildId;
  String? _staleTracker;
  final Map<String, int> _cache = <String, int>{};

  @override
  int build() {
    _currentGuildId = null;
    _cache.clear();
    return 0;
  }
}
'''),
      <String>[
        'lib/example.dart:4:11: [keepalive-reset] mutable field `_staleTracker` on `@Riverpod(keepAlive: true)` notifier `MyKeptNotifier` is not reset in `build()`',
      ],
    );
  });

  test(
    'requires rule-scoped safety-lint-ignore and reports unscoped/unused ignores',
    () {
      expect(
        _lint('''
class _ExampleState extends ConsumerState<ExampleWidget> {
  @override
  void dispose() {
    // safety-lint-ignore[dispose-ref]: verified safe in test
    ref.read(coordProvider);
    // safety-lint-ignore: missing rule scope
    Navigator.of(context);
    // safety-lint-ignore[dispose-ref]: dead ignore on clean line
    final int safeValue = 1;
    super.dispose();
  }
}
'''),
        <String>[
          'lib/example.dart:6:1: [unscoped-ignore] `safety-lint-ignore` must specify a rule scope `[dispose-ref]`',
          'lib/example.dart:7:18: [dispose-ref] `context` read inside `State.dispose()`',
          'lib/example.dart:8:1: [unused-ignore] unused `safety-lint-ignore` for rule(s) [dispose-ref] (no matching violation suppressed)',
        ],
      );
    },
  );

  test(
    'exempts pure ++ and += 1 monotonic counters while flagging decrements and steps > 1',
    () {
      expect(
        _lint(r'''
@Riverpod(keepAlive: true)
class MyCounterNotifier extends _$MyCounterNotifier {
  int _prefixGen = 0;
  int _postfixToken = 0;
  int _thisPrefixed = 0;
  int _plusOneEpoch = 0;
  int _decremented = 10;
  int _steppedByFive = 0;

  @override
  int build() {
    ++_prefixGen;
    _postfixToken++;
    this._thisPrefixed++;
    _plusOneEpoch += 1;
    --_decremented;
    _steppedByFive += 5;
    return 0;
  }

  Future<void> check() async {
    final int gen = _prefixGen;
    await Future<void>.delayed(Duration.zero);
    if (gen != _prefixGen) {
      return;
    }
  }
}
'''),
        <String>[
          'lib/example.dart:7:7: [keepalive-reset] mutable field `_decremented` on `@Riverpod(keepAlive: true)` notifier `MyCounterNotifier` is not reset in `build()`',
          'lib/example.dart:8:7: [keepalive-reset] mutable field `_steppedByFive` on `@Riverpod(keepAlive: true)` notifier `MyCounterNotifier` is not reset in `build()`',
        ],
      );
    },
  );

  test(
    'suppresses reviewed chat-layout, keepalive-reset, and string-lint entries across line shifts',
    () {
      final ReviewedLintCatalog
      catalog = ReviewedLintCatalog.fromEntries(<ReviewedLintEntry>[
        const ReviewedLintEntry(
          linter: 'safety',
          rule: 'chat-layout',
          file: 'lib/features/chat/presentation/widgets/messages/skeleton.dart',
          enclosing: 'LeafSkeleton.build',
          reason: 'pure leaf sizing builder',
        ),
        const ReviewedLintEntry(
          linter: 'safety',
          rule: 'keepalive-reset',
          file: 'lib/features/example_provider.dart',
          symbol: 'ReviewedNotifier.*',
          reason: 'onDispose tear-off cleans timers and monotonic counter',
        ),
        const ReviewedLintEntry(
          linter: 'string',
          file: 'lib/features/example_widget.dart',
          enclosing: 'ExampleWidget.build',
          target: 'Text()',
          reason: 'reviewed literal',
        ),
      ]);

      const String chatSource = '''
class LeafSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (_, _) => const SizedBox());
}
''';
      expect(
        lintSafetySource(
          'lib/features/chat/presentation/widgets/messages/skeleton.dart',
          '\n\n$chatSource',
          null,
          reviewed: catalog,
        ),
        isEmpty,
      );

      const String providerSource =
          r'''
@Riverpod(keepAlive: true)
class ReviewedNotifier extends _$ReviewedNotifier {
  int _nextId = 0;
  @override
  int build() => 0;
}

@Riverpod(keepAlive: true)
class UnreviewedNotifier extends _$UnreviewedNotifier {
  String? _leaked;
  @override
  int build() => 0;
}
''' +
          _mayRebuild;
      expect(
        lintSafetySource(
          'lib/features/example_provider.dart',
          providerSource,
          null,
          reviewed: catalog,
        ),
        <String>[
          'lib/features/example_provider.dart:10:11: [keepalive-reset] mutable field `_leaked` on `@Riverpod(keepAlive: true)` notifier `UnreviewedNotifier` is not reset in `build()`',
        ],
      );

      expect(
        string_lint.lintSource(
          'lib/features/example_widget.dart',
          '''
class ExampleWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const Text('Upstream brand');
}
''',
          null,
          reviewed: catalog,
        ),
        isEmpty,
      );

      expect(catalog.unmatchedEntries('safety'), isEmpty);
      expect(catalog.unmatchedEntries('string'), isEmpty);
      expect(
        () => ReviewedLintCatalog.fromJsonString(
          '{"version":1,"entries":[{"linter":"safety","file":"lib/a.dart","enclosing":"Foo.build","reason":"missing rule"}]}',
        ),
        throwsFormatException,
      );
    },
  );

  test(
    'exempts sound keepAlive patterns (onDispose, fenced generation counters, try/finally mutexes, Future queues, whenComplete workers) (tyne-chat/tyne#950)',
    () {
      expect(
        _lint(r'''
@Riverpod(keepAlive: true)
class SafeMutexAndQueueNotifier extends _$SafeMutexAndQueueNotifier {
  int _generation = 0;
  Timer? _timer;
  bool _busy = false;
  Future<void>? _inFlight;
  Future<void> _queue = Future<void>.value();
  Future<void>? _reconcileInFlight;
  bool _workerActive = false;
  Future<void> _workerIdle = Future<void>.value();

  @override
  int build() {
    ref.onDispose(_cancelTimer);
    return 0;
  }

  void _cancelTimer() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> guardedLoad() async {
    final int gen = ++_generation;
    await Future<void>.delayed(Duration.zero);
    if (gen != _generation) {
      return;
    }
  }

  Future<void> runBusy() async {
    _busy = true;
    try {
      await Future<void>.delayed(Duration.zero);
    } finally {
      _busy = false;
    }
  }

  Future<void> runInFlight(Completer<void> completer) async {
    _inFlight = completer.future;
    try {
      await Future<void>.delayed(Duration.zero);
    } finally {
      try {
        await Future<void>.delayed(Duration.zero);
      } finally {
        _inFlight = null;
      }
    }
  }

  Future<void> enqueue(Future<void> Function() task) {
    final Future<void> previous = _queue;
    final Future<void> next = previous.then((_) => task());
    _queue = next;
    return next;
  }

  Future<void> reconcile() {
    final Future<void> run = Future<void>.value();
    _reconcileInFlight = run;
    return run.whenComplete(() {
      if (identical(_reconcileInFlight, run)) {
        _reconcileInFlight = null;
      }
    });
  }

  void pumpWorker() {
    _workerActive = true;
    _workerIdle = Future<void>.value().whenComplete(() {
      _workerActive = false;
    });
  }
}
'''),
        isEmpty,
      );
    },
  );

  test(
    'still flags conditional onDispose, un-reset mutexes, assigned ints, and unchained Future fields (tyne-chat/tyne#950)',
    () {
      final List<String> problems = _lint(r'''
@Riverpod(keepAlive: true)
class LeakyNotifier extends _$LeakyNotifier {
  Timer? _conditionalTimer;
  int _unusedCounter = 0;
  int _assignedCounter = 0;
  bool _unresetBusy = false;
  Future<void> _unchainedFuture = Future<void>.value();
  bool _notWorkerBool = false;
  Future<void> _unrelatedFuture = Future<void>.value();

  @override
  int build() {
    if (_assignedCounter > 0) {
      return 1;
    }
    ref.onDispose(() {
      _conditionalTimer?.cancel();
      _conditionalTimer = null;
    });
    return 0;
  }

  void mutate() {
    _assignedCounter = 5;
    _assignedCounter++;
    _unresetBusy = true;
    _unchainedFuture = Future<void>.delayed(Duration.zero);
    _unrelatedFuture = Future<void>.value().whenComplete(() {
      _notWorkerBool = false;
    });
  }
}
''');
      expect(problems, <String>[
        'lib/example.dart:3:10: [keepalive-reset] mutable field `_conditionalTimer` on `@Riverpod(keepAlive: true)` notifier `LeakyNotifier` is not reset in `build()`',
        'lib/example.dart:4:7: [keepalive-reset] mutable field `_unusedCounter` on `@Riverpod(keepAlive: true)` notifier `LeakyNotifier` is not reset in `build()`',
        'lib/example.dart:5:7: [keepalive-reset] mutable field `_assignedCounter` on `@Riverpod(keepAlive: true)` notifier `LeakyNotifier` is not reset in `build()`',
        'lib/example.dart:6:8: [keepalive-reset] mutable field `_unresetBusy` on `@Riverpod(keepAlive: true)` notifier `LeakyNotifier` is not reset in `build()`',
        'lib/example.dart:7:16: [keepalive-reset] mutable field `_unchainedFuture` on `@Riverpod(keepAlive: true)` notifier `LeakyNotifier` is not reset in `build()`',
        'lib/example.dart:8:8: [keepalive-reset] mutable field `_notWorkerBool` on `@Riverpod(keepAlive: true)` notifier `LeakyNotifier` is not reset in `build()`',
        'lib/example.dart:9:16: [keepalive-reset] mutable field `_unrelatedFuture` on `@Riverpod(keepAlive: true)` notifier `LeakyNotifier` is not reset in `build()`',
      ]);
    },
  );

  test(
    'checks unmounted_listener.dart.fixture and keepalive_reset.dart.fixture corpus',
    () {
      final String listenerSource = File(
        'tool/fork_lint/fixtures/unmounted_listener.dart.fixture',
      ).readAsStringSync();
      expect(_lint(listenerSource, rules: const <String>{'unmounted-listener'}), <
        String
      >[
        'lib/example.dart:8:7: [unmounted-listener] `setState` in `then` callback without `mounted` check',
        'lib/example.dart:9:7: [unmounted-listener] `ref` read in `then` callback without `mounted` check',
        'lib/example.dart:12:7: [unmounted-listener] `ref` read in `catchError` callback without `mounted` check',
        'lib/example.dart:15:7: [unmounted-listener] `setState` in `whenComplete` callback without `mounted` check',
        'lib/example.dart:18:7: [unmounted-listener] `ref` read in `listenManual` callback without `mounted` check',
        'lib/example.dart:21:7: [unmounted-listener] `setState` in `listen` callback without `mounted` check',
        'lib/example.dart:24:7: [unmounted-listener] `setState` in `Timer` callback without `mounted` check',
        'lib/example.dart:33:7: [unmounted-listener] `setState` in `listen` callback without `mounted` check',
        'lib/example.dart:38:7: [unmounted-listener] `setState` in `listen` callback without `mounted` check',
        'lib/example.dart:53:9: [unmounted-listener] `setState` in `listen` callback without `mounted` check',
        'lib/example.dart:58:7: [unmounted-listener] `setState` in `listen` callback without `mounted` check',
        'lib/example.dart:64:7: [unmounted-listener] `setState` in `listen` callback without `mounted` check',
        'lib/example.dart:71:7: [unmounted-listener] `setState` in `listen` callback without `mounted` check',
      ]);

      final String keepAliveSource = File(
        'tool/fork_lint/fixtures/keepalive_reset.dart.fixture',
      ).readAsStringSync();
      expect(_lint(keepAliveSource, rules: const <String>{'keepalive-reset'}), <
        String
      >[
        'lib/example.dart:5:8: [keepalive-reset] mutable field `_unreset` on `@Riverpod(keepAlive: true)` notifier `FixtureLeakyKeepAlive` is not reset in `build()`',
        'lib/example.dart:6:8: [keepalive-reset] mutable field `_behindEarlyReturn` on `@Riverpod(keepAlive: true)` notifier `FixtureLeakyKeepAlive` is not reset in `build()`',
        'lib/example.dart:7:7: [keepalive-reset] mutable field `_decremented` on `@Riverpod(keepAlive: true)` notifier `FixtureLeakyKeepAlive` is not reset in `build()`',
        'lib/example.dart:8:7: [keepalive-reset] mutable field `_steppedByFive` on `@Riverpod(keepAlive: true)` notifier `FixtureLeakyKeepAlive` is not reset in `build()`',
        'lib/example.dart:56:7: [keepalive-reset] mutable field `_retryAttempt` on `@Riverpod(keepAlive: true)` notifier `FixtureThresholdAndLoopLeaky` is not reset in `build()`',
        'lib/example.dart:57:8: [keepalive-reset] mutable field `_behindLoopReturn` on `@Riverpod(keepAlive: true)` notifier `FixtureThresholdAndLoopLeaky` is not reset in `build()`',
        'lib/example.dart:58:8: [keepalive-reset] mutable field `_behindSwitchReturn` on `@Riverpod(keepAlive: true)` notifier `FixtureThresholdAndLoopLeaky` is not reset in `build()`',
      ]);
    },
  );

  test(
    'emits invalid-ignore on empty reason and honors multi-line block comments',
    () {
      expect(
        _lint(
          r'''
@Riverpod(keepAlive: true)
class DirectiveNotifier extends _$DirectiveNotifier {
  // safety-lint-ignore[keepalive-reset]:
  bool _emptyReason = false;
  /*
   * safety-lint-ignore[keepalive-reset]: multi-line block comment reason
   */
  bool _multiLine = false;

  @override
  int build() => 0;

  void mutate() {
    _emptyReason = true;
    _multiLine = true;
  }
}
''' +
              _mayRebuild,
          rules: const <String>{'keepalive-reset'},
        ),
        <String>[
          'lib/example.dart:3:1: [invalid-ignore] `safety-lint-ignore` directive must include a non-empty reason after `:`',
          'lib/example.dart:4:8: [keepalive-reset] mutable field `_emptyReason` on `@Riverpod(keepAlive: true)` notifier `DirectiveNotifier` is not reset in `build()`',
        ],
      );
    },
  );

  test(
    'flags non-fence int counters in keepalive-reset (return/argument/constructor/post-block) (F-107)',
    () {
      expect(
        _lint(
          r'''
@Riverpod(keepAlive: true)
class CounterLeakNotifier extends _$CounterLeakNotifier {
  CounterLeakNotifier(int unused) {
    _ctorRead++;
    externalSink(_ctorRead);
  }

  int _nextId = 0;
  int _nextPage = 0;
  int _ctorRead = 0;
  int _postBlockRead = 0;
  int _leakyViaHelper = 0;
  int _safeFence = 0;
  int _safeHelperFence = 0;

  @override
  int build() => 0;

  int nextId() => _nextId++;

  void fetchPage() {
    externalSink(_nextPage++);
  }

  void blockShadow() {
    {
      int _postBlockRead = 0;
      _postBlockRead++;
      externalSink(_postBlockRead);
    }
    _postBlockRead++;
    externalSink(_postBlockRead);
  }

  void passToLeakyHelper() {
    _leakyHelper(++_leakyViaHelper);
  }

  void _leakyHelper(int value) {
    externalSink(value);
  }

  Future<void> fenced() async {
    final int gen = ++_safeFence;
    await Future<void>.delayed(Duration.zero);
    if (identical(gen, _safeFence)) {
      return;
    }
  }

  Future<void> fencedViaHelper() async {
    final int gen = ++_safeHelperFence;
    await _checkHelper(gen: gen);
  }

  Future<void> _checkHelper({required int gen}) async {
    await Future<void>.delayed(Duration.zero);
    if (gen != _safeHelperFence) {
      return;
    }
  }
}
''' +
              _mayRebuild,
          rules: const <String>{'keepalive-reset'},
        ),
        <String>[
          'lib/example.dart:8:7: [keepalive-reset] mutable field `_nextId` on `@Riverpod(keepAlive: true)` notifier `CounterLeakNotifier` is not reset in `build()`',
          'lib/example.dart:9:7: [keepalive-reset] mutable field `_nextPage` on `@Riverpod(keepAlive: true)` notifier `CounterLeakNotifier` is not reset in `build()`',
          'lib/example.dart:10:7: [keepalive-reset] mutable field `_ctorRead` on `@Riverpod(keepAlive: true)` notifier `CounterLeakNotifier` is not reset in `build()`',
          'lib/example.dart:11:7: [keepalive-reset] mutable field `_postBlockRead` on `@Riverpod(keepAlive: true)` notifier `CounterLeakNotifier` is not reset in `build()`',
          'lib/example.dart:12:7: [keepalive-reset] mutable field `_leakyViaHelper` on `@Riverpod(keepAlive: true)` notifier `CounterLeakNotifier` is not reset in `build()`',
        ],
      );
    },
  );

  test(
    'does not treat typed or guarded wildcards as exhaustive and tracks do-while continues (F-032, F-103)',
    () {
      expect(
        _lint(
          r'''
@Riverpod(keepAlive: true)
class SwitchAndDoNotifier extends _$SwitchAndDoNotifier {
  Object? _typedWildcard;
  Object? _guardedWildcard;
  Object? _doContinue;
  Object? _doContinueOk;

  @override
  int build([Object? input, bool skip = false]) {
    otherBuild(skip);
    switch (input) {
      case String _:
        _typedWildcard = null;
        return 1;
    }
    switch (input) {
      case _ when skip:
        _guardedWildcard = null;
        return 2;
    }
    return 0;
  }

  int otherBuild(bool skip) {
    do {
      if (skip) {
        continue;
      }
      _doContinue = null;
    } while (false);
    do {
      if (skip) {
        _doContinueOk = null;
        continue;
      }
      _doContinueOk = null;
    } while (false);
    return 0;
  }

  void mutate() {
    _typedWildcard = 'a';
    _guardedWildcard = 'b';
    _doContinue = 'c';
    _doContinueOk = 'e';
  }
}

@Riverpod(keepAlive: true)
class SwitchJoinedDefaultOkNotifier extends _$SwitchJoinedDefaultOkNotifier {
  Object? _joinedDefaultOk;

  @override
  int build([Object? input, bool skip = false]) {
    switch (input) {
      case 1 when skip:
      case _:
        _joinedDefaultOk = null;
        return 3;
    }
  }

  void mutate() {
    _joinedDefaultOk = 'd';
  }
}
''',
          rules: const <String>{'keepalive-reset'},
        ),
        <String>[
          'lib/example.dart:3:11: [keepalive-reset] mutable field `_typedWildcard` on `@Riverpod(keepAlive: true)` notifier `SwitchAndDoNotifier` is not reset in `build()`',
          'lib/example.dart:4:11: [keepalive-reset] mutable field `_guardedWildcard` on `@Riverpod(keepAlive: true)` notifier `SwitchAndDoNotifier` is not reset in `build()`',
          'lib/example.dart:5:11: [keepalive-reset] mutable field `_doContinue` on `@Riverpod(keepAlive: true)` notifier `SwitchAndDoNotifier` is not reset in `build()`',
        ],
      );
    },
  );

  test(
    'flags unmounted-listener through typed/guarded wildcards and Stream HOFs (F-103, F-104)',
    () {
      expect(
        _lint(
          '''
class _ListenerState extends State<StatefulWidget> {
  void delayedSwitch(Object v) {
    Future<void>.delayed(Duration.zero, () {
      switch (v) {
        case String _:
          return;
      }
      setState(() {});
    });
    Future<void>.delayed(Duration.zero, () {
      switch (v) {
        case _ when mounted:
          return;
      }
      setState(() {});
    });
    Future<void>.delayed(Duration.zero, () {
      switch (v) {
        case 1 when mounted:
        case 2:
          setState(() {});
      }
    });
    Future<void>.delayed(Duration.zero, () {
      switch (v) {
        case 1:
        case 2 when mounted:
          setState(() {});
      }
    });
  }

  void subscribe(Stream<int> stream) {
    Future<void>.delayed(Duration.zero, () {
      if (!mounted) return;
      [1, 2].forEach((_) {
        setState(() {});
      });
      stream.forEach((_) {
        setState(() {});
      });
      unawaited(
        stream.map((int e) {
          setState(() {});
          return e;
        }).drain(),
      );
    });
  }
}
''',
          rules: const <String>{'unmounted-listener'},
        ),
        <String>[
          'lib/example.dart:8:7: [unmounted-listener] `setState` in `Future.delayed` callback without `mounted` check',
          'lib/example.dart:15:7: [unmounted-listener] `setState` in `Future.delayed` callback without `mounted` check',
          'lib/example.dart:21:11: [unmounted-listener] `setState` in `Future.delayed` callback without `mounted` check',
          'lib/example.dart:28:11: [unmounted-listener] `setState` in `Future.delayed` callback without `mounted` check',
          'lib/example.dart:40:9: [unmounted-listener] `setState` in `forEach` callback without `mounted` check',
          'lib/example.dart:44:11: [unmounted-listener] `setState` in `map` callback without `mounted` check',
        ],
      );

      expect(
        _lint(
          '''
class _InferredStreamState extends State<StatefulWidget> {
  void inferredStreams(StreamController<int> controller) {
    final events = controller.stream;
    events.forEach((_) {
      setState(() {});
    });
    final s = Stream.value(1);
    s.forEach((_) {
      setState(() {});
    });
    Stream<int>.periodic(Duration.zero).listen((_) {
      setState(() {});
    });
    final a = b;
    final b = a;
    a.forEach((_) {
      setState(() {});
    });
    [1, 2].forEach((_) {
      setState(() {});
    });
  }
}
''',
          rules: const <String>{'unmounted-listener'},
        ),
        <String>[
          'lib/example.dart:5:7: [unmounted-listener] `setState` in `forEach` callback without `mounted` check',
          'lib/example.dart:9:7: [unmounted-listener] `setState` in `forEach` callback without `mounted` check',
          'lib/example.dart:12:7: [unmounted-listener] `setState` in `listen` callback without `mounted` check',
        ],
      );
    },
  );

  test(
    'tracks try/finally exit paths and rejects non-alias comparisons and branch-reassigned counter aliases in keepalive-reset (F-117, F-120, F-129)',
    () {
      expect(
        _lint(
          r'''
const int kMaxRetries = 3;

@Riverpod(keepAlive: true)
class HardenedKeepAliveNotifier extends _$HardenedKeepAliveNotifier {
  int _finallyCondReturn = 0;
  int _retries = 0;
  int _other = 0;
  int _vsOtherField = 0;
  int _branchAlias = 0;
  int _blockAlias = 0;
  int _loopAlias = 0;
  int _overwrittenFence = 0;
  int _declaredAboveOk = 0;

  Future<void> _checkAbove({required int gen}) async {
    await Future<void>.delayed(Duration.zero);
    if (gen != _declaredAboveOk) {
      return;
    }
  }

  Future<void> _refreshMutual(int generation) async {
    await Future<void>.delayed(Duration.zero);
    if (generation != _declaredAboveOk) {
      return;
    }
    _scheduleMutual(generation);
  }

  void _scheduleMutual(int generation) {
    Future<void>.delayed(Duration.zero, () => _refreshMutual(generation));
  }

  @override
  int build([bool skip = false]) {
    _other = 0;
    try {
      // throw happens before reset
    } finally {
      if (skip) return 1;
      _finallyCondReturn = 0;
    }
    return 0;
  }

  Future<void> useAll(bool cond) async {
    _finallyCondReturn = 1;
    _other++;
    if (_retries++ == kMaxRetries) {
      return;
    }
    if (_vsOtherField++ == _other) {
      return;
    }
    int b = 0;
    if (cond) {
      b = _branchAlias;
    }
    externalSink(b);

    int blk = 0;
    {
      blk = _blockAlias;
    }
    externalSink(blk);

    int lp = 0;
    while (cond) {
      externalSink(lp);
      lp = _loopAlias;
    }

    int ov = ++_overwrittenFence;
    if (cond) {
      ov = 0;
    }
    if (ov != _overwrittenFence) {
      return;
    }

    final int g = ++_declaredAboveOk;
    await _checkAbove(gen: g);
    await _refreshMutual(g);
  }
}

@Riverpod(keepAlive: true)
class FinallyReturnOkNotifier extends _$FinallyReturnOkNotifier {
  int _finallyReturnOk = 0;

  @override
  int build() {
    try {
      throw Exception();
    } finally {
      _finallyReturnOk = 0;
      return 2;
    }
  }

  void mutate() {
    _finallyReturnOk = 1;
  }
}
''',
          rules: const <String>{'keepalive-reset'},
        ),
        <String>[
          'lib/example.dart:5:7: [keepalive-reset] mutable field `_finallyCondReturn` on `@Riverpod(keepAlive: true)` notifier `HardenedKeepAliveNotifier` is not reset in `build()`',
          'lib/example.dart:6:7: [keepalive-reset] mutable field `_retries` on `@Riverpod(keepAlive: true)` notifier `HardenedKeepAliveNotifier` is not reset in `build()`',
          'lib/example.dart:8:7: [keepalive-reset] mutable field `_vsOtherField` on `@Riverpod(keepAlive: true)` notifier `HardenedKeepAliveNotifier` is not reset in `build()`',
          'lib/example.dart:9:7: [keepalive-reset] mutable field `_branchAlias` on `@Riverpod(keepAlive: true)` notifier `HardenedKeepAliveNotifier` is not reset in `build()`',
          'lib/example.dart:10:7: [keepalive-reset] mutable field `_blockAlias` on `@Riverpod(keepAlive: true)` notifier `HardenedKeepAliveNotifier` is not reset in `build()`',
          'lib/example.dart:11:7: [keepalive-reset] mutable field `_loopAlias` on `@Riverpod(keepAlive: true)` notifier `HardenedKeepAliveNotifier` is not reset in `build()`',
          'lib/example.dart:12:7: [keepalive-reset] mutable field `_overwrittenFence` on `@Riverpod(keepAlive: true)` notifier `HardenedKeepAliveNotifier` is not reset in `build()`',
        ],
      );
    },
  );

  test(
    'unmounted-listener infers Stream receivers from .asStream() and same-class Stream helpers (F-118, F-132)',
    () {
      expect(
        _lint(
          '''
class _StreamState extends State<Demo> {
  Stream<int> _makeStream() => Stream<int>.empty();
  Stream<int> get _streamGetter => Stream<int>.empty();

  void start() {
    final s1 = Future<int>.value(1).asStream();
    s1.listen((_) {
      setState(() {});
    });
    final s2 = _makeStream();
    s2.listen((_) {
      setState(() {});
    });
    final s3 = _streamGetter;
    s3.listen((_) {
      setState(() {});
    });
  }
}
''',
          rules: const <String>{'unmounted-listener'},
        ),
        <String>[
          'lib/example.dart:8:7: [unmounted-listener] `setState` in `listen` callback without `mounted` check',
          'lib/example.dart:12:7: [unmounted-listener] `setState` in `listen` callback without `mounted` check',
          'lib/example.dart:16:7: [unmounted-listener] `setState` in `listen` callback without `mounted` check',
        ],
      );
    },
  );

  test(
    'keepalive-reset flags fence reads inside switch and if-case when guards and isolates stacked switch pattern scopes (F-140, F-154)',
    () {
      expect(
        _lint(
          r'''
@Riverpod(keepAlive: true)
class SwitchGuardNotifier extends _$SwitchGuardNotifier {
  int _stmtEpoch = 0;
  int _exprEpoch = 0;
  int _ifCaseEpoch = 0;
  int _stackedEpoch = 0;

  @override
  int build() => 0;

  void checkStmt(int x) {
    _stmtEpoch++;
    switch (x) {
      case final int v when _stmtEpoch > v:
        break;
      default:
        break;
    }
  }

  int checkExpr(int x) {
    _exprEpoch++;
    return switch (x) {
      final int v when _exprEpoch == v => 1,
      _ => 0,
    };
  }

  void checkIfCase(Object? x) {
    _ifCaseEpoch++;
    if (x case final int v when _ifCaseEpoch < v) {}
  }

  void checkStacked((int, int) pair) {
    _stackedEpoch++;
    switch (pair) {
      case (final int _stackedEpoch, 0) when _stackedEpoch > 0:
      case (_, 1) when _stackedEpoch > 5:
        break;
      default:
        break;
    }
  }
}
''' +
              _mayRebuild,
          rules: const <String>{'keepalive-reset'},
        ),
        <String>[
          'lib/example.dart:3:7: [keepalive-reset] mutable field `_stmtEpoch` on `@Riverpod(keepAlive: true)` notifier `SwitchGuardNotifier` is not reset in `build()`',
          'lib/example.dart:4:7: [keepalive-reset] mutable field `_exprEpoch` on `@Riverpod(keepAlive: true)` notifier `SwitchGuardNotifier` is not reset in `build()`',
          'lib/example.dart:5:7: [keepalive-reset] mutable field `_ifCaseEpoch` on `@Riverpod(keepAlive: true)` notifier `SwitchGuardNotifier` is not reset in `build()`',
          'lib/example.dart:6:7: [keepalive-reset] mutable field `_stackedEpoch` on `@Riverpod(keepAlive: true)` notifier `SwitchGuardNotifier` is not reset in `build()`',
        ],
      );
    },
  );

  test(
    'keepalive-reset credits typed-param try resets before finally return while rejecting throwing setters and overloaded operators (F-141, F-163, F-170)',
    () {
      expect(
        _lint(
          r'''
@Riverpod(keepAlive: true)
class FinallyResetNotifier extends _$FinallyResetNotifier {
  int _safeBeforeCall = 0;
  int _safeFromParam = 0;
  int _unsafeAfterCall = 0;

  @override
  int build(int initial) {
    try {
      _safeBeforeCall = 0;
      _safeFromParam = initial;
      _mayThrow();
      _unsafeAfterCall = 0;
    } finally {
      return 1;
    }
  }

  void _mayThrow() {}
}

@Riverpod(keepAlive: true)
class SetterResetNotifier extends _$SetterResetNotifier {
  int _afterSetter = 0;

  set _throwingSetter(int value) {
    throw StateError('boom');
  }

  @override
  int build() {
    try {
      _throwingSetter = 1;
      _afterSetter = 0;
    } finally {
      return 1;
    }
  }
}

@Riverpod(keepAlive: true)
class OverloadedOpResetNotifier extends _$OverloadedOpResetNotifier {
  int _fromOverloadedPlus = 0;

  int operator +(int other) => throw StateError('boom');

  @override
  int build() {
    try {
      final self = this;
      _fromOverloadedPlus = self + 1;
    } finally {
      return 1;
    }
  }
}
''',
          rules: const <String>{'keepalive-reset'},
        ),
        <String>[
          'lib/example.dart:5:7: [keepalive-reset] mutable field `_unsafeAfterCall` on `@Riverpod(keepAlive: true)` notifier `FinallyResetNotifier` is not reset in `build()`',
          'lib/example.dart:24:7: [keepalive-reset] mutable field `_afterSetter` on `@Riverpod(keepAlive: true)` notifier `SetterResetNotifier` is not reset in `build()`',
          'lib/example.dart:43:7: [keepalive-reset] mutable field `_fromOverloadedPlus` on `@Riverpod(keepAlive: true)` notifier `OverloadedOpResetNotifier` is not reset in `build()`',
        ],
      );
    },
  );

  test(
    'unmounted-listener propagates pending loop break across awaiting finally block (F-155)',
    () {
      expect(
        _lint(
          '''
class _LoopFinallyState extends State<Demo> {
  void run(bool cond) {
    Future<void>.delayed(Duration.zero, () async {
      if (!mounted) return;
      for (int i = 0; i < 2; i++) {
        try {
          if (cond) break;
        } finally {
          await Future<void>.value();
        }
      }
      setState(() {});
    });
  }

  void returningFinally(bool cond) {
    Future<void>.delayed(Duration.zero, () async {
      if (!mounted) return;
      for (int i = 0; i < 2; i++) {
        try {
          if (cond) break;
        } finally {
          await Future<void>.value();
          return;
        }
      }
      setState(() {});
    });
  }
}
''',
          rules: const <String>{'unmounted-listener'},
        ),
        <String>[
          'lib/example.dart:12:7: [unmounted-listener] `setState` in `Future.delayed` callback without `mounted` check',
        ],
      );
    },
  );

  test(
    'hardens keepalive-reset and fence analysis against branch scalar aliasing (F-170/F-188), shared switch default (F-176), dynamic downcasts (F-177), unread late locals (F-178), and shadowed onDispose locals (F-179)',
    () {
      expect(
        _lint(
          r'''
@Riverpod(keepAlive: true)
class BranchScalarEqNotifier extends _$BranchScalarEqNotifier {
  int _branchScalarEq = 0;

  @override
  int build(bool c) {
    Object objScalar = 1;
    if (c) objScalar = this;
    try {
      _branchScalarEq = (objScalar == 2) ? 0 : 1;
    } finally {
      return 0;
    }
  }
}

@Riverpod(keepAlive: true)
class BranchDynamicPlusNotifier extends _$BranchDynamicPlusNotifier {
  int _branchDynamicPlus = 0;

  @override
  int build(bool c) {
    dynamic dynLocal = 0;
    if (c) {
      dynLocal = this;
    }
    try {
      _branchDynamicPlus = dynLocal + 1;
    } finally {
      return 0;
    }
  }
}

@Riverpod(keepAlive: true)
class SwitchFenceNotifier extends _$SwitchFenceNotifier {
  int _epoch = 0;

  int _consume(int x) => x + 1;

  @override
  int build(int n) {
    int v = ++_epoch;
    switch (n) {
      case 0 when (v = 0) == 0:
      default:
        return _consume(v);
    }
  }
}

@Riverpod(keepAlive: true)
class LateAndDisposeNotifier extends _$LateAndDisposeNotifier {
  int _unreadLate = 0;
  int _shadowedOnDispose = 0;
  int _explicitThisOnDispose = 0;
  int _dynamicCast = 0;
  int _okParam = 0;
  int? _nullableInt = 1;
  int _arrowShadowed = 0;
  int _patternShadowed = 0;

  @override
  int build(int ok, int? okNullable, [dynamic bad = 's']) {
    int _shadowedOnDispose = 1;
    ref.onDispose(() {
      _shadowedOnDispose = 0;
      this._explicitThisOnDispose = 0;
    });
    int _arrowShadowed = 1;
    ref.onDispose(() => _arrowShadowed = 0);
    final (_patternShadowed, _) = (1, 2);
    ref.onDispose(() => _patternShadowed = 0);
    late final unused = (_unreadLate = 0);
    try {
      _okParam = ok;
      _nullableInt = okNullable;
      _dynamicCast = bad;
    } finally {
      return 0;
    }
  }
}

@Riverpod(keepAlive: true)
class Round7TryEdgeNotifier extends _$Round7TryEdgeNotifier {
  int _forInMut = 0;
  var _inferredList = const <int>[];
  int? _nullableInt = 1;
  int _labeledField = 0;
  double _mixedBranch = 0;
  int _afterMixed = 0;

  @override
  int build(bool flag, int? okNullable, [dynamic bad = 's']) {
    Object operand = 1;
    for (operand in <Object>[this]) {}
    dynamic badList = const <String>[];
    int tmp = 0;
    dynamic mixed = flag ? 1 : 2.5;
    try {
      _nullableInt = okNullable;
      _forInMut = (operand == 1) ? 0 : 1;
    } finally {
      try {
        _inferredList = badList;
      } finally {
        lbl:
        try {
          tmp = bad;
          _labeledField = 0;
        } finally {
          try {
            _mixedBranch = mixed;
            _afterMixed = 0;
          } finally {
            return 0;
          }
        }
      }
    }
  }
}
''',
          rules: const <String>{'keepalive-reset'},
        ),
        <String>[
          'lib/example.dart:3:7: [keepalive-reset] mutable field `_branchScalarEq` on `@Riverpod(keepAlive: true)` notifier `BranchScalarEqNotifier` is not reset in `build()`',
          'lib/example.dart:19:7: [keepalive-reset] mutable field `_branchDynamicPlus` on `@Riverpod(keepAlive: true)` notifier `BranchDynamicPlusNotifier` is not reset in `build()`',
          'lib/example.dart:37:7: [keepalive-reset] mutable field `_epoch` on `@Riverpod(keepAlive: true)` notifier `SwitchFenceNotifier` is not reset in `build()`',
          'lib/example.dart:54:7: [keepalive-reset] mutable field `_unreadLate` on `@Riverpod(keepAlive: true)` notifier `LateAndDisposeNotifier` is not reset in `build()`',
          'lib/example.dart:55:7: [keepalive-reset] mutable field `_shadowedOnDispose` on `@Riverpod(keepAlive: true)` notifier `LateAndDisposeNotifier` is not reset in `build()`',
          'lib/example.dart:57:7: [keepalive-reset] mutable field `_dynamicCast` on `@Riverpod(keepAlive: true)` notifier `LateAndDisposeNotifier` is not reset in `build()`',
          'lib/example.dart:60:7: [keepalive-reset] mutable field `_arrowShadowed` on `@Riverpod(keepAlive: true)` notifier `LateAndDisposeNotifier` is not reset in `build()`',
          'lib/example.dart:61:7: [keepalive-reset] mutable field `_patternShadowed` on `@Riverpod(keepAlive: true)` notifier `LateAndDisposeNotifier` is not reset in `build()`',
          'lib/example.dart:87:7: [keepalive-reset] mutable field `_forInMut` on `@Riverpod(keepAlive: true)` notifier `Round7TryEdgeNotifier` is not reset in `build()`',
          'lib/example.dart:88:7: [keepalive-reset] mutable field `_inferredList` on `@Riverpod(keepAlive: true)` notifier `Round7TryEdgeNotifier` is not reset in `build()`',
          'lib/example.dart:90:7: [keepalive-reset] mutable field `_labeledField` on `@Riverpod(keepAlive: true)` notifier `Round7TryEdgeNotifier` is not reset in `build()`',
          'lib/example.dart:91:10: [keepalive-reset] mutable field `_mixedBranch` on `@Riverpod(keepAlive: true)` notifier `Round7TryEdgeNotifier` is not reset in `build()`',
          'lib/example.dart:92:7: [keepalive-reset] mutable field `_afterMixed` on `@Riverpod(keepAlive: true)` notifier `Round7TryEdgeNotifier` is not reset in `build()`',
        ],
      );
    },
  );

  test(
    'handles inferred const declarations (F-215), pattern RHS arm bindings (F-216), type-parameter bounds (F-177), and shadowed onDispose tear-offs (F-179)',
    () {
      // The onDispose registrations come first: only an inert prologue may
      // precede a credited reset (tyne-chat/tyne#976 F-008).
      expect(
        _lint(
          r'''
@Riverpod(keepAlive: true)
class GenericParamNotifier<T, B extends Object> extends _$GenericParamNotifier<T, B> {
  Object _badUnboundedObj = 0;
  Object? _okUnboundedNullable = 0;
  Object _okBoundedObj = 0;
  T? _okSameType;

  @override
  int build(T item, B bounded) {
    try {
      _badUnboundedObj = item;
    } finally {
      try {
        _okUnboundedNullable = item;
        _okBoundedObj = bounded;
        _okSameType = item;
      } finally {
        return 0;
      }
    }
  }
}

@Riverpod(keepAlive: true)
class InferredAndPatternNotifier extends _$InferredAndPatternNotifier {
  int _okInferred = 0;
  int _okSwitchArm = 0;
  int _badShadowedTearOff = 0;
  int _okExplicitThisTearOff = 0;
  int _shadowedArm = 0;
  var _badListReassign = const <int>[1];

  void _shadowedTearOff() {
    _badShadowedTearOff = 0;
  }

  void _explicitThisTearOff() {
    _okExplicitThisTearOff = 0;
  }

  @override
  int build(int sel, [dynamic bad = 'x']) {
    final void Function() _shadowedTearOff = () {};
    ref.onDispose(_shadowedTearOff);
    ref.onDispose(this._explicitThisTearOff);
    ref.onDispose(() {
      _okSwitchArm = sel - sel;
    });
    final (okBound, _) = switch (sel) {
      final _okSwitchArm when sel == 0 => (1, 2),
      _ => (3, 4),
    };
    final _shadowedArm = okBound;
    try {
      final xs = const <int>[1];
      _okInferred = 0;
    } finally {
      try {
        _badListReassign = bad;
      } finally {
        return 0;
      }
    }
  }
}
''',
          rules: const <String>{'keepalive-reset'},
        ),
        <String>[
          'lib/example.dart:3:10: [keepalive-reset] mutable field `_badUnboundedObj` on `@Riverpod(keepAlive: true)` notifier `GenericParamNotifier` is not reset in `build()`',
          'lib/example.dart:28:7: [keepalive-reset] mutable field `_badShadowedTearOff` on `@Riverpod(keepAlive: true)` notifier `InferredAndPatternNotifier` is not reset in `build()`',
          'lib/example.dart:30:7: [keepalive-reset] mutable field `_shadowedArm` on `@Riverpod(keepAlive: true)` notifier `InferredAndPatternNotifier` is not reset in `build()`',
          'lib/example.dart:31:7: [keepalive-reset] mutable field `_badListReassign` on `@Riverpod(keepAlive: true)` notifier `InferredAndPatternNotifier` is not reset in `build()`',
        ],
      );
    },
  );

  test(
    'exempts sync build-only writes post-dominated by synchronous ref.onDispose while flagging near-misses (tyne-chat/tyne#973)',
    () {
      expect(
        _lint(
          r'''
part 'example.g.dart';

@Riverpod(keepAlive: true)
class BuildScopedDisposeSafeNotifier extends _$BuildScopedDisposeSafeNotifier {
  StreamSubscription<int>? _sub;
  bool _listening = false;
  StreamSubscription<int>? _tearOffSub;
  StreamSubscription<int>? _capturedFirstSub;
  StreamSubscription<int>? _finallyResetSub;
  bool _guardReady = true;

  void _resetTearOff() {
    _tearOffSub?.cancel();
    _tearOffSub = null;
  }

  @override
  int build() {
    _guardReady = true;
    if (!shouldRun()) {
      return 0;
    }
    unawaited(_sub?.cancel());
    _sub = stream.listen((_) {});
    ref.onDispose(() {
      unawaited(_sub?.cancel());
      _sub = null;
    });
    _listening = true;
    ref
      ..onDispose(() {
        _listening = false;
      })
      ..listen(otherProvider, (_, _) {});
    _tearOffSub = stream.listen((_) {});
    ref.onDispose(_resetTearOff);
    _capturedFirstSub = stream.listen((_) {});
    ref.onDispose(() {
      final old = _capturedFirstSub;
      _capturedFirstSub = null;
      old?.cancel();
    });
    _finallyResetSub = stream.listen((_) {});
    ref.onDispose(() {
      try {
        riskyTeardown();
      } finally {
        _finallyResetSub = null;
      }
    });
    return 1;
  }
}

@Riverpod(keepAlive: true)
class BuildScopedDisposeUnsafeNotifier extends _$BuildScopedDisposeUnsafeNotifier {
  StreamSubscription<int>? _outsideBuild;
  StreamSubscription<int>? _missingNullReset;
  StreamSubscription<int>? _asyncOnDispose;
  StreamSubscription<int>? _earlyReturnBeforeDispose;
  StreamSubscription<int>? _closureWrite;
  StreamSubscription<int>? _loopWrite;
  StreamSubscription<int>? _twoWrites;
  StreamSubscription<int>? _shadowedInClosure;
  StreamSubscription<int>? _interveningCall;
  StreamSubscription<int>? _patternAssigned;
  StreamSubscription<int>? _precedingCascadeSection;
  StreamSubscription<int>? _chainedCascadeReceiver;
  StreamSubscription<int>? _throwingBeforeResetInDispose;
  StreamSubscription<int>? _bangCancelBeforeReset;
  StreamSubscription<int>? publicFieldSub;
  StreamSubscription<int>? _externallyWrittenSub;

  @override
  int build() {
    if (shouldSkip()) {
      return 0;
    }
    _missingNullReset = stream.listen((_) {});
    ref.onDispose(() {
      _missingNullReset?.cancel();
    });
    _asyncOnDispose = stream.listen((_) {});
    ref.onDispose(() async {
      _asyncOnDispose = null;
    });
    _earlyReturnBeforeDispose = stream.listen((_) {});
    if (shouldBail()) {
      return 2;
    }
    ref.onDispose(() {
      _earlyReturnBeforeDispose = null;
    });
    addPostFrameCallback((_) {
      _closureWrite = stream.listen((_) {});
    });
    ref.onDispose(() {
      _closureWrite = null;
    });
    for (final s in streams) {
      _loopWrite = s.listen((_) {});
    }
    ref.onDispose(() {
      _loopWrite = null;
    });
    _twoWrites = stream.listen((_) {});
    _twoWrites = stream.listen((_) {});
    ref.onDispose(() {
      _twoWrites = null;
    });
    _shadowedInClosure = stream.listen((_) {});
    ref.onDispose(() {
      StreamSubscription<int>? _shadowedInClosure;
      _shadowedInClosure = null;
    });
    _interveningCall = stream.listen((_) {});
    mayThrowSync();
    ref.onDispose(() {
      _interveningCall = null;
    });
    _patternAssigned = stream.listen((_) {});
    (_patternAssigned, _) = (stream.listen((_) {}), 1);
    ref.onDispose(() {
      _patternAssigned = null;
    });
    _precedingCascadeSection = stream.listen((_) {});
    ref
      ..listen(otherProvider, (_, _) {})
      ..onDispose(() {
        _precedingCascadeSection = null;
      });
    _chainedCascadeReceiver = stream.listen((_) {});
    ref..read(otherProvider).onDispose(() {
      _chainedCascadeReceiver = null;
    });
    _throwingBeforeResetInDispose = stream.listen((_) {});
    ref.onDispose(() {
      riskyCleanupThatThrows();
      _throwingBeforeResetInDispose = null;
    });
    _bangCancelBeforeReset = stream.listen((_) {});
    ref.onDispose(() {
      _bangCancelBeforeReset!.cancel();
      _bangCancelBeforeReset = null;
    });
    publicFieldSub = stream.listen((_) {});
    ref.onDispose(() {
      publicFieldSub = null;
    });
    _externallyWrittenSub = stream.listen((_) {});
    ref.onDispose(() {
      _externallyWrittenSub = null;
    });
    ref.onDispose(() {
      _outsideBuild = null;
    });
    return 0;
  }

  void startOutside() {
    _outsideBuild = stream.listen((_) {});
  }
}

void writePrivateOutsideClass(BuildScopedDisposeUnsafeNotifier n) {
  n._externallyWrittenSub = stream.listen((_) {});
}

@Riverpod(keepAlive: true)
class AsyncBuildScopedUnsafeNotifier extends _$AsyncBuildScopedUnsafeNotifier {
  StreamSubscription<int>? _asyncBuildField;

  @override
  Future<int> build() async {
    if (shouldSkip()) {
      return 0;
    }
    await setup();
    _asyncBuildField = stream.listen((_) {});
    ref.onDispose(() {
      _asyncBuildField = null;
    });
    return 0;
  }
}

@Riverpod(keepAlive: true)
class ShadowedRefNotifier extends _$ShadowedRefNotifier {
  StreamSubscription<int>? _sub;

  @override
  int build() {
    if (shouldSkip()) {
      return 0;
    }
    final ref = fakeRef();
    _sub = stream.listen((_) {});
    ref.onDispose(() {
      _sub = null;
    });
    return 0;
  }
}

@Riverpod(keepAlive: true)
class ShadowedRefUnconditionalNotifier extends _$ShadowedRefUnconditionalNotifier {
  StreamSubscription<int>? _outsideSub;
  StreamSubscription<int>? _delayedAsyncDisposeSub;
  StreamSubscription<int>? _wrongCascadeTargetSub;

  @override
  int build() {
    ref.onDispose(() async {
      await teardown();
      _delayedAsyncDisposeSub = null;
    });
    ref..read(otherProvider).onDispose(() {
      _wrongCascadeTargetSub = null;
    });
    final refLocal = fakeRef();
    return _helper(refLocal);
  }

  int _helper(Object _) => 0;

  void start() {
    _outsideSub = stream.listen((_) {});
    _delayedAsyncDisposeSub = stream.listen((_) {});
    _wrongCascadeTargetSub = stream.listen((_) {});
  }
}

@Riverpod(keepAlive: true)
class ShadowedRefTopOfBuildNotifier extends _$ShadowedRefTopOfBuildNotifier {
  StreamSubscription<int>? _outsideSub;

  @override
  int build() {
    final ref = fakeRef();
    ref.onDispose(() {
      _outsideSub = null;
    });
    return 0;
  }

  void start() {
    _outsideSub = stream.listen((_) {});
  }
}
''',
          rules: const <String>{'keepalive-reset'},
        ),
        <String>[
          // A `?.cancel()` before the reset counts only when the prover shows
          // it cannot throw, which needs resolved types (tyne-chat/tyne#976
          // F-009; keepalive_reset_soundness.dart.fixture).
          'lib/example.dart:5:28: [keepalive-reset] mutable field `_sub` on `@Riverpod(keepAlive: true)` notifier `BuildScopedDisposeSafeNotifier` is not reset in `build()`',
          'lib/example.dart:7:28: [keepalive-reset] mutable field `_tearOffSub` on `@Riverpod(keepAlive: true)` notifier `BuildScopedDisposeSafeNotifier` is not reset in `build()`',
          'lib/example.dart:57:28: [keepalive-reset] mutable field `_outsideBuild` on `@Riverpod(keepAlive: true)` notifier `BuildScopedDisposeUnsafeNotifier` is not reset in `build()`',
          'lib/example.dart:58:28: [keepalive-reset] mutable field `_missingNullReset` on `@Riverpod(keepAlive: true)` notifier `BuildScopedDisposeUnsafeNotifier` is not reset in `build()`',
          'lib/example.dart:59:28: [keepalive-reset] mutable field `_asyncOnDispose` on `@Riverpod(keepAlive: true)` notifier `BuildScopedDisposeUnsafeNotifier` is not reset in `build()`',
          'lib/example.dart:60:28: [keepalive-reset] mutable field `_earlyReturnBeforeDispose` on `@Riverpod(keepAlive: true)` notifier `BuildScopedDisposeUnsafeNotifier` is not reset in `build()`',
          'lib/example.dart:61:28: [keepalive-reset] mutable field `_closureWrite` on `@Riverpod(keepAlive: true)` notifier `BuildScopedDisposeUnsafeNotifier` is not reset in `build()`',
          'lib/example.dart:62:28: [keepalive-reset] mutable field `_loopWrite` on `@Riverpod(keepAlive: true)` notifier `BuildScopedDisposeUnsafeNotifier` is not reset in `build()`',
          'lib/example.dart:63:28: [keepalive-reset] mutable field `_twoWrites` on `@Riverpod(keepAlive: true)` notifier `BuildScopedDisposeUnsafeNotifier` is not reset in `build()`',
          'lib/example.dart:64:28: [keepalive-reset] mutable field `_shadowedInClosure` on `@Riverpod(keepAlive: true)` notifier `BuildScopedDisposeUnsafeNotifier` is not reset in `build()`',
          'lib/example.dart:65:28: [keepalive-reset] mutable field `_interveningCall` on `@Riverpod(keepAlive: true)` notifier `BuildScopedDisposeUnsafeNotifier` is not reset in `build()`',
          'lib/example.dart:66:28: [keepalive-reset] mutable field `_patternAssigned` on `@Riverpod(keepAlive: true)` notifier `BuildScopedDisposeUnsafeNotifier` is not reset in `build()`',
          'lib/example.dart:67:28: [keepalive-reset] mutable field `_precedingCascadeSection` on `@Riverpod(keepAlive: true)` notifier `BuildScopedDisposeUnsafeNotifier` is not reset in `build()`',
          'lib/example.dart:68:28: [keepalive-reset] mutable field `_chainedCascadeReceiver` on `@Riverpod(keepAlive: true)` notifier `BuildScopedDisposeUnsafeNotifier` is not reset in `build()`',
          'lib/example.dart:69:28: [keepalive-reset] mutable field `_throwingBeforeResetInDispose` on `@Riverpod(keepAlive: true)` notifier `BuildScopedDisposeUnsafeNotifier` is not reset in `build()`',
          'lib/example.dart:70:28: [keepalive-reset] mutable field `_bangCancelBeforeReset` on `@Riverpod(keepAlive: true)` notifier `BuildScopedDisposeUnsafeNotifier` is not reset in `build()`',
          'lib/example.dart:71:28: [keepalive-reset] mutable field `publicFieldSub` on `@Riverpod(keepAlive: true)` notifier `BuildScopedDisposeUnsafeNotifier` is not reset in `build()`',
          'lib/example.dart:72:28: [keepalive-reset] mutable field `_externallyWrittenSub` on `@Riverpod(keepAlive: true)` notifier `BuildScopedDisposeUnsafeNotifier` is not reset in `build()`',
          'lib/example.dart:171:28: [keepalive-reset] mutable field `_asyncBuildField` on `@Riverpod(keepAlive: true)` notifier `AsyncBuildScopedUnsafeNotifier` is not reset in `build()`',
          'lib/example.dart:189:28: [keepalive-reset] mutable field `_sub` on `@Riverpod(keepAlive: true)` notifier `ShadowedRefNotifier` is not reset in `build()`',
          'lib/example.dart:207:28: [keepalive-reset] mutable field `_outsideSub` on `@Riverpod(keepAlive: true)` notifier `ShadowedRefUnconditionalNotifier` is not reset in `build()`',
          'lib/example.dart:208:28: [keepalive-reset] mutable field `_delayedAsyncDisposeSub` on `@Riverpod(keepAlive: true)` notifier `ShadowedRefUnconditionalNotifier` is not reset in `build()`',
          'lib/example.dart:209:28: [keepalive-reset] mutable field `_wrongCascadeTargetSub` on `@Riverpod(keepAlive: true)` notifier `ShadowedRefUnconditionalNotifier` is not reset in `build()`',
          'lib/example.dart:235:28: [keepalive-reset] mutable field `_outsideSub` on `@Riverpod(keepAlive: true)` notifier `ShadowedRefTopOfBuildNotifier` is not reset in `build()`',
        ],
      );
    },
  );
}
