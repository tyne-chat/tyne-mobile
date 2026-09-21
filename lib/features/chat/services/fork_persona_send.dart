import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/features/chat/domain/cloud_composer_attachments.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/providers/upload/cloud_upload_controller.dart';
import 'package:fluxer_app/features/profile/domain/persona_matcher.dart';
import 'package:fluxer_app/features/profile/providers/persona_providers.dart';
import 'package:fluxer_app/features/ui/ui.dart';
import 'package:fluxer_app/shared/utils/fluxer_haptics.dart';

/// What a composer send goes out as once persona tags and the latched persona
/// are applied. [unlatched] is true when the text was only the `\\` command
/// that clears the active persona: nothing is sent, the composer is cleared.
typedef ForkPersonaSend = ({
  bool unlatched,
  String text,
  Map<String, dynamic>? personaData,
});

ForkPersonaSend forkResolvePersonaSend(
  WidgetRef ref, {
  required String channelId,
  required String baseContent,
}) {
  // Check in-chat unlatch command: "\\" clears active persona latch
  final String trimmed = baseContent.trim();
  if (trimmed == r'\\') {
    final activeState = ref.read(activePersonaProvider);
    if (activeState.isLatched || activeState.activePersonaId != null) {
      ref.read(activePersonaProvider.notifier).unlatch();
      FluxerHaptics.light();
      ref
          .read(toastProvider.notifier)
          .show(const FluxerToast(message: 'Active persona cleared'));
      return (unlatched: true, text: baseContent, personaData: null);
    }
  }

  // Match persona tags or active latched persona
  final personas = ref.read(myPersonasProvider).asData?.value ?? const [];
  final activeState = ref.read(activePersonaProvider);
  final bool hasPendingAttachments = ref.read(
    cloudUploadControllerProvider(
      readAccountUserId(ref),
      channelId,
    ).select((CloudComposerAttachments a) => a.items.isNotEmpty),
  );

  final String? latchedId = activeState.isLatched
      ? activeState.activePersonaId
      : null;
  final MatchResult matchResult = matchPersona(
    baseContent,
    personas,
    latchedId,
    hasPendingAttachments,
    allowEmptyContent: hasPendingAttachments,
  );

  if (matchResult.clearedLatch ||
      (matchResult.wasEscaped && activeState.mode == PersonaMode.last)) {
    ref.read(activePersonaProvider.notifier).unlatch();
  } else if (matchResult.matched && matchResult.persona != null) {
    ref
        .read(activePersonaProvider.notifier)
        .recordUsage(matchResult.persona!.id);
    if (activeState.mode == PersonaMode.last &&
        activeState.activePersonaId != matchResult.persona!.id) {
      ref
          .read(activePersonaProvider.notifier)
          .setActivePersona(matchResult.persona!.id, mode: PersonaMode.last);
    }
  }

  final String finalOutgoingText = matchResult.matched || matchResult.wasEscaped
      ? matchResult.strippedContent
      : baseContent;

  Map<String, dynamic>? personaData;
  if (matchResult.matched && matchResult.persona != null) {
    final p = matchResult.persona!;
    final systemTag = ref.read(systemDisplayTagProvider);
    final String? tagText =
        (systemTag.text != null && systemTag.text!.trim().isNotEmpty)
        ? systemTag.text!.trim()
        : null;
    final String? tagIcon =
        (systemTag.iconUrl != null && systemTag.iconUrl!.trim().isNotEmpty)
        ? systemTag.iconUrl!.trim()
        : null;

    personaData = <String, dynamic>{
      'id': p.id,
      'name': p.name,
      if (p.avatarUrl != null) 'avatar': p.avatarUrl,
      if (p.bannerUrl != null) 'banner': p.bannerUrl,
      if (p.color != null) 'avatar_color': p.color,
      'display_tag_text': ?tagText,
      'system_name': ?tagText,
      'display_tag_icon': ?tagIcon,
      if (p.pronouns != null) 'pronouns': p.pronouns,
      if (p.color != null) 'color': p.color,
      if (p.bio != null) 'bio': p.bio,
    };
  }

  return (unlatched: false, text: finalOutgoingText, personaData: personaData);
}

/// The persona an expression sent on its own (a GIF, a sticker, a favourite
/// meme) goes out as, from the composer's [baseContent] and the latched
/// persona.
Map<String, dynamic>? forkResolveOutgoingPersonaData(
  WidgetRef ref, {
  required String baseContent,
  bool allowEmptyContent = true,
}) {
  final personas = ref.read(myPersonasProvider).asData?.value ?? const [];
  final activeState = ref.read(activePersonaProvider);
  final String channelId = ref.read(chatViewModelProvider).channelId;
  final bool hasPendingAttachments =
      !channelId.isEmpty &&
      ref.read(
        cloudUploadControllerProvider(
          readAccountUserId(ref),
          channelId,
        ).select((CloudComposerAttachments a) => a.items.isNotEmpty),
      );

  final String? latchedId = activeState.isLatched
      ? activeState.activePersonaId
      : null;
  final MatchResult matchResult = matchPersona(
    baseContent,
    personas,
    latchedId,
    hasPendingAttachments,
    allowEmptyContent: allowEmptyContent,
  );

  if (matchResult.clearedLatch ||
      (matchResult.wasEscaped && activeState.mode == PersonaMode.last)) {
    ref.read(activePersonaProvider.notifier).unlatch();
  } else if (matchResult.matched && matchResult.persona != null) {
    ref
        .read(activePersonaProvider.notifier)
        .recordUsage(matchResult.persona!.id);
    if (activeState.mode == PersonaMode.last &&
        activeState.activePersonaId != matchResult.persona!.id) {
      ref
          .read(activePersonaProvider.notifier)
          .setActivePersona(matchResult.persona!.id, mode: PersonaMode.last);
    }
  }

  if (matchResult.matched && matchResult.persona != null) {
    final p = matchResult.persona!;
    final systemTag = ref.read(systemDisplayTagProvider);
    final String? tagText =
        (systemTag.text != null && systemTag.text!.trim().isNotEmpty)
        ? systemTag.text!.trim()
        : null;
    final String? tagIcon =
        (systemTag.iconUrl != null && systemTag.iconUrl!.trim().isNotEmpty)
        ? systemTag.iconUrl!.trim()
        : null;

    return <String, dynamic>{
      'id': p.id,
      'name': p.name,
      if (p.avatarUrl != null) 'avatar': p.avatarUrl,
      if (p.bannerUrl != null) 'banner': p.bannerUrl,
      if (p.color != null) 'avatar_color': p.color,
      'display_tag_text': ?tagText,
      'system_name': ?tagText,
      'display_tag_icon': ?tagIcon,
      if (p.pronouns != null) 'pronouns': p.pronouns,
      if (p.color != null) 'color': p.color,
      if (p.bio != null) 'bio': p.bio,
    };
  }
  return null;
}
