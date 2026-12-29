// Fork: a check with the server after a lost connection is owed until it is
// made (tyne-chat/tyne#1437, tyne-chat/tyne#1459, tyne-chat/tyne#1460).
// Upstream asks for one when something happens (the connection comes back, a
// channel is opened, another load ends), and remembers in one flag that one
// came at a bad moment. A load that takes the window over can clear that flag,
// or set it for a check that is on its way already. Here the state decides, not
// the event. `fluxer_app/formal/phone-rest/` in tyne shows that it is enough.
import 'dart:async';

import 'package:fluxer_app/core/providers/gateway/gateway_ready_provider.dart';
import 'package:fluxer_app/features/chat/providers/core/message_sync.dart';
import 'package:fluxer_app/features/chat/providers/core/view_model_context.dart';
import 'package:fluxer_app/features/chat/providers/core/view_state.dart';
import 'package:fluxer_app/features/chat/utils/messages/message_page_sync.dart';

/// Which channel, and what it has missed.
typedef _Owed = ({String channelId, ResyncGenerations missed});

class ForkOwedCheck {
  ForkOwedCheck(this._ctx);

  final ViewModelContext _ctx;

  bool _isScheduled = false;

  /// What the page that is shown was asked for after. Null while nothing is
  /// shown, as what comes next may be a stored list.
  _Owed? _shown;

  /// The check that was asked for from here last.
  _Owed? _asked;

  /// The check that the server has refused, where asking again does not help.
  _Owed? _refused;

  _Owed get _owed => (
    channelId: _ctx.state.channelId,
    missed: _ctx.sync.currentResyncGenerations(),
  );

  void reset() {
    _shown = null;
    _asked = null;
    _refused = null;
  }

  void begins() => _refused = null;

  /// A page has taken the list's place that was asked for when [asOf] was
  /// missed.
  void shows(String channelId, {required ResyncGenerations asOf}) =>
      _shown = _isEmpty ? null : (channelId: channelId, missed: asOf);

  void refused() => _refused = _owed;

  /// To call whenever the state has changed, and when a page or the reader's
  /// finger no longer holds the list.
  void check() {
    if (_isEmpty || _ctx.state.channelId != _shown?.channelId) {
      _shown = null;
    }
    if (_isScheduled || !_isDue) {
      return;
    }
    _isScheduled = true;
    // Whoever changed the state may be about to ask for a page.
    scheduleMicrotask(_run);
  }

  bool get _isEmpty => _ctx.state.messages.every(isLocalOnlyMessage);

  bool get _isDue {
    final ChatViewState state = _ctx.state;
    return state.channelId.isNotEmpty &&
        !state.isLoading &&
        !state.isSyncingMessages &&
        !state.messageLoadFailed &&
        !_ctx.pagination.userScrollActive &&
        _ctx.realtime.armedSwap == null &&
        _ctx.sync.syncRetryTimer == null &&
        _ctx.sync.messagesNeedResync(state.channelId) &&
        // A channel that was opened at a message has not been checked as a whole,
        // but what it shows is new.
        _shown != _owed &&
        _refused != _owed &&
        // An empty list is ForkRefill's.
        !_isEmpty &&
        // Before that, READY would only ask again.
        _ctx.ref.read(gatewayReadyProvider) &&
        !_ctx.sync.gatewayAwaitsFreshSession();
  }

  void _run() {
    _isScheduled = false;
    if (!_ctx.ref.mounted || !_isDue) {
      return;
    }
    final _Owed owed = _owed;
    if (owed == _asked) {
      // The last one came to nothing. Never a loop of requests: this one waits,
      // and each further one longer.
      _ctx.sync.forkCheckLater(owed.channelId);
      return;
    }
    _asked = owed;
    unawaited(_ctx.sync.reconcileCurrentChannelFromNetwork());
  }
}
