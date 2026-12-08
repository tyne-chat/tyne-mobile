import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/features/chat/data/persona_emoji_usage_store.dart';
import 'package:fluxer_app/features/chat/providers/pickers/emoji_picker_provider.dart';
import 'package:fluxer_app/features/chat/providers/pickers/sent_expression_usage_provider.dart';
import 'package:fluxer_app/shared/utils/emoji/emoji_registry.dart';

/// Fork: a persona's emoji use, counted where upstream counts the account's
/// ([SentExpressionUsage], fluxerapp/flutter_client eeb9078d10): from the
/// content of a message sent as the persona, and from a reaction the persona
/// adds, with upstream's keys. Picking an emoji counts nothing, so one picked
/// and deleted again does not count, and one typed does (tyne-chat/tyne#1178).
final Provider<ForkPersonaSentEmojiUsage> forkPersonaSentEmojiUsageProvider =
    Provider<ForkPersonaSentEmojiUsage>(ForkPersonaSentEmojiUsage.new);

class ForkPersonaSentEmojiUsage {
  ForkPersonaSentEmojiUsage(this._ref);

  final Ref _ref;

  /// Counts every emoji in [content] for [personaId], as
  /// [SentExpressionUsage.recordMessage] does for the account. Nothing
  /// without a persona.
  Future<void> recordMessage({
    required String content,
    required String? personaId,
  }) async {
    if (!_isPersona(personaId) || content.isEmpty) {
      return;
    }
    await EmojiRegistry.ensureLoaded();
    final SentMessageEmojis emojis = sentMessageEmojis(content);
    final List<String?> customKeys = await Future.wait(
      emojis.customEmojiIds.map(_customEmojiUsageKey),
    );
    await _track(personaId!, <String>[
      ...customKeys.nonNulls,
      ...emojis.unicodeUsageKeys,
    ]);
  }

  /// Counts a reaction [personaId] adds, as
  /// [SentExpressionUsage.recordReaction] does for the account.
  Future<void> recordReaction({
    required String name,
    required String? personaId,
    String? emojiId,
  }) async {
    if (!_isPersona(personaId)) {
      return;
    }
    final String? key;
    if (emojiId != null && emojiId.isNotEmpty) {
      key = await _customEmojiUsageKey(emojiId);
    } else {
      await EmojiRegistry.ensureLoaded();
      key = unicodeEmojiUsageKeyForSurrogates(name);
    }
    if (key == null) {
      return;
    }
    await _track(personaId!, <String>[key]);
  }

  static bool _isPersona(String? personaId) =>
      personaId != null && personaId.isNotEmpty && personaId != '0';

  // As upstream's SentExpressionUsage._customEmojiUsageKey.
  Future<String?> _customEmojiUsageKey(String emojiId) async {
    if (!_ref.mounted) {
      return null;
    }
    final GuildEmoji? row = await _ref
        .read(fluxerDatabaseProvider)
        .guildEmojiDao
        .getById(emojiId);
    return row == null
        ? null
        : customEmojiFavoriteKey(GuildEmojiEntry.fromRow(row));
  }

  Future<void> _track(String personaId, List<String> keys) async {
    if (keys.isEmpty) {
      return;
    }
    await PersonaEmojiUsageStore.trackUsages(keys, personaId);
    if (_ref.mounted) {
      _ref.invalidate(rankedEmojiUsageKeysForPersonaProvider);
    }
  }
}
