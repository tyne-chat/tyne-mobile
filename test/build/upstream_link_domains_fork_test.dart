// Fork: the app declares none of Fluxer's domains as its own (tyne-chat/tyne#1039).
//
// Upstream's Android manifest claimed Fluxer's hosts for app links and its iOS entitlements claim
// them for app links and passkeys. Android's are gone from the manifest. iOS's stay in upstream's
// committed entitlements, which tool/fork_ios_identity.py rewrites before every Tyne build (the
// TestFlight workflow runs it), so the iOS check runs that script on a copy and reads what the build
// signs. The Dart lint does not read these files.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/instance/instance_constants.dart';

final RegExp _fluxerDomain = RegExp(
  r'(?:^|\.)fluxer(?:status|static|usercontent)?\.(?:app|gg|dev|com|media|gift|tools)$',
);

const String _associatedDomainsKey = 'com.apple.developer.associated-domains';

void main() {
  final Directory root = _findProjectRoot(Directory.current);

  test("no Android manifest claims one of Fluxer's hosts", () {
    final List<File> manifests = <File>[
      for (final FileSystemEntity entity in Directory(
        '${root.path}/android/app/src',
      ).listSync())
        if (entity is Directory &&
            File('${entity.path}/AndroidManifest.xml').existsSync())
          File('${entity.path}/AndroidManifest.xml'),
    ];
    expect(
      manifests.map((File f) => _relative(root, f)),
      contains('android/app/src/main/AndroidManifest.xml'),
    );

    final List<String> claimed = <String>[];
    for (final File manifest in manifests) {
      final String xml = manifest.readAsStringSync().replaceAll(
        RegExp('<!--.*?-->', dotAll: true),
        '',
      );
      for (final RegExpMatch match in RegExp(
        r'android:host\s*=\s*"([^"]*)"',
      ).allMatches(xml)) {
        final String host = match.group(1)!.toLowerCase();
        if (_fluxerDomain.hasMatch(host)) {
          claimed.add('${_relative(root, manifest)}: $host');
        }
      }
    }
    expect(claimed, isEmpty);
  });

  test("the iOS build claims none of Fluxer's domains and keeps the "
      "instance's passkeys", () {
    final Directory copy = Directory.systemTemp.createTempSync(
      'tyne-ios-identity-',
    );
    addTearDown(() => copy.deleteSync(recursive: true));
    _copyTree(Directory('${root.path}/ios'), Directory('${copy.path}/ios'));
    _copyTree(
      Directory('${root.path}/tool/fork_ios'),
      Directory('${copy.path}/tool/fork_ios'),
    );
    File(
      '${root.path}/tool/fork_ios_identity.py',
    ).copySync('${copy.path}/tool/fork_ios_identity.py');

    final ProcessResult result = Process.runSync('python3', <String>[
      '${copy.path}/tool/fork_ios_identity.py',
    ], workingDirectory: copy.path);
    expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');

    final Map<String, List<String>> domainsByFile = <String, List<String>>{
      for (final FileSystemEntity entity in Directory(
        '${copy.path}/ios',
      ).listSync(recursive: true, followLinks: false))
        if (entity is File && entity.path.endsWith('.entitlements'))
          _relative(copy, entity): _associatedDomains(
            entity.readAsStringSync(),
          ),
    };
    expect(domainsByFile.keys, contains('ios/Runner/Runner.entitlements'));

    final List<String> claimed = <String>[
      for (final MapEntry<String, List<String>> entry in domainsByFile.entries)
        for (final String value in entry.value)
          if (_fluxerDomain.hasMatch(_domainOf(value))) '${entry.key}: $value',
    ];
    expect(claimed, isEmpty);
    expect(
      domainsByFile['ios/Runner/Runner.entitlements'],
      contains('webcredentials:${InstanceConstants.defaultInstanceInputUrl}'),
    );
  });
}

/// The values of the associated-domains array in an entitlements plist.
List<String> _associatedDomains(String plist) {
  final RegExpMatch? array = RegExp(
    '<key>${RegExp.escape(_associatedDomainsKey)}</key>\\s*<array>(.*?)</array>',
    dotAll: true,
  ).firstMatch(plist);
  if (array == null) {
    return const <String>[];
  }
  return <String>[
    for (final RegExpMatch value in RegExp(
      '<string>([^<]*)</string>',
    ).allMatches(array.group(1)!))
      value.group(1)!.trim(),
  ];
}

/// The domain of an associated-domains value such as `applinks:example.com?mode=developer`.
String _domainOf(String value) {
  final int colon = value.indexOf(':');
  final String domain = colon == -1 ? value : value.substring(colon + 1);
  return domain.split('?').first.toLowerCase();
}

/// Copies the files of [from] into [to], leaving out links and the folders a local build writes.
void _copyTree(Directory from, Directory to) {
  const Set<String> skipped = <String>{
    'Pods',
    '.symlinks',
    'build',
    'DerivedData',
    'ephemeral',
  };
  for (final FileSystemEntity entity in from.listSync(followLinks: false)) {
    final String name = entity.uri.pathSegments.lastWhere(
      (String segment) => segment.isNotEmpty,
    );
    if (entity is Directory) {
      if (!skipped.contains(name)) {
        _copyTree(entity, Directory('${to.path}/$name'));
      }
    } else if (entity is File) {
      to.createSync(recursive: true);
      entity.copySync('${to.path}/$name');
    }
  }
}

String _relative(Directory root, FileSystemEntity entity) =>
    entity.path.substring(root.path.length + 1);

Directory _findProjectRoot(Directory start) {
  Directory? current = start;
  while (current != null) {
    if (File('${current.path}/pubspec.yaml').existsSync()) {
      return current;
    }
    current = current.parent;
  }
  throw StateError('Could not find project root (pubspec.yaml)');
}
