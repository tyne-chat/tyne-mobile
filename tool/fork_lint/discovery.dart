// Fork: Stage 1 of the mobile custom compiler-pipeline linter — git discovery
// pass with fork-line tracking, merge-base metadata, and batched git blob reads
// (tyne-chat/tyne#953, tyne-chat/tyne#955).

import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

export 'rules.dart' show kAllMobileLinters;

final RegExp _generatedPath = RegExp(
  r'(\.(g|freezed|pb|pbenum|pbjson|pbserver|fcm|mocks)\.dart$|/generated/)',
);

enum MobileChangeKind { added, modified, upstream }

class MobileTargetDescriptor {
  const MobileTargetDescriptor({
    required this.file,
    required this.lines,
    required this.forkLines,
    required this.changeKind,
    required this.mergeBase,
    this.unknownProvenance = false,
  });

  final String file;

  /// `null` means every line is enabled; an empty set means disabled.
  final Set<int>? lines;

  /// `null` when `--all` scanned an untouched upstream file or whole-file add.
  final Set<int>? forkLines;
  final MobileChangeKind changeKind;
  final String mergeBase;
  final bool unknownProvenance;

  bool get isWholeFileFork =>
      !unknownProvenance && changeKind == MobileChangeKind.added;
}

ProcessResult _runGit(List<String> args) => Process.runSync('git', args);

String _git(List<String> args) {
  final ProcessResult result = _runGit(args);
  if (result.exitCode != 0) {
    stderr.write(result.stderr);
    exit(2);
  }
  return result.stdout as String;
}

final RegExp _windowsAbsPath = RegExp('^(?:[A-Za-z]:/|//)');

