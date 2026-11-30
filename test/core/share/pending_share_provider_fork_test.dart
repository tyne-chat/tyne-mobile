// Fork: regression tests proving PendingShare fences overlapping
// getInitialMedia() futures and stream subscriptions across rebuilds and
// disposal (tyne-chat/tyne#955).

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/share/pending_share_provider.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

class _ScriptedReceiveSharingIntent extends ReceiveSharingIntent {
  final List<Completer<List<SharedMediaFile>>> initialCompleters =
      <Completer<List<SharedMediaFile>>>[];
  final List<StreamController<List<SharedMediaFile>>> streamControllers =
      <StreamController<List<SharedMediaFile>>>[];
  int activeSubscriptions = 0;
  int cancelledSubscriptions = 0;

  @override
  Future<List<SharedMediaFile>> getInitialMedia() {
    final Completer<List<SharedMediaFile>> completer =
        Completer<List<SharedMediaFile>>();
    initialCompleters.add(completer);
    return completer.future;
  }

  @override
  Stream<List<SharedMediaFile>> getMediaStream() {
    late final StreamController<List<SharedMediaFile>> controller;
    controller = StreamController<List<SharedMediaFile>>.broadcast(
      onListen: () => activeSubscriptions++,
      onCancel: () {
        activeSubscriptions--;
        cancelledSubscriptions++;
      },
    );
    streamControllers.add(controller);
    return controller.stream;
  }

  @override
  Future<dynamic> reset() async {}

  Future<void> dispose() async {
    for (final StreamController<List<SharedMediaFile>> c in streamControllers) {
      await c.close();
    }
  }
}

/// A share stream whose cancel fails, as a platform stream's teardown can.
class _FailingCancelReceiveSharingIntent extends ReceiveSharingIntent {
  int listens = 0;
  int cancels = 0;

  @override
  Future<List<SharedMediaFile>> getInitialMedia() =>
      Completer<List<SharedMediaFile>>().future;

  @override
  Stream<List<SharedMediaFile>> getMediaStream() {
    return StreamController<List<SharedMediaFile>>(
      onListen: () => listens++,
      onCancel: () {
        cancels++;
        return Future<void>.error(StateError('cancel failed'));
      },
    ).stream;
  }

  @override
  Future<dynamic> reset() async {}
}

class _MobilePendingShare extends PendingShare {
  @override
  bool get forkIsMobilePlatform => true;
}

void main() {
  test(
    'invalidating PendingShare fences stale getInitialMedia and cancels prior stream subscription',
    () async {
      final ReceiveSharingIntent previous = ReceiveSharingIntent.instance;
      final _ScriptedReceiveSharingIntent fakeIntent =
          _ScriptedReceiveSharingIntent();
      ReceiveSharingIntent.instance = fakeIntent;
      addTearDown(() async {
        ReceiveSharingIntent.instance = previous;
        await fakeIntent.dispose();
      });

      final ProviderContainer container = ProviderContainer(
        overrides: [pendingShareProvider.overrideWith(_MobilePendingShare.new)],
      );
      addTearDown(container.dispose);

      container.read(pendingShareProvider);
      await pumpEventQueue();
      expect(fakeIntent.initialCompleters, hasLength(1));
      expect(fakeIntent.activeSubscriptions, 1);

      // Rebuild PendingShare while generation 1's getInitialMedia is still pending.
      container
        ..invalidate(pendingShareProvider)
        ..read(pendingShareProvider);
      await pumpEventQueue();

      expect(fakeIntent.cancelledSubscriptions, 1);
      expect(fakeIntent.activeSubscriptions, 1);
      expect(fakeIntent.initialCompleters, hasLength(2));

      // Stale generation 1 completion and stale stream emission must be ignored.
      fakeIntent.initialCompleters[0].complete(<SharedMediaFile>[
        SharedMediaFile(path: 'stale.jpg', type: SharedMediaType.image),
      ]);
      fakeIntent.streamControllers[0].add(<SharedMediaFile>[
        SharedMediaFile(path: 'stale_stream.jpg', type: SharedMediaType.image),
      ]);
      await pumpEventQueue();
      expect(container.read(pendingShareProvider), isNull);

      // Current generation 2 completion is accepted.
      fakeIntent.initialCompleters[1].complete(<SharedMediaFile>[
        SharedMediaFile(path: 'fresh.jpg', type: SharedMediaType.image),
      ]);
      await pumpEventQueue();
      expect(
        container.read(pendingShareProvider)?.files.single.path,
        'fresh.jpg',
      );
    },
  );

  test(
    'disposing container before getInitialMedia resolves cancels stream without touching unmounted ref',
    () async {
      final ReceiveSharingIntent previous = ReceiveSharingIntent.instance;
      final _ScriptedReceiveSharingIntent fakeIntent =
          _ScriptedReceiveSharingIntent();
      ReceiveSharingIntent.instance = fakeIntent;
      addTearDown(() async {
        ReceiveSharingIntent.instance = previous;
        await fakeIntent.dispose();
      });

      final ProviderContainer container = ProviderContainer(
        overrides: [pendingShareProvider.overrideWith(_MobilePendingShare.new)],
      )..read(pendingShareProvider);
      await pumpEventQueue();
      expect(fakeIntent.activeSubscriptions, 1);

      container.dispose();
      await pumpEventQueue();
      expect(fakeIntent.activeSubscriptions, 0);
      expect(fakeIntent.cancelledSubscriptions, 1);

      fakeIntent.initialCompleters[0].complete(<SharedMediaFile>[
        SharedMediaFile(path: 'after_dispose.jpg', type: SharedMediaType.image),
      ]);
      await pumpEventQueue();
    },
  );

  test(
    'a failed stream cancel on rebuild or dispose is not left unhandled in the zone (tyne-chat/tyne#990)',
    () async {
      final ReceiveSharingIntent previous = ReceiveSharingIntent.instance;
      final _FailingCancelReceiveSharingIntent fakeIntent =
          _FailingCancelReceiveSharingIntent();
      ReceiveSharingIntent.instance = fakeIntent;
      addTearDown(() => ReceiveSharingIntent.instance = previous);

      final ProviderContainer container = ProviderContainer(
        overrides: [pendingShareProvider.overrideWith(_MobilePendingShare.new)],
      )..read(pendingShareProvider);
      await pumpEventQueue();
      expect(fakeIntent.listens, 1);

      container
        ..invalidate(pendingShareProvider)
        ..read(pendingShareProvider);
      await pumpEventQueue();
      expect(fakeIntent.listens, 2);
      expect(fakeIntent.cancels, 1);

      container.dispose();
      await pumpEventQueue();
      expect(fakeIntent.cancels, 2);
    },
  );
}
