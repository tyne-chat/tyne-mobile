// Fork: tests the fork adds, kept out of upstream's message_dao_test.dart so that file stays as
// upstream has it.
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/domain/message_poll.dart';

import '../../../helpers/open_test_database.dart';
import '../../../helpers/poll_fixtures.dart';
import 'message_dao_test.dart' hide main;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final String idA = forkUpstream.snowflakeForUtc(
    DateTime.utc(2026, 5, 10, 10),
  );
  final String idB = forkUpstream.snowflakeForUtc(
    DateTime.utc(2026, 5, 10, 11),
  );

  test(
    'updatePersonaAttributes updates cached message persona attributes in SQLite',
    () async {
      final db = openTestDatabase();
      final Message msg1 = forkUpstream
          .msg(idA)
          .copyWith(
            personaId: 'p_target',
            personaName: 'Alice Old',
            personaAvatar: 'a7a7a7a7',
            personaTag: '[Old]',
          );
      final Message msg2 = forkUpstream
          .msg(idB)
          .copyWith(personaId: 'p_other', personaName: 'Bob');
      await db.messageDao.upsertMessage(msg1.toCompanion());
      await db.messageDao.upsertMessage(msg2.toCompanion());

      await db.messageDao.updatePersonaAttributes(
        personaId: 'p_target',
        personaName: 'Alice New',
        personaAvatar: 'a8a8a8a8',
        personaTag: '[New]',
        personaTagIcon: 'c7c7c7c7',
      );

      final Message row1 = Message.fromRow(
        (await db.messageDao.getMessage('ch', idA))!,
      );
      final Message row2 = Message.fromRow(
        (await db.messageDao.getMessage('ch', idB))!,
      );

      expect(row1.personaName, 'Alice New');
      expect(row1.personaAvatar, 'a8a8a8a8');
      expect(row1.personaTag, '[New]');
      expect(row1.personaTagIcon, 'c7c7c7c7');

      // Untargeted persona should remain untouched
      expect(row2.personaName, 'Bob');
      expect(row2.personaAvatar, isNull);
    },
  );

  test(
    'forkUpsertMessagesIfAllowed keeps the results of a poll when a copy comes without them, tyne-chat/tyne#1368',
    () async {
      final db = openTestDatabase();
      Future<MessagePoll?> store(MessagePoll poll) async {
        final Message message = testPollMessage(poll);
        await db.messageDao.forkUpsertMessagesIfAllowed([
          message.toCompanion(),
        ], canPersist: () => true);
        return await db.messageDao.getPoll(message.channelId, message.id);
      }

      final MessagePoll known = testPoll(
        counts: const <int, PollAnswerCount>{
          1: PollAnswerCount(count: 3, voted: true),
        },
      );
      final MessagePoll bare = MessagePoll(
        question: known.question,
        answers: known.answers,
        expiry: known.expiry,
        hasResults: false,
      );
      await store(known);

      final MessagePoll? kept = await store(bare);
      expect(kept?.countFor(1).count, 3);
      expect(kept?.countFor(1).voted, isTrue);

      // A copy with results of its own still replaces them.
      final MessagePoll? newer = await store(
        testPoll(
          counts: const <int, PollAnswerCount>{
            1: PollAnswerCount(count: 5, voted: true),
          },
        ),
      );
      expect(newer?.countFor(1).count, 5);
    },
  );
}
