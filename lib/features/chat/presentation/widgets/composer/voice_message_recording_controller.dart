import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/system_permissions/system_permission_kind.dart';
import 'package:fluxer_app/core/system_permissions/system_permission_service.dart';
import 'package:fluxer_app/core/talker.dart';
import 'package:fluxer_app/features/chat/providers/messages/voice_message_max_duration_provider.dart';
import 'package:fluxer_app/features/chat/services/voice_message_recording_service.dart';
// ignore: unused_import // Fork: shadowed by VoiceMessageRecordingController.sendPreparedVoiceMessage so _stopUpstream keeps upstream stop() untouched (tyne-chat/tyne#955).
import 'package:fluxer_app/features/chat/services/voice_message_send.dart';
import 'package:fluxer_app/features/chat/utils/attachments/voice_message_constants.dart';
import 'package:fluxer_app/features/chat/utils/attachments/voice_message_recording_gestures.dart';
import 'package:fluxer_app/features/shell/providers/layout/shell_manual_gesture_block_provider.dart';
import 'package:fluxer_app/features/ui/toast/fluxer_toast.dart';
import 'package:fluxer_app/features/ui/toast/toast_provider.dart';
import 'package:fluxer_app/features/voice/providers/voice_session_provider.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/utils/fluxer_haptics.dart';

// Fork imports.
// ignore: directives_ordering // Fork: fork imports stay below upstream imports
import 'dart:io';
// ignore: directives_ordering // Fork: fork imports stay below upstream imports
import 'package:fluxer_app/core/api/fork_session_request_guard.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';

class VoiceMessageRecordingController extends ChangeNotifier {
  VoiceMessageRecordingController({
    required WidgetRef ref,
    required this.onPrepareUi,
    VoiceMessageRecordingService? recordingService,
  }) : _ref = ref,
       _recordingService = recordingService ?? VoiceMessageRecordingService(),
       _shellGestureBlock = ref.read(shellManualGestureBlockProvider.notifier);

  final WidgetRef _ref;
  final VoidCallback onPrepareUi;
  final VoiceMessageRecordingService _recordingService;
  final ShellManualGestureBlock _shellGestureBlock;

  final ValueNotifier<double> rmsLevel = ValueNotifier<double>(0);
  final ValueNotifier<int> durationMs = ValueNotifier<int>(0);
  final GlobalKey trashKey = GlobalKey();
  final GlobalKey lockKey = GlobalKey();

  Timer? _durationTimer;
  Timer? _rmsTimer;
  Timer? _armTimer;
  StreamSubscription<void>? _maxDurationSubscription;
  int? _pointerId;
  Offset? _pointerStart;
  Offset? _lastPointerPosition;
  PointerRoute? _pointerRoute;
  int _previewSyncAttempts = 0;
  String _channelId = '';
  bool _isActive = false;
  bool _isArming = false;
  bool _isRecording = false;
  bool _isLocked = false;
  bool _isSending = false;
  bool _lockPreview = false;
  bool _discardPreview = false;
  bool _disposed = false;
  // Fork: defer _recordingService.dispose(), single-flight stop, and capture
  // container/channel/user/epoch across _stopUpstream awaits (tyne-chat/tyne#955).
  bool _forkDisposeServiceAfterStop = false;
  bool _forkStopping = false;
  bool _forkCancelledDuringStop = false;
  Future<void>? _forkActiveStopFuture;
  Future<void>? _forkInFlightStopOp;
  ({
    ProviderContainer container,
    String channelId,
    String? userId,
    int sessionEpoch,
  })?
  _forkActiveStopSession;

  bool get isActive => _isActive;
  bool get isArming => _isArming;
  bool get isRecording => _isRecording;
  bool get isLocked => _isLocked;
  bool get isSending => _isSending || _forkStopping;
  bool get lockPreview => _lockPreview;
  bool get discardPreview => _discardPreview;

  @visibleForTesting
  void debugSetActive({required bool value}) {
    _isActive = value;
    _emit();
  }

  void _emit() {
    if (_disposed) {
      return;
    }
    notifyListeners();
  }

  void _setShellGesturesBlocked(bool blocked) {
    _shellGestureBlock.setBlocked(value: blocked);
  }

