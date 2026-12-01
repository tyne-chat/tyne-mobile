// Answers that come back too late (tyne-chat/tyne#1020): a bar or summary
// asked for before the provider was disposed, or for the account used before
// a switch, is dropped instead of throwing or showing the other account's.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/features/signal_bar/data/signal_bar_repository.dart';
import 'package:fluxer_app/features/signal_bar/domain/signal_bar_models.dart';
import 'package:fluxer_app/features/signal_bar/providers/signal_bar_providers.dart';

const SignalBarConfig _barOfA = SignalBarConfig(
  version: 4,
  signals: <SignalBarSignal>[
    SignalBarSignal(id: 'reading', emojiName: '📖', animated: false),
  ],
);

const SignalBarConfig _barOfB = SignalBarConfig(
  version: 7,
  signals: <SignalBarSignal>[
    SignalBarSignal(id: 'done', emojiName: '✅', animated: false),
  ],
);

UserSignalsSummary _summaryIn(String channelId) => UserSignalsSummary(
  chats: <UserSignalChat>[
    UserSignalChat(
      channelId: channelId,
      signals: const <UserSignalRef>[UserSignalRef(signalId: 'reading')],
      updatedAt: 1,
    ),
  ],
  restoreAvailable: false,
);

/// A server whose bar and summary answers wait until the test lets them go,
/// one at a time in the order they were asked for.
class _Server implements SignalBarRepository {
  final List<Completer<SignalBarConfig>> bars = <Completer<SignalBarConfig>>[];
  final List<Completer<UserSignalsSummary>> summaries =
      <Completer<UserSignalsSummary>>[];

  @override
  Future<SignalBarConfig> fetchBar() {
    final Completer<SignalBarConfig> answer = Completer<SignalBarConfig>();
    bars.add(answer);
    return answer.future;
  }

  @override
  Future<UserSignalsSummary> fetchMySignals() {
    final Completer<UserSignalsSummary> answer =
        Completer<UserSignalsSummary>();
    summaries.add(answer);
    return answer.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

ProviderContainer _container(_Server server, {String account = 'a'}) {
  final ProviderContainer container = ProviderContainer(
    overrides: [signalBarRepositoryProvider.overrideWithValue(server)],
  );
  container.read(currentUserIdProvider.notifier).set(account);
  return container;
}

void main() {
  group('the bar', () {
    test('an answer after disposal is dropped without throwing', () async {
      final _Server server = _Server();
      final ProviderContainer container = _container(server);
      final Future<void> refresh = container
          .read(signalBarConfigProvider.notifier)
          .refresh();
      await pumpEventQueue();

      container.dispose();
      server.bars.single.complete(_barOfA);

      await expectLater(refresh, completes);
      expect(server.summaries, isEmpty);
    });

    test('a failure after disposal is dropped without throwing', () async {
      final _Server server = _Server();
      final ProviderContainer container = _container(server);
      final Future<void> refresh = container
          .read(signalBarConfigProvider.notifier)
          .refresh();
      await pumpEventQueue();

      container.dispose();
      server.bars.single.completeError(Exception('offline'));

      await expectLater(refresh, completes);
    });

    test("the previous account's answer never replaces the new one's "
        'bar', () async {
      final _Server server = _Server();
      final ProviderContainer container = _container(server);
      addTearDown(container.dispose);
      final Future<void> refresh = container
          .read(signalBarConfigProvider.notifier)
          .refresh();
      await pumpEventQueue();

      container.read(currentUserIdProvider.notifier).set('b');
      server.bars.single.complete(_barOfA);
      await refresh;

      expect(container.read(signalBarConfigProvider).version, -1);
      expect(container.read(signalBarConfigProvider).signals, isEmpty);
      // Nor does it load the summary for the account now signed in.
      expect(server.summaries, isEmpty);
    });

    test('after an account switch the new account asks for its own bar, and '
        "the previous account's request ending does not forget it", () async {
      final _Server server = _Server();
      final ProviderContainer container = _container(server);
      addTearDown(container.dispose);
      final SignalBarConfigNotifier bar = container.read(
        signalBarConfigProvider.notifier,
      );
      final Future<void> forA = bar.refresh();
      await pumpEventQueue();

      container.read(currentUserIdProvider.notifier).set('b');
      bar.ensureLoaded();
      await pumpEventQueue();
      expect(server.bars, hasLength(2));

      server.bars.first.complete(_barOfA);
      await forA;
      // B's request is still the one in flight: asking again shares it.
      final Future<void> forB = bar.refresh();
      expect(server.bars, hasLength(2));

      server.bars.last.complete(_barOfB);
      await forB;
      expect(container.read(signalBarConfigProvider).version, 7);
    });

    test(
      'switching back and forth during a request drops its answer',
      () async {
        final _Server server = _Server();
        final ProviderContainer container = _container(server);
        addTearDown(container.dispose);
        final Future<void> refresh = container
            .read(signalBarConfigProvider.notifier)
            .refresh();
        await pumpEventQueue();

        container.read(currentUserIdProvider.notifier).set('b');
        container.read(currentUserIdProvider.notifier).set('a');
        server.bars.single.complete(_barOfA);
        await refresh;

        // Asked for before the switches: the bar shown is the device's copy
        // (none here), and the account asks again.
        expect(container.read(signalBarConfigProvider).version, -1);
      },
    );
  });

  group('signals everywhere', () {
    test('an answer after disposal is dropped without throwing', () async {
      final _Server server = _Server();
      final ProviderContainer container = _container(server);
      final Future<void> refresh = container
          .read(mySignalsProvider.notifier)
          .refresh();
      await pumpEventQueue();

      container.dispose();
      server.summaries.single.complete(_summaryIn('c'));

      await expectLater(refresh, completes);
    });

    test("the previous account's answer never replaces the new one's "
        'summary', () async {
      final _Server server = _Server();
      final ProviderContainer container = _container(server);
      addTearDown(container.dispose);
      final MySignalsNotifier signals = container.read(
        mySignalsProvider.notifier,
      );
      final Future<void> forA = signals.refresh();
      await pumpEventQueue();

      container.read(currentUserIdProvider.notifier).set('b');
      final Future<void> forB = signals.refresh();
      await pumpEventQueue();
      expect(server.summaries, hasLength(2));

      server.summaries.first.complete(_summaryIn('a-chat'));
      await forA;
      expect(container.read(mySignalsProvider).summary, isNull);
      // B's request is still the one in flight: asking again shares it.
      expect(signals.refresh(), same(forB));

      server.summaries.last.complete(_summaryIn('b-chat'));
      await forB;
      expect(
        container.read(mySignalsProvider).summary!.chats.single.channelId,
        'b-chat',
      );
    });
  });
}
