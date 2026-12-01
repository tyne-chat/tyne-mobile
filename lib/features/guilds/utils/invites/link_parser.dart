import 'package:fluxer_app/core/instance/instance_endpoints.dart';
import 'package:fluxer_app/features/chat/utils/messages/url_sanitization_utils.dart';
import 'package:fluxer_app/features/gifts/utils/gift_code_utils.dart';

const int kMaxInviteCodesPerMessage = 10;

const List<String> kOfficialInviteUrlBases = <String>[
  'https://fluxer.app/invite',
  'https://canary.fluxer.app/invite',
  'https://web.fluxer.app/invite',
  'https://web.canary.fluxer.app/invite',
  'https://fluxer.gg/invite',
  'https://fluxer.gg',
];

const List<String> _officialMessageInviteUrlBases = <String>[
  'https://fluxer.gg',
  'https://fluxer.app/invite',
  'https://web.fluxer.app/invite',
  'https://fluxer.com/invite',
];

String? _cachedMessageInvitePatternKey;
RegExp? _cachedMessageInvitePattern;

RegExp messageInviteRegExpFor(List<String> urlBases) {
  final List<String> ordered =
      <String>{
        for (final String base in urlBases) ?normalizeGiftUrlBase(base),
      }.toList()..sort((a, b) {
        final int byLength = b.length.compareTo(a.length);
        return byLength != 0 ? byLength : a.compareTo(b);
      });
  if (ordered.isEmpty) {
    return RegExp('(?!)');
  }
  final String key = ordered.join('|');
  if (_cachedMessageInvitePatternKey == key &&
      _cachedMessageInvitePattern != null) {
    return _cachedMessageInvitePattern!;
  }
  final String branches = ordered.map(RegExp.escape).join('|');
  final RegExp pattern = RegExp(
    '(?:https?://)?(?:$branches)/(?!invite/)([a-zA-Z0-9\\-]{2,32})(?![a-zA-Z0-9\\-])',
    caseSensitive: false,
  );
  _cachedMessageInvitePatternKey = key;
  _cachedMessageInvitePattern = pattern;
  return pattern;
}

List<String> findMessageInviteCodes(String content) {
  final RegExp pattern = messageInviteRegExpFor(
    InstanceEndpoints.selfHosted
        ? <String>[
            InstanceEndpoints.invite,
            '${InstanceEndpoints.webApp}/invite',
          ]
        : _officialMessageInviteUrlBases,
  );
  final Set<String> seen = <String>{};
  final List<String> result = <String>[];
  for (final Match m in pattern.allMatches(content)) {
    if (matchOverlapsMarkdownCodeSpan(content, m)) {
      continue;
    }
    final String? code = m.group(1);
    if (code != null && seen.add(code)) {
      result.add(code);
      if (result.length == kMaxInviteCodesPerMessage) {
        break;
      }
    }
  }
  return result;
}

final RegExp _bareInviteCodePattern = RegExp(r'^[a-zA-Z0-9\-]{2,32}$');
final RegExp _genericInvitePathPattern = RegExp(
  r'(?:https?:\/\/)?[^/\s]+/invite/([a-zA-Z0-9\-]{2,32})',
  caseSensitive: false,
);

String? parseInviteCode(
  String input, {
  List<String> inviteUrlBases = const <String>[],
}) {
  final String trimmed = input.trim();
  if (trimmed.isEmpty) {
    return null;
  }
  final Set<String> bases = <String>{
    ...forkOfficialInviteUrlBases(),
    ...inviteUrlBases,
  };
  final List<String> sortedBases = bases.toList()
    ..sort((String a, String b) => b.length.compareTo(a.length));
  for (final String base in sortedBases) {
    final String? code = _extractCodeFromBase(trimmed, base);
    if (code != null) {
      return code;
    }
  }
  final RegExpMatch? genericMatch = forkInstanceInvitePathMatch(trimmed);
  if (genericMatch != null) {
    return genericMatch.group(1);
  }
  if (_bareInviteCodePattern.hasMatch(trimmed)) {
    return trimmed;
  }
  return null;
}

