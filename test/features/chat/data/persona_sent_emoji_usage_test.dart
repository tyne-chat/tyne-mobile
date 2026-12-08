import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/features/chat/data/persona_emoji_usage_store.dart';
import 'package:fluxer_app/features/chat/data/persona_sent_emoji_usage.dart';
import 'package:fluxer_app/shared/utils/emoji/emoji_registry.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/open_test_database.dart';

// A persona's emoji use counts when its message or reaction is sent, with the
// keys upstream's SentExpressionUsage gives the account (tyne-chat/tyne#1178).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FluxerDatabase db;
  late ProviderContainer container;
  late ForkPersonaSentEmojiUsage usage;

  String surrogates(String name) => EmojiRegistry.entryByName(name)!.surrogates;

  setUpAll(EmojiRegistry.preload);

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    db = openTestDatabase();
    await db
        .into(db.guildEmojis)
        .insert(
          GuildEmojisCompanion.insert(id: '111', guildId: 'g1', name: 'blob'),
        );
    container = ProviderContainer(
      overrides: [fluxerDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    usage = container.read(forkPersonaSentEmojiUsageProvider);
  });

  group('a message sent as a persona', () {
    test(
      'counts each emoji it holds, typed or picked, custom or not',
      () async {
        await usage.recordMessage(
          content: 'hi :fire: ${surrogates('heart')} <:blob:111>',
          personaId: 'fox',
        );

        expect(
          (await PersonaEmojiUsageStore.getRankedKeys('fox')).toSet(),
          <String>{'unicode:fire', 'unicode:heart', 'custom:g1:111'},
        );
      },
    );

    test('counts an emoji used twice twice', () async {
      await usage.recordMessage(content: ':fire:', personaId: 'fox');
      await usage.recordMessage(content: ':heart: :heart:', personaId: 'fox');

      expect(await PersonaEmojiUsageStore.getRankedKeys('fox'), <String>[
        'unicode:heart',
        'unicode:fire',
      ]);
    });

    test('ignores code, as upstream does', () async {
      await usage.recordMessage(
        content: '`:fire:` and ```\n:heart:\n```',
        personaId: 'fox',
      );

      expect(await PersonaEmojiUsageStore.getRankedKeys('fox'), isEmpty);
    });

    test('counts nothing for a custom emoji it cannot find', () async {
      await usage.recordMessage(content: '<:gone:999>', personaId: 'fox');

      expect(await PersonaEmojiUsageStore.getRankedKeys('fox'), isEmpty);
    });

    test('counts nothing without a persona', () async {
      await usage.recordMessage(content: ':fire:', personaId: null);
      await usage.recordMessage(content: ':fire:', personaId: '0');
      await usage.recordReaction(name: surrogates('fire'), personaId: null);

      final SharedPreferences prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('fluxer_persona_emoji_usage'), isNull);
    });

    test('loses no use when two are recorded at once', () async {
      await Future.wait(<Future<void>>[
        usage.recordMessage(content: ':fire:', personaId: 'fox'),
        usage.recordMessage(content: ':heart:', personaId: 'fox'),
        usage.recordMessage(content: ':heart:', personaId: 'fox'),
      ]);

      expect(await PersonaEmojiUsageStore.getRankedKeys('fox'), <String>[
        'unicode:heart',
        'unicode:fire',
      ]);
    });
  });

  group('a reaction a persona adds', () {
    test('counts a unicode emoji by its name', () async {
      await usage.recordReaction(name: surrogates('fire'), personaId: 'fox');

      expect(await PersonaEmojiUsageStore.getRankedKeys('fox'), <String>[
        'unicode:fire',
      ]);
    });

    test('counts a custom emoji by its community and id', () async {
      await usage.recordReaction(
        name: 'blob',
        emojiId: '111',
        personaId: 'fox',
      );

      expect(await PersonaEmojiUsageStore.getRankedKeys('fox'), <String>[
        'custom:g1:111',
      ]);
    });

    test('counts nothing for a custom emoji it cannot find', () async {
      await usage.recordReaction(
        name: 'gone',
        emojiId: '999',
        personaId: 'fox',
      );

      expect(await PersonaEmojiUsageStore.getRankedKeys('fox'), isEmpty);
    });
  });
}
