// Fork: a channel link is this instance's only on the instance's own host (tyne-chat/tyne#1025).

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/deep_links/app_page_links.dart';
import 'package:fluxer_app/core/instance/instance_endpoints.dart';
import 'package:fluxer_app/core/utils/channel_jump_link.dart';

void main() {
  const String guildId = '123456789012345678';
  const String channelId = '987654321098765432';

  tearDown(InstanceEndpoints.resetToDefaults);

  group('on a self-hosted instance', () {
    setUp(() {
      InstanceEndpoints.selfHosted = true;
      InstanceEndpoints.webApp = 'https://chat.example';
    });

    test("Fluxer's channel links are not this instance's", () {
      for (final String host in kOfficialChannelJumpHosts) {
        final String link = 'https://$host/channels/$guildId/$channelId';
        expect(isChannelJumpHost(host), isFalse, reason: host);
        expect(parseChannelJumpLink(link), isNull, reason: link);
        expect(
          instanceChannelJumpLinkPattern().hasMatch(link),
          isFalse,
          reason: link,
        );
        expect(
          parseAppPageLink(
            'https://$host/channels/@me',
            availability: const AppPageLinkAvailability(),
          ),
          isNull,
          reason: host,
        );
      }
    });

    test("the instance's own channel links still parse", () {
      const String link = 'https://chat.example/channels/$guildId/$channelId';
      final ChannelJumpLink? jump = parseChannelJumpLink(link);
      expect(jump, isNotNull);
      expect(jump!.channelId, channelId);
      expect(instanceChannelJumpLinkPattern().hasMatch(link), isTrue);
      expect(
        parseAppPageLink(
          'https://chat.example/channels/@me',
          availability: const AppPageLinkAvailability(),
        ),
        AppPageId.directMessages,
      );
    });
  });

  test("Fluxer's channel links stay the instance's on Fluxer's instance", () {
    InstanceEndpoints.selfHosted = false;
    InstanceEndpoints.webApp = 'https://web.fluxer.app';
    expect(
      parseChannelJumpLink('https://fluxer.app/channels/$guildId/$channelId'),
      isNotNull,
    );
  });

  test('the instance pattern follows the self-hosted flag after caching', () {
    const String link = 'https://fluxer.app/channels/@me/$channelId';
    InstanceEndpoints.webApp = 'https://chat.example';

    InstanceEndpoints.selfHosted = false;
    expect(instanceChannelJumpLinkPattern().hasMatch(link), isTrue);

    InstanceEndpoints.selfHosted = true;
    expect(instanceChannelJumpLinkPattern().hasMatch(link), isFalse);
  });
}
