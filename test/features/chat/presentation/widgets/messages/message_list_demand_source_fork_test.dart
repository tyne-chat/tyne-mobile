import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/domain/pagination_pump_policy.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/messages/message_list_demand_source.dart';
import 'package:fluxer_app/features/chat/providers/core/message_pagination_coordinator.dart';

// Fork: MessageList builds its demand source without a clock of its own, so
// the scroll velocity comes from the default one. That clock is package:clock's
// stopwatch: real time in the app, the fake clock in tests. A plain Stopwatch
// made every widget test's scrolling look like a fling, because fake frames
// are microseconds apart in real time (tyne-chat/tyne#1077).

class _RecordingPort implements PaginationDemandPort {
  DemandChanged? lastOlder;

  @override
  void onDemandChanged(DemandChanged event) {
    if (event.edge == PaginationEdge.older) {
      lastOlder = event;
    }
  }

  @override
  void onEdgeRetry(EdgeRetry event) {}
}

const double _viewportHeight = 800;
const ContextToken _context = ContextToken(
  channelId: 'channel-1',
  windowEpoch: 0,
);

/// Scrolls toward older messages [samples] times, [step] apart on the fake
/// clock, then samples the geometry just past the enter margin.
bool _olderActiveAfter(
  FakeAsync async, {
  required double px,
  required Duration step,
  int samples = 10,
}) {
  final _RecordingPort port = _RecordingPort();
  final MessageListDemandSource source = MessageListDemandSource(port: port);
  final double beyond = messageListLoadEnterMargin(_viewportHeight) + 200;
  void sample(double older) => source.updateGeometry(
    distanceToOlderEdge: older,
    distanceToNewerEdge: 5000,
    viewportHeight: _viewportHeight,
    hasMoreOlder: true,
    hasMoreNewer: true,
    context: _context,
  );

  sample(beyond);
  expect(port.lastOlder!.active, isFalse);
  for (int i = 0; i < samples; i += 1) {
    async.elapse(step);
    source.onScrollDelta(px);
  }
  sample(beyond - 1);
  return port.lastOlder!.active;
}

void main() {
  test('slow scrolling on the default clock builds no lookahead', () {
    fakeAsync((FakeAsync async) {
      expect(
        _olderActiveAfter(async, px: 1, step: const Duration(seconds: 1)),
        isFalse,
        reason: '1 px per second must not reach 200 px past the margin',
      );
    });
  });

  test('a fling on the default clock widens the older zone', () {
    fakeAsync((FakeAsync async) {
      expect(
        _olderActiveAfter(
          async,
          px: 48,
          step: const Duration(milliseconds: 16),
        ),
        isTrue,
      );
    });
  });
}
