import 'dart:io';

final RegExp _packagePath = RegExp(r'^(.*?fluxer/)packages/([^/]+)/(.*)$');

/// Fork: [path], a server file in the `fluxer` submodule named as upstream's
/// app names it (`fluxer/packages/<name>/...`), at the place upstream's server
/// moved it to (`fluxer/fluxer_common/js/fluxer-<name>/...`, with `_` as `-`;
/// fluxerapp/fluxer 3f98a80d66) when the submodule has that layout. The
/// submodule can be on either side of the move: the fork's server has moved,
/// upstream's app still pins one from before it (tyne-chat/tyne#1236).
String forkServerPath(String path) {
  final RegExpMatch? match = _packagePath.firstMatch(path);
  if (match == null) {
    return path;
  }
  final String name = match[2]!.replaceAll('_', '-');
  final String moved = '${match[1]}fluxer_common/js/fluxer-$name/${match[3]}';
  return FileSystemEntity.typeSync(moved) == FileSystemEntityType.notFound
      ? path
      : moved;
}
