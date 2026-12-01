// Fork: regression tests proving VoiceActivityGateController preserves
// capture across vadThreshold rebuilds while cleaning up tracks, visualizers,
// listeners, and hangover timers on container disposal (tyne-chat/tyne#955).

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/settings/providers/preferences/voice_settings_provider.dart';
import 'package:fluxer_app/features/voice/domain/voice_settings_state.dart';
import 'package:fluxer_app/features/voice/providers/voice_activity_gate_provider.dart';
import 'package:fluxer_app/features/voice/providers/voice_noise_filter_provider.dart';
import 'package:fluxer_app/features/voice/providers/voice_session_provider.dart';
import 'package:fluxer_app/features/voice/providers/voice_session_state.dart';
import 'package:fluxer_app/features/voice/providers/voice_transmit_provider.dart';
import 'package:livekit_client/livekit_client.dart';

class _ActiveVoiceSession extends VoiceSession {
  @override
  VoiceSessionState build() => const VoiceSessionState(
    isConnected: true,
    channelId: 'voice-1',
    guildId: 'g1',
  );
}

class _FakeVoiceSettings extends VoiceSettings {
  @override
  VoiceSettingsState build() => const VoiceSettingsState(
    voiceProcessingMode: VoiceProcessingMode.custom,
    vadAutoSensitivity: false,
  );

  void setThreshold(int threshold) {
    state = state.copyWith(vadThreshold: threshold);
  }

  void setAutoSensitivity(bool auto) {
    state = state.copyWith(vadAutoSensitivity: auto);
  }
}

class _NoopVoiceNoiseFilter extends VoiceNoiseFilter {
  @override
  Set<NoiseSuppressionBackend> build() => const <NoiseSuppressionBackend>{};

  @override
  Future<void> prepareCapture() async {}
}

class _RecordingTransmitHold extends VoiceTransmitHold {
  final List<bool> opens = <bool>[];

  @override
  VoiceTransmitHoldState build() => const VoiceTransmitHoldState();

  @override
  void setVoiceActivityOpen({required bool open}) {
    opens.add(open);
    super.setVoiceActivityOpen(open: open);
  }
}

class _FakeLocalAudioTrack extends Fake implements LocalAudioTrack {
  int started = 0;
  int stopped = 0;
  int disposed = 0;

  @override
  Future<bool> start() async {
    started++;
    return true;
  }

  @override
  Future<bool> stop() async {
    stopped++;
    return true;
  }

  @override
  Future<bool> dispose() async {
    disposed++;
    return true;
  }
}

class _FakeAudioVisualizer extends AudioVisualizer {
  int started = 0;
  int stopped = 0;

  @override
  Future<void> start() async {
    started++;
  }

  @override
  Future<void> stop() async {
    stopped++;
  }
}

class _GatedStopVisualizer extends _FakeAudioVisualizer {
  _GatedStopVisualizer({required this.stopGate, required this.stopReached});

  final Completer<void> stopGate;
  final Completer<void> stopReached;
  bool pauseNextStop = false;

  @override
  Future<void> stop() async {
    await super.stop();
    if (pauseNextStop) {
      pauseNextStop = false;
      if (!stopReached.isCompleted) {
        stopReached.complete();
      }
      await stopGate.future;
    }
  }
}

class _TestVoiceActivityGateController extends VoiceActivityGateController {
  _TestVoiceActivityGateController({
    required this.onStop,
    required this.createMonitor,
  });

  final void Function() onStop;
  final ({
    LocalAudioTrack track,
    AudioVisualizer visualizer,
    EventsListener<AudioVisualizerEvent> listener,
  })
  Function()
  createMonitor;
  int createMonitorCount = 0;

  @override
  Future<LocalAudioTrack> forkCreateCaptureTrack(
    AudioCaptureOptions options,
  ) async {
    createMonitorCount++;
    return createMonitor().track;
  }

  @override
  AudioVisualizer forkCreateAudioVisualizer(LocalAudioTrack track) =>
      createMonitor().visualizer;

  @override
  void forkOnStop() => onStop();
}

