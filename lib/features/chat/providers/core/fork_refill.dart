// Fork (tyne-chat/tyne#1433): asks for messages when the list runs empty.
//
// When everything that is shown was deleted, upstream shows the start of the
// channel, although older messages are still there: nothing asks for them, and
// scrolling has no message to ask from. Here a list that is empty although the
// channel goes on asks for the newest page.
//
// One request for each time the list runs empty. If its page shows nothing
// either, because all of it was deleted while it was on its way, the next one
// waits for the server to tell of another deletion, or of a message, so this
// cannot go round in circles. When the request fails, upstream's message with the button to try
// again shows.
//
// This is the rule `refills` of the model in `fluxer_app/formal/phone-history/`
// of tyne.
import 'dart:async';

import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/features/chat/providers/core/view_model_context.dart';
import 'package:fluxer_app/features/chat/providers/core/view_state.dart';
import 'package:fluxer_app/features/chat/utils/messages/message_page_sync.dart';

class ForkRefill {
  ForkRefill(this._ctx);

  final ViewModelContext _ctx;

  bool _isScheduled = false;

  /// The open channel, once it has shown a message or got one to show. A list
  /// that is empty from the start is its loader's business.
  String? _filledChannelId;

  /// How many deletions were known when the last page was asked for, until a
  /// message shows again.
  int? _goneWhenAsked;

  void reset() {
    _filledChannelId = null;
    _goneWhenAsked = null;
  }

  /// All that a page had for the channel is gone.
  // ignore: use_setters_to_change_properties // Fork: this says what happened.
  void lostPage(String channelId) => _filledChannelId = channelId;

  /// The server told of a message that does not go into the list, which does not
  /// reach there. If the list is empty, it can only come with a page.
  void missedNews() {
    if (_ctx.state.messages.every(isLocalOnlyMessage)) {
      _filledChannelId = _ctx.state.channelId;
      _goneWhenAsked = null;
      check();
    }
  }

  /// To call whenever the state has changed, and when a page no longer holds
  /// the list back.
  void check() {
    final ChatViewState state = _ctx.state;
    if (state.messages.any((message) => !isLocalOnlyMessage(message))) {
      _filledChannelId = state.channelId;
      _goneWhenAsked = null;
    } else if (state.channelId != _filledChannelId) {
      reset();
    } else {
      // The list from an earlier visit still has what is gone from this one
      // (tyne-chat/tyne#1438).
      _ctx.parked.parkedWindows.remove(state.channelId);
    }
    if (_isScheduled || !_isNeeded) {
      return;
    }
    _isScheduled = true;
    // Whoever changed the state may be about to ask for a page.
    scheduleMicrotask(_refill);
  }

  bool get _isNeeded {
    final ChatViewState state = _ctx.state;
    return state.channelId.isNotEmpty &&
        state.channelId == _filledChannelId &&
        !state.isLoading &&
        !state.isSyncingMessages &&
        !state.messageLoadFailed &&
        (state.hasMoreMessages || state.hasMoreNewerMessages) &&
        _ctx.realtime.armedSwap == null &&
        state.messages.every(isLocalOnlyMessage);
  }

  void _refill() {
    _isScheduled = false;
    if (!_ctx.ref.mounted || !_isNeeded) {
      return;
    }
    final int gone = _ctx.ref
        .read(fluxerDatabaseProvider)
        .messageDao
        .forkNews
        .goneCount;
    if (gone == _goneWhenAsked) {
      return;
    }
    _goneWhenAsked = gone;
    unawaited(
      _ctx.sync.refreshMessagesFromNetwork(
        _ctx.state.channelId,
        isDirectLatestLoad: true,
        showLoadingSpinner: true,
      ),
    );
  }
}
