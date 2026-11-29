import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/features/chat/domain/cloud_composer_attachments.dart';
import 'package:fluxer_app/features/chat/providers/pickers/pending_composer_sticker_provider.dart';
import 'package:fluxer_app/features/chat/providers/upload/cloud_upload_controller.dart';
import 'package:fluxer_app/features/chat/utils/composer/composer_persona_resolution.dart';
import 'package:fluxer_app/features/chat/utils/composer/fork_persona_tag_selection.dart';
import 'package:fluxer_app/features/profile/domain/persona.dart';
import 'package:fluxer_app/features/profile/providers/persona_providers.dart';
import 'package:fluxer_app/features/ui/ui.dart';
import 'package:fluxer_app/l10n/app_locale_provider.dart';
import 'package:fluxer_app/l10n_fork/fork_localizations_x.dart';
import 'package:fluxer_app/shared/utils/fluxer_haptics.dart';

/// What a composer send goes out as once persona tags and the latched persona
/// are applied. `composerOnly` is true when the text was a command to the
/// composer rather than a message: only `\\`, which clears the active persona,
/// or only a persona's tags, which select that persona (tyne-chat/tyne#628).
/// Nothing is sent, and the composer is cleared.
/// Null when the send is held until the personas load (tyne-chat/tyne#30);
/// [forkResolvePersonaSend]'s `onSendAsAccount` then starts it again. Null too
/// when the draft changed while it waited: `canProceed` says whether the send
/// may still go on, `shouldClearDraft` whether the composer still shows the
/// draft that selected a persona by its tags, and `hasStagedAttachments` is
/// what was staged when the send started (tyne-chat/tyne#955).
typedef ForkPersonaSend = ({
  bool composerOnly,
  String text,
  Map<String, dynamic>? personaData,
});

Future<ForkPersonaSend?> forkResolvePersonaSend(
  WidgetRef ref, {
  required String channelId,
  required String baseContent,
  required Future<void>? Function() onSendAsAccount,
  required bool Function() canRetryAsAccount,
  bool Function()? canProceed,
  bool Function()? shouldClearDraft,
  bool? hasStagedAttachments,
  bool hasPendingSticker = false,
}) async {
  // Check in-chat unlatch command: "\\" clears active persona latch
  final String trimmed = baseContent.trim();
  if (trimmed == r'\\' && hasStagedAttachments != true && !hasPendingSticker) {
    final activeState = ref.read(activePersonaProvider);
    if (activeState.latchedIdFor(channelId) != null) {
      final String clearedMessage = ref
          .read(appLocalizationsProvider)
          .fork
          .personaActiveCleared;
      // Not waited for: a second tap would find `\\` still there and send
      // it (tyne-chat/tyne#882).
      unawaited(
        ref.read(activePersonaProvider.notifier).unlatch(channelId: channelId),
      );
      FluxerHaptics.light();
      ref
          .read(toastProvider.notifier)
          .show(FluxerToast(message: clearedMessage));
      return (composerOnly: true, text: baseContent, personaData: null);
    }
  }

  if (canProceed != null && !canProceed()) {
    return null;
  }
  // Fork: a message of only a persona's tags selects that persona instead
  // of being sent (tyne-chat/tyne#628).
  if (await _forkSelectPersonaByTagsOnly(ref, channelId, baseContent)) {
    // The draft is cleared only if it is still the one that selected it.
    if (!ref.context.mounted ||
        (shouldClearDraft != null && !shouldClearDraft())) {
      return null;
    }
    FluxerHaptics.light();
    return (composerOnly: true, text: baseContent, personaData: null);
  }
  if (!ref.context.mounted || (canProceed != null && !canProceed())) {
    return null;
  }

  // Match persona tags or active latched persona
  final bool hasPendingAttachments =
      hasStagedAttachments ??
      ref.read(
        cloudUploadControllerProvider(
          readAccountUserId(ref),
          channelId,
        ).select((CloudComposerAttachments a) => a.items.isNotEmpty),
      );

  final OutgoingMessageResolution? resolution = await resolveOutgoingPersona(
    ref: ref,
    rawText: baseContent,
    channelId: channelId,
    allowEmptyContent: hasPendingAttachments || hasPendingSticker,
    canProceed: canProceed,
    canRetryAsAccount: canRetryAsAccount,
    onSendAsAccount: onSendAsAccount,
  );
  if (resolution == null) {
    return null;
  }

  return (
    composerOnly: false,
    text: resolution.text,
    personaData: resolution.personaData,
  );
}

// True when [text] was only a persona's tags and selected that persona, so
// nothing is sent. No toast: the pill shows who the composer now sends as.
Future<bool> _forkSelectPersonaByTagsOnly(
  WidgetRef ref,
  String channelId,
  String text,
) async {
  final bool hasAttachments = ref.read(
    cloudUploadControllerProvider(
      readAccountUserId(ref),
      channelId,
    ).select((CloudComposerAttachments a) => a.items.isNotEmpty),
  );
  final bool hasPendingSticker = ref
      .read(pendingComposerStickerProvider)
      .containsKey(channelId);
  if (hasAttachments || hasPendingSticker) {
    return false;
  }
  final Persona? persona = forkPersonaSelectedByTags(
    text,
    ref.read(myPersonasProvider).asData?.value ?? const <Persona>[],
  );
  if (persona == null) {
    return false;
  }
  await forkSelectPersonaByTags(ref, persona, channelId: channelId);
  return true;
}
