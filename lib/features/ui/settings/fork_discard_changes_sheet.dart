// SPDX-License-Identifier: AGPL-3.0-or-later

// Fork: asks before Reset, or a persona copy's Cancel, throws unsaved changes
// away (tyne-chat/tyne#1258), as the web app's ForkDiscardChangesModal does.
// Upstream's save bar and header banner hand their Reset to
// `forkConfirmedReset`.
//
// Built so that a fumble cannot discard:
// - Keep editing is the default: it takes the focus where buttons take it at
//   all (desktop pointer layouts), and it sits at the bottom, under the thumb
//   that pressed Reset.
// - Discard takes no tap or key for a moment after the sheet opens, so a
//   double tap on Reset or a quick second Space does not reach it.
// - A key held from before the sheet opened (the Enter or Space that pressed
//   Reset) repeats; those repeats press neither button.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/ui/bottom_sheet/fluxer_bottom_sheet.dart';
import 'package:fluxer_app/features/ui/button/fluxer_button.dart';
import 'package:fluxer_app/features/ui/tappable/fluxer_autofocus.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/l10n_fork/fork_localizations_x.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/utils/fluxer_haptics.dart';

/// How long Discard ignores taps and keys after the sheet opens.
const Duration kForkDiscardArmDelay = Duration(milliseconds: 600);

/// [onReset], asked first (tyne-chat/tyne#1258).
VoidCallback forkConfirmedReset(BuildContext context, VoidCallback onReset) {
  return () => unawaited(_confirmThen(context, onReset));
}

Future<void> _confirmThen(BuildContext context, VoidCallback onDiscard) async {
  final bool discard = await confirmDiscardChanges(context);
  // The bar is gone with whatever it would reset.
  if (discard && context.mounted) {
    onDiscard();
  }
}

/// Asks whether to throw unsaved changes away: true only for Discard.
Future<bool> confirmDiscardChanges(BuildContext context) async {
  final FluxerLocalizations l10n = FluxerLocalizations.of(context);
  final bool? discard = await FluxerBottomSheet.show<bool>(
    context,
    useRootNavigator: true,
    title: l10n.fork.discardChangesTitle,
    builder: (BuildContext sheetContext, VoidCallback close) =>
        const ForkDiscardChangesBody(),
  );
  return discard ?? false;
}

/// The sheet's text and buttons; pops true for Discard, false for Keep
/// editing.
@visibleForTesting
class ForkDiscardChangesBody extends StatefulWidget {
  const ForkDiscardChangesBody({super.key});

  @override
  State<ForkDiscardChangesBody> createState() => _ForkDiscardChangesBodyState();
}

class _ForkDiscardChangesBodyState extends State<ForkDiscardChangesBody> {
  static final Set<LogicalKeyboardKey> _activationKeys = <LogicalKeyboardKey>{
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.numpadEnter,
    LogicalKeyboardKey.space,
  };

  bool _armed = false;
  Timer? _armTimer;

  /// Keys pressed since the sheet opened.
  final Set<LogicalKeyboardKey> _freshKeys = <LogicalKeyboardKey>{};

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
    _armTimer = Timer(kForkDiscardArmDelay, () {
      if (mounted) {
        setState(() => _armed = true);
      }
    });
  }

  @override
  void dispose() {
    _armTimer?.cancel();
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  // Runs before the focused button's shortcuts see the key.
  bool _onKey(KeyEvent event) {
    if (event is KeyDownEvent) {
      _freshKeys.add(event.logicalKey);
    } else if (event is KeyUpEvent) {
      _freshKeys.remove(event.logicalKey);
    }
    return false;
  }

  /// False while an Enter or Space held from before the sheet opened is down.
  bool get _noHeldKey => HardwareKeyboard.instance.logicalKeysPressed
      .where(_activationKeys.contains)
      .every(_freshKeys.contains);

  void _keepEditing() {
    if (_noHeldKey) {
      Navigator.of(context).pop(false);
    }
  }

  void _discard() {
    if (!_armed || !_noHeldKey) {
      return;
    }
    FluxerHaptics.warning();
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final layout = context.layout;
    return Padding(
      padding: EdgeInsets.fromLTRB(layout.s4, 0, layout.s4, 0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              l10n.fork.discardChangesDescription,
              style: context.textStyles.bodySmall.copyWith(
                color: context.colors.textSecondary,
                height: 1.4,
              ),
            ),
            SizedBox(height: layout.s4),
            FluxerButton.dangerPrimary(
              onPressed: _discard,
              label: l10n.fork.discardChangesConfirm,
            ),
            SizedBox(height: layout.s2),
            FluxerAutofocus(
              child: FluxerButton.secondary(
                onPressed: _keepEditing,
                label: l10n.fork.discardChangesKeepEditing,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