  void _attachPointerRoute(int pointer) {
    _detachPointerRoute();
    _pointerRoute = _onGlobalPointerEvent;
    _pointerId = pointer;
    GestureBinding.instance.pointerRouter.addRoute(pointer, _pointerRoute!);
  }

  void _detachPointerRoute() {
    if (_pointerId != null && _pointerRoute != null) {
      GestureBinding.instance.pointerRouter.removeRoute(
        _pointerId!,
        _pointerRoute!,
      );
    }
    _pointerRoute = null;
  }

  void _onGlobalPointerEvent(PointerEvent event) {
    if (_pointerId != event.pointer) {
      return;
    }
    if (event is PointerMoveEvent) {
      _handlePointerMove(event);
    } else if (event is PointerUpEvent) {
      _handlePointerUp(event);
    } else if (event is PointerCancelEvent) {
      _handlePointerCancel(event);
    }
  }

  bool _isVoiceMicInUse() {
    return _ref.read(voiceSessionProvider).isInVoice;
  }

  void _listenForMaxDuration() {
    unawaited(_maxDurationSubscription?.cancel());
    _maxDurationSubscription = _recordingService.onMaxDurationReached.listen((
      _,
    ) {
      if (_isRecording && !_isSending && !_forkStopping) {
        unawaited(stop(send: true));
      }
    });
  }

  void _startMeters() {
    _durationTimer?.cancel();
    _rmsTimer?.cancel();
    _durationTimer = Timer.periodic(
      const Duration(milliseconds: kVoiceMessageRecordingTickMs),
      (_) {
        if (!_isRecording) {
          return;
        }
        durationMs.value = _recordingService.capturedDurationMs;
      },
    );
    _rmsTimer = Timer.periodic(
      const Duration(milliseconds: kVoiceMessageRmsUpdateIntervalMs),
      (_) {
        if (!_isRecording) {
          return;
        }
        rmsLevel.value = _recordingService.liveRmsLevel;
      },
    );
  }

  void _stopMeters() {
    _durationTimer?.cancel();
    _durationTimer = null;
    _rmsTimer?.cancel();
    _rmsTimer = null;
  }

  Future<void> startHold({
    required BuildContext context,
    required String channelId,
    required PointerDownEvent event,
  }) async {
    if (_isActive ||
        _isSending ||
        _isArming ||
        _pointerId != null ||
        _forkStopping ||
        _forkActiveStopFuture != null) {
      return;
    }
    _channelId = channelId;
    _pointerStart = event.position;
    _lastPointerPosition = event.position;
    _isArming = true;
    _attachPointerRoute(event.pointer);
    _armTimer = Timer(
      const Duration(milliseconds: kVoiceMessageHoldArmDelayMs),
      () {
        unawaited(_commitHold(context));
      },
    );
  }

  Future<void> _commitHold(BuildContext context) async {
    _armTimer = null;
    if (!_isArming || _pointerId == null || _disposed) {
      _isArming = false;
      return;
    }
    if (!context.mounted) {
      _abortArm();
      return;
    }
    _isArming = false;
    _beginSession(locked: false);
    _schedulePreviewSync();
    await _startRecording(context);
  }

  void _abortArm() {
    _armTimer?.cancel();
    _armTimer = null;
    _isArming = false;
    _detachPointerRoute();
    _pointerId = null;
    _pointerStart = null;
    _lastPointerPosition = null;
  }

  Future<void> startLocked({
    required BuildContext context,
    required String channelId,
  }) async {
    if (_isActive ||
        _isSending ||
        _forkStopping ||
        _forkActiveStopFuture != null) {
      return;
    }
    _channelId = channelId;
    _beginSession(locked: true);
    await _startRecording(context);
  }

  void _beginSession({required bool locked}) {
    _setShellGesturesBlocked(true);
    onPrepareUi();
    _isActive = true;
    _isLocked = locked;
    _lockPreview = false;
    _discardPreview = false;
    _isSending = false;
    durationMs.value = 0;
    rmsLevel.value = 0;
    _emit();
  }

