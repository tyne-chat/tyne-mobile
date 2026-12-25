// Fork: the persona badge and the server command's chip in upstream's author line
// (MessageAuthorLine): the name is never shortened for the badge, and the timestamp stays where it is
// without one, beside the name (tyne-chat/tyne#1351, #1362).
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/messages/author/message_author_line.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/messages/message_item.dart';
import 'package:fluxer_app/features/guild_commands/presentation/guild_command_chip.dart';
import 'package:fluxer_app/features/settings/providers/preferences/chat_preferences_provider.dart';
import 'package:fluxer_app/features/ui/badge/fluxer_user_tag.dart';
import 'package:fluxer_dart/constants.dart';
import 'package:fluxer_dart/export.dart';

import '../../../../../helpers/message_item_test_overrides.dart';
import '../../../../../helpers/open_test_database.dart';
import 'message_item_cozy_test.dart' hide main;

const MessageRenderSettings _settings = MessageRenderSettings(
  activeGuildId: null,
  renderEmbeds: false,
  renderReactions: false,
  inlineAttachmentMedia: false,
  renderSpoilers: RenderSpoilers.onClick,
  revealSpoilers: false,
  chatPreferences: ChatPreferencesState(),
  messageGroupSpacing: 16,
);

/// The app's own font, so that text has its real width; the test font draws every glyph as a square of
/// the same size.
Future<void> _loadAppFont() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final FontLoader sans = FontLoader('IBMPlexSans');
  for (final String weight in <String>['Regular', 'Medium', 'SemiBold']) {
    sans.addFont(rootBundle.load('assets/fonts/IBMPlexSans-$weight.ttf'));
  }
  await sans.load();
}

Message _message(
  String name, {
  String? tag,
  String? commandName,
  bool persona = true,
  int flags = 0,
}) => Message(
  id: '3',
  channelId: 'c1',
  authorId: '123456789012345678',
  authorName: persona ? 'Account' : name,
  content: 'hello world',
  timestamp: DateTime(2026, 1, 1, 12),
  flags: flags,
  personaId: persona ? '555' : null,
  personaName: persona ? name : null,
  personaTag: tag,
  commandId: commandName == null ? null : '777',
  commandGuildId: commandName == null ? null : 'g1',
  commandName: commandName,
);

Future<void> _pumpRow(WidgetTester tester, Message message) async {
  await tester.binding.setSurfaceSize(const Size(420, 640));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    forkUpstream.app(MessageItem(message: message, renderSettings: _settings)),
  );
  await tester.pump();
}

Finder get _timestamp => find.textContaining('12:00');
Rect _line(WidgetTester tester) =>
    tester.getRect(find.byType(MessageAuthorLine));
double _lineWidth(WidgetTester tester) => tester
    .renderObject<RenderBox>(find.byType(MessageAuthorLine))
    .constraints
    .maxWidth;
double _bottom(WidgetTester tester, Finder finder) =>
    tester.getRect(finder).bottom;
bool _cut(WidgetTester tester, Finder name) =>
    tester.renderObject<RenderParagraph>(name).didExceedMaxLines;

