// SPDX-License-Identifier: AGPL-3.0-or-later

// Fork: whether picking a sticker should stage it onto the draft rather than
// sending immediately, matching Tyne Web's StickerSendUtils.shouldSetPendingSticker.

import 'package:fluxer_app/features/profile/domain/persona.dart';
import 'package:fluxer_app/features/profile/domain/persona_matcher.dart';
import 'package:fluxer_markdown/fluxer_markdown.dart' show hasVisibleContent;

/// Whether selecting a sticker should stage it on the composer instead of
/// sending immediately.
///
/// Matches Tyne Web (`StickerSendUtils.ts`): files, slash sessions, and active
/// edits stage the sticker; otherwise, if the draft consists only of whitespace,
/// a persona's proxy tag (`a:`), or a persona escape (`\` or `\\` while
/// latched), the sticker sends immediately as that identity.
bool forkShouldStageStickerSelection({
  required bool slashSessionActive,
  required bool isEditing,
  required bool hasAttachments,
  required String wireText,
  required List<Persona>? loadedPersonas,
  required List<PersonaTag> knownTags,
  required String? latchedPersonaId,
}) {
  if (slashSessionActive || isEditing || hasAttachments) {
    return true;
  }
  if (!hasVisibleContent(wireText)) {
    return false;
  }
  final List<Persona> candidates =
      loadedPersonas ??
      <Persona>[
        if (knownTags.isNotEmpty ||
            (latchedPersonaId != null && latchedPersonaId.isNotEmpty))
          Persona(id: latchedPersonaId ?? '', name: '', personaTags: knownTags),
      ];
  final MatchResult match = matchPersona(
    wireText,
    candidates,
    latchedPersonaId,
    hasAttachments: false,
    allowEmptyContent: true,
  );
  final String remaining = match.matched || match.wasEscaped
      ? match.strippedContent
      : wireText;
  return hasVisibleContent(remaining);
}