  Future<void> _startRecording(BuildContext context) async {
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    try {
      final int maxSeconds = _ref.read(maxVoiceMessageDurationSecondsProvider);
      await _recordingService.start(
        maxDurationSeconds: maxSeconds,
        isMicrophoneInUse: _isVoiceMicInUse(),
      );
    } on VoiceMessageMicrophoneInUseException {
      if (!_disposed && context.mounted && _ref.context.mounted) {
        _ref
            .read(toastProvider.notifier)
            .show(
              FluxerToast(
                message: l10n.voiceMessageMicInUse,
                variant: FluxerToastVariant.danger,
              ),
            );
      }
      await cancel();
      return;
    } on VoiceMessageRecordingPermissionException catch (error) {
      talker.warning(
        '[VoiceMessageRecorder] Microphone permission denied (channel=$_channelId)',
        error,
      );
      if (context.mounted) {
        if (error.requiresSettings) {
          await ensureSystemPermission(
            context,
            SystemPermissionKind.microphone,
          );
        } else if (!_disposed && _ref.context.mounted) {
          _ref
              .read(toastProvider.notifier)
              .show(
                FluxerToast(
                  message: l10n.voiceMessageMicPermissionDenied,
                  variant: FluxerToastVariant.danger,
                ),
              );
        }
      }
      await cancel();
      return;
    } on Object catch (error, stackTrace) {
      talker.error(
        '[VoiceMessageRecorder] Failed to start recording (channel=$_channelId)',
        error,
        stackTrace,
      );
      if (!_disposed && context.mounted && _ref.context.mounted) {
        _ref
            .read(toastProvider.notifier)
            .show(
              FluxerToast(
                message: l10n.voiceMessageRecordingFailed,
                variant: FluxerToastVariant.danger,
              ),
            );
      }
      await cancel();
      return;
    }
    if (_disposed) {
      await _recordingService.discard();
      return;
    }
    if (_pointerId == null && !_isLocked) {
      talker.debug(
        '[VoiceMessageRecorder] Pointer released before recording started (channel=$_channelId)',
      );
      await _recordingService.discard();
      await cancel();
      return;
    }
    _isRecording = true;
    durationMs.value = 0;
    FluxerHaptics.medium();
    _emit();
    _listenForMaxDuration();
    _startMeters();
    _schedulePreviewSync();
  }

  Future<void> _cancelUpstream() async {
    _armTimer?.cancel();
    _armTimer = null;
    _isArming = false;
    _detachPointerRoute();
    _stopMeters();
    await _maxDurationSubscription?.cancel();
    _maxDurationSubscription = null;
    if (!_disposed && _recordingService.isRecording) {
      await _recordingService.discard();
    }
    _pointerId = null;
    _pointerStart = null;
    _lastPointerPosition = null;
    _resetUi();
  }

  Future<void> _stopUpstream({required bool send}) async {
    if (!_isRecording || _isSending) {
      await _cancelUpstream();
      return;
    }
    _stopMeters();
    await _maxDurationSubscription?.cancel();
    _maxDurationSubscription = null;
    final int capturedMs = durationMs.value;
    if (!send || capturedMs < kVoiceMessageMinSendDurationMs) {
      await _recordingService.discard();
      _detachPointerRoute();
      _pointerId = null;
      _pointerStart = null;
      _resetUi();
      return;
    }
    _isSending = true;
    _emit();
    final VoiceMessagePreparedRecording? prepared = await _recordingService
        .stop();
    if (prepared == null) {
      talker.error(
        '[VoiceMessageRecorder] stop() returned no recording (channel=$_channelId, durationMs=$capturedMs)',
      );
      _showSendOrRecordFailed(recording: true);
      _detachPointerRoute();
      _pointerId = null;
      _pointerStart = null;
      _resetUi();
      return;
    }
    try {
      await sendPreparedVoiceMessage(ref: _ref, prepared: prepared);
    } on Object catch (error, stackTrace) {
      talker.error(
        '[VoiceMessageRecorder] Failed to send voice message (channel=$_channelId)',
        error,
        stackTrace,
      );
      _showSendOrRecordFailed(recording: false);
    }
    _detachPointerRoute();
    _pointerId = null;
    _pointerStart = null;
    _resetUi();
  }