String? _extractCodeFromBase(String input, String urlBase) {
  final String? normalizedBase = _normalizeUrlBase(urlBase);
  if (normalizedBase == null) {
    return null;
  }
  final String lowerInput = input.toLowerCase();
  final int slashIndex = normalizedBase.indexOf('/');
  final String host = slashIndex == -1
      ? normalizedBase
      : normalizedBase.substring(0, slashIndex);
  final String path = slashIndex == -1
      ? ''
      : normalizedBase.substring(slashIndex);
  final List<String> hostVariants = <String>[
    host,
    if (host.startsWith('www.')) host.substring(4) else 'www.$host',
  ];
  for (final String hostVariant in hostVariants) {
    final String prefixWithPath = '$hostVariant$path/';
    final String prefixHostOnly = '$hostVariant/';
    final int indexWithPath = lowerInput.indexOf(prefixWithPath);
    if (indexWithPath != -1) {
      return _codeFromSuffix(
        input.substring(indexWithPath + prefixWithPath.length),
      );
    }
    if (path.isEmpty) {
      final int indexHostOnly = lowerInput.indexOf(prefixHostOnly);
      if (indexHostOnly != -1) {
        return _codeFromSuffix(
          input.substring(indexHostOnly + prefixHostOnly.length),
        );
      }
    }
  }
  return null;
}

String? _codeFromSuffix(String suffix) {
  final int end = suffix.indexOf(RegExp(r'[/?#\s]'));
  final String candidate = (end == -1 ? suffix : suffix.substring(0, end))
      .trim();
  if (_bareInviteCodePattern.hasMatch(candidate)) {
    return candidate;
  }
  return null;
}

String? _normalizeUrlBase(String urlBase) {
  final String trimmed = urlBase.trim().replaceAll(RegExp(r'/+$'), '');
  if (trimmed.isEmpty) {
    return null;
  }
  try {
    final Uri uri = trimmed.contains('://')
        ? Uri.parse(trimmed)
        : Uri.parse('https://$trimmed');
    final String path = uri.path == '/'
        ? ''
        : uri.path.replaceAll(RegExp(r'/+$'), '');
    return '${uri.host}$path'.toLowerCase();
  } on FormatException {
    return trimmed
        .replaceFirst(RegExp('^https?://', caseSensitive: false), '')
        .toLowerCase();
  }
}

// Fork: an invite link is this instance's only on one of the instance's own hosts
// (tyne-chat/tyne#1024). Fluxer's invite bases are the instance's own only on Fluxer's instance, as
// in `findMessageInviteCodes` above: on a self-hosted one such as Tyne's, a fluxer.gg link names a
// community on another service, and looking its code up here finds an invalid invite or a different
// community that uses the same vanity code. Upstream's catch-all `/invite/` pattern also claimed any
// site's `/invite/` path; it now accepts the instance's hosts only. A link that neither matches is
// an ordinary link: tapped, it opens in the browser; pasted into Add or Join community, it is not an
// invite of this instance.

/// The official invite bases [parseInviteCode] always tries: Fluxer's, unless the instance is
/// self-hosted.
List<String> forkOfficialInviteUrlBases() =>
    InstanceEndpoints.selfHosted ? const <String>[] : kOfficialInviteUrlBases;

/// The first match of upstream's `/invite/` pattern in [input] on one of [forkInstanceInviteHosts]
/// that starts a link: at the start of [input] or after a character that does not continue a host,
/// path or query, so that an address inside another site's link never counts.
RegExpMatch? forkInstanceInvitePathMatch(String input) {
  final Set<String> hosts = forkInstanceInviteHosts();
  for (final RegExpMatch match in _genericInvitePathPattern.allMatches(input)) {
    if (match.start > 0 && _forkUrlCharacter.hasMatch(input[match.start - 1])) {
      continue;
    }
    if (hosts.contains(_forkInviteHost(match.group(0)!))) {
      return match;
    }
  }
  return null;
}

/// The hosts whose `/invite/` links are this instance's: its web app's and its invite endpoint's,
/// and Fluxer's unless the instance is self-hosted.
Set<String> forkInstanceInviteHosts() => <String>{
  for (final String base in <String>[
    InstanceEndpoints.webApp,
    InstanceEndpoints.invite,
    ...forkOfficialInviteUrlBases(),
    if (!InstanceEndpoints.selfHosted) ..._officialMessageInviteUrlBases,
  ])
    ?_forkInviteHost(base),
};

final RegExp _forkUrlCharacter = RegExp(r'[a-zA-Z0-9.\-_~:/?#@%&=+]');

String? _forkInviteHost(String url) {
  final String trimmed = url.trim();
  final Uri? uri = Uri.tryParse(
    trimmed.contains('://') ? trimmed : 'https://$trimmed',
  );
  final String host = uri?.host.toLowerCase() ?? '';
  if (host.isEmpty) {
    return null;
  }
  return host.startsWith('www.') ? host.substring(4) : host;
}
