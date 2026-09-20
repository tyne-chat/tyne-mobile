import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/features/chat/providers/upload/cloud_upload_controller.dart';
import 'package:fluxer_app/features/profile/domain/persona_matcher.dart';
import 'package:fluxer_app/features/profile/providers/persona_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

/// The persona [text] would be sent as, for the typing indicator
/// (tyne-chat/tyne#136); null types as the account.
Map<String, dynamic>? forkTypingPersonaData(
  Ref ref,
  String channelId,
  String text,
) {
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
        'avatar': ?p.avatarUrl,
        'banner': ?p.bannerUrl,
        'avatar_color': ?p.color,
        'display_tag_text': ?tagText,
        'system_name': ?tagText,
        'display_tag_icon': ?tagIcon,
        'pronouns': ?p.pronouns,
        'color': ?p.color,
        'bio': ?p.bio,
      };
    }
  }
  return personaData;
}
