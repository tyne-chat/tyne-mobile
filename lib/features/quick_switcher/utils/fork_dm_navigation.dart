import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/providers/instance/runtime_config_provider.dart';
import 'package:fluxer_app/features/channels/utils/navigation/navigate_to_channel_content.dart';
import 'package:fluxer_app/features/dm/providers/dm_providers.dart';
import 'package:fluxer_app/features/quick_switcher/domain/result.dart';
import 'package:fluxer_app/features/ui/toast/fluxer_toast.dart';
import 'package:fluxer_app/features/ui/toast/toast_provider.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/utils/api_error_presentation.dart';

/// Tyne: opens the DM with [userId] from the quick switcher: [dmChannelId]
/// when known, otherwise the channel the server opens for the pair, or the
/// local notes channel for [isPersonalNotes] (tyne-chat/tyne#441). With direct
/// messages turned off on the instance it says so and closes the switcher,
/// as a pick does. Calls [onClose] before navigating.
Future<void> openDmWithUserFromQuickSwitcher({
  required BuildContext context,
  required WidgetRef ref,
  required String userId,
  required VoidCallback onClose,
  String? dmChannelId,
  bool isPersonalNotes = false,
}) async {
  if (ref.read(instanceRuntimeConfigProvider).directMessagesDisabled) {
    ref
        .read(toastProvider.notifier)
        .show(
          FluxerToast(
            message: FluxerLocalizations.of(context).assistantDmsDisabled,
          ),
        );
    onClose();
    return;
  }
  String? resolvedChannelId = dmChannelId;
  try {
    if (isPersonalNotes) {
      resolvedChannelId = userId;
      await ref.read(dmRepositoryProvider).ensurePersonalNotesChannel(userId);
    } else if (resolvedChannelId == null || resolvedChannelId.isEmpty) {
      resolvedChannelId = await ref
          .read(dmRepositoryProvider)
          .ensureDmChannel(userId);
    }
  } on Object catch (e) {
    if (context.mounted) {
      await showApiError(context, ApiErrorAction.openDm, e);
    }
    return;
  }
  if (!context.mounted) {
    return;
  }
  onClose();
  if (!context.mounted) {
    return;
  }
  await navigateToDmChannelContent(
    context: context,
    ref: ref,
    channelId: resolvedChannelId,
  );
}

/// Tyne: a person picked in the quick switcher, where Tyne differs from
/// upstream's `executeQuickSwitcherResult` (which has closed the switcher
/// already): direct messages turned off, and personal notes. Returns whether
/// it took [result], whose opening it has started; anything but a person is
/// left to upstream. It decides at once, so upstream's own path does not wait
/// on it.
bool forkOpenUserResult({
  required BuildContext context,
  required WidgetRef ref,
  required QuickSwitcherResult result,
}) {
  if (result is! QuickSwitcherUserResult ||
      (!result.isPersonalNotes &&
          !ref.read(instanceRuntimeConfigProvider).directMessagesDisabled)) {
    return false;
  }
  unawaited(
    openDmWithUserFromQuickSwitcher(
      context: context,
      ref: ref,
      userId: result.userId,
      onClose: () {},
      dmChannelId: result.dmChannelId,
      isPersonalNotes: result.isPersonalNotes,
    ),
  );
  return true;
}
