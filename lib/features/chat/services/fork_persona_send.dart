import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/features/chat/domain/cloud_composer_attachments.dart';
import 'package:fluxer_app/features/chat/providers/upload/cloud_upload_controller.dart';
import 'package:fluxer_app/features/chat/utils/composer/composer_persona_resolution.dart';
import 'package:fluxer_app/features/profile/providers/persona_providers.dart';
import 'package:fluxer_app/features/ui/ui.dart';
import 'package:fluxer_app/l10n/app_locale_provider.dart';
import 'package:fluxer_app/l10n_fork/fork_localizations_x.dart';
import 'package:fluxer_app/shared/utils/fluxer_haptics.dart';

/// What a composer send goes out as once persona tags and the latched persona
/// are applied. [unlatched] is true when the text was only the `\\` command
/// that clears the active persona: nothing is sent, the composer is cleared.
/// Null when the send is held until the personas load (tyne-chat/tyne#30);
/// [forkResolvePersonaSend]'s `onSendAsAccount` then starts it again.
typedef ForkPersonaSend = ({
  bool unlatched,
  String text,
  Map<String, dynamic>? personaData,
});

Future<ForkPersonaSend?> forkResolvePersonaSend(
  WidgetRef ref, {
  required String channelId,
  required String baseContent,
  required VoidCallback onSendAsAccount,
}) async {
  // Check in-chat unlatch command: "\\" clears active persona latch
  final String trimmed = baseContent.trim();
  if (trimmed == r'\\') {
    final activeState = ref.read(activePersonaProvider);
    if (activeState.latchedIdFor(channelId) != null) {
      final String clearedMessage = ref
          .read(appLocalizationsProvider)
          .fork
          .personaActiveCleared;
      // Not waited for: a second tap would find `\\` still there and send
      // it (tyne-chat/tyne#882).
      unawaited(
        ref
            .read(activePersonaProvider.notifier)
            .unlatch(channelId: channelId),
      );
      FluxerHaptics.light();
      ref
          .read(toastProvider.notifier)
          .show(FluxerToast(message: clearedMessage));
      return (unlatched: true, text: baseContent, personaData: null);
    }
  }

  // Match persona tags or active latched persona
  final bool hasPendingAttachments = ref.read(
    cloudUploadControllerProvider(
      readAccountUserId(ref),
      channelId,
    ).select((CloudComposerAttachments a) => a.items.isNotEmpty),
  );

  final OutgoingMessageResolution? resolution = await resolveOutgoingPersona(
    ref: ref,
    rawText: baseContent,
    channelId: channelId,
    allowEmptyContent: hasPendingAttachments,
    onSendAsAccount: onSendAsAccount,
  );
  if (resolution == null) {
    return null;
  }

  return (
    unlatched: false,
    text: resolution.text,
    personaData: resolution.personaData,
  );
}
