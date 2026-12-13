// SPDX-License-Identifier: AGPL-3.0-or-later

// Fork: blocking one persona of another account (tyne-chat/tyne#921), where
// blocking the account sits (tyne-chat/tyne#1234): Block persona in the "…"
// at the top right of the persona's profile, as Block user is in the
// account's (`user_profile_actions_sheet.dart`), and a round Unblock beside it
// while blocked, as `UserProfileRelationshipButton` shows for a blocked
// account. The long-press menu adds the same before the account's Block
// (`menus/items/fork_persona_block.dart`). It asks first, as blocking an
// account does: a danger confirmation to block, a plain one to unblock; Shift
// skips it on a keyboard. One request each, never retried; a failure shows a
// toast.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/talker.dart';
import 'package:fluxer_app/features/chat/utils/messages/fork_blocked_persona.dart';
import 'package:fluxer_app/features/profile/presentation/sheets/confirmation_sheet.dart';
import 'package:fluxer_app/features/profile/providers/persona_blocks_provider.dart';
import 'package:fluxer_app/features/ui/action_menu/fluxer_action_menu.dart';
import 'package:fluxer_app/features/ui/button/fluxer_button.dart';
import 'package:fluxer_app/features/ui/button/fluxer_button_variant.dart';
import 'package:fluxer_app/features/ui/tappable/fluxer_key_modifiers.dart';
import 'package:fluxer_app/features/ui/toast/fluxer_toast.dart';
import 'package:fluxer_app/features/ui/toast/toast_provider.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/l10n_fork/fork_localizations_x.dart';
import 'package:fluxer_app/shared/icons/phosphor.dart';

/// One persona of another account, named as the confirmations name it.
@immutable
class PersonaBlockTarget {
  const PersonaBlockTarget({
    required this.userId,
    required this.personaId,
    required this.personaName,
    required this.ownerName,
  });

  final String userId;
  final String personaId;
  final String personaName;
  final String ownerName;
}

bool _isBlocked(Set<String> keys, PersonaBlockTarget target) =>
    keys.contains(personaBlockKey(target.userId, target.personaId));

/// Block persona or Unblock persona, whichever [isBlocked] says applies.
FluxerMenuItem personaBlockMenuItem({
  required FluxerLocalizations l10n,
  required bool isBlocked,
  required FluxerSelectCallback onSelect,
}) {
  return FluxerMenuItem(
    label: isBlocked
        ? l10n.fork.personaUnblockConfirmTitle
        : l10n.fork.personaBlockConfirmTitle,
    icon: PhosphorIconsFill.prohibit,
    isDanger: !isBlocked,
    onSelect: onSelect,
  );
}

/// Asks, then blocks or unblocks [target], whichever applies when called.
/// Everything it needs from [container] is read before the first await, so
/// it finishes after the profile or menu that started it has closed.
Future<void> confirmTogglePersonaBlock(
  BuildContext context,
  ProviderContainer container,
  PersonaBlockTarget target, {
  bool skipConfirm = false,
}) async {
  final FluxerLocalizations l10n = FluxerLocalizations.of(context);
  final PersonaBlocksNotifier blocks = container.read(
    blockedPersonaKeysProvider.notifier,
  );
  final Toast toast = container.read(toastProvider.notifier);
  final bool isBlocked = _isBlocked(
    container.read(blockedPersonaKeysProvider),
    target,
  );
  if (!skipConfirm) {
    final bool confirmed = isBlocked
        ? await UserProfileConfirmationSheet.show(
            context,
            title: l10n.fork.personaUnblockConfirmTitle,
            description: l10n.fork.personaUnblockConfirmDescription(
              target.personaName,
            ),
            primaryLabel: l10n.fork.personaUnblockButton,
            primaryVariant: FluxerButtonVariant.primary,
          )
        : await UserProfileConfirmationSheet.show(
            context,
            title: l10n.fork.personaBlockConfirmTitle,
            description: l10n.fork.personaBlockConfirmDescription(
              target.personaName,
              target.ownerName,
            ),
            primaryLabel: l10n.fork.personaBlockButton,
            primaryVariant: FluxerButtonVariant.dangerPrimary,
          );
    if (!confirmed) {
      return;
    }
  }
  try {
    if (isBlocked) {
      await blocks.unblock(target.userId, target.personaId);
    } else {
      await blocks.block(target.userId, target.personaId);
    }
  } on Object catch (err, st) {
    talker.warning(
      '[PersonaBlockActions] Failed to change the block: $err',
      err,
      st,
    );
    toast.show(
      FluxerToast(
        message: isBlocked
            ? l10n.fork.personaUnblockFailed
            : l10n.fork.personaBlockFailed,
        variant: FluxerToastVariant.danger,
      ),
    );
  }
}

/// The persona's "…" menu, opened at [position], as
/// `UserProfileActionsSheet.show` opens the account's.
Future<void> showPersonaActionsMenu(
  BuildContext context,
  WidgetRef ref, {
  required Offset position,
  required PersonaBlockTarget target,
}) {
  final ProviderContainer container = ref.container;
  return FluxerActionMenu.showReactive(
    context,
    position: position,
    builder: (BuildContext menuContext, WidgetRef menuRef, VoidCallback close) {
      return <Widget>[
        personaBlockMenuItem(
          l10n: FluxerLocalizations.of(menuContext),
          isBlocked: _isBlocked(
            menuRef.watch(blockedPersonaKeysProvider),
            target,
          ),
          onSelect: (FluxerKeyModifiers modifiers) {
            close();
            if (!context.mounted) {
              return;
            }
            unawaited(
              confirmTogglePersonaBlock(
                context,
                container,
                target,
                skipConfirm: modifiers.shift,
              ),
            );
          },
        ),
      ];
    },
  );
}

/// A round Unblock while the persona is blocked, as
/// `UserProfileRelationshipButton` shows one for a blocked account.
class PersonaUnblockButton extends ConsumerWidget {
  const PersonaUnblockButton({required this.target, super.key});

  final PersonaBlockTarget target;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!_isBlocked(ref.watch(blockedPersonaKeysProvider), target)) {
      return const SizedBox.shrink();
    }
    return FluxerButton.circleAlt(
      icon: PhosphorIconsFill.prohibit,
      semanticLabel: FluxerLocalizations.of(
        context,
      ).fork.personaUnblockConfirmTitle,
      onPressed: () =>
          unawaited(confirmTogglePersonaBlock(context, ref.container, target)),
    );
  }
}
