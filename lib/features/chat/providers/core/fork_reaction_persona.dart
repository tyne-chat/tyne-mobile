import 'package:fluxer_app/features/chat/providers/core/view_model_context.dart';
import 'package:fluxer_app/features/profile/domain/persona_matcher.dart';
import 'package:fluxer_app/features/profile/providers/persona_providers.dart';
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
  final String? latchedId = activeState.latchedIdFor(ctx.state.channelId);
  final preview = previewPersona(
    composerText,
    personas,
    latchedId,
    hasAttachments: false,
  );
  if (preview.isFromTag && preview.persona != null) {
    return preview.persona!.id;
  }

  // 3. The persona selected for this channel
  if (latchedId != null) {
    return latchedId;
  }

  // 4. Default: root account
  return null;
}