  // Fork: serialize both cancel() and stop() on a shared FIFO tail so neither
  // direction can overlap recorder stop/discard, while running deferred
  // service disposal exactly once when the tail settles (tyne-chat/tyne#955).
  Future<void> _forkEnqueueOp(Future<void> Function() op) {
    final Future<void>? prev = _forkActiveStopFuture;
    Future<void> run() async {
      if (prev != null) {
        try {
          await prev;
        } on Object catch (_) {}
      }
      await op();
    }

    late final Future<void> chained;
    chained = run().whenComplete(() {
      if (identical(_forkActiveStopFuture, chained)) {
        _forkActiveStopFuture = null;
        if (_forkDisposeServiceAfterStop) {
          _forkDisposeServiceAfterStop = false;
          unawaited(_recordingService.dispose());
        }
      }
    });
    _forkActiveStopFuture = chained;
    return chained;
  }

  void _forkForceResetCleanup() {
    _armTimer?.cancel();
    _armTimer = null;
    _isArming = false;
    _detachPointerRoute();
    _stopMeters();
    _isRecording = false;
    _pointerId = null;
    _pointerStart = null;
    _lastPointerPosition = null;
    _resetUi();
  }

  Future<void> cancel() {
    if (_forkInFlightStopOp != null) {
      _forkCancelledDuringStop = true;
    }
    return _forkEnqueueOp(() async {
      try {
        await _cancelUpstream();
      } on Object catch (error, stackTrace) {
        talker.warning(
          '[VoiceMessageRecorder] Failed to discard recording during cancel (channel=$_channelId)',
          error,
          stackTrace,
        );
      } finally {
        _forkForceResetCleanup();
      }
    });
  }

  Future<void> stop({required bool send}) {
    final Future<void>? inFlight = _forkInFlightStopOp;
    if (inFlight != null) {
      return inFlight;
    }
    late final Future<void> op;
    op = _forkEnqueueOp(() => _forkRunStop(send: send)).whenComplete(() {
      if (identical(_forkInFlightStopOp, op)) {
        _forkInFlightStopOp = null;
      }
      _forkCancelledDuringStop = false;
    });
    _forkInFlightStopOp = op;
    return op;
  }

  Future<void> _forkRunStop({required bool send}) async {
    if (!_isRecording || _isSending) {
      try {
        await _cancelUpstream();
      } on Object catch (error, stackTrace) {
        talker.warning(
          '[VoiceMessageRecorder] Failed to discard recording during stop (channel=$_channelId)',
          error,
          stackTrace,
        );
      } finally {
        _forkForceResetCleanup();
      }
      return;
    }
    final ProviderContainer container = _ref.container;
    _forkActiveStopSession = (
      container: container,
      channelId: _channelId,
      userId: container.read(currentUserIdProvider),
      sessionEpoch: container.read(forkAuthSessionEpochProvider),
    );
    _forkStopping = true;
    try {
      await _stopUpstream(send: send);
    } on Object catch (error, stackTrace) {
      talker.error(
        '[VoiceMessageRecorder] Failed to stop recording (channel=$_channelId)',
        error,
        stackTrace,
      );
      if (_recordingService.isRecording) {
        try {
          await _recordingService.discard();
        } on Object catch (_) {}
      }
      if (send) {
        _showSendOrRecordFailed(recording: true);
      }
    } finally {
      _forkStopping = false;
      _isSending = false;
      _forkActiveStopSession = null;
      _forkForceResetCleanup();
    }
  }

  // Fork: shadows imported sendPreparedVoiceMessage so _stopUpstream keeps its
  // upstream lines intact while forwarding pre-captured session context (tyne-chat/tyne#955).
  Future<void> sendPreparedVoiceMessage({
    required WidgetRef ref,
    required VoiceMessagePreparedRecording prepared,
  }) {
    final captured = _forkActiveStopSession;
    if (captured == null) {
      return _forkDeleteTempFile(prepared.filePath);
    }
    return _forkSendOrDiscardStoppedRecording(
      container: captured.container,
      initiatingChannelId: captured.channelId,
      initiatingUserId: captured.userId,
      initiatingEpoch: captured.sessionEpoch,
      prepared: prepared,
    );
  }

  Future<void> _forkDeleteTempFile(String filePath) async {
    try {
      final File tempFile = File(filePath);
      if (tempFile.existsSync()) {
        await tempFile.delete();
      }
    } on Object catch (_) {}
  }

