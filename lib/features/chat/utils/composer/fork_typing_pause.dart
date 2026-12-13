import 'dart:async';

/// Lets work that would run on every keystroke wait until typing pauses
/// (tyne-chat/tyne#911): the composer's `/gif` autocomplete searches once the
/// query stops changing, not once per letter, whichever way the change came
/// in (the open list, a `/gif` command's query field, a refocus).
///
/// Each [wait] replaces the one before it: of a burst of calls less than
/// [delay] apart, only the last completes with true, [delay] after it was
/// made. The others complete with false as soon as the next call comes, as
/// does a wait still pending when [cancel] is called.
class ForkTypingPause {
  ForkTypingPause(this.delay);

  final Duration delay;
  Timer? _timer;
  Completer<bool>? _pending;

  /// Completes with true once [delay] passes without another [wait] or a
  /// [cancel], and with false as soon as one comes.
  Future<bool> wait() {
    cancel();
    final Completer<bool> pending = Completer<bool>();
    _pending = pending;
    _timer = Timer(delay, () {
      _timer = null;
      _pending = null;
      pending.complete(true);
    });
    return pending.future;
  }

  /// Ends the pending wait, if any, with false. Call it from `dispose`, so no
  /// timer outlives its owner.
  void cancel() {
    _timer?.cancel();
    _timer = null;
    final Completer<bool>? pending = _pending;
    _pending = null;
    pending?.complete(false);
  }
}
