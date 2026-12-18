// SPDX-License-Identifier: AGPL-3.0-or-later

// Fork: sheets that hold unsaved edits (tyne-chat/tyne#1270). Upstream closes
// every sheet when the route changes (`FluxerSheetRoute`), and when the
// connection fails the router swaps the whole app for the Reconnecting screen;
// both threw a persona editor's edits away. A sheet marked here stays open
// over a route change, and Reconnecting waits until it closes or its edits are
// saved or discarded.
//
// A notification, a link or a call that would take the person elsewhere asks
// first (`forkAskBeforeLeavingUnsavedSheets`): Keep editing stays, Discard
// changes closes the marked sheets and goes on. A change that replaces the
// page under the sheet without asking (sign-out, an expired session, the
// system stopping the app) still closes it; the persona editor's draft on the
// device (tyne-chat/tyne#1267) brings those edits back.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/features/ui/settings/fork_discard_changes_sheet.dart';
import 'package:fluxer_app/material_ui.dart';

class ForkUnsavedSheets extends ChangeNotifier {
  // Each marked route, with what its owner does when the edits are discarded
  // from outside it.
  final Map<Route<dynamic>, VoidCallback?> _routes =
      <Route<dynamic>, VoidCallback?>{};
  bool _notifyScheduled = false;
  bool _asking = false;
  // Set while the caller's navigation runs again after the question, which
  // reaches the same check.
  bool _leaving = false;

  bool get isEmpty => _routes.isEmpty;

  bool holds(Route<dynamic> route) => _routes.containsKey(route);

  /// Marks [route] as holding unsaved edits, or no longer. [onDiscard] runs
  /// when the person discards them from outside the sheet, just before it
  /// closes. Listeners hear of it in a microtask: an editor unmarks itself
  /// from `dispose`, while the widget tree is locked, and the router rebuilds
  /// when it hears.
  void mark(
    Route<dynamic>? route, {
    required bool unsaved,
    VoidCallback? onDiscard,
  }) {
    if (route == null) {
      return;
    }
    final bool changed = unsaved != _routes.containsKey(route);
    if (unsaved) {
      _routes[route] = onDiscard;
    } else {
      _routes.remove(route);
    }
    if (changed) {
      _notifySoon();
    }
  }

  /// Discards the edits of every marked sheet and closes it, with anything
  /// opened over it.
  void discardAll() {
    final List<MapEntry<Route<dynamic>, VoidCallback?>> entries = _routes
        .entries
        .toList()
        .reversed
        .toList();
    _routes.clear();
    if (entries.isEmpty) {
      return;
    }
    for (final MapEntry<Route<dynamic>, VoidCallback?> entry in entries) {
      entry.value?.call();
      final Route<dynamic> route = entry.key;
      final NavigatorState? navigator = route.navigator;
      if (navigator == null || !navigator.mounted || !route.isActive) {
        continue;
      }
      navigator.popUntil((Route<dynamic> top) => top == route);
      if (route.isCurrent) {
        navigator.pop();
      }
    }
    _notifySoon();
  }

  /// A context inside the newest marked sheet, to ask from.
  BuildContext? _questionContext() {
    for (final Route<dynamic> route in _routes.keys.toList().reversed) {
      if (route is ModalRoute<dynamic> && route.isActive) {
        final BuildContext? context = route.subtreeContext;
        if (context != null && context.mounted) {
          return context;
        }
      }
    }
    return null;
  }

  void _notifySoon() {
    if (_notifyScheduled) {
      return;
    }
    _notifyScheduled = true;
    scheduleMicrotask(() {
      _notifyScheduled = false;
      notifyListeners();
    });
  }
}

/// The app's one registry, which the router and the sheets read.
final ForkUnsavedSheets forkUnsavedSheets = ForkUnsavedSheets();

/// Whether the redirect to Reconnecting waits: a sheet holds unsaved edits.
bool forkHoldsReconnecting() => !forkUnsavedSheets.isEmpty;

/// Runs the router's redirect again whenever a sheet is marked or unmarked,
/// so Reconnecting follows once the last unsaved sheet is done.
void forkRefreshRouterOnUnsavedSheets(Ref ref, VoidCallback refresh) {
  forkUnsavedSheets.addListener(refresh);
  ref.onDispose(() => forkUnsavedSheets.removeListener(refresh));
}

/// Before a notification, a link or a call takes the person elsewhere: with
/// no sheet holding unsaved edits, returns false and the caller goes on.
/// Otherwise returns true, and the caller stops: the person is asked
/// (**Discard unsaved changes?**), and [leave] runs only after **Discard
/// changes**, once the sheets have closed. A second request while the
/// question is open is dropped.
bool forkAskBeforeLeavingUnsavedSheets(VoidCallback leave) {
  if (forkUnsavedSheets.isEmpty || forkUnsavedSheets._leaving) {
    return false;
  }
  if (!forkUnsavedSheets._asking) {
    unawaited(_askThenLeave(leave));
  }
  return true;
}

Future<void> _askThenLeave(VoidCallback leave) async {
  final ForkUnsavedSheets sheets = forkUnsavedSheets;
  final BuildContext? context = sheets._questionContext();
  if (context == null) {
    // Nowhere to ask from: leave as upstream would; the editor keeps its
    // draft.
    _leave(sheets, leave);
    return;
  }
  sheets._asking = true;
  final bool discard;
  try {
    discard = await confirmDiscardChanges(context);
  } finally {
    sheets._asking = false;
  }
  if (!discard) {
    return;
  }
  sheets.discardAll();
  _leave(sheets, leave);
}

void _leave(ForkUnsavedSheets sheets, VoidCallback leave) {
  sheets._leaving = true;
  try {
    leave();
  } finally {
    sheets._leaving = false;
  }
}