  Future<void> _forkSendOrDiscardStoppedRecording({
    required ProviderContainer container,
    required String initiatingChannelId,
    required String? initiatingUserId,
    required int initiatingEpoch,
    required VoiceMessagePreparedRecording prepared,
  }) async {
    if (_forkCancelledDuringStop) {
      await _forkDeleteTempFile(prepared.filePath);
      talker.info(
        '[VoiceMessageRecorder] Discarded recording because controller was cancelled during stop (channel=$initiatingChannelId)',
      );
      return;
    }
    bool sessionMatches;
    try {
      sessionMatches =
          container.read(currentUserIdProvider) == initiatingUserId &&
          container.read(forkAuthSessionEpochProvider) == initiatingEpoch &&
          container.read(chatViewModelProvider).channelId ==
              initiatingChannelId;
    } on Object catch (error) {
      if (error is! StateError) {
        rethrow;
      }
      sessionMatches = false;
    }
    if (!sessionMatches) {
      await _forkDeleteTempFile(prepared.filePath);
      talker.info(
        '[VoiceMessageRecorder] Discarded recording because channel or account changed (channel=$initiatingChannelId)',
      );
      return;
    }
    await container
        .read(chatViewModelProvider.notifier)
        .sendVoiceMessage(
          filePath: prepared.filePath,
          duration: prepared.duration,
          waveform: prepared.waveform,
          forkExpectedChannelId: initiatingChannelId,
          forkExpectedUserId: initiatingUserId,
          forkExpectedEpoch: initiatingEpoch,
        );
  }

  void _showSendOrRecordFailed({required bool recording}) {
    // Fork: widget may unmount before recording/send error toast runs (tyne-chat/tyne#955).
    if (_disposed || !_ref.context.mounted) {
      return;
    }
    final BuildContext? context = trashKey.currentContext;
    if (context == null || !context.mounted) {
      return;
    }
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    _ref
        .read(toastProvider.notifier)
        .show(
          FluxerToast(
            message: recording
                ? l10n.voiceMessageRecordingFailed
                : l10n.voiceMessageSendFailed,
            variant: FluxerToastVariant.danger,
          ),
        );
  }

  void _resetUi() {
    _setShellGesturesBlocked(false);
    _isActive = false;
    _isArming = false;
    _isRecording = false;
    _isLocked = false;
    _isSending = false;
    _lockPreview = false;
    _discardPreview = false;
    _previewSyncAttempts = 0;
    _lastPointerPosition = null;
    // Fork: post-dispose completion must not touch disposed ValueNotifiers (tyne-chat/tyne#955).
    if (!_disposed) {
      durationMs.value = 0;
      rmsLevel.value = 0;
      _emit();
    }
  }

  void _schedulePreviewSync() {
    if (_isLocked || _pointerId == null) {
      return;
    }
    _previewSyncAttempts = 0;
    WidgetsBinding.instance.addPostFrameCallback(_onPreviewSyncFrame);
  }

  void _onPreviewSyncFrame(Duration _) {
    if (_disposed || !_isActive || _isLocked || _pointerId == null) {
      return;
    }
    final Offset? position = _lastPointerPosition ?? _pointerStart;
    if (position != null) {
      _updateHoldPreviews(position);
    }
    if (voiceMessageHitRect(trashKey) == null && _previewSyncAttempts < 8) {
      _previewSyncAttempts++;
      WidgetsBinding.instance.addPostFrameCallback(_onPreviewSyncFrame);
    }
  }

  void _updateHoldPreviews(Offset globalPosition) {
    if (_isLocked || _pointerId == null || !_isActive) {
      return;
    }
    _lastPointerPosition = globalPosition;
    final VoiceMessageHoldPreview next = voiceMessageHoldPreview(
      globalPosition: globalPosition,
      pointerStart: _pointerStart,
      trashRect: voiceMessageHitRect(trashKey),
      lockRect: voiceMessageHitRect(lockKey),
    );
    if (next.discardPreview == _discardPreview &&
        next.lockPreview == _lockPreview) {
      return;
    }
    if (voiceMessageDiscardPreviewJustArmed(
      previous: _discardPreview,
      next: next.discardPreview,
    )) {
      FluxerHaptics.medium();
    } else if (next.lockPreview && !_lockPreview) {
      FluxerHaptics.soft();
    }
    _discardPreview = next.discardPreview;
    _lockPreview = next.lockPreview;
    _emit();
  }

