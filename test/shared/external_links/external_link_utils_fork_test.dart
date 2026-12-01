// Fork: the instance's own hosts are trusted links (tyne-chat/tyne#875).

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/instance/instance_endpoints.dart';
import 'package:fluxer_app/shared/external_links/external_link_utils.dart';

void main() {
  setUp(() {
    InstanceEndpoints.webApp = 'https://chat.example';
    InstanceEndpoints.media = 'https://media.example/media';
    InstanceEndpoints.staticCdn = 'https://static.example';
    InstanceEndpoints.api = 'https://api.example/api';
  });
  tearDown(InstanceEndpoints.resetToDefaults);

  test('trusts the hosts of the instance endpoints without asking', () {
    for (final String host in <String>[
      'chat.example',
      'media.example',
      'static.example',
      'api.example',
      'MEDIA.example',
    ]) {
      expect(
        isTrustedDomain(host, trustedDomains: const <String>[]),
        isTrue,
        reason: host,
      );
    }
  });

  test(
    'still asks for any other host, subdomains of the instance included',
    () {
      for (final String host in <String>[
        'example.org',
        'evil.media.example',
        'example',
        '',
      ]) {
        expect(
          isTrustedDomain(host, trustedDomains: const <String>[]),
          isFalse,
          reason: host,
        );
      }
    },
  );

  test('trusts the default instance before its endpoints are loaded', () {
    InstanceEndpoints.resetToDefaults();
    final String host = Uri.parse(InstanceEndpoints.defaultMedia).host;
    expect(isTrustedDomain(host, trustedDomains: const <String>[]), isTrue);
  });

  // Fork: Fluxer's domains are trusted only on Fluxer's instance (tyne-chat/tyne#1028).
  group("Fluxer's built-in domains", () {
    const List<String> fluxerHosts = <String>[
      'fluxer.app',
      'web.fluxer.app',
      'fluxer.com',
      'canary.fluxer.com',
      'fluxer.dev',
      'docs.fluxer.dev',
      'fluxer.gg',
      'fluxer.gift',
      'fluxerstatus.com',
      'fluxerusercontent.com',
      'fluxerstatic.com',
    ];

    test('ask for the warning on a self-hosted instance', () {
      InstanceEndpoints.selfHosted = true;
      for (final String host in fluxerHosts) {
        expect(
          isTrustedDomain(host, trustedDomains: const <String>[]),
          isFalse,
          reason: host,
        );
      }
      expect(
        isTrustedDomain('chat.example', trustedDomains: const <String>[]),
        isTrue,
      );
      expect(
        isTrustedDomain('fluxer.app', trustedDomains: const <String>['*']),
        isTrue,
      );
      expect(
        isTrustedDomain(
          'web.fluxer.app',
          trustedDomains: const <String>['*.fluxer.app'],
        ),
        isTrue,
      );
    });

    test("stay trusted on Fluxer's instance", () {
      InstanceEndpoints.selfHosted = false;
      for (final String host in fluxerHosts) {
        expect(
          isTrustedDomain(host, trustedDomains: const <String>[]),
          isTrue,
          reason: host,
        );
      }
    });
  });
}
