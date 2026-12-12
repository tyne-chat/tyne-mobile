// Fork: tests of tool/fork_string_lint.dart, the check for hard-coded
// user-facing strings in the fork's code (tyne-chat/tyne#184).

import 'package:flutter_test/flutter_test.dart';

import '../../tool/fork_lint/engine.dart';
import '../../tool/fork_lint/ir.dart';
import '../../tool/fork_lint_reviewed.dart';
import '../../tool/fork_string_lint.dart';

List<String> _lint(String source, [Set<int>? lines]) =>
    lintSource('lib/example.dart', source, lines);

void main() {
  test('reports literals where people read them', () {
    final List<String> problems = _lint(r'''
void f(BuildContext context, Ref ref, int n) {
  Text('Alice');
  ref.read(toastProvider.notifier).show(const FluxerToast(message: 'Active persona cleared'));
  FluxerButton.secondary(label: 'Add Tag Pair ($n/5)');
  state = state.copyWith(errorMessage: 'Failed to change message persona');
  throw Exception(userFacingErrorMessage(e, 'Failed to change persona'));
  final String tooltipText = 'Account: @name';
  Semantics(label: busy ? 'Saving now' : label);
}
''');
    expect(problems, <String>[
      'lib/example.dart:2:8: Text(): "Alice"',
      'lib/example.dart:3:68: argument message: "Active persona cleared"',
      'lib/example.dart:4:33: argument label: "Add Tag Pair (/5)"',
      'lib/example.dart:5:40: argument errorMessage: "Failed to change message persona"',
      'lib/example.dart:6:45: userFacingErrorMessage(): "Failed to change persona"',
      'lib/example.dart:7:30: variable tooltipText: "Account: @name"',
      'lib/example.dart:8:27: argument label: "Saving now"',
    ]);
  });

  test('leaves strings nobody reads alone', () {
    expect(
      _lint('''
void f() {
  debugPrint('[ChatViewModel] Failed to change message persona');
  _logger.warning('Failed to load personas');
  throw StateError('Persona list is not loaded');
  const ValueKey<String>('Persona row');
  final String debugLabel = 'Persona list';
  if (mode == 'Manual mode') {}
  FluxerButton.secondary(label: 'persona-row');
}

@FluxerWidgetPreview(name: 'Example')
Widget examplePreview() => const Text('Invite friends');
'''),
      isEmpty,
    );
  });

  test('skips a literal marked i18n-ignore, with a reason', () {
    expect(
      _lint('''
void f() {
  // i18n-ignore: a process name, not text in the app
  Text('Example GIF preview');
  Text('Network error'); // i18n-ignore: shown to developers only
  // i18n-ignore:
  Text('Active persona cleared');
}
'''),
      <String>[
        'lib/example.dart:5:1: [invalid-ignore] `i18n-ignore` directive must include a non-empty reason after `:`',
        'lib/example.dart:6:8: Text(): "Active persona cleared"',
      ],
    );
  });

  test(
    'lets an i18n-ignore comment above a wrapped declaration cover its literal',
    () {
      expect(
        _lint('''
// i18n-ignore: a process name, not text in the app
const String playerTitle =
    'Example GIF preview';
const String otherTitle =
    'Example GIF preview';
'''),
        <String>[
          'lib/example.dart:5:5: variable otherTitle: "Example GIF preview"',
        ],
      );
    },
  );

  test('checks only the lines it is given', () {
    expect(
      _lint(
        '''
void f() {
  Text('Failed to set active persona');
  Text('Failed to clear active persona');
}
''',
        <int>{3},
      ),
      <String>[
        'lib/example.dart:3:8: Text(): "Failed to clear active persona"',
      ],
    );
  });

  test('skips generated files', () {
    expect(
      _lint('''
// GENERATED CODE - DO NOT MODIFY BY HAND
void f() => Text('Failed to save persona');
'''),
      isEmpty,
    );
  });

  test(
    'skips talker, diagnostics, offscreen TextPainter metrics, multipliers, and log-only locals/private helpers while flagging UI siblings (tyne-chat/tyne#950)',
    () {
      expect(
        _lint(r'''
class _Helper {
  void _runAsync({String? label}) {
    final String tag = label ?? 'async work';
    final String message = '[Voice] $tag';
    talker.warning(message);
  }

  void run(double playbackRate) {
    talker.debug('Diagnostics only');
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: 'boom',
        context: ErrorDescription('while handling a quick reaction'),
      ),
    );
    _runAsync(label: 'start call audio');
    final TextPainter metrics = TextPainter(
      text: const TextSpan(text: 'Ag'),
      textDirection: TextDirection.ltr,
    )..layout();
    metrics.dispose();
    Text('${playbackRate}x');
  }
}
'''),
        isEmpty,
      );

      final List<String> uiProblems = _lint(r'''
class _UiHelper {
  Widget _chip({required String label}) => Text(label);

  void paint(Canvas canvas, int count) {
    final String message = 'Visible error';
    Text(message);
    _chip(label: 'Mute Category');
    final TextPainter painted = TextPainter(
      text: const TextSpan(text: 'Canvas title'),
      textDirection: TextDirection.ltr,
    )..layout();
    painted.paint(canvas, Offset.zero);
    Text('$count messages');
  }
}
''');
      expect(uiProblems, <String>[
        'lib/example.dart:5:28: variable message: "Visible error"',
        'lib/example.dart:7:18: argument label: "Mute Category"',
        'lib/example.dart:9:34: argument text: "Canvas title"',
        'lib/example.dart:13:10: Text(): "messages"',
      ]);
    },
  );

  test(
    'follows a call into another file to tell a log-only parameter of a public method (tyne-chat/tyne#1230)',
    () async {
      const String callee = 'lib/__fork_lint_virtual__/string_callee_1230.dart';
      MobileAnalyzerSession.instance.setTestOverlay(callee, r'''
import 'package:flutter/widgets.dart';

class VoiceRunner {
  void run(void Function() body, {String? label}) {
    final String tag = label ?? 'async work';
    debugPrint('[Voice] $tag');
    body();
  }

  Widget chip({required String label}) => Text(label);
}

class OtherRunner {
  void run(void Function() body, {String? label}) {
    body();
    Text(label ?? '');
  }
}

void logStep({required String label}) => debugPrint(label);
''');
      addTearDown(
        () => MobileAnalyzerSession.instance.removeTestOverlay(callee),
      );
      final DartPipelineResult result = await lintDartFileWithPipeline(
        'lib/__fork_lint_virtual__/string_caller_1230.dart',
        '''
import 'package:fluxer_app/__fork_lint_virtual__/string_callee_1230.dart';

void f(VoiceRunner voice, OtherRunner other) {
  voice.run(() {}, label: 'start call audio');
  logStep(label: 'Rejoin after the network came back');
  voice.chip(label: 'Mute Category');
  other.run(() {}, label: 'Leave the call');
}
''',
        null,
        linters: const <String>['string'],
      );
      expect(result.problemsByLinter['string'], <String>[
        'lib/__fork_lint_virtual__/string_caller_1230.dart:6:21: argument label: "Mute Category"',
        'lib/__fork_lint_virtual__/string_caller_1230.dart:7:27: argument label: "Leave the call"',
      ]);

      final DartPipelineResult unresolved = await lintDartFileWithPipeline(
        'lib/__fork_lint_virtual__/string_caller_1230.dart',
        '''
void f(VoiceRunner voice) {
  voice.run(() {}, label: 'start call audio');
}
''',
        null,
        linters: const <String>['string'],
        resolveWithAnalyzer: false,
      );
      expect(unresolved.problemsByLinter['string'], <String>[
        'lib/__fork_lint_virtual__/string_caller_1230.dart:2:27: argument label: "start call audio"',
      ]);
    },
  );

  test(
    'supports target wildcard "*" in ReviewedLintCatalog (tyne-chat/tyne#950)',
    () {
      final ReviewedLintCatalog catalog =
          ReviewedLintCatalog.fromEntries(const <ReviewedLintEntry>[
            ReviewedLintEntry(
              linter: 'string',
              file: 'lib/dev_tools.dart',
              target: '*',
              count: 3,
              reason: 'developer-only debug screen',
            ),
          ]);
      expect(
        lintSource(
          'lib/dev_tools.dart',
          '''
void buildDevTools() {
  const String _emptyMessage = 'Paste JSON';
  Text('Phase:');
  FluxerButton(label: 'Copy', description: _emptyMessage);
}
''',
          null,
          reviewed: catalog,
        ),
        isEmpty,
      );
      expect(catalog.unmatchedEntries('string'), isEmpty);
    },
  );

  test('flags unused i18n-ignore and detects count mismatches', () {
    expect(
      _lint('''
void f() {
  // i18n-ignore: unused comment on non-string statement
  final int value = 42;
}
'''),
      <String>[
        'lib/example.dart:2:1: [unused-ignore] unused `i18n-ignore` directive (no matching string-lint violation suppressed)',
      ],
    );

    final ReviewedLintCatalog catalog =
        ReviewedLintCatalog.fromEntries(const <ReviewedLintEntry>[
          ReviewedLintEntry(
            linter: 'string',
            file: 'lib/strings.dart',
            target: 'Text()',
            count: 2,
            reason: 'expects 2 literal hits',
          ),
        ]);
    expect(
      lintSource(
        'lib/strings.dart',
        "void g() => Text('Only one');",
        null,
        reviewed: catalog,
      ),
      isEmpty,
    );
    expect(catalog.staleDescriptions('string'), hasLength(1));
    expect(
      catalog.staleDescriptions('string').first,
      contains('expected count=2, matched=1'),
    );
  });

  test(
    'ignores directive text inside string literals and honors multi-line block comments',
    () {
      expect(
        _lint('''
void f() {
  const String url = 'https://example.com/?note=i18n-ignore: sample';
  Text('Uncovered label');
  /*
   * i18n-ignore: multi-line block comment covering next line
   */
  Text('Covered label');
}
'''),
        <String>['lib/example.dart:3:8: Text(): "Uncovered label"'],
      );
    },
  );
}
