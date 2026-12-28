// Fork: tyne-chat/tyne#1402, #1410, #1411. What a message of mine shows while
// edits of it wait for their answers: my newest unanswered edit, on top of what
// the server last said. Once an edit is answered or refused, the newest text the
// server has told of shows, whichever of a page, an answer and the gateway's news
// came last.
@Tags(['slow'])
library;

import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fork_held_server.dart';
import '../../../../helpers/fork_late_answer_harness.dart';
import '../../../../helpers/fork_message_gap_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late HeldScene held;

  setUp(() async {
    held = await HeldScene.create();
  });

  Future<void> news(Map<String, Object?> copy) =>
      lateAnswerGatewayUpdate(held.scene, copy);

  Future<String?> storedText() async =>
      (await lateAnswerStored(held.scene, HeldScene.messageId))?.content;

  // Versions as the server sends them, and none, as from a Fluxer server.
  for (final bool versions in <bool>[true, false]) {
    int? version(int number) => versions ? number : null;

    group(versions ? 'with versions,' : 'without versions,', () {
      test('two quick edits are refused: the text from before both comes '
          'back', () async {
        await held.open(held.copy('from before', version: version(1)));
        final (HeldCall first, Future<void> firstDone) = await held.edit(
          'first edit',
        );
        final (HeldCall second, Future<void> secondDone) = await held.edit(
          'second edit',
        );
        first.refuse();
        await held.settle(firstDone);
        expect(held.shown!.content, 'second edit');
        second.refuse();
        await held.settle(secondDone);
        expect(held.shown!.content, 'from before');
        expect(held.shown!.editedTimestamp, isNull);
      });

      test('a refused edit gives way to a newer text from elsewhere', () async {
        await held.open(held.copy('from before', version: version(1)));
        final (HeldCall mine, Future<void> done) = await held.edit('my edit');
        await news(
          held.copy('from my computer', edited: 3, version: version(2)),
        );
        expect(held.shown!.content, 'my edit', reason: 'not answered yet');
        mine.refuse();
        await held.settle(done);
        expect(held.shown!.content, 'from my computer');
        expect(held.shown!.editedTimestamp!.minute, 3);
      });

      test('so it does when a page brought the newer text', () async {
        await held.open(held.copy('from before', version: version(1)));
        final (HeldCall mine, Future<void> done) = await held.edit('my edit');
        final (HeldCall page, Future<void> pageDone) = await held.reload();
        page.answer(
          held.page(
            held.copy('from my computer', edited: 3, version: version(2)),
          ),
        );
        await held.settle(pageDone);
        expect(held.shown!.content, 'my edit', reason: 'not answered yet');
        mine.refuse();
        await held.settle(done);
        expect(held.shown!.content, 'from my computer');
      });

      test('a page as new as the answer does not get my edit laid over '
          'it', () async {
        await held.open(held.copy('from before', version: version(1)));
        final (HeldCall mine, Future<void> done) = await held.edit('my edit');
        await news(held.copy('my edit', edited: 2, version: version(2)));
        await news(
          held.copy('from my computer', edited: 3, version: version(3)),
        );
        final (HeldCall page, Future<void> pageDone) = await held.reload();
        mine.answer(held.copy('my edit', edited: 2, version: version(2)));
        await held.settle(done);
        page.answer(
          held.page(
            held.copy('from my computer', edited: 3, version: version(3)),
          ),
        );
        await held.settle(pageDone);
        expect(held.shown!.content, 'from my computer');
        expect(await storedText(), 'from my computer');
      });

      test('an answer that comes after a newer text leaves it', () async {
        await held.open(held.copy('from before', version: version(1)));
        final (HeldCall mine, Future<void> done) = await held.edit('my edit');
        await news(held.copy('my edit', edited: 2, version: version(2)));
        await news(
          held.copy('from my computer', edited: 3, version: version(3)),
        );
        mine.answer(held.copy('my edit', edited: 2, version: version(2)));
        await held.settle(done);
        expect(held.shown!.content, 'from my computer');
        expect(await storedText(), 'from my computer');
      });

      test('a page from before the edit does not undo its answer', () async {
        await held.open(held.copy('from before', version: version(1)));
        final (HeldCall page, Future<void> pageDone) = await held.reload();
        final (HeldCall mine, Future<void> done) = await held.edit('my edit');
        mine.answer(held.copy('my edit', edited: 2, version: version(2)));
        await held.settle(done);
        page.answer(held.page(held.copy('from before', version: version(1))));
        await held.settle(pageDone);
        expect(held.shown!.content, 'my edit');
        expect(held.shown!.editedTimestamp!.minute, 2);
      });

      test('an earlier edit answered last does not show again', () async {
        await held.open(held.copy('from before', version: version(1)));
        final (HeldCall first, Future<void> firstDone) = await held.edit(
          'first edit',
        );
        final (HeldCall second, Future<void> secondDone) = await held.edit(
          'second edit',
        );
        second.answer(held.copy('second edit', edited: 3, version: version(3)));
        await held.settle(secondDone);
        expect(held.shown!.content, 'second edit');
        first.answer(held.copy('first edit', edited: 2, version: version(2)));
        await held.settle(firstDone);
        expect(held.shown!.content, 'second edit');
        expect(await storedText(), 'second edit');
      });

      test('nor does it with a page, before it is answered', () async {
        await held.open(held.copy('from before', version: version(1)));
        final (HeldCall page, Future<void> pageDone) = await held.reload();
        final (HeldCall first, Future<void> firstDone) = await held.edit(
          'first edit',
        );
        final (HeldCall second, Future<void> secondDone) = await held.edit(
          'second edit',
        );
        second.answer(held.copy('second edit', edited: 2, version: version(2)));
        await held.settle(secondDone);
        page.answer(held.page(held.copy('from before', version: version(1))));
        await held.settle(pageDone);
        expect(held.shown!.content, 'second edit');
        first.refuse();
        await held.settle(firstDone);
        expect(held.shown!.content, 'second edit');
      });

      test('what an earlier edit brought shows under the later one', () async {
        await held.open(held.copy('from before', version: version(1)));
        final (HeldCall first, Future<void> firstDone) = await held.edit(
          'first edit',
        );
        final (HeldCall second, Future<void> secondDone) = await held.edit(
          'second edit',
        );
        first.answer(
          held.copy(
            'first edit',
            edited: 2,
            version: version(2),
            withEmbed: true,
          ),
        );
        await held.settle(firstDone);
        expect(held.shown!.content, 'second edit');
        expect(held.shown!.embeds, hasLength(1));
        second.refuse();
        await held.settle(secondDone);
        expect(held.shown!.content, 'first edit');
        expect(held.shown!.editedTimestamp!.minute, 2);
        expect(held.shown!.embeds, hasLength(1));
      });

      test('an edit refused while another channel is open is gone on the way '
          'back', () async {
        await held.open(held.copy('from before', version: version(1)));
        final (HeldCall mine, Future<void> done) = await held.edit('my edit');
        await held.settle(
          held.scene.notifier.switchChannel(kGapOtherChannelId),
        );
        mine.refuse();
        await held.settle(done);
        final int before = held.server.calls.length;
        final Future<void> back = held.scene.notifier.switchChannel(
          kGapChannelId,
        );
        await held.settle(back.timeout(Duration.zero, onTimeout: () {}));
        expect(held.shown?.content, 'from before');
        for (final HeldCall call in held.server.calls.skip(before)) {
          call.answer(held.page(held.copy('from before', version: version(1))));
        }
        await held.settle(back);
        expect(held.shown!.content, 'from before');
      });
    });
  }

  test('news of the send that comes last does not bring the first text '
      'back', () async {
    await held.open(held.copy('edited', edited: 2, version: 2));
    final (HeldCall page, Future<void> done) = await held.reload();
    await lateAnswerGatewayCreate(held.scene, held.copy('as sent', version: 1));
    // Deleted meanwhile. The page cannot say that: it may have been read before the message was sent.
    page.answer(held.page(null));
    await held.settle(done);
    expect(held.shown?.content, 'edited');
  });

  test('an embed that comes while my edit waits shows, and my text stays '
      'on top', () async {
    await held.open(held.copy('from before', version: 1));
    final (HeldCall mine, Future<void> done) = await held.edit('my edit');
    await news(held.copy('from before', version: 2, withEmbed: true));
    expect(held.shown!.content, 'my edit');
    expect(held.shown!.embeds, hasLength(1));
    mine.refuse();
    await held.settle(done);
    expect(held.shown!.content, 'from before');
    expect(held.shown!.editedTimestamp, isNull);
    expect(held.shown!.embeds, hasLength(1));
  });
}
