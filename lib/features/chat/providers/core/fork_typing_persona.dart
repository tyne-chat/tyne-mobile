import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/features/chat/providers/upload/cloud_upload_controller.dart';
import 'package:fluxer_app/features/profile/domain/persona_matcher.dart';
import 'package:fluxer_app/features/profile/providers/persona_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

/// Who typing `text` shows as (tyne-chat/tyne#136): `personaData` is the
/// persona, null for the account. `holdBack` is true while the text may still
/// become another persona's tag, when nothing is said about who is typing.
typedef ForkTypingPersona = ({
  bool holdBack,
  Map<String, dynamic>? personaData,
});

ForkTypingPersona forkTypingPersona(Ref ref, String channelId, String text) {
  Map<String, dynamic>? personaData;
  final personas = ref.read(myPersonasProvider).asData?.value ?? const [];
  if (personas.isNotEmpty) {
    final activeState = ref.read(activePersonaProvider);
    final String? latchedId = activeState.isLatched
        ? activeState.activePersonaId
        : null;
    final bool hasPendingAttachments = ref
        .read(cloudUploadControllerProvider(readAccountUserId(ref), channelId))
        .items
        .isNotEmpty;
    final PreviewResult preview = previewPersona(
      text,
      personas,
      latchedId,
      hasPendingAttachments,
    );
    // Fork: the text may still become another persona's tag. Until it is one
    // or stops looking like one, neither the signals nor the typing notice
    // say who is typing.
    if (isUnfinishedPersonaTag(text, personas, preview.persona?.id)) {
      return (holdBack: true, personaData: null);
    }
    if (preview.persona != null) {
      final p = preview.persona!;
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
        'avatar': ?p.avatarHash,
        'banner': ?p.bannerHash,
        'avatar_color': ?p.color,
        'display_tag_text': ?tagText,
        'display_tag_icon': ?tagIcon,
        'pronouns': ?p.pronouns,
        'color': ?p.color,
        'bio': ?p.bio,
      };
    }
  }
  return (holdBack: false, personaData: personaData);
}
