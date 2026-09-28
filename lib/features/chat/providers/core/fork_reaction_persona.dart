import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/features/chat/data/persona_emoji_usage_store.dart';
import 'package:fluxer_app/features/chat/providers/core/view_model_context.dart';
import 'package:fluxer_app/features/chat/providers/pickers/emoji_picker_provider.dart';
import 'package:fluxer_app/features/profile/domain/persona_matcher.dart';
import 'package:fluxer_app/features/profile/providers/persona_providers.dart';
import 'package:fluxer_app/shared/utils/emoji/emoji_registry.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

/// Who a reaction goes out as: the persona whose signature emoji it is, the
/// persona the composer's tags name, the latched persona, or null for the
/// account.
String? forkResolveEffectiveReactionPersona(
  ViewModelContext ctx, {
  required String emoji,
  String? emojiId,
}) {
  final personas = ctx.ref.read(myPersonasProvider).asData?.value ?? const [];
  if (personas.isEmpty) {
    return null;
  }

  // 1. Signature emoji match across all personas
  for (final persona in personas) {
    for (final sig in persona.signatureEmojis) {
      if (sig.matches(emojiName: emoji, emojiId: emojiId)) {
        return persona.id;
      }
    }
  }

  // 2. Composer proxy tag match
  final composerText = ctx.state.messageText;
  final activeState = ctx.ref.read(activePersonaProvider);
  final String? latchedId = activeState.isLatched
      ? activeState.activePersonaId
      : null;
  final preview = previewPersona(composerText, personas, latchedId, false);
  if (preview.isFromTag && preview.persona != null) {
    return preview.persona!.id;
  }

  // 3. Active latched persona
  if (activeState.isLatched && activeState.activePersonaId != null) {
    return activeState.activePersonaId;
  }

  // 4. Default: root account
  return null;
}

// Fork: upstream counts the reaction emoji globally; the persona it was used
// as keeps its own count.
Future<void> forkTrackPersonaReactionUsage(
  Ref ref,
  String emoji,
  String? emojiId,
  String personaId,
) async {
  final String key;
  if (emojiId != null) {
    final row = await ref
        .read(fluxerDatabaseProvider)
        .guildEmojiDao
        .getById(emojiId);
    final guildId = row?.guildId ?? '';
    key = 'custom:$guildId:$emojiId';
  } else {
    final name = EmojiRegistry.entryBySurrogates(emoji)?.primaryName;
    key = name != null ? 'unicode:$name' : 'unicode:$emoji';
  }
  await PersonaEmojiUsageStore.trackUsage(key, personaId);
  ref.invalidate(rankedEmojiUsageKeysForPersonaProvider);
}
