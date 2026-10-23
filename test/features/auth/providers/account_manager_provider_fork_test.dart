import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/auth/providers/account_manager_provider.dart';
import 'package:fluxer_app/features/chat/data/channel_persona_mention_cache.dart';

import 'account_manager_provider_test.dart' hide main;

/// The mention cache as the account left it: one of its private personas, with its use count.
void _seedAccountsPersonas() {
  ChannelPersonaMentionCache.instance.setChannelPersonas('channel-1', [
    <String, dynamic>{
      'id': 'persona-private',
      'name': 'Private persona',
      'visibility': 'private',
      'use_count': 12,
    },
  ], guildId: 'guild-1');
  expect(ChannelPersonaMentionCache.instance.cachedItems, isNotEmpty);
}

void main() {
  setUp(ChannelPersonaMentionCache.instance.clear);
  tearDown(ChannelPersonaMentionCache.instance.clear);

  test('an expired session empties the persona mention cache', () async {
    final ForkFakeApiServer server = await ForkFakeApiServer.start();
    addTearDown(server.close);
    server.statusCode = HttpStatus.unauthorized;
    final (:container, :device, sessions: _) = forkUpstream.harness(
      baseUrl: server.baseUrl,
    );
    await forkUpstream.signIn(container, device);
    _seedAccountsPersonas();

    final bool expired = await container
        .read(accountManagerProvider.notifier)
        .expireSessionIfInvalid();

    expect(expired, isTrue);
    expect(ChannelPersonaMentionCache.instance.cachedItems, isEmpty);
  });
}
