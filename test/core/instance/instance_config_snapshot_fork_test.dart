// Fork: Fluxer's terms and privacy policy are never the fallback for an
// instance that has not said Fluxer hosts it (tyne-chat/tyne#1022).

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/instance/instance_config_snapshot.dart';
import 'package:fluxer_app/core/instance/instance_constants.dart';

import '../../helpers/fork_instance_hosting.dart';

void main() {
  test('before its .well-known is known, an instance links no terms or '
      'privacy policy', () {
    final InstanceConfigSnapshot unknown = forkInstanceSaying(selfHosted: null);

    expect(unknown.termsUrl, isNull);
    expect(unknown.privacyUrl, isNull);
  });

  test(
    "this build's default instance, unknown yet, links none of Fluxer's",
    () {
      final InstanceConfigSnapshot tyne =
          InstanceConfigSnapshot.officialDefault();

      expect(tyne.termsUrl, isNull);
      expect(tyne.privacyUrl, isNull);
    },
  );

  test('a self-hosted instance without legal URLs links none', () {
    final InstanceConfigSnapshot selfHosted = forkInstanceSaying(
      selfHosted: true,
    );

    expect(selfHosted.termsUrl, isNull);
    expect(selfHosted.privacyUrl, isNull);
  });

  test("an instance Fluxer hosts falls back to Fluxer's, as upstream", () {
    final InstanceConfigSnapshot fluxer = forkInstanceSaying(selfHosted: false);

    expect(fluxer.termsUrl, InstanceConstants.defaultTermsUrl);
    expect(fluxer.privacyUrl, InstanceConstants.defaultPrivacyUrl);
  });
}
