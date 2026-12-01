// Fork: an invite link is this instance's only on one of its own hosts (tyne-chat/tyne#1024).

import 'package:fluxer_app/core/instance/instance_endpoints.dart';
import 'package:fluxer_app/features/guilds/utils/invites/invite_link_navigator.dart';
import 'package:fluxer_app/features/guilds/utils/invites/invite_link_parser.dart';
import 'package:test/test.dart';

void main() {
  tearDown(InstanceEndpoints.resetToDefaults);

  group('on a self-hosted instance', () {
    setUp(() {
      InstanceEndpoints.selfHosted = true;
      InstanceEndpoints.webApp = 'https://chat.example';
      InstanceEndpoints.invite = 'https://chat.example/invite';
    });

    test("Fluxer's invite links are not this instance's invites", () {
      for (final String link in <String>[
        'https://fluxer.gg/abcd',
        'fluxer.gg/abcd',
        'https://fluxer.gg/invite/abcd',
        'https://fluxer.app/invite/abcd',
        'https://web.fluxer.app/invite/abcd',
        'https://canary.fluxer.app/invite/abcd',
        'https://fluxer.com/invite/abcd',
      ]) {
        expect(parseInviteCode(link), isNull, reason: link);
        expect(isInviteLink(link), isFalse, reason: link);
      }
    });

    test("another site's /invite/ path is not an invite", () {
      for (final String link in <String>[
        'https://other.example/invite/abcd',
        'other.example/invite/abcd',
        'https://other.example/go?to=https://chat.example/invite/abcd',
        'https://other.example/chat.example/invite/abcd',
      ]) {
        expect(parseInviteCode(link), isNull, reason: link);
        expect(isInviteLink(link), isFalse, reason: link);
      }
    });

    test("the instance's own invite links still parse", () {
      for (final String link in <String>[
        'https://chat.example/invite/abcd',
        'chat.example/invite/abcd',
        'https://CHAT.example/invite/abcd',
        'https://www.chat.example/invite/abcd',
        'join us at https://chat.example/invite/abcd today',
        '<https://chat.example/invite/abcd>',
      ]) {
        expect(parseInviteCode(link), 'abcd', reason: link);
      }
      expect(isInviteLink('https://chat.example/invite/abcd'), isTrue);
      expect(parseInviteCode('abcd'), 'abcd');
    });

    test('a foreign link before the instance link does not hide it', () {
      expect(
        parseInviteCode(
          'https://other.example/invite/nope or https://chat.example/invite/abcd',
        ),
        'abcd',
      );
    });

    test('an invite endpoint on a host of its own parses with its base', () {
      InstanceEndpoints.invite = 'https://inv.example';
      expect(
        parseInviteCode(
          'https://inv.example/abcd',
          inviteUrlBases: <String>['https://inv.example'],
        ),
        'abcd',
      );
      expect(parseInviteCode('https://inv.example/invite/abcd'), 'abcd');
    });
  });

  group("on Fluxer's instance", () {
    setUp(() {
      InstanceEndpoints.selfHosted = false;
      InstanceEndpoints.webApp = 'https://web.fluxer.app';
      InstanceEndpoints.invite = 'https://fluxer.gg';
    });

    test("Fluxer's invite links stay the instance's invites", () {
      for (final String link in <String>[
        'https://fluxer.gg/abcd',
        'https://fluxer.gg/invite/abcd',
        'https://web.fluxer.app/invite/abcd',
        'https://fluxer.com/invite/abcd',
      ]) {
        expect(parseInviteCode(link), 'abcd', reason: link);
      }
    });

    test("another site's /invite/ path is not an invite", () {
      expect(parseInviteCode('https://other.example/invite/abcd'), isNull);
    });
  });
}
