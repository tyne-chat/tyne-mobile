import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef MessageKeyboardNavigationHandler = void Function();

class MessageKeyboardNavigationCoordinator {
  MessageKeyboardNavigationHandler? _focusNext;
  MessageKeyboardNavigationHandler? _focusPrevious;

  bool get hasHandlers => _focusNext != null || _focusPrevious != null;

  void register({
    required MessageKeyboardNavigationHandler focusNext,
    required MessageKeyboardNavigationHandler focusPrevious,
  }) {
    _focusNext = focusNext;
    _focusPrevious = focusPrevious;
    _forkRemember(this, focusNext, focusPrevious);
  }

  void unregister({
    required MessageKeyboardNavigationHandler focusNext,
    required MessageKeyboardNavigationHandler focusPrevious,
  }) {
    // Fork: hand back to the newest list still registered (tyne-chat/tyne#1048).
    final _ForkRegistration? newest = _forkForget(
      this,
      focusNext,
      focusPrevious,
    );
    if (_focusNext == focusNext) {
      _focusNext = newest?.focusNext;
    }
    if (_focusPrevious == focusPrevious) {
      _focusPrevious = newest?.focusPrevious;
    }
  }

  void focusNext() => _focusNext?.call();

  void focusPrevious() => _focusPrevious?.call();
}

final messageKeyboardNavigationProvider =
    Provider<MessageKeyboardNavigationCoordinator>(
      (Ref ref) => MessageKeyboardNavigationCoordinator(),
    );

// Fork: every message list registers here, and a voice channel's chat sheet
// shows a second one over the current page. The coordinator kept only the
// last one, so closing the sheet cleared the handlers while the page's list
// was still on screen, and keyboard navigation between messages stopped
// until it was rebuilt (tyne-chat/tyne#1048). Every registered pair is kept;
// unregistering one hands back to the newest one left.
typedef _ForkRegistration = ({
  MessageKeyboardNavigationHandler focusNext,
  MessageKeyboardNavigationHandler focusPrevious,
});

final Expando<List<_ForkRegistration>> _forkRegistrations =
    Expando<List<_ForkRegistration>>();

void _forkRemember(
  MessageKeyboardNavigationCoordinator coordinator,
  MessageKeyboardNavigationHandler focusNext,
  MessageKeyboardNavigationHandler focusPrevious,
) {
  (_forkRegistrations[coordinator] ??= <_ForkRegistration>[]).add((
    focusNext: focusNext,
    focusPrevious: focusPrevious,
  ));
}

/// Forgets the pair and returns the newest one still registered.
_ForkRegistration? _forkForget(
  MessageKeyboardNavigationCoordinator coordinator,
  MessageKeyboardNavigationHandler focusNext,
  MessageKeyboardNavigationHandler focusPrevious,
) {
  final List<_ForkRegistration>? registrations =
      _forkRegistrations[coordinator];
  if (registrations == null) {
    return null;
  }
  registrations.removeWhere(
    (_ForkRegistration r) =>
        r.focusNext == focusNext && r.focusPrevious == focusPrevious,
  );
  return registrations.isEmpty ? null : registrations.last;
}
