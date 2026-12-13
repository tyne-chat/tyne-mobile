// SPDX-License-Identifier: AGPL-3.0-or-later

// Fork: upstream's server moved `packages/markdown_parser/` to
// `fluxer_common/js/fluxer-markdown-parser/` (fluxerapp/fluxer 3f98a80d66), and
// the `fluxer` submodule can be on either side of that move: the fork's server
// has moved, upstream's app still pins one from before it (tyne-chat/tyne#1236).
// The build hook takes the crate from whichever place the submodule has.

import 'dart:io';

/// The markdown parser's Rust crate in the `fluxer` submodule, for the package
/// at [packageRoot]: its place since the server's move, or before it.
Uri forkMarkdownCrateRoot(Uri packageRoot) {
  final Uri moved = packageRoot.resolve(
    '../../fluxer/fluxer_common/js/fluxer-markdown-parser/rust/',
  );
  if (File.fromUri(moved.resolve('Cargo.toml')).existsSync()) {
    return moved;
  }
  return packageRoot.resolve('../../fluxer/packages/markdown_parser/rust/');
}
