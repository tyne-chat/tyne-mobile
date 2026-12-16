// Fork: tests for tool/fork_async_ref_lint.dart, the check for unguarded
// WidgetRef and BuildContext reads after `await` in the fork's code
// (tyne-chat/tyne#943).

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/fork_async_ref_lint.dart';
import '../../tool/fork_lint/engine.dart';
import '../../tool/fork_lint_reviewed.dart';

Future<List<String>> _lint(
  String source, [
  Set<int>? lines,
  ReviewedLintCatalog? reviewed,
  bool resolveWithAnalyzer = true,
]) => lintAsyncRefSource(
  'lib/example.dart',
  source,
  lines,
  reviewed: reviewed,
  resolveWithAnalyzer: resolveWithAnalyzer,
);

void main() {
  test(
    'flags unguarded WidgetRef reads after await across syntax and ConsumerState',
    () async {
      final List<String> problems = await _lint('''
Future<List<String>> withEmojiPins(WidgetRef ref, String channelId) async {
  final pins = await ref.read(emojiPinsProvider.future);
  return rankingWithEmojiPins(ref.read(otherProvider), channelId);
}

Future<void> openSheet(BuildContext context) async {
  await handOffFluxerSheet(context);
  Navigator.of(context).pop();
}

class _RowState extends ConsumerState<RowWidget> {
  Future<void> toggle() async {
    await Future<void>.delayed(Duration.zero);
    ref.read(chatViewModelProvider.notifier).ping();
    ScaffoldMessenger.of(context);
  }
}
''');
      expect(problems, <String>[
        "lib/example.dart:3:31: [async-ref] WidgetRef 'ref' used across an async gap without a mounted check (withEmojiPins)",
        "lib/example.dart:14:5: [async-ref] WidgetRef 'ref' used across an async gap without a mounted check (_RowState.toggle)",
      ]);
    },
  );

  test(
    'accepts mounted, context.mounted, and ref.context.mounted guards',
    () async {
      expect(
        await _lint('''
Future<List<String>> withEmojiPins(WidgetRef ref, String channelId) async {
  final pins = await ref.read(emojiPinsProvider.future);
  if (pins.isEmpty || !ref.context.mounted) {
    return const <String>[];
  }
  return rankingWithEmojiPins(ref.read(otherProvider), channelId);
}

Future<void> openSheet(BuildContext context, WidgetRef ref) async {
  await handOffFluxerSheet(context);
  if (context.mounted) {
    ref.read(otherProvider);
  }
}

class _RowState extends ConsumerState<RowWidget> {
  Future<void> toggle() async {
    await Future<void>.delayed(Duration.zero);
    if (!mounted) {
      return;
    }
    ref.read(chatViewModelProvider.notifier).ping();
    ScaffoldMessenger.of(context);
  }
}
'''),
        isEmpty,
      );
    },
  );

  test('invalidates earlier mounted guard after a subsequent await', () async {
    final List<String> problems = await _lint('''
class _RowState extends ConsumerState<RowWidget> {
  Future<void> twoSteps() async {
    await Future<void>.delayed(Duration.zero);
    if (!mounted) {
      return;
    }
    ref.read(firstProvider);
    await Future<void>.delayed(Duration.zero);
    ref.read(secondProvider);
  }
}
''');
    expect(problems, <String>[
      "lib/example.dart:9:5: [async-ref] WidgetRef 'ref' used across an async gap without a mounted check (_RowState.twoSteps)",
    ]);
  });

  test(
    'ignores Riverpod Notifier Ref (not a WidgetRef) and immediate sync closures',
    () async {
      expect(
        await _lint(r'''
class MyNotifier extends _$MyNotifier {
  Future<void> refreshData(Ref helperRef) async {
    await Future<void>.delayed(Duration.zero);
    ref.read(otherProvider);
    helperRef.read(otherProvider);
  }
}

class _RowState extends ConsumerState<RowWidget> {
  void syncHandler() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(firstProvider);
    });
  }

  Future<void> safeImmediateHof(List<int> items) async {
    await Future<void>.delayed(Duration.zero);
    if (!mounted) return;
    items.forEach((int _) => ref.read(firstProvider));
  }
}
'''),
        isEmpty,
      );
    },
  );

  test(
    'respects async-ref-ignore with a non-empty reason, reports unused-ignore, and obeys line filter',
    () async {
      expect(
        await _lint(
          '''
Future<void> f(WidgetRef a, WidgetRef b) async {
  await Future<void>.delayed(Duration.zero);
  // async-ref-ignore: root overlay ref stays mounted for app lifetime
  a.read(firstProvider);
  // async-ref-ignore:
  b.read(secondProvider);
  // async-ref-ignore: dead comment over clean statement
  final int x = 1;
}
''',
          <int>{4, 6, 8},
        ),
        <String>[
          'lib/example.dart:5:1: [invalid-ignore] `async-ref-ignore` directive must include a non-empty reason after `:`',
          "lib/example.dart:6:3: [async-ref] WidgetRef 'b' used across an async gap without a mounted check (f)",
          'lib/example.dart:7:1: [unused-ignore] unused `async-ref-ignore` directive (no matching async-ref violation suppressed)',
        ],
      );
    },
  );

  test(
    'handles switch cases, conditional-await joins, and State context params',
    () async {
      expect(
        await _lint('''
Future<void> helper(BuildContext context, WidgetRef ref, int kind) async {
  switch (kind) {
    case 1:
      await handOffFluxerSheet(context);
      if (!context.mounted) return;
      ref.read(firstProvider);
    case 2:
      ref.read(secondProvider);
  }
}

class _SettingsState extends ConsumerState<SettingsWidget> {
  Future<void> deleteItem(BuildContext context, bool needsConfirm) async {
    if (needsConfirm) {
      if (!await confirm(context) || !mounted) {
        return;
      }
    }
    ref.read(firstProvider);
  }
}
'''),
        isEmpty,
      );
    },
  );

  test(
    'suppresses reviewed upstream findings across line shifts while keeping unreviewed siblings and fork lines',
    () async {
      final ReviewedLintCatalog catalog =
          ReviewedLintCatalog.fromEntries(<ReviewedLintEntry>[
            const ReviewedLintEntry(
              linter: 'async-ref',
              file: 'lib/example.dart',
              enclosing: 'safeFlow',
              target: 'ref',
              reason: 'known-safe external lifetime',
            ),
          ]);
      const String source = '''
Future<void> safeFlow(WidgetRef ref) async {
  await Future<void>.delayed(Duration.zero);
  ref.read(otherProvider);
}

Future<void> unreviewedSibling(WidgetRef ref) async {
  await Future<void>.delayed(Duration.zero);
  ref.read(someProvider);
}
''';
      final List<String> problems = await lintAsyncRefSource(
        'lib/example.dart',
        source,
        null,
        reviewed: catalog,
      );
      expect(problems, <String>[
        "lib/example.dart:8:3: [async-ref] WidgetRef 'ref' used across an async gap without a mounted check (unreviewedSibling)",
      ]);
      expect(catalog.unmatchedEntries('async-ref'), isEmpty);

      // Simulate an upstream rebase shifting line numbers downward.
      final ReviewedLintCatalog shiftedCatalog =
          ReviewedLintCatalog.fromEntries(catalog.entries);
      final List<String> shiftedProblems = await lintAsyncRefSource(
        'lib/example.dart',
        '\n\n\n$source',
        null,
        reviewed: shiftedCatalog,
      );
      expect(shiftedProblems, <String>[
        "lib/example.dart:11:3: [async-ref] WidgetRef 'ref' used across an async gap without a mounted check (unreviewedSibling)",
      ]);
      expect(shiftedCatalog.unmatchedEntries('async-ref'), isEmpty);

      // Reviewed entries must never suppress fork-modified lines.
      final ReviewedLintCatalog forkLineCatalog =
          ReviewedLintCatalog.fromEntries(catalog.entries);
      final DartPipelineResult forkLineResult = await lintDartFileWithPipeline(
        'lib/example.dart',
        source,
        null,
        linters: const <String>['async-ref'],
        forkLines: const <int>{3, 8},
        reviewed: forkLineCatalog,
      );
      expect(forkLineResult.problems, hasLength(2));
    },
  );

  test(
    'allows null checks, = reassignments that clear old guards, De Morgan exits, || chains, and dead exit code',
    () async {
      expect(
        await _lint('''
Future<void> safePatterns(
  WidgetRef? ref,
  bool flag,
) async {
  await Future<void>.delayed(Duration.zero);
  if (ref == null || !ref.context.mounted) {
    return;
  }
  await Future<void>.delayed(Duration.zero);
  final WidgetRef? other = ref != null && ref.context.mounted ? ref : null;
  if (other == null || !other.context.mounted) {
    return;
  }
  other.read(otherProvider);
}

Future<void> deMorganAndReassignment(
  WidgetRef? ref,
  WidgetRef? Function() nextRoot,
) async {
  await Future<void>.delayed(Duration.zero);
  if (ref != null && !ref.context.mounted) {
    return;
  }
  WidgetRef? current = ref;
  if (current == null || !current.context.mounted) {
    await Future<void>.delayed(Duration.zero);
    current = nextRoot();
  }
  if (current == null || !current.context.mounted) {
    return;
  }
  current.read(otherProvider);
}

class _GateState extends ConsumerState<GateWidget> {
  Future<void> check(bool ready, String userId) async {
    final res = await fetchResult();
    if (!mounted || ready || ref.read(userIdProvider) != userId || ref.read(extraProvider) != null) {
      return;
    }
    return;
    ref.read(deadProvider);
  }
}

Future<void> switchDeadCode(WidgetRef ref, int kind) async {
  switch (kind) {
    case 1:
      await Future<void>.delayed(Duration.zero);
      return;
      ref.read(deadProvider);
  }
}
'''),
        isEmpty,
      );

      final List<String> unsoundCases = await _lint('''
Future<void> reassignedWithoutRecheck(
  WidgetRef? current,
  WidgetRef? Function() nextRoot,
) async {
  await Future<void>.delayed(Duration.zero);
  if (current == null || !current.context.mounted) {
    return;
  }
  current = nextRoot();
  current!.read(otherProvider);
}

Future<void> compoundAssignmentStillReads(WidgetRef? current) async {
  await Future<void>.delayed(Duration.zero);
  current ??= fallbackRef();
}
''');
      expect(unsoundCases, <String>[
        "lib/example.dart:10:3: [async-ref] WidgetRef 'current' used across an async gap without a mounted check (reassignedWithoutRecheck)",
        "lib/example.dart:15:3: [async-ref] WidgetRef 'current' used across an async gap without a mounted check (compoundAssignmentStillReads)",
      ]);
    },
  );

  test(
    'analyzes resolved WidgetRef async_ref.dart.fixture covering loops, catch, deferred closures, _ref fields, Ref vs WidgetRef, and container pre-capture',
    () async {
      final String fixtureSource = File(
        'tool/fork_lint/fixtures/async_ref.dart.fixture',
      ).readAsStringSync();
      final List<String> problems = await lintAsyncRefSource(
        'lib/__fork_lint_virtual__/async_ref_fixture.dart',
        fixtureSource,
        null,
      );
      expect(problems, <String>[
        "lib/__fork_lint_virtual__/async_ref_fixture.dart:23:5: [async-ref] WidgetRef 'ref' used across an async gap without a mounted check (_FixtureConsumerWidgetState.simpleAfterAwait)",
        "lib/__fork_lint_virtual__/async_ref_fixture.dart:29:7: [async-ref] WidgetRef 'ref' used across an async gap without a mounted check (_FixtureConsumerWidgetState.loopReadAtTop)",
        "lib/__fork_lint_virtual__/async_ref_fixture.dart:39:7: [async-ref] WidgetRef 'ref' used across an async gap without a mounted check (_FixtureConsumerWidgetState.catchAfterAwait)",
        "lib/__fork_lint_virtual__/async_ref_fixture.dart:46:18: [async-ref] WidgetRef 'ref' used across an async gap without a mounted check (_FixtureConsumerWidgetState.deferredClosureAfterAwait)",
        "lib/__fork_lint_virtual__/async_ref_fixture.dart:57:5: [async-ref] WidgetRef 'ref' used across an async gap without a mounted check (_FixtureConsumerWidgetState.secondAwaitInvalidatesGuard)",
        "lib/__fork_lint_virtual__/async_ref_fixture.dart:86:5: [async-ref] WidgetRef '_ref' used across an async gap without a mounted check (_RefFieldController.loadUnsafe)",
        "lib/__fork_lint_virtual__/async_ref_fixture.dart:108:3: [async-ref] WidgetRef 'ref' used across an async gap without a mounted check (helperWithWidgetRef)",
        "lib/__fork_lint_virtual__/async_ref_fixture.dart:118:18: [async-ref] WidgetRef 'ref' used across an async gap without a mounted check (_FixtureExt.escapingUnderOuterGuard)",
        "lib/__fork_lint_virtual__/async_ref_fixture.dart:129:7: [async-ref] WidgetRef 'ref' used across an async gap without a mounted check (_FixtureExt.catchAwaitRethrowFinally)",
        "lib/__fork_lint_virtual__/async_ref_fixture.dart:141:5: [async-ref] WidgetRef 'ref' used across an async gap without a mounted check (_FixtureExt.forEachGuardDoesNotLeak)",
        "lib/__fork_lint_virtual__/async_ref_fixture.dart:150:53: [async-ref] WidgetRef 'ref' used across an async gap without a mounted check (_FixtureExt.lazyVsImmediateIterable)",
        "lib/__fork_lint_virtual__/async_ref_fixture.dart:175:3: [async-ref] WidgetRef 'sheetRef' used across an async gap without a mounted check (mismatchedOwners)",
        "lib/__fork_lint_virtual__/async_ref_fixture.dart:184:3: [async-ref] WidgetRef 'secondRef' used across an async gap without a mounted check (twoDistinctRefs)",
      ]);
    },
  );

  test(
    'supports ConsumerState extensions, safety-lint-ignore[async-ref], await-for, and fresh inner Consumer builders',
    () async {
      expect(
        await _lint('''
class _HostWidget extends ConsumerStatefulWidget {
  const _HostWidget();

  @override
  ConsumerState<_HostWidget> createState() => _HostWidgetState();
}

class _HostWidgetState extends ConsumerState<_HostWidget> {
  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

extension _HostActions on _HostWidgetState {
  Future<void> safeExtensionRead() async {
    await Future<void>.delayed(Duration.zero);
    if (!mounted) return;
    // safety-lint-ignore[async-ref]: test exemption on clean guarded call
    ref.read(counterProvider);
    await Future<void>.delayed(Duration.zero);
    ref.read(counterProvider);
  }
}

Future<void> innerConsumerBuilderIsFresh(WidgetRef outerRef) async {
  await Future<void>.delayed(Duration.zero);
  final Consumer widget = Consumer(
    builder: (BuildContext context, WidgetRef innerRef, Widget? child) {
      innerRef.watch(counterProvider);
      return const SizedBox.shrink();
    },
  );
  widget.hashCode;
}
'''),
        <String>[
          'lib/example.dart:17:1: [unused-ignore] unused `safety-lint-ignore` for rule(s) [async-ref] (no matching violation suppressed)',
          "lib/example.dart:20:5: [async-ref] WidgetRef 'ref' used across an async gap without a mounted check (_HostActions.safeExtensionRead)",
        ],
      );

      final List<String> awaitForAndSuppressed = await _lint('''
class _StreamState extends ConsumerState<ConsumerStatefulWidget> {
  Future<void> streamLoop(Stream<int> stream) async {
    if (!mounted) return;
    await for (final int _ in stream) {
      ref.read(counterProvider);
    }
  }

  Future<void> suppressedWithRule(WidgetRef ref) async {
    await Future<void>.delayed(Duration.zero);
    // safety-lint-ignore[async-ref]: verified safe lifetime
    ref.read(counterProvider);
  }
}
''');
      expect(awaitForAndSuppressed, <String>[
        "lib/example.dart:5:7: [async-ref] WidgetRef 'ref' used across an async gap without a mounted check (_StreamState.streamLoop)",
      ]);
    },
  );

  test(
    'links handles a plain class forwards from one final field or gets as constructor closures checked at each construction, and a final local copy of the host context (tyne-chat/tyne#1229)',
    () async {
      final String fixtureSource = File(
        'tool/fork_lint/fixtures/async_ref_forwarding.dart.fixture',
      ).readAsStringSync();
      final List<String> problems = await lintAsyncRefSource(
        'lib/__fork_lint_virtual__/async_ref_forwarding_fixture.dart',
        fixtureSource,
        null,
      );
      const String file =
          'lib/__fork_lint_virtual__/async_ref_forwarding_fixture.dart';
      const String gap =
          "[async-ref] WidgetRef 'ref' used across an async gap without a mounted check";
      const String owners =
          "[async-ref] 'FixtureHolder' gets its ref, mounted and context from different owners, so its mounted does not guard its ref";
      expect(problems, <String>[
        '$file:66:5: $gap (FixtureForwarder.guardBeforeAwait)',
        '$file:75:5: $gap (FixtureForwarder.otherObjectMounted)',
        '$file:85:5: $gap (FixtureForwarder.shadowedMounted)',
        '$file:116:5: $gap (FixtureContextElsewhere.otherFieldContext)',
        '$file:149:5: $gap (FixtureLocalContextCopy.nonFinalCopy)',
        '$file:159:5: $gap (FixtureLocalContextCopy.copyOfOtherContext)',
        '$file:212:5: $gap (FixtureTwoFields.differentFields)',
        '$file:233:5: $gap (FixtureComputedMounted.computedMounted)',
        '$file:252:5: $gap (FixtureMutableField.mutableField)',
        '$file:307:5: $owners (_FixtureHolderWidgetState)',
        '$file:315:7: $owners (_FixtureHolderWidgetState.rebuildHolder)',
        '$file:342:5: $gap (FixturePositionalHolder.positionalHolder)',
        '$file:364:5: $gap (FixtureTwoConstructorHolder.secondConstructor)',
        '$file:387:5: $gap (FixtureComputedHolder.computedHolder)',
      ]);
    },
  );

  test(
    'links forwarded handles from syntax alone when types do not resolve (tyne-chat/tyne#1229)',
    () async {
      final List<String> problems = await _lint(
        '''
class Forwarder {
  Forwarder(this._ctx);

  final Handles _ctx;

  BuildContext get context => _ctx.context;

  WidgetRef get ref => _ctx.ref;

  bool get mounted => this._ctx.mounted;

  Future<void> guarded() async {
    await pause();
    if (!context.mounted) {
      return;
    }
    ref.read(counterProvider);
  }

  Future<void> localCopy() async {
    final BuildContext context = this.context;
    await pause();
    if (!context.mounted) {
      return;
    }
    ref.read(counterProvider);
  }
}

class Holder {
  Holder({required this._ref, required this._mounted});

  final WidgetRef Function() _ref;
  final bool Function() _mounted;

  WidgetRef get ref => _ref();

  bool get mounted => _mounted();

  Future<void> guarded() async {
    await pause();
    if (!mounted) {
      return;
    }
    ref.read(counterProvider);
  }
}

class _HostState extends ConsumerState<Host> {
  late final Holder _same = Holder(ref: () => ref, mounted: () => mounted);
  late final Holder _mixed = Holder(ref: () => ref, mounted: () => true);
}

class TwoFields {
  TwoFields(this._a, this._b);

  final Handles _a;
  final Handles _b;

  WidgetRef get ref => _a.ref;

  bool get mounted => _b.mounted;

  Future<void> unguarded() async {
    await pause();
    if (!mounted) {
      return;
    }
    ref.read(counterProvider);
  }
}
''',
        null,
        null,
        false,
      );
      expect(problems, <String>[
        "lib/example.dart:51:53: [async-ref] 'Holder' gets its ref, mounted and context from different owners, so its mounted does not guard its ref (_HostState)",
        "lib/example.dart:69:5: [async-ref] WidgetRef 'ref' used across an async gap without a mounted check (TwoFields.unguarded)",
      ]);
    },
  );

  test('validates reviewed catalog schema and loads checked-in catalog', () {
    expect(
      () => ReviewedLintCatalog.fromJsonString(
        '{"version":1,"entries":[{"linter":"async-ref","file":"lib/a.dart","enclosing":"fn","target":"ctx","reason":"   "}]}',
      ),
      throwsFormatException,
    );
    expect(
      () => ReviewedLintCatalog.fromJsonString(
        '{"version":1,"entries":[{"linter":"async-ref","file":"lib/a.dart","reason":"missing selector"}]}',
      ),
      throwsFormatException,
    );
    expect(
      () => ReviewedLintCatalog.fromJsonString(
        '{"version":1,"entries":[{"linter":"async-ref","file":"lib/a.dart","enclosing":"fn","enclosingMethod":"typo","reason":"bad key"}]}',
      ),
      throwsFormatException,
    );

    final ReviewedLintCatalog checkedIn = ReviewedLintCatalog.load();
    expect(checkedIn.entries, isNotEmpty);
  });

  test(
    'flags async-ref after typed/guarded wildcards, await-for-only files, local async declarations, and Stream HOFs (F-103, F-104)',
    () async {
      final List<String> problems = await _lint('''
class _SwitchAndStreamState extends ConsumerState<ConsumerStatefulWidget> {
  Future<void> switchPaths(Object payload) async {
    await Future<void>.delayed(Duration.zero);
    switch (payload) {
      case String _:
        return;
    }
    ref.read(counterProvider);

    switch (payload) {
      case _ when mounted:
        return;
    }
    ref.read(counterProvider);

    switch (payload) {
      case 1 when mounted:
      case 2:
        ref.read(counterProvider);
    }

    switch (payload) {
      case 1:
      case 2 when mounted:
        ref.read(counterProvider);
    }
  }

  Future<void> streamHofs(Stream<int> stream) async {
    await Future<void>.delayed(Duration.zero);
    if (!mounted) return;
    stream.forEach((int _) {
      ref.read(counterProvider);
    });
    unawaited(
      stream.map((int e) {
        ref.read(counterProvider);
        return e;
      }).toList(),
    );
    [1, 2].map((int e) {
      ref.read(counterProvider);
      return e;
    }).toList();
  }

  Future<void> localAsyncDeclInSyncClosure() async {
    await Future<void>.delayed(Duration.zero);
    [1].forEach((int _) {
      Future<void> inner() async {
        await Future<void>.delayed(Duration.zero);
        ref.read(counterProvider);
      }

      unawaited(inner());
    });
  }
}
''');
      expect(problems, <String>[
        "lib/example.dart:8:5: [async-ref] WidgetRef 'ref' used across an async gap without a mounted check (_SwitchAndStreamState.switchPaths)",
        "lib/example.dart:14:5: [async-ref] WidgetRef 'ref' used across an async gap without a mounted check (_SwitchAndStreamState.switchPaths)",
        "lib/example.dart:19:9: [async-ref] WidgetRef 'ref' used across an async gap without a mounted check (_SwitchAndStreamState.switchPaths)",
        "lib/example.dart:25:9: [async-ref] WidgetRef 'ref' used across an async gap without a mounted check (_SwitchAndStreamState.switchPaths)",
        "lib/example.dart:33:7: [async-ref] WidgetRef 'ref' used across an async gap without a mounted check (_SwitchAndStreamState.streamHofs)",
        "lib/example.dart:37:9: [async-ref] WidgetRef 'ref' used across an async gap without a mounted check (_SwitchAndStreamState.streamHofs)",
        "lib/example.dart:52:9: [async-ref] WidgetRef 'ref' used across an async gap without a mounted check (_SwitchAndStreamState.localAsyncDeclInSyncClosure)",
      ]);

      // File whose ONLY suspension point is `await for` still triggers analyzer resolution.
      final List<String> awaitForOnly = await _lint('''
import 'dart:async';

Future<void> aliasStreamOnly(r, Stream<int> stream) async {
  await for (final int _ in stream) {
    r.read(counterProvider);
  }
}
''');
      expect(awaitForOnly, isEmpty);

      final List<String> typedAwaitForOnly = await _lint('''
class _WidgetRef {
  Object? read(Object p) => p;
}

class WidgetRef extends _WidgetRef {}

Future<void> typedStreamOnly(WidgetRef r, Stream<int> stream) async {
  await for (final int _ in stream) {
    r.read(counterProvider);
  }
}
''');
      expect(typedAwaitForOnly, <String>[
        "lib/example.dart:9:5: [async-ref] WidgetRef 'r' used across an async gap without a mounted check (typedStreamOnly)",
      ]);
    },
  );

  test('analyzer use_build_context_synchronously covers BuildContext gaps', () {
    final String repoAnalysisOptions = File(
      'analysis_options.yaml',
    ).readAsStringSync();
    expect(repoAnalysisOptions, contains('package:lint_hard/all.yaml'));
    expect(
      RegExp(
        r'use_build_context_synchronously\s*:\s*false',
      ).hasMatch(repoAnalysisOptions),
      isFalse,
    );

    const String source = '''
import 'package:flutter/widgets.dart';

class _ProbeHost extends StatelessWidget {
  const _ProbeHost();

  @override
  Widget build(BuildContext context) => const SizedBox();

  Future<void> straightLine(BuildContext context) async {
    await Future<void>.value();
    Directionality.of(context);
  }

  Future<void> inCatch(BuildContext context) async {
    try {
      await Future<void>.value();
    } catch (_) {
      Directionality.of(context);
    }
  }

  Future<void> inLoop(BuildContext context) async {
    for (var i = 0; i < 2; i++) {
      Directionality.of(context);
      await Future<void>.value();
    }
  }

  Future<void> inAsyncClosure(BuildContext context) async {
    Future<void> fn() async {
      await Future<void>.value();
      Directionality.of(context);
    }

    await fn();
  }

  Future<void> guarded(BuildContext context) async {
    await Future<void>.value();
    if (!context.mounted) return;
    Directionality.of(context);
  }
}
''';
    final Directory tempDir = Directory.systemTemp.createTempSync(
      'fork_lint_ubs_probe_',
    );
    try {
      Directory('${tempDir.path}/lib').createSync();
      Directory('${tempDir.path}/.dart_tool').createSync();
      File(
        '${tempDir.path}/pubspec.yaml',
      ).writeAsStringSync('name: fork_lint_ubs_probe\n');
      File(
        '${tempDir.path}/analysis_options.yaml',
      ).writeAsStringSync('include: package:lint_hard/all.yaml\n');

      final Map<String, Object?> pkgConfig =
          jsonDecode(File('.dart_tool/package_config.json').readAsStringSync())
              as Map<String, Object?>;
      final Uri baseConfigUri = Directory.current.uri.resolve('.dart_tool/');
      final List<Map<String, Object?>> rewrittenPackages =
          <Map<String, Object?>>[];
      for (final Object? entry
          in (pkgConfig['packages'] as List<Object?>? ?? const <Object?>[])) {
        if (entry is! Map<String, Object?>) {
          continue;
        }
        final String? rootUri = entry['rootUri'] as String?;
        if (rootUri == null) {
          continue;
        }
        rewrittenPackages.add(<String, Object?>{
          ...entry,
          'rootUri': baseConfigUri.resolve(rootUri).toString(),
        });
      }
      rewrittenPackages.add(<String, Object?>{
        'name': 'fork_lint_ubs_probe',
        'rootUri': tempDir.uri.toString(),
        'packageUri': 'lib/',
        'languageVersion': '3.11',
      });
      File('${tempDir.path}/.dart_tool/package_config.json').writeAsStringSync(
        jsonEncode(<String, Object?>{
          ...pkgConfig,
          'packages': rewrittenPackages,
        }),
      );

      final File probeFile = File('${tempDir.path}/lib/probe.dart')
        ..writeAsStringSync(source);
      final ProcessResult res = Process.runSync('dart', <String>[
        'analyze',
        '--format=machine',
        probeFile.path,
      ], workingDirectory: tempDir.path);
      final List<int> lines = <int>[];
      for (final String row in '${res.stdout}\n${res.stderr}'.split('\n')) {
        final List<String> parts = row.split('|');
        if (parts.length >= 5 &&
            parts[2].toLowerCase() == 'use_build_context_synchronously') {
          lines.add(int.parse(parts[4]));
        }
      }
      expect(lines, containsAll(<int>[11, 18, 24, 32]));
      expect(lines, isNot(contains(41)));
    } finally {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    }
  }, timeout: const Timeout(Duration(seconds: 90)));

  test(
    'propagates loop break and continue across an awaiting finally block (F-155)',
    () async {
      final List<String> problems = await _lint('''
class _WidgetRef {
  Object? read(Object p) => p;
}

class WidgetRef extends _WidgetRef {}

Future<void> breakAcrossFinally(WidgetRef ref, bool cond) async {
  for (int i = 0; i < 2; i++) {
    try {
      if (cond) break;
    } finally {
      await Future<void>.value();
    }
  }
  ref.read(counterProvider);
}
''');
      expect(problems, <String>[
        "lib/example.dart:15:3: [async-ref] WidgetRef 'ref' used across an async gap without a mounted check (breakAcrossFinally)",
      ]);
    },
  );

  test(
    'follows reads through getters and methods of the same class in async_ref_member_reads.dart.fixture (tyne-chat/tyne#1254)',
    () async {
      final String fixtureSource = File(
        'tool/fork_lint/fixtures/async_ref_member_reads.dart.fixture',
      ).readAsStringSync();
      final List<String> problems = await lintAsyncRefSource(
        'lib/__fork_lint_virtual__/async_ref_member_reads_fixture.dart',
        fixtureSource,
        null,
      );
      const String path =
          'lib/__fork_lint_virtual__/async_ref_member_reads_fixture.dart';
      const String gap = 'used across an async gap without a mounted check';
      expect(problems, <String>[
        "$path:38:5: [async-ref] WidgetRef '_ref' $gap, through '_history' (_Submitter.run)",
        "$path:38:26: [async-ref] WidgetRef '_ref' $gap, through '_scope' (_Submitter.run)",
        "$path:52:5: [async-ref] WidgetRef '_ref' $gap, through '_record' (_Submitter.runThroughMethod)",
        "$path:58:5: [async-ref] WidgetRef '_ref' $gap, through '_scopeTwice' (_Submitter.runThroughChain)",
        "$path:64:10: [async-ref] WidgetRef '_ref' $gap, through '_history' (_Submitter.runThroughThis)",
        "$path:102:5: [async-ref] WidgetRef 'ref' $gap, through '_history' (_HistoryPanelState.clearLater)",
      ]);
    },
  );

  test(
    'member reads: try, loops, deferred closures, async members, own parameters, shadowing, cascades (tyne-chat/tyne#1254)',
    () async {
      final List<String> problems = await _lint('''
class Submitter {
  Submitter(this._ref, this._host);

  final WidgetRef _ref;
  final Host _host;

  List<String> get _history => _ref.read(historyProvider);

  void clearAll() {
    _ref.read(historyProvider).clear();
  }

  Future<void> _load() async {
    _ref.read(loadProvider);
    await later();
  }

  Future<void> _loadAfterOwnAwait() async {
    await later();
    if (!_ref.context.mounted) return;
    _ref.read(loadProvider);
  }

  void _useOwn(WidgetRef ref) {
    ref.read(loadProvider);
  }

  Future<void> inTry() async {
    try {
      await later();
    } catch (_) {
      _history.clear();
    }
  }

  Future<void> inLoop(List<int> ids) async {
    for (final int id in ids) {
      _history.add(id.toString());
      await later();
    }
  }

  Future<void> deferred() async {
    await later();
    Future<void>.microtask(() => _history.clear());
  }

  Future<void> asyncMembers() async {
    await later();
    await _load();
    await _loadAfterOwnAwait();
  }

  Future<void> ownParameter(WidgetRef other) async {
    await later();
    if (!other.context.mounted) return;
    _useOwn(other);
  }

  Future<void> shadowed() async {
    await later();
    final List<String> _history = <String>[];
    _history.clear();
  }

  Future<void> cascadeOnAnother(Submitter other) async {
    await later();
    other..clearAll();
  }

  // `_host.mounted` does not guard `_ref`, as for a direct read.
  Future<void> hostMounted() async {
    await later();
    if (!_host.mounted) return;
    _history.clear();
  }

  Future<void> beforeAwait() async {
    _history.clear();
    clearAll();
    await later();
  }
}
''');
      const String gap = 'used across an async gap without a mounted check';
      expect(problems, <String>[
        "lib/example.dart:32:7: [async-ref] WidgetRef '_ref' $gap, through '_history' (Submitter.inTry)",
        "lib/example.dart:38:7: [async-ref] WidgetRef '_ref' $gap, through '_history' (Submitter.inLoop)",
        "lib/example.dart:45:34: [async-ref] WidgetRef '_ref' $gap, through '_history' (Submitter.deferred)",
        "lib/example.dart:50:11: [async-ref] WidgetRef '_ref' $gap, through '_load' (Submitter.asyncMembers)",
        "lib/example.dart:75:5: [async-ref] WidgetRef '_ref' $gap, through '_history' (Submitter.hostMounted)",
      ]);
    },
  );

  test(
    'member reads are followed from syntax alone when types do not resolve (tyne-chat/tyne#1254)',
    () async {
      final List<String> problems = await _lint(
        '''
class Submitter {
  Submitter(this._ref);

  final WidgetRef _ref;

  List<String> get _history => _ref.read(historyProvider);

  Future<void> run() async {
    await later();
    _history.clear();
  }

  Future<void> fixed() async {
    final List<String> history = _history;
    await later();
    history.clear();
  }
}
''',
        null,
        null,
        false,
      );
      expect(problems, <String>[
        "lib/example.dart:10:5: [async-ref] WidgetRef '_ref' used across an async gap without a mounted check, through '_history' (Submitter.run)",
      ]);
    },
  );
}
