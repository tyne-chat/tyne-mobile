// SPDX-License-Identifier: AGPL-3.0-or-later

// Fork: sheets that hold unsaved edits (tyne-chat/tyne#1270). Upstream closes
// every sheet when the route changes (`FluxerSheetRoute`), and when the
// connection fails the router swaps the whole app for the Reconnecting screen;
// both threw a persona editor's edits away. A sheet marked here stays open
// over a route change, and Reconnecting waits until it closes or its edits are
// saved or discarded.
//
// A change that replaces the page under the sheet (sign-out, an account
// switch) still closes it, as do calls and jumps to a channel or message, from
// a notification or a link (`popShellCoveringPages`); the persona editor's
// draft on the device (tyne-chat/tyne#1267) brings those edits back.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/material_ui.dart';

class ForkUnsavedSheets extends ChangeNotifier {
  final Set<Route<dynamic>> _routes = <Route<dynamic>>{};
  bool _notifyScheduled = false;

  bool get isEmpty => _routes.isEmpty;

  bool holds(Route<dynamic> route) => _routes.contains(route);

  /// Marks [route] as holding unsaved edits, or no longer. Listeners hear of
  /// it in a microtask: an editor unmarks itself from `dispose`, while the
  /// widget tree is locked, and the router rebuilds when it hears.
  void mark(Route<dynamic>? route, {required bool unsaved}) {
    if (route == null) {
      return;
    }
    final bool changed = unsaved ? _routes.add(route) : _routes.remove(route);
    if (!changed || _notifyScheduled) {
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
