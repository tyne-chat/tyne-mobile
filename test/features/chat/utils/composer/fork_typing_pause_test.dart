// Fork: the wait behind the composer's `/gif` search (tyne-chat/tyne#911).
import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/utils/composer/fork_typing_pause.dart';

void main() {
  const Duration delay = Duration(milliseconds: 300);

  test('a wait ends with true once the delay passes', () {
    fakeAsync((FakeAsync async) {
      final ForkTypingPause pause = ForkTypingPause(delay);
      bool? result;
      unawaited(pause.wait().then((bool paused) => result = paused));

      async.elapse(const Duration(milliseconds: 299));
      expect(result, isNull);
      async.elapse(const Duration(milliseconds: 1));
      expect(result, isTrue);
      expect(async.pendingTimers, isEmpty);
    });
  });

  test(
    'of a burst of waits only the last ends with true, a delay after it',
    () {
      fakeAsync((FakeAsync async) {
        final ForkTypingPause pause = ForkTypingPause(delay);
        final List<bool?> results = List<bool?>.filled(3, null);
        for (int i = 0; i < 3; i++) {
          unawaited(pause.wait().then((bool paused) => results[i] = paused));
          async.elapse(const Duration(milliseconds: 200));
        }

        // 600 ms after the first wait, 200 ms after the last.
        expect(results, <bool?>[false, false, null]);
        async.elapse(const Duration(milliseconds: 100));
        expect(results, <bool?>[false, false, true]);
        expect(async.pendingTimers, isEmpty);
      });
    },
  );

  test('cancel ends a pending wait with false and leaves no timer', () {
    fakeAsync((FakeAsync async) {
      final ForkTypingPause pause = ForkTypingPause(delay);
      bool? result;
      unawaited(pause.wait().then((bool paused) => result = paused));

      pause.cancel();
      async.flushMicrotasks();
      expect(result, isFalse);
      expect(async.pendingTimers, isEmpty);

      pause.cancel();
      async.elapse(delay);
      expect(result, isFalse);
    });
  });

  test('a wait after a cancel still ends with true', () {
    fakeAsync((FakeAsync async) {
      final ForkTypingPause pause = ForkTypingPause(delay)..cancel();
      bool? result;
      unawaited(pause.wait().then((bool paused) => result = paused));

      async.elapse(delay);
      expect(result, isTrue);
    });
  });
}