void main() {
  setUpAll(_loadAppFont);

  setUp(() {
    forkUpstream.setDatabase(openTestDatabase());
  });

  messageItemTestWidgets('a short name has its tag and timestamp beside it', (
    WidgetTester tester,
  ) async {
    await _pumpRow(tester, _message('Luna', tag: 'Host'));
    final Rect name = tester.getRect(find.text('Luna'));
    final Rect tag = tester.getRect(find.byType(FluxerUserTag));
    final Rect stamp = tester.getRect(_timestamp);
    expect(tag.left, moreOrLessEquals(name.right + 5.6, epsilon: 0.5));
    expect(stamp.left, greaterThan(tag.right));
    expect(stamp.top, lessThan(name.bottom));
  });

  messageItemTestWidgets('a name that fills the line has no tag', (
    WidgetTester tester,
  ) async {
    await _pumpRow(tester, _message('A' * 80, tag: 'Host'));
    expect(find.byType(FluxerUserTag), findsNothing);
    final Rect name = tester.getRect(find.textContaining('AAAA'));
    final Rect stamp = tester.getRect(_timestamp);
    expect(name.right, lessThanOrEqualTo(stamp.left));
    expect(stamp.top, lessThan(name.bottom));
    expect(stamp.right, lessThanOrEqualTo(_line(tester).right));
  });

  messageItemTestWidgets(
    'a tag without room beside the timestamp is left out, and the name is whole',
    (WidgetTester tester) async {
      await _pumpRow(tester, _message('A', tag: 'Host'));
      final double glyph = tester.getSize(find.text('A')).width;
      final double stamp = tester.getSize(_timestamp).width;
      final String long = 'A' * ((_lineWidth(tester) - stamp - 10) ~/ glyph);
      await _pumpRow(tester, _message(long, tag: 'Host'));
      final Finder name = find.text(long);
      expect(_cut(tester, name), isFalse);
      expect(find.byType(FluxerUserTag), findsNothing);
      expect(tester.getRect(_timestamp).top, lessThan(_bottom(tester, name)));
    },
  );

  messageItemTestWidgets(
    'a name that leaves the timestamp no room is cut for it alone, without a tag',
    (WidgetTester tester) async {
      await _pumpRow(tester, _message('A', tag: 'Host'));
      final double glyph = tester.getSize(find.text('A')).width;
      final double stamp = tester.getSize(_timestamp).width;
      final double width = _lineWidth(tester);
      final String long = 'A' * ((width - stamp - 7.2) / glyph).ceil();
      await _pumpRow(tester, _message(long, tag: 'Host'));
      final Finder name = find.text(long);
      expect(_cut(tester, name), isTrue);
      expect(find.byType(FluxerUserTag), findsNothing);
      final Rect nameRect = tester.getRect(name);
      final Rect stampRect = tester.getRect(_timestamp);
      expect(stampRect.top, lessThan(nameRect.bottom));
      expect(stampRect.left, moreOrLessEquals(nameRect.right + 7.2));
    },
  );

  // With the app's own font, at every length of a name: the badge neither moves
  // the timestamp nor shortens the name, compared with the account's own row.
  // A short tag as well: it still fits beside a name that a long one does not
  // (tyne-chat/tyne#1362).
  for (final (:String label, :String tag, :double textScale, :int flags)
      in <({String label, String tag, double textScale, int flags})>[
        (
          label: 'at the normal text size',
          tag: 'The Constellation',
          textScale: 1,
          flags: 0,
        ),
        (label: 'with a short tag', tag: 'Host', textScale: 1, flags: 0),
        (
          label: 'with large text',
          tag: 'The Constellation',
          textScale: 1.4,
          flags: 0,
        ),
        (
          label: 'on a silent message',
          tag: 'The Constellation',
          textScale: 1,
          flags: MessageFlagBits.suppressNotifications,
        ),
      ]) {
    messageItemTestWidgets('the badge gives way to the timestamp $label', (
      WidgetTester tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      const String letters =
          'Willow-and-the-Quiet-Moonlit-Orchard-Beyond-the-Hills';
      int shown = 0;
      int leftOut = 0;
      int cut = 0;
      for (int length = 1; length <= letters.length; length += 1) {
        final String text = letters.substring(0, length);
        final Finder name = find.text(text);
        await _pumpRow(tester, _message(text, persona: false, flags: flags));
        final double nameWidth = tester.getSize(name).width;
        final Offset stamp = tester.getTopLeft(_timestamp);
        final bool nameCut = _cut(tester, name);
        expect(stamp.dy, lessThan(_bottom(tester, name)), reason: text);

        await _pumpRow(tester, _message(text, tag: tag, flags: flags));
        expect(tester.getSize(name).width, nameWidth, reason: text);
        expect(tester.getTopLeft(_timestamp).dy, stamp.dy, reason: text);
        final bool hasTag = find.byType(FluxerUserTag).evaluate().isNotEmpty;
        shown += hasTag ? 1 : 0;
        leftOut += !hasTag && !nameCut ? 1 : 0;
        cut += nameCut ? 1 : 0;
      }
      expect(shown, greaterThan(0));
      expect(leftOut, greaterThan(0));
      expect(cut, greaterThan(0));
    });
  }

  messageItemTestWidgets('a long command chip stays inside the row', (
    WidgetTester tester,
  ) async {
    await _pumpRow(
      tester,
      _message('Luna', tag: 'Host', commandName: 'c' * 60),
    );
    final Rect chip = tester.getRect(find.byType(GuildCommandChip));
    expect(chip.right, lessThanOrEqualTo(420 - 16));
  });
}
