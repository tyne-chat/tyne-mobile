import 'package:fluxer_app/core/instance/instance_endpoints.dart';

class ChannelJumpLink {
  const ChannelJumpLink({required this.scope, required this.channelId});

  final String scope;
  final String channelId;

  bool get isDm => scope == '@me';
}

class MessageJumpLink extends ChannelJumpLink {
  const MessageJumpLink({
    required super.scope,
    required super.channelId,
    required this.messageId,
  });

  final String messageId;
}

const Set<String> kOfficialChannelJumpHosts = <String>{
  'fluxer.com',
  'canary.fluxer.com',
  'fluxer.app',
  'canary.fluxer.app',
  'web.fluxer.app',
  'web.canary.fluxer.app',
  'web.fluxer.com',
  'web.canary.fluxer.com',
};

String? channelJumpHostFromBaseUrl(String baseUrl) {
  final String trimmed = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
  if (trimmed.isEmpty) {
    return null;
  }
  try {
    final Uri uri = trimmed.contains('://')
        ? Uri.parse(trimmed)
        : Uri.parse('https://$trimmed');
    if (uri.host.isEmpty) {
      return null;
    }
    return uri.host.toLowerCase();
  } on FormatException {
    return null;
  }
}

Set<String> channelJumpLinkHosts({String? instanceWebAppBase}) {
  final Set<String> hosts = Set<String>.from(forkOfficialChannelJumpHosts());
  final String? instanceHost = channelJumpHostFromBaseUrl(
    instanceWebAppBase ?? InstanceEndpoints.webApp,
  );
  if (instanceHost != null && instanceHost.isNotEmpty) {
    hosts.add(instanceHost);
  }
  return hosts;
}

bool isChannelJumpHost(String host, {String? instanceWebAppBase}) {
  if (host.isEmpty) {
    return false;
  }
  return channelJumpLinkHosts(
    instanceWebAppBase: instanceWebAppBase,
  ).contains(host.toLowerCase());
}

RegExp buildChannelJumpLinkPattern(Set<String> hosts) {
  final String hostPattern = hosts.map(RegExp.escape).join('|');
  return RegExp(
    'https?://(?:$hostPattern)/channels/'
    r'(?:@me|\d{15,21})/\d{15,21}(?:/\d{15,21})?',
    caseSensitive: false,
  );
}

String? _instanceJumpLinkPatternBase;
RegExp? _instanceJumpLinkPattern;

RegExp instanceChannelJumpLinkPattern() {
  // Fork: tyne-chat/tyne#1025.
  _forkForgetPatternWhenSelfHostedChanges();
  final String base = InstanceEndpoints.webApp;
  final RegExp? cached = _instanceJumpLinkPattern;
  if (cached != null && base == _instanceJumpLinkPatternBase) {
    return cached;
  }
  _instanceJumpLinkPatternBase = base;
  return _instanceJumpLinkPattern = buildChannelJumpLinkPattern(
    channelJumpLinkHosts(instanceWebAppBase: base),
  );
}

bool _isSnowflake(String? s) {
  if (s == null || s.isEmpty) {
    return false;
  }
  return RegExp(r'^\d{15,21}$').hasMatch(s);
}

ChannelJumpLink? parseChannelJumpLink(
  String url, {
  String? instanceWebAppBase,
}) {
  final uri = Uri.tryParse(url);
  if (uri == null) {
    return null;
  }
  if (!isChannelJumpHost(uri.host, instanceWebAppBase: instanceWebAppBase)) {
    return null;
  }

  final parts = uri.pathSegments;
  if (parts.length < 3 || parts[0] != 'channels') {
    return null;
  }

  final scope = parts[1];
  final channelId = parts[2];

  final isDm = scope == '@me';
  if (!isDm && !_isSnowflake(scope)) {
    return null;
  }
  if (!_isSnowflake(channelId)) {
    return null;
  }

  if (parts.length >= 4 && _isSnowflake(parts[3])) {
    return MessageJumpLink(
      scope: scope,
      channelId: channelId,
      messageId: parts[3],
    );
  }

  return ChannelJumpLink(scope: scope, channelId: channelId);
}

// Fork: a channel link is this instance's only on the instance's own host (tyne-chat/tyne#1025).
// Fluxer's hosts are the instance's own only on Fluxer's instance, as with gift and invite links. On
// a self-hosted one such as Tyne's, a https://fluxer.app/channels/... link points at a channel on
// another service: it is an ordinary link, not an in-app channel pill, and opens in the browser.
// `kOfficialChannelJumpHosts` itself stays whole, because the deep link policy uses it to recognise
// Fluxer's links as another instance's.

/// Fluxer's channel-link hosts, unless the instance is self-hosted.
Set<String> forkOfficialChannelJumpHosts() =>
    InstanceEndpoints.selfHosted ? const <String>{} : kOfficialChannelJumpHosts;

bool? _forkPatternSelfHosted;

/// Drops the cached [instanceChannelJumpLinkPattern] when the instance's self-hosted flag changed
/// since it was built: the web app base it is keyed on stays the same when the flag arrives with
/// the instance's configuration.
void _forkForgetPatternWhenSelfHostedChanges() {
  if (_forkPatternSelfHosted == InstanceEndpoints.selfHosted) {
    return;
  }
  _forkPatternSelfHosted = InstanceEndpoints.selfHosted;
  _instanceJumpLinkPattern = null;
}