  void _handlePointerUp(PointerUpEvent event) {
    if (_pointerId != event.pointer) {
      return;
    }
    if (_isArming) {
      _abortArm();
      return;
    }
    _updateHoldPreviews(event.position);
    final VoiceMessageHoldReleaseAction action = resolveVoiceMessageHoldRelease(
      isLocked: _isLocked,
      isSending: _isSending,
      isRecording: _isRecording,
      discardPreview: _discardPreview,
      lockPreview: _lockPreview,
      durationMs: durationMs.value,
    );
    _detachPointerRoute();
    _pointerId = null;
    _pointerStart = null;
    _lastPointerPosition = null;
    switch (action) {
      case VoiceMessageHoldReleaseAction.lock:
        FluxerHaptics.success();
        _isLocked = true;
        _lockPreview = false;
        _discardPreview = false;
        _emit();
      case VoiceMessageHoldReleaseAction.discard:
        unawaited(stop(send: false));
      case VoiceMessageHoldReleaseAction.send:
        unawaited(stop(send: true));
      case VoiceMessageHoldReleaseAction.ignore:
        break;
    }
  }

  void _handlePointerMove(PointerMoveEvent event) {
    if (_pointerId != event.pointer || _isLocked) {
      return;
    }
    _lastPointerPosition = event.position;
    _updateHoldPreviews(event.position);
  }

  void _handlePointerCancel(PointerCancelEvent event) {
    if (_pointerId != event.pointer) {
      return;
    }
    if (_isArming) {
      _abortArm();
      return;
    }
    if (_isLocked) {
      _detachPointerRoute();
      _pointerId = null;
      _pointerStart = null;
      return;
    }
    _detachPointerRoute();
    _pointerId = null;
    _pointerStart = null;
    if (_isRecording && !_isSending && !_forkStopping) {
      unawaited(stop(send: durationMs.value >= kVoiceMessageMinSendDurationMs));
    } else if (!_forkStopping) {
      unawaited(cancel());
    }
  }

  Future<void> discardIfDisabled() async {
    if (_isArming) {
      _abortArm();
      return;
    }
    if (_isRecording && !_isSending && !_forkStopping) {
      await stop(send: false);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _armTimer?.cancel();
    _armTimer = null;
    _isArming = false;
    _detachPointerRoute();
    _stopMeters();
    unawaited(_maxDurationSubscription?.cancel());
    _maxDurationSubscription = null;
    scheduleMicrotask(() => _shellGestureBlock.setBlocked(value: false));
    if (_isSending || _forkStopping || _forkActiveStopFuture != null) {
      _forkDisposeServiceAfterStop = true;
    } else {
      unawaited(_recordingService.dispose());
    }
    rmsLevel.dispose();
    durationMs.dispose();
    super.dispose();
  }
}

class ActiveVoiceRecordingTarget {
  const ActiveVoiceRecordingTarget({
    required this.controller,
    required this.startLockedRecording,
    this.isOnScreen,
  });

  final VoiceMessageRecordingController controller;
  final Future<void> Function() startLockedRecording;

  /// Whether the composer is the one the user sees: its route is the current
  /// one. Null counts as on screen.
  final bool Function()? isOnScreen;
}

// Fork: every mounted composer column re-keys its composer when the global
// channel changes, so a server switch creates a composer for the new channel
// in the page fading in and in the page fading out, and the last one built
// registers last. A single slot then pointed at the outgoing page's composer,
// and its dispose cleared the slot: the voice button in the attachment panel
// found no target and did nothing until the next channel change
// (tyne-chat/tyne#1047). The coordinator keeps every registered composer and
// hands out the newest one on screen.
class ActiveVoiceRecordingCoordinator {
  final List<ActiveVoiceRecordingTarget> _targets =
      <ActiveVoiceRecordingTarget>[];

  ActiveVoiceRecordingTarget? get target {
    for (final ActiveVoiceRecordingTarget target in _targets.reversed) {
      if (target.isOnScreen?.call() ?? true) {
        return target;
      }
    }
    return _targets.isEmpty ? null : _targets.last;
  }

  void register(ActiveVoiceRecordingTarget target) {
    _targets
      ..remove(target)
      ..add(target);
  }

  void unregister(ActiveVoiceRecordingTarget target) {
    _targets.remove(target);
  }
}

final activeVoiceRecordingCoordinatorProvider =
    Provider<ActiveVoiceRecordingCoordinator>(
      (Ref ref) => ActiveVoiceRecordingCoordinator(),
    );
