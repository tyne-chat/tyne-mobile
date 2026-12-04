import 'package:fluxer_app/core/instance/instance_discovery_service.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';

// Fork imports.
import 'package:fluxer_app/l10n_fork/fork_localizations_x.dart';

String instanceCompatibilityBody(
  InstanceDiscoveryFailureReason reason,
  String domain,
  FluxerLocalizations l10n,
) {
  switch (reason) {
    case InstanceDiscoveryFailureReason.invalidDiscoveryResponse:
      return l10n.instanceInvalidDiscoveryResponse;
    case InstanceDiscoveryFailureReason.instanceOutdated:
      return l10n.fork.instanceOutdatedForClientTyne(domain);
    case InstanceDiscoveryFailureReason.requiresNewerClient:
      return l10n.fork.instanceRequiresNewerClientTyne(domain);
    case InstanceDiscoveryFailureReason.insecureConnection:
      return l10n.fork.instanceInsecureConnectionTyne(domain);
  }
}

String instanceDiscoveryFailureMessage({
  required InstanceDiscoveryFailureReason? reason,
  required String? errorMessage,
  required String domain,
  required FluxerLocalizations l10n,
}) {
  if (reason != null) {
    return instanceCompatibilityBody(reason, domain, l10n);
  }
  if (errorMessage != null && errorMessage.isNotEmpty) {
    return errorMessage;
  }
  if (domain.isNotEmpty) {
    return l10n.instanceConnectFailedDomain(domain);
  }
  return l10n.instanceConnectFailed;
}
