import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/updater/app_update_info.dart';
import 'package:fluxer_app/core/updater/app_update_provider.dart';
import 'package:fluxer_app/core/updater/app_update_service.dart';
import 'package:fluxer_app/features/updater/presentation/app_update_sheet.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/external_links/external_link_handler.dart';

// Fork: the compatibility gate's "Update" button, when the instance needs a
// newer app (tyne-chat/tyne#1026). Upstream opens Fluxer's download page, or
// Fluxer's App Store app on iOS. This build is Tyne's app, which neither
// updates, so on every instance the button updates Tyne.

/// Tyne's newest Android release, for a build without the in-app updater or
/// when the updater finds nothing newer to install.
const String kForkAndroidLatestReleaseUrl =
    'https://github.com/tyne-chat/tyne-mobile/releases/latest';

/// The public TestFlight link to Tyne's iOS app.
const String kForkIosTestFlightUrl =
    'https://testflight.apple.com/join/MJtxfkND';

/// Takes the place of [Platform.isIOS] in tests.
@visibleForTesting
bool? debugForkAppUpdateIsIOS;

Future<void>? _forkAppUpdateInFlight;

/// Updates Tyne from the gate. On iOS it opens TestFlight. On Android it
/// shows the in-app updater's sheet over the gate, for a release the updater
/// already knows or finds now with one request; when it finds none, or cannot
/// tell, it opens Tyne's latest release instead. A tap while the last one is
/// still checking or opening a page does nothing more.
Future<void> forkOpenAppUpdate(BuildContext context) {
  return _forkAppUpdateInFlight ??= _openAppUpdate(
    context,
  ).whenComplete(() => _forkAppUpdateInFlight = null);
}

Future<void> _openAppUpdate(BuildContext context) async {
  if (debugForkAppUpdateIsIOS ?? Platform.isIOS) {
    await handleExternalLinkTap(
      context,
      kForkIosTestFlightUrl,
      skipWarning: true,
    );
    return;
  }
  if (AppUpdateService.isSupportedPlatform()) {
    final ProviderContainer container = ProviderScope.containerOf(
      context,
      listen: false,
    );
    if (_releaseOffered(container.read(appUpdateProvider)) == null) {
      // Not manual: the shell's toast for a manual check would contradict
      // the release page opened below.
      await container.read(appUpdateProvider.notifier).checkForUpdate();
      if (!context.mounted) {
        return;
      }
    }
    final AppUpdateInfo? release = _releaseOffered(
      container.read(appUpdateProvider),
    );
    if (release != null) {
      // From the gate's own navigator: the shell's sheet for the same
      // release opens under the gate, out of sight.
      unawaited(AppUpdateSheet.show(context, release));
      return;
    }
  }
  await handleExternalLinkTap(
    context,
    kForkAndroidLatestReleaseUrl,
    skipWarning: true,
  );
}

/// The release the updater offers to install, if any.
AppUpdateInfo? _releaseOffered(AppUpdateState state) => switch (state.status) {
  AppUpdateStatus.available ||
  AppUpdateStatus.downloading ||
  AppUpdateStatus.readyToInstall => state.updateInfo,
  _ => null,
};
