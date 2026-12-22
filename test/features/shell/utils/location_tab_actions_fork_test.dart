// Fork (tyne-chat/tyne#1310): the link a message opens in a background tab when it is in a DM or in a
// thread of one, which have no community id.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' hide Message;
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/shell/utils/location_tab_actions.dart';
import 'package:fluxer_app/features/threads/fork_dm_threads/dm_threads.dart';

import '../../../helpers/open_test_database.dart';

Message _messageIn(String channelId) => Message(
  id: 'message-1',
  channelId: channelId,
  authorId: 'other',
  authorName: 'other',
  content: 'hello',
  timestamp: DateTime.utc(2026, 12, 22),
);

void main() {
  late ProviderContainer container;

  setUp(() async {
    final FluxerDatabase db = openTestDatabase();
    for (final (String id, String guildId) in <(String, String)>[
      ('dm-thread', forkDmThreadGuildKey),
      ('community-channel', 'guild-1'),
    ]) {
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(id: id, guildId: guildId, name: id),
      );
    }
    container = ProviderContainer(
      overrides: [fluxerDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(() async {
      container.dispose();
      await db.close();
    });
  });

  test('a message in a thread of a DM opens in the DMs', () async {
    expect(
      await messageTabRoute(container, _messageIn('dm-thread')),
      '/channels/@me/dm-thread/message-1',
    );
  });

  test('a mention in a DM, listed with an empty community id, opens in the '
      'DMs', () async {
    expect(
      await messageTabRoute(container, _messageIn('dm-1'), guildId: ''),
      '/channels/@me/dm-1/message-1',
    );
  });

  test('a message in a community keeps its community', () async {
    expect(
      await messageTabRoute(container, _messageIn('community-channel')),
      '/channels/guild-1/community-channel/message-1',
    );
  });
}