String _normalizePosixPath(String rawPath) {
  final String slash = rawPath.replaceAll(r'\', '/');
  final bool isUnc = slash.startsWith('//');
  final RegExpMatch? driveMatch = RegExp(
    r'^([A-Za-z]:)(/|$)',
  ).firstMatch(slash);
  final String? drivePrefix = driveMatch?.group(1);
  final bool isDriveAbs = drivePrefix != null && driveMatch!.group(2) == '/';
  final String rest = drivePrefix != null
      ? slash.substring(drivePrefix.length)
      : isUnc
      ? slash.substring(2)
      : slash;
  final bool isAbs = isUnc || isDriveAbs || rest.startsWith('/');
  final List<String> stack = <String>[];
  for (final String seg in rest.split('/')) {
    if (seg.isEmpty || seg == '.') {
      continue;
    }
    if (seg == '..') {
      if (stack.isNotEmpty && stack.last != '..') {
        stack.removeLast();
      } else if (!isAbs) {
        stack.add('..');
      }
      continue;
    }
    stack.add(seg);
  }
  if (isUnc) {
    return stack.isEmpty ? '//' : '//${stack.join('/')}';
  }
  if (drivePrefix != null) {
    final String drive = drivePrefix.toLowerCase();
    if (isDriveAbs) {
      return '$drive/${stack.join('/')}';
    }
    return stack.isEmpty ? drive : '$drive${stack.join('/')}';
  }
  if (isAbs) {
    return '/${stack.join('/')}';
  }
  return stack.isEmpty ? '.' : stack.join('/');
}

String? _tryRealParentPath(String absPath) {
  final int lastSlash = absPath.lastIndexOf('/');
  if (lastSlash <= 0 || (absPath.startsWith('//') && lastSlash <= 1)) {
    return null;
  }
  final String parent = absPath.substring(0, lastSlash);
  final String parentDir = RegExp(r'^[A-Za-z]:$').hasMatch(parent)
      ? '$parent/'
      : parent;
  final String base = absPath.substring(lastSlash + 1);
  try {
    final String resolvedParent = Directory(
      parentDir,
    ).resolveSymbolicLinksSync();
    return _normalizePosixPath('$resolvedParent/$base');
  } on Object {
    return null;
  }
}

List<String> _buildRepoRootPrefixes() {
  final Set<String> roots = <String>{};
  void addRoot(String candidate) {
    if (candidate.isEmpty) {
      return;
    }
    roots.add(_normalizePosixPath(candidate));
    try {
      roots.add(
        _normalizePosixPath(Directory(candidate).resolveSymbolicLinksSync()),
      );
    } on Object {
      // Directory may not resolve symlinks in synthetic environments.
    }
  }

  final ProcessResult top = _runGit(const <String>[
    'rev-parse',
    '--show-toplevel',
  ]);
  if (top.exitCode == 0) {
    addRoot((top.stdout as String).trim());
  }
  addRoot(Directory.current.absolute.path);
  return roots.toList()
    ..sort((String a, String b) => b.length.compareTo(a.length));
}

String _canonicalizeRepoPath(String rawPath, List<String> rootPrefixes) {
  final String normalizedRaw = _normalizePosixPath(rawPath);
  final bool isAbs =
      normalizedRaw.startsWith('/') || _windowsAbsPath.hasMatch(normalizedRaw);
  final String absPath = isAbs
      ? normalizedRaw
      : _normalizePosixPath(
          '${Directory.current.absolute.path}/$normalizedRaw',
        );
  final List<String> candidates = <String>[
    absPath,
    ...?(() {
      final String? real = _tryRealParentPath(absPath);
      return real == null ? null : <String>[real];
    })(),
  ];
  for (final String candidate in candidates) {
    for (final String prefix in rootPrefixes) {
      final String withSlash = prefix.endsWith('/') ? prefix : '$prefix/';
      if (candidate.startsWith(withSlash)) {
        return candidate.substring(withSlash.length);
      }
    }
  }
  return normalizedRaw;
}

/// Normalizes [rawPath] against normalized [rootPrefixes] for unit testing.
String canonicalizeRepoPathForTest(String rawPath, List<String> rootPrefixes) {
  final List<String> normalizedPrefixes = <String>{
    for (final String p in rootPrefixes) _normalizePosixPath(p),
  }.toList()..sort((String a, String b) => b.length.compareTo(a.length));
  return _canonicalizeRepoPath(rawPath, normalizedPrefixes);
}

String _unescapeGitQuotedPath(String quoted) {
  final String inner = quoted.substring(1, quoted.length - 1);
  final List<int> bytes = <int>[];
  for (int i = 0; i < inner.length; i++) {
    final int code = inner.codeUnitAt(i);
    if (code != 0x5c || i + 1 >= inner.length) {
      bytes.addAll(utf8.encode(inner[i]));
      continue;
    }
    final String esc = inner[++i];
    switch (esc) {
      case 'a':
        bytes.add(0x07);
      case 'b':
        bytes.add(0x08);
      case 'f':
        bytes.add(0x0c);
      case 'n':
        bytes.add(0x0a);
      case 'r':
        bytes.add(0x0d);
      case 't':
        bytes.add(0x09);
      case 'v':
        bytes.add(0x0b);
      case r'\':
        bytes.add(0x5c);
      case '"':
        bytes.add(0x22);
      default:
        if (esc.codeUnitAt(0) >= 0x30 &&
            esc.codeUnitAt(0) <= 0x37 &&
            i + 2 < inner.length) {
          final String oct = inner.substring(i, i + 3);
          final int? parsed = int.tryParse(oct, radix: 8);
          if (parsed != null) {
            bytes.add(parsed);
            i += 2;
            continue;
          }
        }
        bytes.addAll(utf8.encode(esc));
    }
  }
  return utf8.decode(bytes, allowMalformed: true);
}

String? _decodeDiffHeaderPath(String line, Set<String> knownModified) {
  if (!line.startsWith('+++ ')) {
    return null;
  }
  final String rawToken = line.substring(4);
  if (rawToken == '/dev/null') {
    return null;
  }
  String decoded;
  if (rawToken.startsWith('"')) {
    final int endQuote = rawToken.lastIndexOf('"');
    if (endQuote <= 0) {
      return null;
    }
    decoded = _unescapeGitQuotedPath(rawToken.substring(0, endQuote + 1));
  } else {
    decoded = rawToken;
  }
  if (!decoded.startsWith('b/')) {
    return null;
  }
  final String candidate = decoded.substring(2);
  if (knownModified.contains(candidate)) {
    return candidate;
  }
  // Git appends a trailing tab to unquoted +++ headers for paths with whitespace.
  if (candidate.endsWith('\t')) {
    final String stripped = candidate.substring(0, candidate.length - 1);
    if (knownModified.contains(stripped)) {
      return stripped;
    }
    return stripped;
  }
  return candidate;
}

bool? _supportsCatFileBatchZ;

Map<String, String> _gitCEnv() => <String, String>{
  ...Platform.environment,
  'LC_ALL': 'C',
  'LANG': 'C',
  'LANGUAGE': 'C',
};

bool _isUnsupportedBatchZError(String errMsg) => RegExp(
  'unknown (?:switch|option)|usage: git cat-file',
  caseSensitive: false,
).hasMatch(errMsg);

Future<Map<String, String?>?> _readGitFilesWithBatchZ(
  String ref,
  List<String> uniqueFiles, {
  required bool allowFallback,
}) async {
  final Process proc = await Process.start('git', const <String>[
    'cat-file',
    '--batch',
    '-Z',
  ], environment: _gitCEnv());
  final BytesBuilder stdoutBuilder = BytesBuilder(copy: false);
  final Future<void> stdoutDone = proc.stdout.forEach(stdoutBuilder.add);
  final Future<List<int>> stderrFuture = proc.stderr.fold<List<int>>(
    <int>[],
    (List<int> acc, List<int> chunk) => acc..addAll(chunk),
  );

  proc.stdin.done.ignore();
  try {
    for (final String f in uniqueFiles) {
      proc.stdin.add(utf8.encode('$ref:$f\x00'));
    }
    await proc.stdin.close();
  } on Object {
    // Older Git exiting before reading large stdin triggers broken pipe; inspect exitCode/stderr below.
  }
  await stdoutDone;
  final List<int> stderrBytes = await stderrFuture;
  final int exitCode = await proc.exitCode;
  if (exitCode != 0) {
    final String errMsg = utf8.decode(stderrBytes, allowMalformed: true).trim();
    if (allowFallback && _isUnsupportedBatchZError(errMsg)) {
      _supportsCatFileBatchZ = false;
      return null;
    }
    throw StateError(
      'git cat-file --batch -Z failed at $ref${errMsg.isEmpty ? '' : ': $errMsg'}',
    );
  }

  final Map<String, String?> results = <String, String?>{};
  final Uint8List bytes = stdoutBuilder.takeBytes();
  int offset = 0;
  for (final String repoFile in uniqueFiles) {
    int nul = -1;
    for (int i = offset; i < bytes.length; i++) {
      if (bytes[i] == 0) {
        nul = i;
        break;
      }
    }
    if (nul == -1) {
      throw StateError(
        'Truncated git cat-file --batch -Z header for $ref:$repoFile',
      );
    }
    final String header = utf8.decode(bytes.sublist(offset, nul));
    offset = nul + 1;
    if (header.endsWith(' missing')) {
      results[repoFile] = null;
      continue;
    }
    final int lastSpace = header.lastIndexOf(' ');
    final int? size = lastSpace == -1
        ? null
        : int.tryParse(header.substring(lastSpace + 1));
    if (size == null || size < 0 || offset + size > bytes.length) {
      throw StateError(
        'Invalid git cat-file --batch -Z payload for $ref:$repoFile',
      );
    }
    results[repoFile] = utf8.decode(
      bytes.sublist(offset, offset + size),
      allowMalformed: true,
    );
    offset += size;
    if (offset < bytes.length && bytes[offset] == 0) {
      offset += 1;
    }
  }
  return results;
}

Future<String?> _readSingleGitBlob(String ref, String repoFile) async {
  final ProcessResult exists = await Process.run('git', <String>[
    'cat-file',
    '-e',
    '$ref:$repoFile',
  ], environment: _gitCEnv());
  if (exists.exitCode != 0) {
    final String errMsg = '${exists.stderr}'.trim();
    if (errMsg.isEmpty ||
        RegExp(
          '(?:not a valid|invalid) object name|does not exist|exists on disk, but not in',
          caseSensitive: false,
        ).hasMatch(errMsg)) {
      return null;
    }
    throw StateError('git cat-file failed for $ref:$repoFile: $errMsg');
  }
  final ProcessResult blob = await Process.run(
    'git',
    <String>['cat-file', 'blob', '$ref:$repoFile'],
    stdoutEncoding: null,
    environment: _gitCEnv(),
  );
  if (blob.exitCode != 0) {
    final String errMsg = '${blob.stderr}'.trim();
    throw StateError(
      'git cat-file blob failed for $ref:$repoFile${errMsg.isEmpty ? '' : ': $errMsg'}',
    );
  }
  return utf8.decode(blob.stdout as List<int>, allowMalformed: true);
}

Future<Map<String, String?>> _readGitFilesWithNewlineBatch(
  String ref,
  List<String> uniqueFiles,
) async {
  final Map<String, String?> results = <String, String?>{};
  final List<String> safeBatch = <String>[];
  final List<String> newlineFiles = <String>[];
  for (final String f in uniqueFiles) {
    if (f.contains('\n') || f.contains('\r')) {
      newlineFiles.add(f);
    } else {
      safeBatch.add(f);
    }
  }
  if (safeBatch.isNotEmpty) {
    final Process proc = await Process.start('git', const <String>[
      'cat-file',
      '--batch',
    ], environment: _gitCEnv());
    final BytesBuilder stdoutBuilder = BytesBuilder(copy: false);
    final Future<void> stdoutDone = proc.stdout.forEach(stdoutBuilder.add);
    final Future<List<int>> stderrFuture = proc.stderr.fold<List<int>>(
      <int>[],
      (List<int> acc, List<int> chunk) => acc..addAll(chunk),
    );
    proc.stdin.done.ignore();
    try {
      for (final String f in safeBatch) {
        proc.stdin.add(utf8.encode('$ref:$f\n'));
      }
      await proc.stdin.close();
    } on Object {
      // Broken pipe when git exits early is reported via exitCode/stderr below.
    }
    await stdoutDone;
    final List<int> stderrBytes = await stderrFuture;
    final int exitCode = await proc.exitCode;
    if (exitCode != 0) {
      final String errMsg = utf8
          .decode(stderrBytes, allowMalformed: true)
          .trim();
      throw StateError(
        'git cat-file --batch failed at $ref${errMsg.isEmpty ? '' : ': $errMsg'}',
      );
    }
    final Uint8List bytes = stdoutBuilder.takeBytes();
    int offset = 0;
    for (final String repoFile in safeBatch) {
      int nl = -1;
      for (int i = offset; i < bytes.length; i++) {
        if (bytes[i] == 0x0a) {
          nl = i;
          break;
        }
      }
      if (nl == -1) {
        throw StateError(
          'Truncated git cat-file --batch header for $ref:$repoFile',
        );
      }
      final String header = utf8.decode(bytes.sublist(offset, nl));
      offset = nl + 1;
      if (header.endsWith(' missing')) {
        results[repoFile] = null;
        continue;
      }
      final int lastSpace = header.lastIndexOf(' ');
      final int? size = lastSpace == -1
          ? null
          : int.tryParse(header.substring(lastSpace + 1));
      if (size == null || size < 0 || offset + size > bytes.length) {
        throw StateError(
          'Invalid git cat-file --batch payload for $ref:$repoFile',
        );
      }
      results[repoFile] = utf8.decode(
        bytes.sublist(offset, offset + size),
        allowMalformed: true,
      );
      offset += size;
      if (offset < bytes.length && bytes[offset] == 0x0a) {
        offset += 1;
      }
    }
  }
  for (final String f in newlineFiles) {
    results[f] = await _readSingleGitBlob(ref, f);
  }
  return results;
}

/// Reads multiple files at [ref] via `git cat-file --batch -Z` (Git 2.42+)
/// with automatic fallback to newline-delimited `--batch` + `cat-file blob`.
Future<Map<String, String?>> readGitFilesAtRef(
  String ref,
  Iterable<String> repoFiles, {
  bool? preferBatchZ,
}) async {
  final Map<String, String?> results = <String, String?>{};
  if (ref.isEmpty) {
    return results;
  }
  final List<String> uniqueFiles = repoFiles.toSet().toList();
  if (uniqueFiles.isEmpty) {
    return results;
  }
  final bool tryBatchZ = preferBatchZ ?? _supportsCatFileBatchZ ?? true;
  if (tryBatchZ) {
    final Map<String, String?>? batchZ = await _readGitFilesWithBatchZ(
      ref,
      uniqueFiles,
      allowFallback: preferBatchZ != true,
    );
    if (batchZ != null) {
      return batchZ;
    }
  }
  return await _readGitFilesWithNewlineBatch(ref, uniqueFiles);
}

({String mergeBase, Map<String, Set<int>?> changes, bool unknownProvenance})
_tryForkChanges(String upstream, {required bool failClosed}) {
  final ProcessResult baseRes = _runGit(<String>[
    'merge-base',
    'HEAD',
    upstream,
  ]);
  if (baseRes.exitCode != 0) {
    final String errText = (baseRes.stderr as String).trim();
    if (failClosed) {
      stderr.writeln(
        'Unable to resolve git diff against upstream ref `$upstream`'
        '${errText.isEmpty ? '.' : ': $errText'}',
      );
      exit(2);
    }
    stderr.writeln(
      'Warning: unable to resolve upstream ref `$upstream`; '
      'provenance is unknown for this scan.',
    );
    return (
      mergeBase: '',
      changes: <String, Set<int>?>{},
      unknownProvenance: true,
    );
  }

  final String base = (baseRes.stdout as String).trim();
  final Map<String, Set<int>?> changes = <String, Set<int>?>{};
  final Set<String> added = _git(<String>[
    '-c',
    'core.quotePath=false',
    'diff',
    '-z',
    '--name-only',
    '--no-renames',
    '--diff-filter=A',
    base,
    '--',
    'lib',
  ]).split('\x00').where((String f) => f.isNotEmpty).toSet();
  final Set<String> modifiedFiles = _git(<String>[
    '-c',
    'core.quotePath=false',
    'diff',
    '-z',
    '--name-only',
    '--no-renames',
    '--diff-filter=M',
    base,
    '--',
    'lib',
  ]).split('\x00').where((String f) => f.isNotEmpty).toSet();

  String? current;
  final RegExp hunk = RegExp(r'^@@ -\S+ \+(\d+)(?:,(\d+))? @@');
  for (final String line in _git(<String>[
    '-c',
    'core.quotePath=false',
    '-c',
    'diff.mnemonicPrefix=false',
    '-c',
    'diff.noprefix=false',
    'diff',
    '-U0',
    '--no-color',
    '--no-ext-diff',
    '--src-prefix=a/',
    '--dst-prefix=b/',
    '--no-renames',
    '--diff-filter=M',
    base,
    '--',
    'lib',
  ]).split('\n')) {
    if (line.startsWith('+++ ')) {
      current = _decodeDiffHeaderPath(line, modifiedFiles);
      if (current != null) {
        changes.putIfAbsent(current, () => <int>{});
      }
    } else if (current != null) {
      final RegExpMatch? match = hunk.firstMatch(line);
      if (match == null) {
        continue;
      }
      final int start = int.parse(match[1]!);
      final int count = match[2] == null ? 1 : int.parse(match[2]!);
      for (int i = 0; i < count; i++) {
        changes[current]!.add(start + i);
      }
    }
  }
  for (final String file in <String>[
    ...added,
    ..._git(<String>[
      '-c',
      'core.quotePath=false',
      'ls-files',
      '-z',
      '--others',
      '--exclude-standard',
      '--',
      'lib',
    ]).split('\x00'),
  ]) {
    if (file.isNotEmpty) {
      changes[file] = null;
    }
  }
  return (mergeBase: base, changes: changes, unknownProvenance: false);
}

MobileChangeKind _changeKindOf(Map<String, Set<int>?> changes, String file) {
  if (!changes.containsKey(file)) {
    return MobileChangeKind.upstream;
  }
  return changes[file] == null
      ? MobileChangeKind.added
      : MobileChangeKind.modified;
}

/// Discovers target Dart descriptors including fork-line sets and merge-base
/// metadata once across all active mobile linters.
List<MobileTargetDescriptor> discoverMobileTargetDescriptors({
  required String upstream,
  required bool all,
  required List<String> given,
}) {
  final List<String> rootPrefixes = _buildRepoRootPrefixes();
  final List<String> canonicalGiven = <String>[
    for (final String g in given) _canonicalizeRepoPath(g, rootPrefixes),
  ];
  final ({
    String mergeBase,
    Map<String, Set<int>?> changes,
    bool unknownProvenance,
  })
  forkInfo = _tryForkChanges(upstream, failClosed: !all);
  final SplayTreeMap<String, MobileTargetDescriptor> ordered =
      SplayTreeMap<String, MobileTargetDescriptor>();

  if (all) {
    final Iterable<String> files = canonicalGiven.isNotEmpty
        ? canonicalGiven
        : _git(<String>[
            '-c',
            'core.quotePath=false',
            'ls-files',
            '-z',
            '--cached',
            '--others',
            '--exclude-standard',
            '--',
            'lib',
          ]).split('\x00');
    for (final String file in files) {
      if (file.isEmpty ||
          !file.endsWith('.dart') ||
          _generatedPath.hasMatch(file) ||
          !File(file).existsSync()) {
        continue;
      }
      final MobileChangeKind kind = forkInfo.unknownProvenance
          ? MobileChangeKind.upstream
          : _changeKindOf(forkInfo.changes, file);
      ordered[file] = MobileTargetDescriptor(
        file: file,
        lines: null,
        forkLines:
            !forkInfo.unknownProvenance && kind == MobileChangeKind.modified
            ? forkInfo.changes[file]
            : null,
        changeKind: kind,
        mergeBase: forkInfo.mergeBase,
        unknownProvenance: forkInfo.unknownProvenance,
      );
    }
  } else if (canonicalGiven.isNotEmpty) {
    for (final String file in canonicalGiven) {
      if (!file.endsWith('.dart') ||
          _generatedPath.hasMatch(file) ||
          !File(file).existsSync()) {
        continue;
      }
      final MobileChangeKind kind = _changeKindOf(forkInfo.changes, file);
      final Set<int>? lines = kind == MobileChangeKind.upstream
          ? <int>{}
          : forkInfo.changes[file];
      ordered[file] = MobileTargetDescriptor(
        file: file,
        lines: lines,
        forkLines: kind == MobileChangeKind.modified
            ? forkInfo.changes[file]
            : null,
        changeKind: kind,
        mergeBase: forkInfo.mergeBase,
      );
    }
  } else {
    for (final MapEntry<String, Set<int>?> entry in forkInfo.changes.entries) {
      final String file = entry.key;
      if (!file.endsWith('.dart') ||
          _generatedPath.hasMatch(file) ||
          !File(file).existsSync()) {
        continue;
      }
      final MobileChangeKind kind = entry.value == null
          ? MobileChangeKind.added
          : MobileChangeKind.modified;
      ordered[file] = MobileTargetDescriptor(
        file: file,
        lines: entry.value,
        forkLines: entry.value,
        changeKind: kind,
        mergeBase: forkInfo.mergeBase,
      );
    }
  }

  return ordered.values.toList();
}

/// Returns whether [upstream] resolves to a valid git merge base with `HEAD`.
bool isUpstreamRefResolvable(String upstream) =>
    _runGit(<String>['merge-base', 'HEAD', upstream]).exitCode == 0;

/// Discovers target Dart files and edited line sets (`null` = whole file) once
/// across all active mobile linters.
SplayTreeMap<String, Set<int>?> discoverMobileTargets({
  required String upstream,
  required bool all,
  required List<String> given,
}) {
  final SplayTreeMap<String, Set<int>?> filtered =
      SplayTreeMap<String, Set<int>?>();
  for (final MobileTargetDescriptor d in discoverMobileTargetDescriptors(
    upstream: upstream,
    all: all,
    given: given,
  )) {
    filtered[d.file] = d.lines;
  }
  return filtered;
}
