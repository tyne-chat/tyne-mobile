import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/fork_lint/engine.dart';

// Fork: `emoji-glyph-tap` reports a gesture on an emoji glyph in a fork test:
// the glyph takes no hits until its asset load settles, so the tap's hit check
// fails under load (tyne-chat/tyne#1165, #1202).

const String _rule = 'emoji-glyph-tap';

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
  safetyRules: const <String>{_rule},
).problems;

String _test(String body) =>
    '''
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('t', (WidgetTester tester) async {
$body
  });
}
''';

void main() {
  test('emoji_glyph_tap.dart.fixture: gestures on glyphs, not on buttons', () {
    final String fixture = File(
      'tool/fork_lint/fixtures/emoji_glyph_tap.dart.fixture',
    ).readAsStringSync();
    final Set<int> marked = _marked(fixture);
    expect(marked, hasLength(22));

    final List<String> problems = _lint(
      'test/features/chat/glyph_fork_test.dart',
      fixture,
    );
    expect(_lines(problems), hasLength(marked.length));
    expect(_lines(problems).toSet(), marked);
    expect(problems.first, contains('[emoji-glyph-tap]'));
    expect(problems.first, contains('`UnicodeEmojiWidget`'));
    expect(problems.first, contains('tyne-chat/tyne#1202'));

    expect(
      _lines(_lint('test/tool/fork_glyph_test.dart', fixture)).toSet(),
      marked,
    );

    // Upstream's tests and the app's code are not checked.
    expect(_lint('test/features/chat/glyph_test.dart', fixture), isEmpty);
    expect(_lint('lib/features/chat/glyph_fork_test.dart', fixture), isEmpty);
  });

  test('the fixed tests of tyne-chat/tyne#1165 and #1202 pass', () {
    const String widgets = 'test/features/chat/presentation/widgets';
    for (final String file in <String>[
      '$widgets/messages/message_list_sheet_reanchor_fork_test.dart',
      '$widgets/channel/channel_chat_content_fork_test.dart',
    ]) {
      expect(_lint(file, File(file).readAsStringSync()), isEmpty, reason: file);
    }
  });

  test('each gesture that checks its hit is reported', () {
    for (final String gesture in <String>[
      'tap(g)',
      'longPress(g)',
      'press(g)',
      'drag(g, const Offset(0, 10))',
      'fling(g, const Offset(0, 10), 100)',
      'timedDrag(g, const Offset(0, 10), const Duration(seconds: 1))',
    ]) {
      final String source = _test('''
    final Finder g = find.byType(UnicodeEmojiWidget);
    await tester.$gesture;
''');
      expect(
        _lint('test/a_fork_test.dart', source),
        hasLength(1),
        reason: gesture,
      );
    }
  });

  test('a variable declared in another block does not leak', () {
    const String source = '''
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a', (WidgetTester tester) async {
    final Finder g = find.byType(QuickReactionGlyph);
    expect(g, findsWidgets);
  });
  testWidgets('b', (WidgetTester tester) async {
    await tester.tap(g);
  });
  testWidgets('c', (WidgetTester tester) async {
    if (true) {
      final Finder h = find.byType(QuickReactionGlyph);
      expect(h, findsWidgets);
    }
    final Finder h = find.byType(QuickReactionRow);
    await tester.tap(h);
  });
}
''';
    expect(_lint('test/a_fork_test.dart', source), isEmpty);
  });

  test('a variable declared later in the block is not followed', () {
    final String source = _test('''
    await tester.tap(g);
    final Finder g = find.byType(QuickReactionGlyph);
''');
    expect(_lint('test/a_fork_test.dart', source), isEmpty);
  });

  test('glyphs in a closure in a loop and a try are reported', () {
    final String source = _test('''
    final Finder g = find.byType(SpriteEmoji);
    for (final int i in <int>[1, 2]) {
      try {
        await tester.runAsync(() async {
          await tester.tap(g.at(i));
        });
      } catch (_) {}
    }
''');
    expect(_lint('test/a_fork_test.dart', source), hasLength(1));
  });

  test('a suppression with the rule and a reason is honoured', () {
    final String source = _test('''
    // safety-lint-ignore[emoji-glyph-tap]: the glyph is loaded synchronously here.
    await tester.tap(find.byType(QuickReactionGlyph).first);
''');
    expect(_lint('test/a_fork_test.dart', source), isEmpty);
  });

  test('recursive helpers stop', () {
    const String source = '''
import 'package:flutter_test/flutter_test.dart';

Finder loop() => loop();

void main() {
  testWidgets('t', (WidgetTester tester) async {
    Finder f = find.byType(Text);
    f = f.first;
    await tester.tap(loop());
    await tester.tap(f);
  });
}
''';
    expect(_lint('test/a_fork_test.dart', source), isEmpty);
  });
}