void main() {
  test(
    'preserves active capture across vadThreshold rebuilds and disposes track, visualizer, listener, and hangover timer on container disposal',
    () async {
      final _FakeLocalAudioTrack track = _FakeLocalAudioTrack();
      final _FakeAudioVisualizer visualizer = _FakeAudioVisualizer();
      final EventsListener<AudioVisualizerEvent> listener = visualizer
          .createListener();
      final _FakeVoiceSettings settings = _FakeVoiceSettings();
      final _RecordingTransmitHold transmitHold = _RecordingTransmitHold();
      int onStopCount = 0;
      late final _TestVoiceActivityGateController gateController;
      gateController = _TestVoiceActivityGateController(
        onStop: () => onStopCount++,
        createMonitor: () =>
            (track: track, visualizer: visualizer, listener: listener),
      );
      addTearDown(() async {
        await visualizer.dispose();
      });

      final ProviderContainer container = ProviderContainer(
        overrides: [
          voiceActivityGateControllerProvider.overrideWith(
            () => gateController,
          ),
          voiceSessionProvider.overrideWith(_ActiveVoiceSession.new),
          voicePushToTalkActiveProvider.overrideWithValue(false),
          voiceSettingsProvider.overrideWith(() => settings),
          voiceNoiseFilterProvider.overrideWith(_NoopVoiceNoiseFilter.new),
          voiceTransmitHoldProvider.overrideWith(() => transmitHold),
        ],
      );
      bool containerDisposed = false;
      addTearDown(() {
        if (!containerDisposed) {
          container.dispose();
        }
      });

      final VoiceActivityGateConfig initial = container.read(
        voiceActivityGateControllerProvider,
      );
      expect(initial.active, isTrue);
      await pumpEventQueue();

      expect(gateController.createMonitorCount, 1);
      expect(onStopCount, 1); // Initial stop inside _restart before start.
      expect(track.started, 1);
      expect(visualizer.started, 1);

      // Updating vadThreshold rebuilds config without restarting or stopping capture.
      settings.setThreshold(80);
      final VoiceActivityGateConfig updated = container.read(
        voiceActivityGateControllerProvider,
      );
      await pumpEventQueue();

      expect(updated.threshold, 80);
      expect(gateController.createMonitorCount, 1);
      expect(onStopCount, 1);
      expect(track.stopped, 0);
      expect(track.disposed, 0);

      // Start the 300ms hangover timer by emitting a sub-threshold frame.
      visualizer.events.streamCtrl.add(
        AudioVisualizerEvent(track: track, event: const <Object?>[0.0]),
      );
      await pumpEventQueue();
      final int opensBeforeDispose = transmitHold.opens.length;

      // Disposing the container schedules the microtask teardown and cleans up.
      containerDisposed = true;
      container.dispose();
      await pumpEventQueue();

      expect(onStopCount, 2);
      expect(visualizer.stopped, 1);
      expect(track.stopped, 1);
      expect(track.disposed, 1);

      // Waiting past the 300ms hangover must not touch the disposed Ref.
      // safety-lint-ignore[fork-test-sleep]: a check that nothing happens after the production 300ms hangover timer, so it cannot fail falsely; under fakeAsync the LiveKit listener's disposal never completes (not yet understood; tyne-chat/tyne#1019).
      await Future<void>.delayed(const Duration(milliseconds: 350));
      expect(transmitHold.opens.length, opensBeforeDispose);
    },
  );

  test(
    'obsolete _restart(false) finishing _stop() after newer _restart(true) does not reopen transmission (F-114)',
    () async {
      final Completer<void> staleStopGate = Completer<void>();
      final Completer<void> trackStopReached = Completer<void>();
      final _FakeLocalAudioTrack track = _FakeLocalAudioTrack();
      final _GatedStopVisualizer visualizer = _GatedStopVisualizer(
        stopGate: staleStopGate,
        stopReached: trackStopReached,
      );
      final EventsListener<AudioVisualizerEvent> listener = visualizer
          .createListener();
      final _FakeVoiceSettings settings = _FakeVoiceSettings();
      final _RecordingTransmitHold transmitHold = _RecordingTransmitHold();
      final _TestVoiceActivityGateController gateController =
          _TestVoiceActivityGateController(
            onStop: () {},
            createMonitor: () =>
                (track: track, visualizer: visualizer, listener: listener),
          );
      addTearDown(() async {
        if (!staleStopGate.isCompleted) {
          staleStopGate.complete();
        }
        await visualizer.dispose();
      });

      final ProviderContainer container = ProviderContainer(
        overrides: [
          voiceActivityGateControllerProvider.overrideWith(
            () => gateController,
          ),
          voiceSessionProvider.overrideWith(_ActiveVoiceSession.new),
          voicePushToTalkActiveProvider.overrideWithValue(false),
          voiceSettingsProvider.overrideWith(() => settings),
          voiceNoiseFilterProvider.overrideWith(_NoopVoiceNoiseFilter.new),
          voiceTransmitHoldProvider.overrideWith(() => transmitHold),
        ],
      );
      addTearDown(container.dispose);

      container.read(voiceActivityGateControllerProvider);
      await pumpEventQueue();
      expect(track.started, 1);

      // Pause inside _stop() on transition to disabled (auto-sensitivity).
      visualizer.pauseNextStop = true;
      settings.setAutoSensitivity(true);
      container.read(voiceActivityGateControllerProvider);
      await trackStopReached.future;

      // Newer _restart(true) overtakes while old _restart(false) awaits _stop().
      settings.setAutoSensitivity(false);
      container.read(voiceActivityGateControllerProvider);
      await pumpEventQueue();
      expect(transmitHold.opens.last, isFalse);
      final int opensAfterActiveRestart = transmitHold.opens.length;

      // Releasing stale _restart(false) must abort without setting open: true.
      staleStopGate.complete();
      await pumpEventQueue();
      expect(transmitHold.opens.length, opensAfterActiveRestart);
      expect(transmitHold.opens.last, isFalse);
    },
  );
}
