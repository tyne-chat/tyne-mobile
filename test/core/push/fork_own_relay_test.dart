// Fork: Tyne's iOS builds name their own APNs relay (FORK_APNS_RELAY_ORIGIN),
// so push delivery details report Fluxer's relay as not used, without its
// notice link, and notification settings offer no switch for it
// (tyne-chat/tyne#1027).

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/build/push_provider_kind.dart';
import 'package:fluxer_app/core/push/delivery/display.dart';
import 'package:fluxer_app/core/push/delivery/fork_own_relay.dart';
import 'package:fluxer_app/core/push/relay_consent/push_relay_consent_provider.dart';

void main() {
  tearDown(() => debugForkHasOwnApnsRelay = null);

  group('with its own APNs relay', () {
    setUp(() => debugForkHasOwnApnsRelay = true);

    test("an Apple build reports Fluxer's relay as not used", () {
      for (final bool official in <bool>[true, false]) {
        for (final bool consent in <bool>[true, false]) {
          expect(
            resolveFluxerRelayDeliveryStatus(
              kind: PushProviderKind.apple,
              isOfficialInstance: official,
              relayConsentGranted: consent,
            ),
            FluxerRelayDeliveryStatus.notUsed,
            reason: 'official $official, consent $consent',
          );
        }
      }
    });

    test('and offers no consent to the relay', () {
      // Tests run as an Apple (`apns`) build on Android.
      expect(pushRelayConsentIsAvailable(), isFalse);
    });

    test("an FCM build still goes through Fluxer's relay", () {
      expect(
        resolveFluxerRelayDeliveryStatus(
          kind: PushProviderKind.firebaseMessaging,
          isOfficialInstance: false,
          relayConsentGranted: true,
        ),
        FluxerRelayDeliveryStatus.inUse,
      );
    });
  });

  test("without it, upstream's relay and its consent stay", () {
    debugForkHasOwnApnsRelay = false;

    expect(
      resolveFluxerRelayDeliveryStatus(
        kind: PushProviderKind.apple,
        isOfficialInstance: true,
        relayConsentGranted: false,
      ),
      FluxerRelayDeliveryStatus.inUse,
    );
    expect(pushRelayConsentIsAvailable(), isTrue);
  });
}
