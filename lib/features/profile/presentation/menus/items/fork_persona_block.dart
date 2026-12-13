// SPDX-License-Identifier: AGPL-3.0-or-later

// Fork: Block persona just before the account's Block in the long-press menu
// on a persona's message (tyne-chat/tyne#1234), as right-clicking the name
// offers on the web. `buildUserSafetyItems` already leaves the whole group out
// for oneself, system accounts and imported placeholders.

import 'package:flutter/widgets.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/utils/messages/fork_blocked_persona.dart';
import 'package:fluxer_app/features/profile/presentation/menus/items/scope.dart';
import 'package:fluxer_app/features/profile/presentation/widgets/persona_block_actions.dart';
import 'package:fluxer_app/features/profile/providers/persona_blocks_provider.dart';
import 'package:fluxer_app/features/ui/tappable/fluxer_key_modifiers.dart';

List<Widget> buildPersonaBlockItems(UserMenuScope scope) {
  final Message? message = scope.state.target.message;
  final String? personaId = message?.personaId;
  final String? personaName = message?.personaName;
  if (personaId == null ||
      personaId.isEmpty ||
      personaId == '0' ||
      personaName == null ||
      personaName.isEmpty) {
    return const <Widget>[];
  }
  final PersonaBlockTarget target = PersonaBlockTarget(
    userId: scope.state.userId,
    personaId: personaId,
    personaName: personaName,
    ownerName: scope.state.displayName,
  );
  final bool isBlocked = scope.ref
      .read(blockedPersonaKeysProvider)
      .contains(personaBlockKey(target.userId, personaId));
  return <Widget>[
    personaBlockMenuItem(
      l10n: scope.l10n,
      isBlocked: isBlocked,
      onSelect: scope.runWithModifiers(
        (BuildContext host, FluxerKeyModifiers modifiers) =>
            confirmTogglePersonaBlock(
              host,
              scope.ref.container,
              target,
              skipConfirm: modifiers.shift,
            ),
      ),
    ),
  ];
}
