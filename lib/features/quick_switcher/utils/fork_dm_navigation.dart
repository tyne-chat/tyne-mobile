import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/providers/instance/runtime_config_provider.dart';
import 'package:fluxer_app/features/channels/utils/navigation/navigate_to_channel_content.dart';
import 'package:fluxer_app/features/dm/providers/dm_providers.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/utils/api_error_presentation.dart';

/// Tyne: opens the DM with [userId] from the quick switcher (the friends tab's
/// DM shortcut): [dmChannelId] when known, otherwise the channel the server
/// opens for the pair. Does nothing while the instance has direct messages
/// turned off. Calls [onClose] before navigating, as upstream's result
/// navigation does.
Future<void> openDmWithUserFromQuickSwitcher({
  required BuildContext context,
  required WidgetRef ref,
  required String userId,
  required VoidCallback onClose,
  String? dmChannelId,
}) async {
  if (ref.read(instanceRuntimeConfigProvider).directMessagesDisabled) {
    return;
  }
  String? resolvedChannelId = dmChannelId;
  if (resolvedChannelId == null || resolvedChannelId.isEmpty) {
    try {
      resolvedChannelId = await ref
          .read(dmRepositoryProvider)
          .ensureDmChannel(userId);
    } on Object catch (e) {
      if (context.mounted) {
        await showApiError(context, ApiErrorAction.openDm, e);
      }
      return;
    }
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
