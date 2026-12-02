import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/input/providers/message_keyboard_navigation_provider.dart';

// Fork: a voice channel's chat sheet shows a second message list over the
// current page. Closing it must hand keyboard navigation back to the page's
// list instead of clearing it (tyne-chat/tyne#1048).

class _List {
  _List(this.name, this.log);

  final String name;
  final List<String> log;

  void next() => log.add('$name next');

  void previous() => log.add('$name previous');

  void registerIn(MessageKeyboardNavigationCoordinator coordinator) =>
      coordinator.register(focusNext: next, focusPrevious: previous);

  void unregisterFrom(MessageKeyboardNavigationCoordinator coordinator) =>
      coordinator.unregister(focusNext: next, focusPrevious: previous);
}

void main() {
  group('MessageKeyboardNavigationCoordinator (tyne-chat/tyne#1048)', () {
    test('closing the sheet hands navigation back to the page`s list', () {
      final List<String> log = <String>[];
      final MessageKeyboardNavigationCoordinator coordinator =
          MessageKeyboardNavigationCoordinator();
      final _List page = _List('page', log)..registerIn(coordinator);
      final _List sheet = _List('sheet', log)..registerIn(coordinator);

      coordinator
        ..focusNext()
        ..focusPrevious();
      expect(log, <String>['sheet next', 'sheet previous']);

      sheet.unregisterFrom(coordinator);
      log.clear();
      coordinator
        ..focusNext()
        ..focusPrevious();
      expect(coordinator.hasHandlers, isTrue);
      expect(log, <String>['page next', 'page previous']);

      page.unregisterFrom(coordinator);
      expect(coordinator.hasHandlers, isFalse);
    });

    test('an older list leaving keeps the newer one in charge', () {
      final List<String> log = <String>[];
      final MessageKeyboardNavigationCoordinator coordinator =
          MessageKeyboardNavigationCoordinator();
      final _List older = _List('older', log)..registerIn(coordinator);
      final _List newer = _List('newer', log)..registerIn(coordinator);

      older.unregisterFrom(coordinator);
      coordinator.focusNext();
      expect(log, <String>['newer next']);

      newer.unregisterFrom(coordinator);
      expect(coordinator.hasHandlers, isFalse);
    });
  });
}
