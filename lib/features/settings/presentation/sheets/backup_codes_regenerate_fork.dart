import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/api/dio_error_message.dart';
import 'package:fluxer_app/core/api/fluxer_client_provider.dart';
import 'package:fluxer_app/core/api/sudo_interceptor.dart';
import 'package:fluxer_app/core/talker.dart';
import 'package:fluxer_app/features/settings/presentation/sheets/backup_codes_sheet.dart';
import 'package:fluxer_app/features/ui/bottom_sheet/fluxer_bottom_sheet.dart';
import 'package:fluxer_app/features/ui/modal/fluxer_modal.dart';
import 'package:fluxer_app/features/ui/toast/fluxer_toast.dart';
import 'package:fluxer_app/features/ui/toast/toast_provider.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/l10n_fork/fork_localizations_x.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_dart/export.dart';

/// Replaces the account's backup codes after a confirmation and shows the new set once.
///
/// The server keeps backup codes only as hashes, so codes already made cannot be shown again; this is
/// what the Backup codes row in Security & login does instead of upstream's `BackupCodesSheet.showView`.
///
/// The new codes are shown from the root navigator, captured before the request: once the server has
/// replaced the set, the old codes no longer work, so the new ones must still be shown if the settings
/// page closed in the meantime.
Future<void> forkRegenerateBackupCodes(
  BuildContext context,
  WidgetRef ref,
) async {
  final FluxerLocalizations l10n = FluxerLocalizations.of(context);
  final ProviderContainer container = ref.container;
  final NavigatorState rootNavigator = Navigator.of(
    context,
    rootNavigator: true,
  );
  final bool? confirmed = await FluxerConfirmModal.show(
    context,
    title: l10n.fork.backupCodesRegenerateTitle,
    description: l10n.fork.backupCodesRegenerateDescription,
    confirmLabel: l10n.continueAction,
    isDanger: true,
    onConfirm: () {},
  );
  if (confirmed != true) {
    return;
  }
  final List<MfaBackupCodesResponseBackupCodes> codes;
  try {
    final MfaBackupCodesResponse response = await container
        .read(fluxerClientProvider)
        .users
        .getBackupCodesMfa(body: const MfaBackupCodesRequest(regenerate: true));
    codes = response.backupCodes;
  } on Exception catch (e) {
    if (isSudoCancellation(e)) {
      return;
    }
    talker.warning(
      '[BackupCodesRegenerate] Generating backup codes failed: $e',
    );
    container
        .read(toastProvider.notifier)
        .show(
          FluxerToast(
            message: userFacingErrorMessage(e, l10n.genericError),
            variant: FluxerToastVariant.danger,
          ),
        );
    return;
  }
  if (!rootNavigator.mounted) {
    talker.warning(
      '[BackupCodesRegenerate] New backup codes made with no navigator to show them',
    );
    return;
  }
  await FluxerBottomSheet.show<void>(
    rootNavigator.context,
    title: l10n.backupCodesTitle,
    useRootNavigator: true,
    builder: (_, _) => BackupCodesSheet(codes: codes),
  );
}
