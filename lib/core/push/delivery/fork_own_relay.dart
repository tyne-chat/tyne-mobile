import 'package:flutter/foundation.dart';
import 'package:fluxer_app/core/build/push_provider_kind.dart';
import 'package:fluxer_app/core/push/web_push/web_push_relay.dart';

// Fork: Tyne's iOS builds name their own relay host (FORK_APNS_RELAY_ORIGIN,
// `forkHasOwnApnsRelay`), whose pushes Tyne's instance delivers itself with
// Tyne's APNs key. Fluxer's push relay is not used, so the push delivery
// details report it as not used, without its notice link, and notification
// settings offer no "Use the Fluxer push relay" switch, which would not change
// the relay (tyne-chat/tyne#1027).

/// Takes the place of the build's FORK_APNS_RELAY_ORIGIN in tests.
@visibleForTesting
bool? debugForkHasOwnApnsRelay;

/// Whether a build pushing through [kind] uses no Fluxer relay where upstream
/// would.
bool forkSkipsFluxerPushRelay(PushProviderKind kind) =>
    kind == PushProviderKind.apple &&
    (debugForkHasOwnApnsRelay ?? forkHasOwnApnsRelay);
