import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/instance/runtime_config.dart';
import 'package:fluxer_app/core/providers/instance/runtime_config_provider.dart';

// Fork: Fluxer's own pages (its help center, feedback board and Fluxer Labs)
// are about Fluxer's instance only. Upstream decides some of them by "the main
// instance", which in this fork is Tyne's own, and some not at all. Here they
// follow the instance's `.well-known`, as the web does: only an instance that
// is not self-hosted is Fluxer's (tyne-chat/tyne#1021, #1023). Until the app
// has loaded or kept one, the instance counts as not self-hosted, as
// everywhere upstream; the sign-in screens' terms and privacy links, shown
// before that, wait for it instead (`InstanceConfigSnapshot`, #1022).

/// Whether the active instance is Fluxer's, that is, not self-hosted.
final Provider<bool> forkInstanceIsFluxerHostedProvider = Provider<bool>(
  (Ref ref) => !ref.watch(
    instanceRuntimeConfigProvider.select(
      (InstanceRuntimeConfig config) => config.selfHosted,
    ),
  ),
);

/// The instance's server-list buttons, without the help button, which opens
/// Fluxer's help center, on a self-hosted instance. The web shows no help
/// button there either (tyne-chat/tyne#1023).
InstanceServerListButtons forkServerListButtons(
  WidgetRef ref,
  InstanceServerListButtons buttons,
) {
  if (!buttons.help || ref.watch(forkInstanceIsFluxerHostedProvider)) {
    return buttons;
  }
  return InstanceServerListButtons(
    favorites: buttons.favorites,
    explore: buttons.explore,
    createJoin: buttons.createJoin,
    download: buttons.download,
    help: false,
  );
}
