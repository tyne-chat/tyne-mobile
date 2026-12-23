// SPDX-License-Identifier: AGPL-3.0-or-later

// Fork: a settings page that keeps its unsaved edits (tyne-chat/tyne#1274,
// tyne-chat/tyne#463). Upstream guards only the wide layouts' settings windows;
// a phone's settings pages, and channel settings everywhere, threw the edits
// away on Back.
//
// The rule is the wide layouts' own (FluxerUnsavedChangesGuard): every way out
// is refused while a FluxerSettingsSheet below has unsaved edits, and its save
// bar flashes. A notification, a link or a call asks first, and Reconnecting
// waits (fork_unsaved_sheets.dart).

import 'package:fluxer_app/features/ui/bottom_sheet/fork_unsaved_sheets.dart';
import 'package:fluxer_app/features/ui/settings/fluxer_unsaved_changes_controller.dart';
import 'package:fluxer_app/features/ui/settings/fluxer_unsaved_changes_guard.dart';
import 'package:fluxer_app/features/ui/settings/fluxer_unsaved_changes_scope.dart';
import 'package:fluxer_app/material_ui.dart';

/// Refuses to let its route close while a settings sheet in [child] has
/// unsaved edits. Buttons that close the route themselves use
/// `Navigator.maybePop` or [forkRefusesToLeave]: `pop` does not ask.
class ForkUnsavedPageGuard extends StatefulWidget {
  const ForkUnsavedPageGuard({required this.child, super.key});

  final Widget child;

  @override
  State<ForkUnsavedPageGuard> createState() => _ForkUnsavedPageGuardState();
}

class _ForkUnsavedPageGuardState extends State<ForkUnsavedPageGuard> {
  static final Set<_ForkUnsavedPageGuardState> _live =
      <_ForkUnsavedPageGuardState>{};

  final FluxerUnsavedChangesController _controller =
      FluxerUnsavedChangesController();
  ModalRoute<dynamic>? _route;

  @override
  void initState() {
    super.initState();
    _live.add(this);
    _controller.addListener(_markRoute);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
  }

  @override
  void dispose() {
    _live.remove(this);
    forkUnsavedSheets.mark(_route, unsaved: false);
    _controller.dispose();
    super.dispose();
  }

  void _markRoute() => forkUnsavedSheets.mark(
    _route,
    unsaved: _controller.isDirty,
    // Some pages keep their edits outside the page, where closing it would
    // leave them.
    onDiscard: () => _controller.dirtyEntry?.onReset(),
  );

  bool _isInside(Route<dynamic> route) {
    BuildContext? context = this.context;
    while (context != null) {
      final ModalRoute<dynamic>? enclosing = ModalRoute.of(context);
      if (enclosing == route) {
        return true;
      }
      context = enclosing?.navigator?.context;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => FluxerUnsavedChangesGuard(
    controller: _controller,
    showsHeaderBanner: false,
    child: widget.child,
  );
}

/// Whether the settings around [context] have unsaved edits; if so, their save
/// bar flashes, and the caller stays where it is.
bool forkRefusesToLeave(BuildContext context) =>
    FluxerUnsavedChangesScope.read(context)?.controller.blocksNavigation() ??
    false;

/// The same for a whole [route], for a gesture that closes it from outside: a
/// page inside it, or in a navigator of its own, has unsaved edits.
bool forkRouteRefusesToClose(Route<dynamic> route) {
  for (final _ForkUnsavedPageGuardState guard
      in _ForkUnsavedPageGuardState._live) {
    if (guard._controller.isDirty && guard._isInside(route)) {
      return guard._controller.blocksNavigation();
    }
  }
  return false;
}
