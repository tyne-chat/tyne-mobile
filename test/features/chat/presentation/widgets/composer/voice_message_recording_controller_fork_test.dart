// Fork: regression test proving VoiceMessageRecordingController.stop guards
// _ref before sending after awaiting _recordingService.stop() (tyne-chat/tyne#955).

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cross_file/cross_file.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart' show NativeDatabase;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/api/fluxer_client_provider.dart';
import 'package:fluxer_app/core/api/fork_session_request_guard.dart';
import 'package:fluxer_app/core/api/session_auth_interceptor.dart';
import 'package:fluxer_app/core/database/daos/message_dao.dart'
    show MessageDao, MessageKey;
import 'package:fluxer_app/core/database/fluxer_database.dart'
    show
        ChannelsCompanion,
        FluxerDatabase,
        MembersCompanion,
        MessagesCompanion,
        RolesCompanion,
        ServersCompanion;
import 'package:fluxer_app/core/instance/instance_constants.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/core/providers/app/ui_lifecycle_provider.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/providers/instance/runtime_config_provider.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/core/talker.dart';
import 'package:fluxer_app/features/channels/data/ack_batcher.dart';
import 'package:fluxer_app/features/channels/providers/ack_batcher_provider.dart';
import 'package:fluxer_app/features/chat/domain/forward_as.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/domain/message_translation.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/composer/voice_message_recording_controller.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/providers/guild/composer_access_provider.dart';
import 'package:fluxer_app/features/chat/providers/messages/abandoned_message_sends_provider.dart';
import 'package:fluxer_app/features/chat/providers/messages/upload_sessions_provider.dart';
import 'package:fluxer_app/features/chat/providers/messages/voice_message_max_duration_provider.dart';
import 'package:fluxer_app/features/chat/providers/slowmode/immunity_provider.dart';
import 'package:fluxer_app/features/chat/providers/slowmode/slowmode_tracker.dart';
import 'package:fluxer_app/features/chat/providers/upload/cloud_upload_controller.dart';
import 'package:fluxer_app/features/chat/providers/upload/user_upload_limits_provider.dart';
import 'package:fluxer_app/features/chat/services/voice_message_recording_service.dart';
import 'package:fluxer_app/features/chat/utils/attachments/file_upload_validator.dart';
import 'package:fluxer_app/features/chat/utils/attachments/voice_message_constants.dart';
import 'package:fluxer_app/features/guild_commands/data/guild_commands_repository.dart';
import 'package:fluxer_app/features/guild_commands/providers/guild_command_runner.dart';
import 'package:fluxer_app/features/guild_commands/providers/guild_commands_providers.dart';
import 'package:fluxer_app/features/guilds/services/guild_verification.dart';
import 'package:fluxer_app/features/profile/domain/persona.dart';
import 'package:fluxer_app/features/profile/providers/persona_providers.dart';
import 'package:fluxer_app/features/settings/providers/preferences/advanced_preferences_provider.dart';
import 'package:fluxer_app/features/settings/providers/view_models/user_settings_view_model.dart';
import 'package:fluxer_app/features/shell/providers/layout/manual_gesture_block_provider.dart';
import 'package:fluxer_app/features/ui/toast/toast_provider.dart';
import 'package:fluxer_app/features/voice/providers/session_provider.dart';
import 'package:fluxer_app/features/voice/providers/session_state.dart';
import 'package:fluxer_app/l10n/fluxer_localizations_delegates.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/services/guild_member_hydration_service.dart';
import 'package:fluxer_app/shared/utils/snowflake_time.dart';
import 'package:fluxer_dart/constants.dart';
import 'package:fluxer_dart/export.dart';
import 'package:record/record.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../../fork_support/wait_until.dart';
import '../../../../../helpers/composer_channel_textarea_harness.dart';
import '../../../../../helpers/instance_runtime_config_override.dart';
import '../../../../../helpers/noop_guild_member_hydration_service.dart';
import '../../../../../helpers/open_test_database.dart';

class _FakeRecordingService extends Fake
    implements VoiceMessageRecordingService {
  Completer<VoiceMessagePreparedRecording?> stopCompleter =
      Completer<VoiceMessagePreparedRecording?>();
  Completer<void>? startCompleter;
  final StreamController<void> _maxDurationController =
      StreamController<void>.broadcast();
  bool _recording = false;
  bool _pendingStop = false;
  int discardCalls = 0;
  bool discardDuringPendingStop = false;

  @override
  Stream<void> get onMaxDurationReached => _maxDurationController.stream;

  @override
  bool get isRecording => _recording;

  @override
  bool get usesPcmCapture => true;

  @override
  int get capturedDurationMs => kVoiceMessageMinSendDurationMs + 200;

  @override
  double get liveRmsLevel => 0.1;

  @override
  Future<void> start({
    required int maxDurationSeconds,
    bool isMicrophoneInUse = false,
  }) async {
    if (startCompleter != null) {
      await startCompleter!.future;
    }
    _recording = true;
  }

  @override
  Future<VoiceMessagePreparedRecording?> stop() async {
    _pendingStop = true;
    try {
      return await stopCompleter.future;
    } finally {
      _pendingStop = false;
      _recording = false;
    }
  }

  bool throwOnDiscard = false;
  Completer<void>? discardCompleter;

  @override
  Future<void> discard() async {
    discardCalls++;
    if (_pendingStop) {
      discardDuringPendingStop = true;
    }
    if (discardCompleter != null) {
      await discardCompleter!.future;
    }
    _recording = false;
    if (throwOnDiscard) {
      throw StateError('discard failed');
    }
  }

  bool disposed = false;

  @override
  Future<void> dispose() async {
    disposed = true;
    if (!stopCompleter.isCompleted) {
      stopCompleter.complete(null);
    }
    await _maxDurationController.close();
  }
}

class _ControllerHost extends StatefulWidget {
  const _ControllerHost({
    required this.recordingService,
    required this.onReady,
  });

  final VoiceMessageRecordingService recordingService;
  final void Function(
    BuildContext context,
    VoiceMessageRecordingController controller,
  )
  onReady;

  @override
  State<_ControllerHost> createState() => _ControllerHostState();
}

class _ControllerHostState extends State<_ControllerHost> {
  VoiceMessageRecordingController? _controller;

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (BuildContext innerContext, WidgetRef ref, Widget? _) {
        _controller ??= VoiceMessageRecordingController(
          ref: ref,
          onPrepareUi: () {},
          recordingService: widget.recordingService,
        );
        widget.onReady(innerContext, _controller!);
        return const SizedBox.shrink();
      },
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }
}

class _CountingChat extends MutableChatViewModel {
  int sendCount = 0;

  @override
  ChatViewState build() =>
      super.build().copyWith(channelId: 'c1', messageText: '');

  @override
  Future<void> sendVoiceMessage({
    required String filePath,
    required int duration,
    required String waveform,
    Map<String, dynamic>? personaData,
    String? forkExpectedChannelId,
    String? forkExpectedUserId,
    int? forkExpectedEpoch,
  }) async {
    sendCount++;
  }
}

class _MutableCurrentUserId extends CurrentUserId {
  void clear() {
    state = null;
  }
}

class _MutableAuthToken extends FluxerAuthToken {
  @override
  String? build() => 'tok-u1';
}

class _CountedStopRecordingService extends _FakeRecordingService {
  int stopCalls = 0;

  @override
  Future<VoiceMessagePreparedRecording?> stop() {
    stopCalls++;
    return super.stop();
  }
}

/// Like [_VoiceHttpAdapter], answers anything but message requests with a 404
/// (tyne-chat/tyne#1216).
class _GatedPostHttpAdapter implements HttpClientAdapter {
  _GatedPostHttpAdapter({
    this.firstPostGate,
    this.firstPostReached,
    this.failFirstPost = false,
    this.unseenGetReached,
    this.unseenGetGate,
    this.unseenMessagesBuilder,
  });

  final Completer<void>? firstPostGate;
  final Completer<void>? firstPostReached;
  final bool failFirstPost;
  final Completer<void>? unseenGetReached;
  final Completer<void>? unseenGetGate;
  final List<Map<String, Object?>> Function(String? lastPostNonce)?
  unseenMessagesBuilder;
  bool _gatedFirstPost = false;
  String? lastPostNonce;
  final List<(String method, String path, String? auth)> requests =
      <(String method, String path, String? auth)>[];

  void _capturePostNonce(RequestOptions options) {
    final Object? data = options.data;
    if (data is Map) {
      final Object? nonce = data['nonce'];
      if (nonce is String && nonce.isNotEmpty) {
        lastPostNonce = nonce;
      }
    } else if (data is FormData) {
      for (final MapEntry<String, String> entry in data.fields) {
        if (entry.key == 'payload_json') {
          final Object? decoded = jsonDecode(entry.value);
          if (decoded is Map && decoded['nonce'] is String) {
            lastPostNonce = decoded['nonce'] as String;
          }
        }
      }
    }
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final String? auth = options.headers['Authorization'] as String?;
    requests.add((options.method, options.path, auth));
    await requestStream?.drain<void>();
    if (options.method == 'POST' && options.path.contains('/messages')) {
      _capturePostNonce(options);
      if (!_gatedFirstPost && firstPostGate != null) {
        _gatedFirstPost = true;
        if (firstPostReached != null && !firstPostReached!.isCompleted) {
          firstPostReached!.complete();
        }
        await firstPostGate!.future;
        if (failFirstPost) {
          return ResponseBody.fromString(
            '{"message": "boom"}',
            500,
            headers: <String, List<String>>{
              Headers.contentTypeHeader: <String>[Headers.jsonContentType],
            },
          );
        }
      }
    }
    if (options.method == 'GET' && options.path.endsWith('/messages')) {
      final bool isUnseenLookup =
          _gatedFirstPost && options.queryParameters.containsKey('after');
      if (isUnseenLookup && unseenGetReached != null) {
        if (!unseenGetReached!.isCompleted) {
          unseenGetReached!.complete();
        }
        if (unseenGetGate != null) {
          await unseenGetGate!.future;
        }
      }
      final List<Map<String, Object?>> payload =
          (isUnseenLookup && unseenMessagesBuilder != null)
          ? unseenMessagesBuilder!(lastPostNonce)
          : const <Map<String, Object?>>[];
      return ResponseBody.fromString(
        jsonEncode(payload),
        200,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>['application/json'],
        },
      );
    }
    if (!options.path.contains('/messages')) {
      return ResponseBody.fromString(
        jsonEncode(<String, Object?>{'code': 'UNKNOWN', 'message': 'no'}),
        404,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>['application/json'],
        },
      );
    }
    return ResponseBody.fromString(
      jsonEncode(<String, Object?>{
        'id': 'v-${requests.length}',
        'channel_id': 'c1',
        'author': <String, Object?>{
          'id': 'u1',
          'username': 'u1',
          'discriminator': '0001',
          'global_name': null,
          'avatar': null,
          'avatar_color': null,
          'flags': 0,
        },
        'type': 0,
        'flags': 0,
        'tts': false,
        'content': '',
        'timestamp': DateTime.utc(2026, 11, 27, 12).toIso8601String(),
        'pinned': false,
        'mention_everyone': false,
        'mentions': <Object?>[],
        'mention_roles': <Object?>[],
      }),
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _PausingVoiceUploadController extends CloudUploadController {
  _PausingVoiceUploadController({
    required this.firstClaimGate,
    required this.firstClaimReached,
  });

  final Completer<void> firstClaimGate;
  final Completer<void> firstClaimReached;
  bool _pausedOnce = false;

  @override
  Future<FileUploadValidationResult> claimVoiceMessage({
    required String nonce,
    required XFile file,
    required int duration,
    required String waveform,
  }) async {
    if (!_pausedOnce) {
      _pausedOnce = true;
      if (!firstClaimReached.isCompleted) {
        firstClaimReached.complete();
      }
      await firstClaimGate.future;
      return const FileUploadValidationResult.failure(
        FileUploadValidationError.noFiles,
      );
    }
    return await super.claimVoiceMessage(
      nonce: nonce,
      file: file,
      duration: duration,
      waveform: waveform,
    );
  }
}

/// Answers the message requests the tests make, and anything else with a 404:
/// a 200 would parse into the SDK's defaults, and upstream's experiments poll
/// would read a poll interval of 0 and ask again at once, so the test's fake
/// clock never moves on (tyne-chat/tyne#1216).
class _VoiceHttpAdapter implements HttpClientAdapter {
  final List<(String method, String path)> postRequests = <(String, String)>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.method == 'POST' && options.path.contains('/messages')) {
      postRequests.add((options.method, options.path));
    }
    await requestStream?.drain<void>();
    if (options.method == 'GET' && options.path.endsWith('/messages')) {
      return ResponseBody.fromString(
        '[]',
        200,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>['application/json'],
        },
      );
    }
    if (!options.path.contains('/messages')) {
      return ResponseBody.fromString(
        jsonEncode(<String, Object?>{'code': 'UNKNOWN', 'message': 'no'}),
        404,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>['application/json'],
        },
      );
    }
    return ResponseBody.fromString(
      jsonEncode(<String, Object?>{
        'id': 'v1',
        'channel_id': 'c1',
        'author': <String, Object?>{
          'id': 'u1',
          'username': 'u1',
          'discriminator': '0001',
          'global_name': null,
          'avatar': null,
          'avatar_color': null,
          'flags': 0,
        },
        'type': 0,
        'flags': 0,
        'tts': false,
        'content': '',
        'timestamp': DateTime.utc(2026, 11, 27, 12).toIso8601String(),
        'pinned': false,
        'mention_everyone': false,
        'mentions': <Object?>[],
        'mention_roles': <Object?>[],
      }),
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _IdleVoiceSession extends VoiceSession {
  @override
  VoiceSessionState build() => const VoiceSessionState();
}

void main() {
  testWidgets(
    'unmounting on the same channel and user completes prepared voice message send without reading unmounted ref',
    (WidgetTester tester) async {
      final _FakeRecordingService service = _FakeRecordingService();
      final _CountingChat chat = _CountingChat();
      final ValueNotifier<bool> showHost = ValueNotifier<bool>(true);
      addTearDown(showHost.dispose);
      final ProviderContainer container = ProviderContainer(
        overrides: [
          currentUserIdProvider.overrideWithValue('u1'),
          chatViewModelProvider.overrideWith(() => chat),
          maxVoiceMessageDurationSecondsProvider.overrideWith((Ref ref) => 60),
          voiceSessionProvider.overrideWith(_IdleVoiceSession.new),
        ],
      );
      addTearDown(container.dispose);
      late VoiceMessageRecordingController controller;
      late BuildContext hostContext;

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: fluxerLocalizationsDelegates,
            supportedLocales: FluxerLocalizations.supportedLocales,
            home: ValueListenableBuilder<bool>(
              valueListenable: showHost,
              builder: (BuildContext context, bool visible, Widget? _) {
                if (!visible) {
                  return const SizedBox.shrink();
                }
                return _ControllerHost(
                  recordingService: service,
                  onReady:
                      (
                        BuildContext innerContext,
                        VoiceMessageRecordingController readyController,
                      ) {
                        hostContext = innerContext;
                        controller = readyController;
                      },
                );
              },
            ),
          ),
        ),
      );
      await controller.startLocked(context: hostContext, channelId: 'c1');
      controller.durationMs.value = kVoiceMessageMinSendDurationMs + 200;

      talker.cleanHistory();
      bool stopDone = false;
      unawaited(
        controller.stop(send: true).whenComplete(() {
          stopDone = true;
        }),
      );
      await _pumpUntil(
        tester,
        () => service._pendingStop,
        'stop() to wait on the recorder',
      );

      // Unmount host widget (its State.dispose calls controller.dispose()) before
      // recordingService.stop() resolves.
      showHost.value = false;
      await tester.pump();
      expect(service.disposed, isFalse);
      expect(stopDone, isFalse);

      service.stopCompleter.complete(
        const VoiceMessagePreparedRecording(
          filePath: '/tmp/voice.wav',
          duration: 1,
          waveform: 'AA==',
        ),
      );
      await _pumpUntil(tester, () => stopDone, 'stop() to finish');

      expect(stopDone, isTrue);
      expect(service.disposed, isTrue);
      final bool hadUnmountedRefError = talker.history.any(
        (entry) => entry.exception is StateError,
      );
      expect(hadUnmountedRefError, isFalse);
      expect(chat.sendCount, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'channel or user change during stop(send: true) aborts send and deletes temp WAV file',
    (WidgetTester tester) async {
      final Directory tempDir = Directory.systemTemp.createTempSync(
        'voice-abort-test-',
      );
      addTearDown(() => tempDir.deleteSync(recursive: true));
      final File wavChannel = File('${tempDir.path}/switch_channel.wav')
        ..writeAsBytesSync(<int>[1, 2, 3, 4]);
      final File wavUser = File('${tempDir.path}/switch_user.wav')
        ..writeAsBytesSync(<int>[5, 6, 7, 8]);

      final _FakeRecordingService service = _FakeRecordingService();
      final _CountingChat chat = _CountingChat();
      final ProviderContainer container = ProviderContainer(
        overrides: [
          chatViewModelProvider.overrideWith(() => chat),
          maxVoiceMessageDurationSecondsProvider.overrideWith((Ref ref) => 60),
          voiceSessionProvider.overrideWith(_IdleVoiceSession.new),
        ],
      );
      addTearDown(container.dispose);
      late VoiceMessageRecordingController controller;
      late BuildContext hostContext;

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: fluxerLocalizationsDelegates,
            supportedLocales: FluxerLocalizations.supportedLocales,
            home: Consumer(
              builder: (BuildContext innerContext, WidgetRef ref, Widget? _) {
                hostContext = innerContext;
                controller = VoiceMessageRecordingController(
                  ref: ref,
                  onPrepareUi: () {},
                  recordingService: service,
                );
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      container.read(currentUserIdProvider.notifier).set('u1');
      container.read(chatViewModelProvider);
      await tester.pump();

      // Case 1: channel switches from c1 to c2 during stop().
      await controller.startLocked(context: hostContext, channelId: 'c1');
      controller.durationMs.value = kVoiceMessageMinSendDurationMs + 200;
      bool stopChannelDone = false;
      unawaited(
        controller.stop(send: true).whenComplete(() => stopChannelDone = true),
      );
      await _pumpUntil(
        tester,
        () => service._pendingStop,
        'stop() to wait on the recorder',
      );

      chat.setComposerChannel(channelId: 'c2', messageText: '');
      service.stopCompleter.complete(
        VoiceMessagePreparedRecording(
          filePath: wavChannel.path,
          duration: 1,
          waveform: 'AA==',
        ),
      );
      await _pumpUntil(
        tester,
        () => stopChannelDone,
        'stop() to finish after the channel switch',
      );

      expect(stopChannelDone, isTrue);
      expect(chat.sendCount, 0);
      expect(wavChannel.existsSync(), isFalse);

      // Case 2: active user switches from u1 to u2 while composer is on c2.
      service.stopCompleter = Completer<VoiceMessagePreparedRecording?>();
      await controller.startLocked(context: hostContext, channelId: 'c2');
      controller.durationMs.value = kVoiceMessageMinSendDurationMs + 200;
      bool stopUserDone = false;
      unawaited(
        controller.stop(send: true).whenComplete(() => stopUserDone = true),
      );
      await _pumpUntil(
        tester,
        () => service._pendingStop,
        'stop() to wait on the recorder',
      );

      container.read(currentUserIdProvider.notifier).set('u2');
      service.stopCompleter.complete(
        VoiceMessagePreparedRecording(
          filePath: wavUser.path,
          duration: 1,
          waveform: 'AA==',
        ),
      );
      await _pumpUntil(
        tester,
        () => stopUserDone,
        'stop() to finish after the user switch',
      );

      expect(stopUserDone, isTrue);
      expect(chat.sendCount, 0);
      expect(wavUser.existsSync(), isFalse);
      controller.dispose();
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '_startRecording failure after controller dispose skips reading unmounted _ref even when passed context stays mounted',
    (WidgetTester tester) async {
      final Completer<void> startGate = Completer<void>();
      final _FakeRecordingService service = _FakeRecordingService()
        ..startCompleter = startGate;
      final _CountingChat chat = _CountingChat();
      final ValueNotifier<bool> showConsumer = ValueNotifier<bool>(true);
      addTearDown(showConsumer.dispose);
      final ProviderContainer container = ProviderContainer(
        overrides: [
          currentUserIdProvider.overrideWithValue('u1'),
          chatViewModelProvider.overrideWith(() => chat),
          maxVoiceMessageDurationSecondsProvider.overrideWith((Ref ref) => 60),
          voiceSessionProvider.overrideWith(_IdleVoiceSession.new),
        ],
      );
      addTearDown(container.dispose);
      late VoiceMessageRecordingController controller;
      late BuildContext outerContext;

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: fluxerLocalizationsDelegates,
            supportedLocales: FluxerLocalizations.supportedLocales,
            home: Builder(
              builder: (BuildContext parentContext) {
                outerContext = parentContext;
                return ValueListenableBuilder<bool>(
                  valueListenable: showConsumer,
                  builder: (BuildContext _, bool visible, Widget? _) {
                    if (!visible) {
                      return const SizedBox.shrink();
                    }
                    return Consumer(
                      builder: (BuildContext _, WidgetRef ref, Widget? _) {
                        controller = VoiceMessageRecordingController(
                          ref: ref,
                          onPrepareUi: () {},
                          recordingService: service,
                        );
                        return const SizedBox.shrink();
                      },
                    );
                  },
                );
              },
            ),
          ),
        ),
      );
      await tester.pump();

      final Future<void> startFuture = controller.startLocked(
        context: outerContext,
        channelId: 'c1',
      );
      await tester.pump();

      // Dispose controller while outerContext remains mounted.
      controller.dispose();
      showConsumer.value = false;
      await tester.pump();
      expect(outerContext.mounted, isTrue);

      startGate.completeError(const VoiceMessageRecordingPermissionException());
      await startFuture;
      await tester.pump();

      expect(container.read(toastProvider), isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'queued voice message in real ChatViewModel discards and deletes temp WAV if user switches channel before queue advances (F-126)',
    (WidgetTester tester) async {
      final Directory dir = Directory.systemTemp.createTempSync(
        'voice-queue-switch-test-',
      );
      addTearDown(() => dir.deleteSync(recursive: true));
      final File blockerWav = File('${dir.path}/blocker.ogg')
        ..writeAsBytesSync(<int>[1, 2, 3]);
      final File queuedWav = File('${dir.path}/queued.ogg')
        ..writeAsBytesSync(<int>[4, 5, 6]);

      final FluxerDatabase db = openTestDatabase();
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(id: 'c1', guildId: '', name: 'dm-1'),
      );
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(id: 'c2', guildId: '', name: 'dm-2'),
      );

      final Completer<void> firstClaimGate = Completer<void>();
      final Completer<void> firstClaimReached = Completer<void>();
      final _PausingVoiceUploadController uploads =
          _PausingVoiceUploadController(
            firstClaimGate: firstClaimGate,
            firstClaimReached: firstClaimReached,
          );
      final _VoiceHttpAdapter adapter = _VoiceHttpAdapter();
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapter;
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final _FakeRecordingService service = _FakeRecordingService();

      final ProviderContainer container = ProviderContainer(
        overrides: [
          fluxerDatabaseProvider.overrideWithValue(db),
          appUiForegroundProvider.overrideWithValue(true),
          fluxerDioProvider.overrideWithValue(dio),
          fluxerClientProvider.overrideWithValue(client),
          currentUserIdProvider.overrideWithValue('u1'),
          ackBatcherProvider.overrideWith((Ref ref) {
            final AckBatcher batcher = AckBatcher(
              client: client,
              batchDelay: Duration.zero,
            );
            ref.onDispose(() {
              unawaited(batcher.dispose());
            });
            return batcher;
          }),
          guildMemberHydrationServiceProvider.overrideWithValue(
            NoopGuildMemberHydrationService(database: db),
          ),
          cloudUploadControllerProvider('u1', 'c1').overrideWith(() => uploads),
          maxVoiceMessageDurationSecondsProvider.overrideWith((Ref ref) => 60),
          voiceSessionProvider.overrideWith(_IdleVoiceSession.new),
        ],
      );
      addTearDown(container.dispose);

      final ChatViewModel chat = container.read(chatViewModelProvider.notifier);
      await chat.switchChannel('c1');
      await tester.pump();

      late VoiceMessageRecordingController controller;
      late BuildContext hostContext;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: fluxerLocalizationsDelegates,
            supportedLocales: FluxerLocalizations.supportedLocales,
            home: _ControllerHost(
              recordingService: service,
              onReady:
                  (
                    BuildContext ctx,
                    VoiceMessageRecordingController readyController,
                  ) {
                    hostContext = ctx;
                    controller = readyController;
                  },
            ),
          ),
        ),
      );
      await tester.pump();

      // Hold ChatViewModel._sendPreparation with an earlier voice send on c1.
      final Future<void> blockerSend = chat.sendVoiceMessage(
        filePath: blockerWav.path,
        duration: 1,
        waveform: 'AA==',
      );
      for (int i = 0; i < 40 && !firstClaimReached.isCompleted; i++) {
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump();
      }
      expect(firstClaimReached.isCompleted, isTrue);

      // Finish recording while active channel is still c1; queues behind blockerSend.
      await controller.startLocked(context: hostContext, channelId: 'c1');
      controller.durationMs.value = kVoiceMessageMinSendDurationMs + 500;
      service.stopCompleter.complete(
        VoiceMessagePreparedRecording(
          filePath: queuedWav.path,
          duration: 1,
          waveform: 'AA==',
        ),
      );
      final Future<void> stopFuture = controller.stop(send: true);
      // Once the recorder's stop() has returned, the controller has handed the
      // recording to ChatViewModel.sendVoiceMessage in the same microtask run.
      await _pumpUntil(
        tester,
        () => !service.isRecording,
        'the recorder stop to hand the recording to ChatViewModel',
      );

      // Switch to c2 while queued send is waiting on _sendPreparation.
      await chat.switchChannel('c2');
      await tester.pump();

      // Release blockerSend so the queued voice send runs while active channel is c2.
      bool bothDone = false;
      unawaited(
        Future.wait<void>(<Future<void>>[blockerSend, stopFuture]).then((_) {
          bothDone = true;
        }),
      );
      firstClaimGate.complete();
      for (int i = 0; i < 60 && !bothDone; i++) {
        await tester.pump(const Duration(milliseconds: 10));
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      }
      expect(bothDone, isTrue);
      await tester.pump();

      expect(
        adapter.postRequests.where(
          ((String, String) r) => r.$2.contains('/channels/c2/messages'),
        ),
        isEmpty,
      );
      expect(queuedWav.existsSync(), isFalse);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'signing out while sendVoiceMessage awaits access before claimVoiceMessage deletes temp WAV without StateError (F-138, F-146, F-151)',
    (WidgetTester tester) async {
      final String? prevFallback = accountUserIdTestFallback;
      addTearDown(() => accountUserIdTestFallback = prevFallback);
      accountUserIdTestFallback = null;

      final Directory dir = Directory.systemTemp.createTempSync(
        'voice-signout-cleanup-',
      );
      addTearDown(() => dir.deleteSync(recursive: true));
      final File wavFile = File('${dir.path}/signout.ogg')
        ..writeAsBytesSync(<int>[1, 2, 3, 4]);

      final FluxerDatabase db = openTestDatabase();
      await tester.runAsync(
        () => db.channelDao.upsertChannel(
          ChannelsCompanion.insert(id: 'c1', guildId: 'g1', name: 'general'),
        ),
      );
      final Completer<void> accessReached = Completer<void>();
      final Completer<GuildComposerAccess> accessGate =
          Completer<GuildComposerAccess>();
      final _GatedPostHttpAdapter adapter = _GatedPostHttpAdapter();
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapter;
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );

      final ProviderContainer container = ProviderContainer(
        overrides: [
          instanceRuntimeConfigOverride(
            const InstanceRuntimeConfig(
              productName: InstanceConstants.defaultProductName,
              selfHosted: false,
              stripeEnabled: true,
              emailsEnabled: true,
              voiceEnabled: true,
              presignedAttachmentUploads: false,
              gifEnabled: true,
              blueskyEnabled: true,
              gifAttributionRequired: false,
              singleCommunity: false,
              directMessagesDisabled: false,
              registrationClosed: false,
              adminRegistrationUrlsEnabled: false,
              collectDateOfBirth: true,
            ),
          ),
          maxAttachmentFileBytesProvider.overrideWithValue(25 * 1024 * 1024),
          fluxerDatabaseProvider.overrideWithValue(db),
          appUiForegroundProvider.overrideWithValue(true),
          fluxerDioProvider.overrideWithValue(dio),
          fluxerClientProvider.overrideWithValue(client),
          currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
          fluxerAuthTokenProvider.overrideWith(_MutableAuthToken.new),
          ackBatcherProvider.overrideWith((Ref ref) {
            final AckBatcher batcher = AckBatcher(
              client: client,
              batchDelay: Duration.zero,
            );
            ref.onDispose(() {
              unawaited(batcher.dispose());
            });
            return batcher;
          }),
          guildMemberHydrationServiceProvider.overrideWithValue(
            NoopGuildMemberHydrationService(database: db),
          ),
          guildMemberComposerAccessProvider('g1').overrideWith((Ref ref) {
            if (!accessReached.isCompleted) {
              accessReached.complete();
            }
            return accessGate.future;
          }),
        ],
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      final ChatViewModel chat = container.read(chatViewModelProvider.notifier);
      await chat.switchChannel('c1');
      await tester.pump();

      bool sendDone = false;
      Object? sendError;
      unawaited(
        chat
            .sendVoiceMessage(
              filePath: wavFile.path,
              duration: 1,
              waveform: 'AA==',
            )
            .then(
              (_) => sendDone = true,
              onError: (Object error) {
                sendError = error;
                sendDone = true;
              },
            ),
      );
      for (int i = 0; i < 60 && !accessReached.isCompleted; i++) {
        await tester.pump(const Duration(milliseconds: 10));
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      }
      expect(accessReached.isCompleted, isTrue);

      (container.read(currentUserIdProvider.notifier) as _MutableCurrentUserId)
          .clear();
      container.read(fluxerAuthTokenProvider.notifier).setToken(null);
      accessGate.complete(GuildComposerAccess.allowed);
      for (int i = 0; i < 60 && !sendDone; i++) {
        await tester.pump(const Duration(milliseconds: 10));
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      }
      expect(sendDone, isTrue);
      expect(sendError, isNull);
      expect(wavFile.existsSync(), isFalse);
      expect(
        adapter.requests.where(
          (r) => r.$1 == 'POST' && r.$2.contains('/messages'),
        ),
        isEmpty,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'queued voice message waiting on orderedSlot.ready after account switch aborts, cleans session, and deletes temp WAV (F-135, F-148)',
    (WidgetTester tester) async {
      final String? prevFallback = accountUserIdTestFallback;
      addTearDown(() => accountUserIdTestFallback = prevFallback);
      accountUserIdTestFallback = prevFallback;

      final Directory dir = Directory.systemTemp.createTempSync(
        'voice-ordered-slot-switch-',
      );
      addTearDown(() => dir.deleteSync(recursive: true));
      final File firstWav = File('${dir.path}/first.ogg')
        ..writeAsBytesSync(<int>[1, 2, 3, 4]);
      final File queuedWav = File('${dir.path}/queued.ogg')
        ..writeAsBytesSync(<int>[5, 6, 7, 8]);

      final FluxerDatabase db = openTestDatabase();
      await tester.runAsync(
        () => db.channelDao.upsertChannel(
          ChannelsCompanion.insert(id: 'c1', guildId: '', name: 'dm-1'),
        ),
      );
      final Completer<void> firstPostReached = Completer<void>();
      final Completer<void> firstPostGate = Completer<void>();
      final _GatedPostHttpAdapter adapter = _GatedPostHttpAdapter(
        firstPostGate: firstPostGate,
        firstPostReached: firstPostReached,
      );
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapter;
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );

      final ProviderContainer container = ProviderContainer(
        overrides: [
          instanceRuntimeConfigOverride(
            const InstanceRuntimeConfig(
              productName: InstanceConstants.defaultProductName,
              selfHosted: false,
              stripeEnabled: true,
              emailsEnabled: true,
              voiceEnabled: true,
              presignedAttachmentUploads: false,
              gifEnabled: true,
              blueskyEnabled: true,
              gifAttributionRequired: false,
              singleCommunity: false,
              directMessagesDisabled: false,
              registrationClosed: false,
              adminRegistrationUrlsEnabled: false,
              collectDateOfBirth: true,
            ),
          ),
          maxAttachmentFileBytesProvider.overrideWithValue(25 * 1024 * 1024),
          advancedPreferencesProvider.overrideWithValue(
            const AdvancedPreferencesState(preuploadMessageAttachments: false),
          ),
          fluxerDatabaseProvider.overrideWithValue(db),
          appUiForegroundProvider.overrideWithValue(true),
          fluxerDioProvider.overrideWithValue(dio),
          fluxerClientProvider.overrideWithValue(client),
          currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
          fluxerAuthTokenProvider.overrideWith(_MutableAuthToken.new),
          ackBatcherProvider.overrideWith((Ref ref) {
            final AckBatcher batcher = AckBatcher(
              client: client,
              batchDelay: Duration.zero,
            );
            ref.onDispose(() {
              unawaited(batcher.dispose());
            });
            return batcher;
          }),
          guildMemberHydrationServiceProvider.overrideWithValue(
            NoopGuildMemberHydrationService(database: db),
          ),
        ],
      );
      addTearDown(container.dispose);

      dio.interceptors.add(
        SessionAuthInterceptor(
          readToken: () => container.read(fluxerAuthTokenProvider),
          readCurrentUserId: () => container.read(currentUserIdProvider),
          readSessionEpoch: () => container.read(forkAuthSessionEpochProvider),
        ),
      );

      container.read(currentUserIdProvider.notifier).set('u1');
      final ChatViewModel chat = container.read(chatViewModelProvider.notifier);
      await chat.switchChannel('c1');
      await tester.pump();

      unawaited(
        chat.sendVoiceMessage(
          filePath: firstWav.path,
          duration: 1,
          waveform: 'AA==',
        ),
      );
      for (int i = 0; i < 80 && !firstPostReached.isCompleted; i++) {
        await tester.pump(const Duration(milliseconds: 10));
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      }
      expect(firstPostReached.isCompleted, isTrue);

      // Queue second voice send behind first send's orderedSlot while still on u1.
      unawaited(
        chat.sendVoiceMessage(
          filePath: queuedWav.path,
          duration: 1,
          waveform: 'AA==',
        ),
      );
      for (
        int i = 0;
        i < 80 &&
            container.read(messageUploadSessionsProvider('u1')).length < 2;
        i++
      ) {
        await tester.pump(const Duration(milliseconds: 10));
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      }
      expect(container.read(messageUploadSessionsProvider('u1')).length, 2);

      // Switch to u2 before firstPostGate releases orderedSlot.
      container.read(currentUserIdProvider.notifier).set('u2');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u2', issuerBaseUrl: 'https://api.fluxer.test/v1');
      firstPostGate.complete();

      // Deleting the queued WAV is the aborted send's last step.
      await _pumpUntil(
        tester,
        () =>
            !queuedWav.existsSync() &&
            container.read(messageUploadSessionsProvider('u1')).isEmpty,
        'the queued send to abort and delete its WAV',
        step: const Duration(milliseconds: 10),
      );
      await tester.pump();

      final List<(String, String, String?)> postMessages = adapter.requests
          .where((r) => r.$1 == 'POST' && r.$2.contains('/messages'))
          .toList();
      expect(postMessages, hasLength(1));
      expect(postMessages.single.$3, 'tok-u1');
      expect(queuedWav.existsSync(), isFalse);
      expect(container.read(messageUploadSessionsProvider('u1')), isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'concurrent stop(send: true) and discardIfDisabled are single-flight and discard cleanly after account switch (F-139, F-144)',
    (WidgetTester tester) async {
      final Directory dir = Directory.systemTemp.createTempSync(
        'voice-singleflight-stop-',
      );
      addTearDown(() => dir.deleteSync(recursive: true));
      final File stoppedWav = File('${dir.path}/stopped.ogg')
        ..writeAsBytesSync(<int>[1, 2, 3, 4]);

      final _CountedStopRecordingService service =
          _CountedStopRecordingService();
      final _CountingChat chat = _CountingChat();
      final ProviderContainer container = ProviderContainer(
        overrides: [
          currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
          fluxerAuthTokenProvider.overrideWith(_MutableAuthToken.new),
          chatViewModelProvider.overrideWith(() => chat),
          maxVoiceMessageDurationSecondsProvider.overrideWith((Ref ref) => 60),
          voiceSessionProvider.overrideWith(_IdleVoiceSession.new),
        ],
      );
      addTearDown(container.dispose);
      container.read(currentUserIdProvider.notifier).set('u1');

      late VoiceMessageRecordingController controller;
      late BuildContext hostContext;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: fluxerLocalizationsDelegates,
            supportedLocales: FluxerLocalizations.supportedLocales,
            home: _ControllerHost(
              recordingService: service,
              onReady:
                  (
                    BuildContext ctx,
                    VoiceMessageRecordingController readyController,
                  ) {
                    hostContext = ctx;
                    controller = readyController;
                  },
            ),
          ),
        ),
      );
      await controller.startLocked(context: hostContext, channelId: 'c1');
      controller.durationMs.value = kVoiceMessageMinSendDurationMs + 500;

      final Future<void> firstStop = controller.stop(send: true);
      expect(controller.isSending, isTrue);
      final Future<void> secondStop = controller.stop(send: true);
      expect(identical(firstStop, secondStop), isTrue);

      final Future<void> discardFuture = controller.discardIfDisabled();
      container.read(currentUserIdProvider.notifier).set('u2');
      container.read(fluxerAuthTokenProvider.notifier).setToken('tok-u2');

      service.stopCompleter.complete(
        VoiceMessagePreparedRecording(
          filePath: stoppedWav.path,
          duration: 1,
          waveform: 'AA==',
        ),
      );
      bool allFinished = false;
      unawaited(
        Future.wait<void>(<Future<void>>[
          firstStop,
          secondStop,
          discardFuture,
        ]).then((_) => allFinished = true),
      );
      for (int i = 0; i < 60 && !allFinished; i++) {
        await tester.pump(const Duration(milliseconds: 10));
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      }

      expect(allFinished, isTrue);
      expect(service.stopCalls, 1);
      expect(controller.isSending, isFalse);
      expect(chat.sendCount, 0);
      expect(stoppedWav.existsSync(), isFalse);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'successful voice send deletes both original source WAV and staged upload copy via real CloudUploadController (F-160, F-171)',
    (WidgetTester tester) async {
      final Directory dir = Directory.systemTemp.createTempSync(
        'voice-success-cleanup-',
      );
      addTearDown(() => dir.deleteSync(recursive: true));
      final File sourceWav = File('${dir.path}/fluxer_voice_12345.wav')
        ..writeAsBytesSync(<int>[1, 2, 3, 4]);
      final File stagedSourceWav = File('${dir.path}/fluxer_voice_#2.wav')
        ..writeAsBytesSync(<int>[9, 8, 7, 6]);

      final FluxerDatabase db = openTestDatabase();
      await tester.runAsync(
        () => db.channelDao.upsertChannel(
          ChannelsCompanion.insert(id: 'c1', guildId: '', name: 'dm-1'),
        ),
      );
      final Completer<void> postReached = Completer<void>();
      final Completer<void> postGate = Completer<void>();
      final _GatedPostHttpAdapter adapter = _GatedPostHttpAdapter(
        firstPostGate: postGate,
        firstPostReached: postReached,
      );
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapter;
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );

      final ProviderContainer container = ProviderContainer(
        overrides: [
          instanceRuntimeConfigOverride(
            const InstanceRuntimeConfig(
              productName: InstanceConstants.defaultProductName,
              selfHosted: false,
              stripeEnabled: true,
              emailsEnabled: true,
              voiceEnabled: true,
              presignedAttachmentUploads: false,
              gifEnabled: true,
              blueskyEnabled: true,
              gifAttributionRequired: false,
              singleCommunity: false,
              directMessagesDisabled: false,
              registrationClosed: false,
              adminRegistrationUrlsEnabled: false,
              collectDateOfBirth: true,
            ),
          ),
          maxAttachmentFileBytesProvider.overrideWithValue(25 * 1024 * 1024),
          advancedPreferencesProvider.overrideWithValue(
            const AdvancedPreferencesState(preuploadMessageAttachments: false),
          ),
          fluxerDatabaseProvider.overrideWithValue(db),
          appUiForegroundProvider.overrideWithValue(true),
          fluxerDioProvider.overrideWithValue(dio),
          fluxerClientProvider.overrideWithValue(client),
          currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
          fluxerAuthTokenProvider.overrideWith(_MutableAuthToken.new),
          ackBatcherProvider.overrideWith((Ref ref) {
            final AckBatcher batcher = AckBatcher(
              client: client,
              batchDelay: Duration.zero,
            );
            ref.onDispose(() {
              unawaited(batcher.dispose());
            });
            return batcher;
          }),
          guildMemberHydrationServiceProvider.overrideWithValue(
            NoopGuildMemberHydrationService(database: db),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      final ChatViewModel chat = container.read(chatViewModelProvider.notifier);
      await chat.switchChannel('c1');
      await tester.pump();

      unawaited(
        chat.sendVoiceMessage(
          filePath: sourceWav.path,
          duration: 1,
          waveform: 'AA==',
        ),
      );
      for (int i = 0; i < 80 && !postReached.isCompleted; i++) {
        await tester.pump(const Duration(milliseconds: 10));
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      }
      expect(postReached.isCompleted, isTrue);

      final sessions = container.read(messageUploadSessionsProvider('u1'));
      expect(sessions, hasLength(1));
      final String stagedPath =
          sessions.values.single.attachments.single.file.path;
      expect(stagedPath, sourceWav.path);
      expect(sourceWav.existsSync(), isTrue);

      postGate.complete();
      // Deleting the WAV is the successful send's last step.
      await _pumpUntil(
        tester,
        () => !File(stagedPath).existsSync() && !sourceWav.existsSync(),
        'the sent WAV to be deleted',
        step: const Duration(milliseconds: 10),
      );
      await tester.pump();

      expect(File(stagedPath).existsSync(), isFalse);
      expect(sourceWav.existsSync(), isFalse);
      expect(container.read(messageUploadSessionsProvider('u1')), isEmpty);
      expect(chat.state.messages, hasLength(1));

      // Also verify staged-copy case where sanitized name forces an upload_* copy:
      // source file is deleted immediately after claim, and staged copy after 200.
      unawaited(
        chat.sendVoiceMessage(
          filePath: stagedSourceWav.path,
          duration: 1,
          waveform: 'AA==',
        ),
      );
      // The source goes once its copy is claimed, the session once the POST
      // succeeds, right before the sent message is committed.
      await _pumpUntil(
        tester,
        () =>
            !stagedSourceWav.existsSync() &&
            container.read(messageUploadSessionsProvider('u1')).isEmpty,
        'the staged-copy send to finish',
        step: const Duration(milliseconds: 10),
      );
      await tester.pump();

      expect(stagedSourceWav.existsSync(), isFalse);
      expect(container.read(messageUploadSessionsProvider('u1')), isEmpty);
      expect(chat.state.messages, hasLength(2));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'channel switch calling cancel() while recordingService.stop() is pending serializes discard and prevents overlapping stop/discard (F-161)',
    (WidgetTester tester) async {
      final Directory dir = Directory.systemTemp.createTempSync(
        'voice-cancel-during-stop-',
      );
      addTearDown(() => dir.deleteSync(recursive: true));
      final File stoppedWav = File('${dir.path}/stopped.wav')
        ..writeAsBytesSync(<int>[1, 2, 3, 4]);

      final _CountedStopRecordingService service =
          _CountedStopRecordingService();
      final _CountingChat chat = _CountingChat();
      final ProviderContainer container = ProviderContainer(
        overrides: [
          currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
          fluxerAuthTokenProvider.overrideWith(_MutableAuthToken.new),
          chatViewModelProvider.overrideWith(() => chat),
          maxVoiceMessageDurationSecondsProvider.overrideWith((Ref ref) => 60),
          voiceSessionProvider.overrideWith(_IdleVoiceSession.new),
        ],
      );
      addTearDown(container.dispose);
      container.read(currentUserIdProvider.notifier).set('u1');

      late VoiceMessageRecordingController controller;
      late BuildContext hostContext;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: fluxerLocalizationsDelegates,
            supportedLocales: FluxerLocalizations.supportedLocales,
            home: _ControllerHost(
              recordingService: service,
              onReady:
                  (
                    BuildContext ctx,
                    VoiceMessageRecordingController readyController,
                  ) {
                    hostContext = ctx;
                    controller = readyController;
                  },
            ),
          ),
        ),
      );

      // Mirror ChannelTextarea._onComposerChannelChanged subscription.
      final ProviderSubscription<String> channelSub = container.listen<String>(
        chatViewModelProvider.select((ChatViewState s) => s.channelId),
        (_, _) {
          if (controller.isActive) {
            unawaited(controller.cancel());
          }
        },
      );
      addTearDown(channelSub.close);

      await controller.startLocked(context: hostContext, channelId: 'c1');
      controller.durationMs.value = kVoiceMessageMinSendDurationMs + 500;

      final Future<void> stopFuture = controller.stop(send: true);
      await tester.pump();
      expect(controller.isActive, isTrue);
      expect(controller.isSending, isTrue);

      chat.setComposerChannel(channelId: 'c2', messageText: '');
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));

      expect(service.discardDuringPendingStop, isFalse);
      expect(service.discardCalls, 0);

      service.stopCompleter.complete(
        VoiceMessagePreparedRecording(
          filePath: stoppedWav.path,
          duration: 1,
          waveform: 'AA==',
        ),
      );
      bool stopDone = false;
      unawaited(stopFuture.whenComplete(() => stopDone = true));
      // stop() deletes the WAV before it completes; the cancel queued behind it
      // needs no I/O, so the pump below runs it to the end.
      await _pumpUntil(
        tester,
        () => stopDone,
        'stop() to finish',
        step: const Duration(milliseconds: 10),
      );
      expect(stopDone, isTrue);
      await tester.pump();

      expect(service.discardDuringPendingStop, isFalse);
      expect(chat.sendCount, 0);
      expect(stoppedWav.existsSync(), isFalse);
      expect(controller.isActive, isFalse);
      expect(controller.isSending, isFalse);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'post-200 account switch during HTTP send does not update next account chat or slowmode (F-159)',
    (WidgetTester tester) async {
      final Directory dir = Directory.systemTemp.createTempSync(
        'voice-post200-switch-',
      );
      addTearDown(() => dir.deleteSync(recursive: true));
      final File wavOne = File('${dir.path}/one.wav')
        ..writeAsBytesSync(<int>[1, 2, 3, 4]);

      final FluxerDatabase db = openTestDatabase();
      await tester.runAsync(
        () => db.channelDao.upsertChannel(
          ChannelsCompanion.insert(id: 'c1', guildId: '', name: 'dm-1'),
        ),
      );

      final Completer<void> postReachedA = Completer<void>();
      final Completer<void> postGateA = Completer<void>();
      final _GatedPostHttpAdapter adapterA = _GatedPostHttpAdapter(
        firstPostGate: postGateA,
        firstPostReached: postReachedA,
      );
      final Dio dioA = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapterA;
      final FluxerClient clientA = FluxerClient(
        dioA,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final ProviderContainer containerA = ProviderContainer(
        overrides: [
          instanceRuntimeConfigOverride(
            const InstanceRuntimeConfig(
              productName: InstanceConstants.defaultProductName,
              selfHosted: false,
              stripeEnabled: true,
              emailsEnabled: true,
              voiceEnabled: true,
              presignedAttachmentUploads: false,
              gifEnabled: true,
              blueskyEnabled: true,
              gifAttributionRequired: false,
              singleCommunity: false,
              directMessagesDisabled: false,
              registrationClosed: false,
              adminRegistrationUrlsEnabled: false,
              collectDateOfBirth: true,
            ),
          ),
          maxAttachmentFileBytesProvider.overrideWithValue(25 * 1024 * 1024),
          advancedPreferencesProvider.overrideWithValue(
            const AdvancedPreferencesState(preuploadMessageAttachments: false),
          ),
          isSlowmodeImmuneProvider(
            'c1',
          ).overrideWith((Ref ref) => Future<bool>.value(false)),
          fluxerDatabaseProvider.overrideWithValue(db),
          appUiForegroundProvider.overrideWithValue(true),
          fluxerDioProvider.overrideWithValue(dioA),
          fluxerClientProvider.overrideWithValue(clientA),
          currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
          fluxerAuthTokenProvider.overrideWith(_MutableAuthToken.new),
          ackBatcherProvider.overrideWith((Ref ref) {
            final AckBatcher batcher = AckBatcher(
              client: clientA,
              batchDelay: Duration.zero,
            );
            ref.onDispose(() {
              unawaited(batcher.dispose());
            });
            return batcher;
          }),
          guildMemberHydrationServiceProvider.overrideWithValue(
            NoopGuildMemberHydrationService(database: db),
          ),
        ],
      );
      addTearDown(containerA.dispose);

      containerA.read(currentUserIdProvider.notifier).set('u1');
      final ChatViewModel chatA = containerA.read(
        chatViewModelProvider.notifier,
      );
      await chatA.switchChannel('c1');
      await tester.pump();

      unawaited(
        chatA.sendVoiceMessage(
          filePath: wavOne.path,
          duration: 1,
          waveform: 'AA==',
        ),
      );
      for (int i = 0; i < 80 && !postReachedA.isCompleted; i++) {
        await tester.pump(const Duration(milliseconds: 10));
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      }
      expect(postReachedA.isCompleted, isTrue);

      containerA.read(currentUserIdProvider.notifier).set('u2');
      containerA
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u2', issuerBaseUrl: 'https://api.fluxer.test/v1');
      postGateA.complete();
      // Deleting the WAV is the send's last step after the 200.
      await _pumpUntil(
        tester,
        () =>
            !wavOne.existsSync() &&
            containerA.read(messageUploadSessionsProvider('u1')).isEmpty,
        'the send to clean up after the 200',
        step: const Duration(milliseconds: 10),
      );
      await tester.pump();

      expect(chatA.state.messages, isEmpty);
      expect(containerA.read(messageUploadSessionsProvider('u1')), isEmpty);
      expect(
        containerA
            .read(slowmodeTrackerProvider.notifier)
            .remainingFor('c1', 10),
        Duration.zero,
      );
      expect(wavOne.existsSync(), isFalse);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'container disposal during failing HTTP send skips disposed ref updates and deletes WAV cleanly (F-159)',
    (WidgetTester tester) async {
      final Directory dir = Directory.systemTemp.createTempSync(
        'voice-disposed-send-err-',
      );
      addTearDown(() => dir.deleteSync(recursive: true));
      final File wavTwo = File('${dir.path}/two.wav')
        ..writeAsBytesSync(<int>[5, 6, 7, 8]);

      final FluxerDatabase db = openTestDatabase();
      await tester.runAsync(
        () => db.channelDao.upsertChannel(
          ChannelsCompanion.insert(id: 'c1', guildId: '', name: 'dm-1'),
        ),
      );

      final Completer<void> postReachedB = Completer<void>();
      final Completer<void> postGateB = Completer<void>();
      final _GatedPostHttpAdapter adapterB = _GatedPostHttpAdapter(
        firstPostGate: postGateB,
        firstPostReached: postReachedB,
        failFirstPost: true,
      );
      final Dio dioB = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapterB;
      final FluxerClient clientB = FluxerClient(
        dioB,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final ProviderContainer containerB = ProviderContainer(
        overrides: [
          instanceRuntimeConfigOverride(
            const InstanceRuntimeConfig(
              productName: InstanceConstants.defaultProductName,
              selfHosted: false,
              stripeEnabled: true,
              emailsEnabled: true,
              voiceEnabled: true,
              presignedAttachmentUploads: false,
              gifEnabled: true,
              blueskyEnabled: true,
              gifAttributionRequired: false,
              singleCommunity: false,
              directMessagesDisabled: false,
              registrationClosed: false,
              adminRegistrationUrlsEnabled: false,
              collectDateOfBirth: true,
            ),
          ),
          maxAttachmentFileBytesProvider.overrideWithValue(25 * 1024 * 1024),
          advancedPreferencesProvider.overrideWithValue(
            const AdvancedPreferencesState(preuploadMessageAttachments: false),
          ),
          fluxerDatabaseProvider.overrideWithValue(db),
          appUiForegroundProvider.overrideWithValue(true),
          fluxerDioProvider.overrideWithValue(dioB),
          fluxerClientProvider.overrideWithValue(clientB),
          currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
          fluxerAuthTokenProvider.overrideWith(_MutableAuthToken.new),
          ackBatcherProvider.overrideWith((Ref ref) {
            final AckBatcher batcher = AckBatcher(
              client: clientB,
              batchDelay: Duration.zero,
            );
            ref.onDispose(() {
              unawaited(batcher.dispose());
            });
            return batcher;
          }),
          guildMemberHydrationServiceProvider.overrideWithValue(
            NoopGuildMemberHydrationService(database: db),
          ),
        ],
      );

      containerB.read(currentUserIdProvider.notifier).set('u1');
      final ChatViewModel chatB = containerB.read(
        chatViewModelProvider.notifier,
      );
      await chatB.switchChannel('c1');
      await tester.pump();
      unawaited(
        chatB.sendVoiceMessage(
          filePath: wavTwo.path,
          duration: 1,
          waveform: 'AA==',
        ),
      );
      for (int i = 0; i < 80 && !postReachedB.isCompleted; i++) {
        await tester.pump(const Duration(milliseconds: 10));
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      }
      expect(postReachedB.isCompleted, isTrue);

      containerB.dispose();
      postGateB.complete();
      // Deleting the WAV is the failed send's last step.
      await _pumpUntil(
        tester,
        () => !wavTwo.existsSync(),
        'the failed send to delete its WAV',
        step: const Duration(milliseconds: 10),
      );
      await tester.pump();
      expect(wavTwo.existsSync(), isFalse);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'failed direct-path voice send retains WAV until retry succeeds, then deletes it (F-160)',
    (WidgetTester tester) async {
      final Directory dir = Directory.systemTemp.createTempSync(
        'voice-retry-cleanup-',
      );
      addTearDown(() => dir.deleteSync(recursive: true));
      final File wav = File('${dir.path}/fluxer_voice_retry.wav')
        ..writeAsBytesSync(<int>[1, 2, 3, 4]);

      final FluxerDatabase db = openTestDatabase();
      await tester.runAsync(
        () => db.channelDao.upsertChannel(
          ChannelsCompanion.insert(id: 'c1', guildId: '', name: 'dm-1'),
        ),
      );

      final Completer<void> postReached = Completer<void>();
      final Completer<void> postGate = Completer<void>();
      final _GatedPostHttpAdapter adapter = _GatedPostHttpAdapter(
        firstPostGate: postGate,
        firstPostReached: postReached,
        failFirstPost: true,
      );
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapter;
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final ProviderContainer container = ProviderContainer(
        overrides: [
          instanceRuntimeConfigOverride(
            const InstanceRuntimeConfig(
              productName: InstanceConstants.defaultProductName,
              selfHosted: false,
              stripeEnabled: true,
              emailsEnabled: true,
              voiceEnabled: true,
              presignedAttachmentUploads: false,
              gifEnabled: true,
              blueskyEnabled: true,
              gifAttributionRequired: false,
              singleCommunity: false,
              directMessagesDisabled: false,
              registrationClosed: false,
              adminRegistrationUrlsEnabled: false,
              collectDateOfBirth: true,
            ),
          ),
          maxAttachmentFileBytesProvider.overrideWithValue(25 * 1024 * 1024),
          advancedPreferencesProvider.overrideWithValue(
            const AdvancedPreferencesState(preuploadMessageAttachments: false),
          ),
          isSlowmodeImmuneProvider(
            'c1',
          ).overrideWith((Ref ref) => Future<bool>.value(false)),
          fluxerDatabaseProvider.overrideWithValue(db),
          appUiForegroundProvider.overrideWithValue(true),
          fluxerDioProvider.overrideWithValue(dio),
          fluxerClientProvider.overrideWithValue(client),
          currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
          fluxerAuthTokenProvider.overrideWith(_MutableAuthToken.new),
          ackBatcherProvider.overrideWith((Ref ref) {
            final AckBatcher batcher = AckBatcher(
              client: client,
              batchDelay: Duration.zero,
            );
            ref.onDispose(() {
              unawaited(batcher.dispose());
            });
            return batcher;
          }),
          guildMemberHydrationServiceProvider.overrideWithValue(
            NoopGuildMemberHydrationService(database: db),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      final ChatViewModel chat = container.read(chatViewModelProvider.notifier);
      await chat.switchChannel('c1');
      await tester.pump();

      unawaited(
        chat.sendVoiceMessage(
          filePath: wav.path,
          duration: 1,
          waveform: 'AA==',
        ),
      );
      for (int i = 0; i < 80 && !postReached.isCompleted; i++) {
        await tester.pump(const Duration(milliseconds: 10));
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      }
      expect(postReached.isCompleted, isTrue);

      postGate.complete();
      for (
        int i = 0;
        i < 80 &&
            !container
                .read(chatViewModelProvider)
                .messages
                .any(
                  (Message m) => m.deliveryState == MessageDeliveryState.failed,
                );
        i++
      ) {
        await tester.pump(const Duration(milliseconds: 10));
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      }

      final Message failed = container
          .read(chatViewModelProvider)
          .messages
          .firstWhere(
            (Message m) => m.deliveryState == MessageDeliveryState.failed,
          );
      expect(wav.existsSync(), isTrue);
      expect(container.read(messageUploadSessionsProvider('u1')), isNotEmpty);

      await tester.runAsync(() => chat.retryMessageSend(failed.id));
      for (
        int i = 0;
        i < 80 &&
            (wav.existsSync() ||
                container.read(messageUploadSessionsProvider('u1')).isNotEmpty);
        i++
      ) {
        await tester.pump(const Duration(milliseconds: 10));
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      }

      expect(
        adapter.requests.where(
          ((String, String, String?) r) =>
              r.$1 == 'POST' && r.$2.contains('/messages'),
        ),
        hasLength(2),
      );
      expect(wav.existsSync(), isFalse);
      expect(container.read(messageUploadSessionsProvider('u1')), isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'cancelling in-flight direct-path voice send deletes original WAV on abandoned catch path (F-187)',
    (WidgetTester tester) async {
      final Directory dir = Directory.systemTemp.createTempSync(
        'voice-cancel-catch-',
      );
      addTearDown(() => dir.deleteSync(recursive: true));
      final File wav = File('${dir.path}/fluxer_voice_abandoned.wav')
        ..writeAsBytesSync(<int>[1, 2, 3, 4]);

      final FluxerDatabase db = openTestDatabase();
      await tester.runAsync(
        () => db.channelDao.upsertChannel(
          ChannelsCompanion.insert(id: 'c1', guildId: '', name: 'dm-1'),
        ),
      );

      final Completer<void> postReached = Completer<void>();
      final Completer<void> postGate = Completer<void>();
      final _GatedPostHttpAdapter adapter = _GatedPostHttpAdapter(
        firstPostGate: postGate,
        firstPostReached: postReached,
        failFirstPost: true,
      );
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapter;
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final ProviderContainer container = ProviderContainer(
        overrides: [
          instanceRuntimeConfigOverride(
            const InstanceRuntimeConfig(
              productName: InstanceConstants.defaultProductName,
              selfHosted: false,
              stripeEnabled: true,
              emailsEnabled: true,
              voiceEnabled: true,
              presignedAttachmentUploads: false,
              gifEnabled: true,
              blueskyEnabled: true,
              gifAttributionRequired: false,
              singleCommunity: false,
              directMessagesDisabled: false,
              registrationClosed: false,
              adminRegistrationUrlsEnabled: false,
              collectDateOfBirth: true,
            ),
          ),
          maxAttachmentFileBytesProvider.overrideWithValue(25 * 1024 * 1024),
          advancedPreferencesProvider.overrideWithValue(
            const AdvancedPreferencesState(preuploadMessageAttachments: false),
          ),
          isSlowmodeImmuneProvider(
            'c1',
          ).overrideWith((Ref ref) => Future<bool>.value(false)),
          fluxerDatabaseProvider.overrideWithValue(db),
          appUiForegroundProvider.overrideWithValue(true),
          fluxerDioProvider.overrideWithValue(dio),
          fluxerClientProvider.overrideWithValue(client),
          currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
          fluxerAuthTokenProvider.overrideWith(_MutableAuthToken.new),
          ackBatcherProvider.overrideWith((Ref ref) {
            final AckBatcher batcher = AckBatcher(
              client: client,
              batchDelay: Duration.zero,
            );
            ref.onDispose(() {
              unawaited(batcher.dispose());
            });
            return batcher;
          }),
          guildMemberHydrationServiceProvider.overrideWithValue(
            NoopGuildMemberHydrationService(database: db),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      final ChatViewModel chat = container.read(chatViewModelProvider.notifier);
      await chat.switchChannel('c1');
      await tester.pump();

      unawaited(
        chat.sendVoiceMessage(
          filePath: wav.path,
          duration: 1,
          waveform: 'AA==',
        ),
      );
      for (int i = 0; i < 80 && !postReached.isCompleted; i++) {
        await tester.pump(const Duration(milliseconds: 10));
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      }
      expect(postReached.isCompleted, isTrue);

      final Message optimistic = container
          .read(chatViewModelProvider)
          .messages
          .single;
      chat.cancelSendingMessage(optimistic.id);
      await tester.pump();

      postGate.complete();
      for (
        int i = 0;
        i < 80 &&
            (wav.existsSync() ||
                container.read(messageUploadSessionsProvider('u1')).isNotEmpty);
        i++
      ) {
        await tester.pump(const Duration(milliseconds: 10));
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      }

      expect(wav.existsSync(), isFalse);
      expect(container.read(messageUploadSessionsProvider('u1')), isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'post-200 account switch cleans upload without marking delivered nonce abandoned (F-190)',
    (WidgetTester tester) async {
      final Directory dir = Directory.systemTemp.createTempSync(
        'voice-post200-no-abandon-',
      );
      addTearDown(() => dir.deleteSync(recursive: true));
      final File wav = File('${dir.path}/fluxer_voice_delivered.wav')
        ..writeAsBytesSync(<int>[1, 2, 3, 4]);

      final FluxerDatabase db = openTestDatabase();
      await tester.runAsync(
        () => db.channelDao.upsertChannel(
          ChannelsCompanion.insert(id: 'c1', guildId: '', name: 'dm-1'),
        ),
      );

      final Completer<void> postReached = Completer<void>();
      final Completer<void> postGate = Completer<void>();
      final _GatedPostHttpAdapter adapter = _GatedPostHttpAdapter(
        firstPostGate: postGate,
        firstPostReached: postReached,
      );
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapter;
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final ProviderContainer container = ProviderContainer(
        overrides: [
          instanceRuntimeConfigOverride(
            const InstanceRuntimeConfig(
              productName: InstanceConstants.defaultProductName,
              selfHosted: false,
              stripeEnabled: true,
              emailsEnabled: true,
              voiceEnabled: true,
              presignedAttachmentUploads: false,
              gifEnabled: true,
              blueskyEnabled: true,
              gifAttributionRequired: false,
              singleCommunity: false,
              directMessagesDisabled: false,
              registrationClosed: false,
              adminRegistrationUrlsEnabled: false,
              collectDateOfBirth: true,
            ),
          ),
          maxAttachmentFileBytesProvider.overrideWithValue(25 * 1024 * 1024),
          advancedPreferencesProvider.overrideWithValue(
            const AdvancedPreferencesState(preuploadMessageAttachments: false),
          ),
          isSlowmodeImmuneProvider(
            'c1',
          ).overrideWith((Ref ref) => Future<bool>.value(false)),
          fluxerDatabaseProvider.overrideWithValue(db),
          appUiForegroundProvider.overrideWithValue(true),
          fluxerDioProvider.overrideWithValue(dio),
          fluxerClientProvider.overrideWithValue(client),
          currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
          fluxerAuthTokenProvider.overrideWith(_MutableAuthToken.new),
          ackBatcherProvider.overrideWith((Ref ref) {
            final AckBatcher batcher = AckBatcher(
              client: client,
              batchDelay: Duration.zero,
            );
            ref.onDispose(() {
              unawaited(batcher.dispose());
            });
            return batcher;
          }),
          guildMemberHydrationServiceProvider.overrideWithValue(
            NoopGuildMemberHydrationService(database: db),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      final ChatViewModel chat = container.read(chatViewModelProvider.notifier);
      await chat.switchChannel('c1');
      await tester.pump();

      unawaited(
        chat.sendVoiceMessage(
          filePath: wav.path,
          duration: 1,
          waveform: 'AA==',
        ),
      );
      for (int i = 0; i < 80 && !postReached.isCompleted; i++) {
        await tester.pump(const Duration(milliseconds: 10));
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      }
      expect(postReached.isCompleted, isTrue);

      final String deliveredNonce = container
          .read(chatViewModelProvider)
          .messages
          .single
          .clientNonce!;

      container.read(currentUserIdProvider.notifier).set('u2');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u2', issuerBaseUrl: 'https://api.fluxer.test/v1');

      postGate.complete();
      for (
        int i = 0;
        i < 80 &&
            (wav.existsSync() ||
                container.read(messageUploadSessionsProvider('u1')).isNotEmpty);
        i++
      ) {
        await tester.pump(const Duration(milliseconds: 10));
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      }

      expect(wav.existsSync(), isFalse);
      expect(container.read(messageUploadSessionsProvider('u1')), isEmpty);
      expect(container.read(abandonedMessageSendsProvider), isEmpty);
      expect(
        container
            .read(abandonedMessageSendsProvider.notifier)
            .isAbandoned(deliveredNonce),
        isFalse,
      );
      container.read(currentUserIdProvider.notifier).set('u1');
      expect(
        container
            .read(abandonedMessageSendsProvider.notifier)
            .isAbandoned(deliveredNonce),
        isFalse,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'stop(send: true) arriving during pending cancel() serializes after discard and defers service dispose until tail settles (F-161, F-182)',
    (WidgetTester tester) async {
      final _CountedStopRecordingService service =
          _CountedStopRecordingService();
      final Completer<void> discardGate = Completer<void>();
      service.discardCompleter = discardGate;
      final _CountingChat chat = _CountingChat();
      final ProviderContainer container = ProviderContainer(
        overrides: [
          currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
          fluxerAuthTokenProvider.overrideWith(_MutableAuthToken.new),
          chatViewModelProvider.overrideWith(() => chat),
          maxVoiceMessageDurationSecondsProvider.overrideWith((Ref ref) => 60),
          voiceSessionProvider.overrideWith(_IdleVoiceSession.new),
        ],
      );
      addTearDown(container.dispose);
      container.read(currentUserIdProvider.notifier).set('u1');

      final ValueNotifier<bool> mountHost = ValueNotifier<bool>(true);
      addTearDown(mountHost.dispose);
      late VoiceMessageRecordingController controller;
      late BuildContext hostContext;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: fluxerLocalizationsDelegates,
            supportedLocales: FluxerLocalizations.supportedLocales,
            home: ValueListenableBuilder<bool>(
              valueListenable: mountHost,
              builder: (_, bool mounted, _) => mounted
                  ? _ControllerHost(
                      recordingService: service,
                      onReady:
                          (
                            BuildContext ctx,
                            VoiceMessageRecordingController readyController,
                          ) {
                            hostContext = ctx;
                            controller = readyController;
                          },
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ),
      );

      await controller.startLocked(context: hostContext, channelId: 'c1');
      controller.durationMs.value = kVoiceMessageMinSendDurationMs + 500;

      bool cancelDone = false;
      bool stopDone = false;
      final Future<void> cancelFuture = controller.cancel().whenComplete(
        () => cancelDone = true,
      );
      final Future<void> stopFuture = controller
          .stop(send: true)
          .whenComplete(() => stopDone = true);
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));

      expect(service.discardCalls, 1);
      expect(service.stopCalls, 0);
      expect(cancelDone, isFalse);
      expect(stopDone, isFalse);

      // Dispose controller while early/cancel tail is still awaiting discard.
      mountHost.value = false;
      await tester.pump();
      expect(service.disposed, isFalse);

      discardGate.complete();
      for (int i = 0; i < 60 && !(cancelDone && stopDone); i++) {
        await tester.pump(const Duration(milliseconds: 10));
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      }
      await Future.wait<void>(<Future<void>>[cancelFuture, stopFuture]);
      await tester.pump();

      expect(cancelDone, isTrue);
      expect(stopDone, isTrue);
      expect(service.stopCalls, 0);
      expect(chat.sendCount, 0);
      expect(service.disposed, isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'throwing discard() during cancel() resets active and recording state so subsequent recordings can start (F-196)',
    (WidgetTester tester) async {
      final _FakeRecordingService service = _FakeRecordingService()
        ..throwOnDiscard = true;
      final _CountingChat chat = _CountingChat();
      final ProviderContainer container = ProviderContainer(
        overrides: [
          currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
          fluxerAuthTokenProvider.overrideWith(_MutableAuthToken.new),
          chatViewModelProvider.overrideWith(() => chat),
          maxVoiceMessageDurationSecondsProvider.overrideWith((Ref ref) => 60),
          voiceSessionProvider.overrideWith(_IdleVoiceSession.new),
        ],
      );
      addTearDown(container.dispose);
      container.read(currentUserIdProvider.notifier).set('u1');

      late VoiceMessageRecordingController controller;
      late BuildContext hostContext;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: fluxerLocalizationsDelegates,
            supportedLocales: FluxerLocalizations.supportedLocales,
            home: _ControllerHost(
              recordingService: service,
              onReady:
                  (BuildContext ctx, VoiceMessageRecordingController created) {
                    hostContext = ctx;
                    controller = created;
                  },
            ),
          ),
        ),
      );

      Future<void> pumpCancel() async {
        bool done = false;
        final Future<void> future = controller.cancel().whenComplete(
          () => done = true,
        );
        for (int i = 0; i < 60 && !done; i++) {
          await tester.pump(const Duration(milliseconds: 10));
          await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        }
        expect(done, isTrue);
        await future;
      }

      await controller.startLocked(context: hostContext, channelId: 'c1');
      expect(controller.isActive, isTrue);
      expect(controller.isRecording, isTrue);

      await pumpCancel();
      await tester.pump();
      expect(service.discardCalls, 1);
      expect(controller.isActive, isFalse);
      expect(controller.isRecording, isFalse);
      expect(container.read(shellManualGestureBlockProvider), isFalse);

      service.throwOnDiscard = false;
      await controller.startLocked(context: hostContext, channelId: 'c1');
      expect(controller.isActive, isTrue);
      expect(controller.isRecording, isTrue);

      await pumpCancel();
      expect(controller.isActive, isFalse);
      expect(controller.isRecording, isFalse);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'in-flight _adoptMaybeCreatedSend lookup aborts adoption when same-user session epoch bumps (F-159)',
    (WidgetTester tester) async {
      final Directory dir = Directory.systemTemp.createTempSync(
        'voice-unseen-epoch-',
      );
      addTearDown(() => dir.deleteSync(recursive: true));
      final File firstWav = File('${dir.path}/first.ogg')
        ..writeAsBytesSync(<int>[1, 2, 3, 4]);

      final FluxerDatabase db = openTestDatabase();
      await tester.runAsync(
        () => db.channelDao.upsertChannel(
          ChannelsCompanion.insert(id: 'c1', guildId: '', name: 'dm-1'),
        ),
      );
      final Completer<void> firstPostReached = Completer<void>();
      final Completer<void> firstPostGate = Completer<void>();
      final Completer<void> unseenGetReached = Completer<void>();
      final Completer<void> unseenGetGate = Completer<void>();
      final _GatedPostHttpAdapter adapter = _GatedPostHttpAdapter(
        firstPostGate: firstPostGate,
        firstPostReached: firstPostReached,
        failFirstPost: true,
        unseenGetReached: unseenGetReached,
        unseenGetGate: unseenGetGate,
        unseenMessagesBuilder: (String? lastPostNonce) =>
            <Map<String, Object?>>[
              <String, Object?>{
                'id': '9001',
                'channel_id': 'c1',
                'author': <String, Object?>{
                  'id': 'u1',
                  'username': 'u1',
                  'discriminator': '0001',
                  'global_name': null,
                  'avatar': null,
                  'avatar_color': null,
                  'flags': 0,
                },
                'type': 0,
                'flags': 0,
                'tts': false,
                'content': '',
                'nonce': lastPostNonce,
                'timestamp': DateTime.utc(2026, 11, 27, 12).toIso8601String(),
                'pinned': false,
                'mention_everyone': false,
                'mentions': <Object?>[],
                'mention_roles': <Object?>[],
              },
            ],
      );
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapter;
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );

      final ProviderContainer container = ProviderContainer(
        overrides: [
          instanceRuntimeConfigOverride(
            const InstanceRuntimeConfig(
              productName: InstanceConstants.defaultProductName,
              selfHosted: false,
              stripeEnabled: true,
              emailsEnabled: true,
              voiceEnabled: true,
              presignedAttachmentUploads: false,
              gifEnabled: true,
              blueskyEnabled: true,
              gifAttributionRequired: false,
              singleCommunity: false,
              directMessagesDisabled: false,
              registrationClosed: false,
              adminRegistrationUrlsEnabled: false,
              collectDateOfBirth: true,
            ),
          ),
          maxAttachmentFileBytesProvider.overrideWithValue(25 * 1024 * 1024),
          advancedPreferencesProvider.overrideWithValue(
            const AdvancedPreferencesState(preuploadMessageAttachments: false),
          ),
          fluxerDatabaseProvider.overrideWithValue(db),
          appUiForegroundProvider.overrideWithValue(true),
          fluxerDioProvider.overrideWithValue(dio),
          fluxerClientProvider.overrideWithValue(client),
          currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
          fluxerAuthTokenProvider.overrideWith(_MutableAuthToken.new),
          ackBatcherProvider.overrideWith((Ref ref) {
            final AckBatcher batcher = AckBatcher(
              client: client,
              batchDelay: Duration.zero,
            );
            ref.onDispose(() {
              unawaited(batcher.dispose());
            });
            return batcher;
          }),
          guildMemberHydrationServiceProvider.overrideWithValue(
            NoopGuildMemberHydrationService(database: db),
          ),
        ],
      );
      addTearDown(container.dispose);

      dio.interceptors.add(
        SessionAuthInterceptor(
          readToken: () => container.read(fluxerAuthTokenProvider),
          readCurrentUserId: () => container.read(currentUserIdProvider),
          readSessionEpoch: () => container.read(forkAuthSessionEpochProvider),
        ),
      );

      container.read(currentUserIdProvider.notifier).set('u1');
      final ChatViewModel chat = container.read(chatViewModelProvider.notifier);
      await chat.switchChannel('c1');
      await tester.pump();

      final Future<void> sendFuture = chat.sendVoiceMessage(
        filePath: firstWav.path,
        duration: 1,
        waveform: 'AA==',
      );
      for (int i = 0; i < 80 && !firstPostReached.isCompleted; i++) {
        await tester.pump(const Duration(milliseconds: 10));
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      }
      expect(firstPostReached.isCompleted, isTrue);

      firstPostGate.complete();
      for (int i = 0; i < 80 && !unseenGetReached.isCompleted; i++) {
        await tester.pump(const Duration(milliseconds: 10));
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      }
      expect(unseenGetReached.isCompleted, isTrue);

      final int epochBefore = container.read(forkAuthSessionEpochProvider);
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken(
            'relogin-tok-u1',
            issuerBaseUrl: 'https://api.fluxer.test/v1',
          );
      expect(
        container.read(forkAuthSessionEpochProvider),
        greaterThan(epochBefore),
      );

      await sendFuture;
      unseenGetGate.complete();
      // Deleting the WAV is the aborted adoption's last step.
      await _pumpUntil(
        tester,
        () =>
            container.read(messageUploadSessionsProvider('u1')).isEmpty &&
            !firstWav.existsSync(),
        'the aborted adoption to clean up',
        step: const Duration(milliseconds: 10),
      );
      await tester.pump();

      expect(
        container
            .read(chatViewModelProvider)
            .messages
            .where((Message m) => m.id == '9001'),
        isEmpty,
      );
      expect(
        adapter.requests.where((r) => r.$1 == 'GET' && r.$2.endsWith('/9001')),
        isEmpty,
      );
      expect(container.read(messageUploadSessionsProvider('u1')), isEmpty);
      expect(firstWav.existsSync(), isFalse);
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'VoiceMessageRecordingService discard failure resets recording state, recovers recorder, and gives next start a fresh path (F-212)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final Directory tempDir = Directory.systemTemp.createTempSync(
        'voice-svc-discard-',
      );
      addTearDown(() => tempDir.deleteSync(recursive: true));

      const MethodChannel permChannel = MethodChannel(
        'flutter.baseflow.com/permissions/methods',
      );
      const MethodChannel pathChannel = MethodChannel(
        'plugins.flutter.io/path_provider',
      );
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        ..setMockMethodCallHandler(permChannel, (MethodCall call) async => 1)
        ..setMockMethodCallHandler(pathChannel, (MethodCall call) async {
          if (call.method == 'getTemporaryDirectory') {
            return tempDir.path;
          }
          return null;
        });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          ..setMockMethodCallHandler(permChannel, null)
          ..setMockMethodCallHandler(pathChannel, null);
      });

      final _ScriptedAudioRecorder firstRecorder = _ScriptedAudioRecorder(
        throwOnStop: true,
        pcmByteFill: 11,
      );
      final _ScriptedAudioRecorder secondRecorder = _ScriptedAudioRecorder(
        throwOnStop: false,
        pcmByteFill: 29,
      );
      int created = 0;
      final VoiceMessageRecordingService service = VoiceMessageRecordingService(
        forkRecorderFactory: () {
          created++;
          return created == 1 ? firstRecorder : secondRecorder;
        },
      );
      addTearDown(service.dispose);

      await service.start(maxDurationSeconds: 60);
      expect(service.isRecording, isTrue);
      final List<String> initialPaths = tempDir
          .listSync()
          .map((FileSystemEntity e) => e.path)
          .toList();
      expect(initialPaths, isNotEmpty);

      await expectLater(service.discard(), throwsA(isA<StateError>()));
      expect(service.isRecording, isFalse);
      expect(firstRecorder.cancelCalls, 1);
      expect(firstRecorder.disposeCalls, 1);
      for (final String p in initialPaths) {
        expect(File(p).existsSync(), isFalse);
      }

      await service.start(maxDurationSeconds: 60);
      expect(service.isRecording, isTrue);
      // stop() returns no recording without PCM data.
      await waitUntil(
        () => service.capturedDurationMs > 0,
        'the scripted recorder to deliver its PCM chunk',
      );
      final VoiceMessagePreparedRecording? prepared = await service.stop();
      expect(prepared, isNotNull);
      expect(initialPaths.contains(prepared!.filePath), isFalse);
      expect(File(prepared.filePath).existsSync(), isTrue);
      expect(secondRecorder.startStreamCalls, 1);
      expect(service.isRecording, isFalse);
    },
  );

  test(
    'text send receiving HTTP 429 aborts before retrying once user switches account during retry delay (F-208)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final FluxerDatabase db = openTestDatabase();
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(id: 'c1', guildId: '', name: 'dm-1'),
      );
      final Completer<void> first429Reached = Completer<void>();
      final _ScriptedSendHttpAdapter adapter = _ScriptedSendHttpAdapter(
        onPost: (int count, RequestOptions options) async {
          if (count == 1) {
            if (!first429Reached.isCompleted) {
              first429Reached.complete();
            }
            return ResponseBody.fromString(
              jsonEncode(<String, Object?>{'retry_after': 0.08}),
              429,
              headers: <String, List<String>>{
                Headers.contentTypeHeader: <String>[Headers.jsonContentType],
                'x-ratelimit-reset-after': <String>['0.08'],
              },
            );
          }
          return ResponseBody.fromString(
            jsonEncode(_serverMessageJson(id: 'm-dup', authorId: 'u2')),
            200,
            headers: <String, List<String>>{
              Headers.contentTypeHeader: <String>[Headers.jsonContentType],
            },
          );
        },
      );
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapter;
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final ProviderContainer container = _createChatTestContainer(
        db: db,
        dio: dio,
        client: client,
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      container.read(currentUserIdProvider.notifier).set('u1');
      final ChatViewModel chat = container.read(chatViewModelProvider.notifier);
      await chat.switchChannel('c1');

      final List<Duration> firedTimers = <Duration>[];
      final Future<void> sendFuture = _runRecordingFiredTimers(
        firedTimers,
        () => chat.sendMessage(text: 'secret-u1'),
      );
      await first429Reached.future;

      container.read(currentUserIdProvider.notifier).set('u2');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u2', issuerBaseUrl: 'https://api.fluxer.test/v1');

      await sendFuture;
      // The 429 asks for 0.08 s before the retry. Once that timer has run, the
      // send has either retried or given up; any retry POST then reaches the
      // adapter within the event queue.
      await waitUntil(
        () => firedTimers.contains(const Duration(milliseconds: 80)),
        'the 429 retry delay to pass',
      );
      await pumpEventQueue();

      final List<(String, String, String?)> posts = adapter.requests
          .where((r) => r.$1 == 'POST' && r.$2.endsWith('/messages'))
          .toList();
      expect(posts, hasLength(1));
      expect(posts.single.$3, 'tok-u1');
    },
  );

  test(
    'restored maybeCreated send outside nonce dedupe window reconciles and adopts without duplicate POST (F-209, F-218)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final FluxerDatabase db = openTestDatabase();
      final String expiredNonce = snowflakeFromDateTime(
        DateTime.now().subtract(const Duration(minutes: 10)),
      );
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(id: 'c1', guildId: '', name: 'dm-1'),
      );
      await db.localMessageSendsDao.upsert(
        clientNonce: expiredNonce,
        channelId: 'c1',
        authorId: 'u1',
        payloadJson: jsonEncode(<String, Object?>{
          'author_name': 'u1',
          'content': 'restored hello',
          'timestamp': DateTime.now()
              .subtract(const Duration(minutes: 10))
              .millisecondsSinceEpoch,
          'maybe_created': true,
        }),
      );

      final Completer<void> firstLookupReached = Completer<void>();
      int listAttempts = 0;
      final _ScriptedSendHttpAdapter adapter = _ScriptedSendHttpAdapter(
        onListMessages: () async {
          listAttempts++;
          if (listAttempts == 1) {
            if (!firstLookupReached.isCompleted) {
              firstLookupReached.complete();
            }
            return ResponseBody.fromString('{"message": "temp"}', 500);
          }
          return ResponseBody.fromString(
            jsonEncode(<Map<String, Object?>>[
              _serverMessageJson(
                id: '9002',
                authorId: 'u1',
                nonce: expiredNonce,
                content: 'restored hello',
              ),
            ]),
            200,
            headers: <String, List<String>>{
              Headers.contentTypeHeader: <String>[Headers.jsonContentType],
            },
          );
        },
        onFetchMessage: (String messageId) async => ResponseBody.fromString(
          jsonEncode(
            _serverMessageJson(
              id: messageId,
              authorId: 'u1',
              nonce: expiredNonce,
              content: 'restored hello',
            ),
          ),
          200,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        ),
      );
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapter;
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final ProviderContainer container = _createChatTestContainer(
        db: db,
        dio: dio,
        client: client,
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      container.read(currentUserIdProvider.notifier).set('u1');
      final ChatViewModel chat = container.read(chatViewModelProvider.notifier);
      await chat.switchChannel('c1');
      await firstLookupReached.future;
      // Let the failed lookup's 500 settle; its own retry backs off for 2 s.
      await pumpEventQueue();
      expect(listAttempts, 1);

      await chat.retryMessageSend(expiredNonce);

      expect(
        container
            .read(chatViewModelProvider)
            .messages
            .where((Message m) => m.id == '9002'),
        hasLength(1),
      );
      expect(
        adapter.requests.where(
          (r) => r.$1 == 'POST' && r.$2.endsWith('/messages'),
        ),
        isEmpty,
      );
    },
  );

  test(
    'stale in-flight maybeCreated lookup after epoch bump cannot adopt or delete newer retry attempt tracking/upload (F-224)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final FluxerDatabase db = openTestDatabase();
      final String retryNonce = snowflakeFromDateTime(DateTime.now());
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(id: 'c1', guildId: '', name: 'dm-1'),
      );
      await db.localMessageSendsDao.upsert(
        clientNonce: retryNonce,
        channelId: 'c1',
        authorId: 'u1',
        payloadJson: jsonEncode(<String, Object?>{
          'author_name': 'u1',
          'content': 'retry content',
          'timestamp': DateTime.now().millisecondsSinceEpoch,
          'maybe_created': true,
        }),
      );

      final Completer<void> unseen1Reached = Completer<void>();
      final Completer<void> unseen1Gate = Completer<void>();
      final Completer<void> unseen2Reached = Completer<void>();
      final Completer<void> unseen2Gate = Completer<void>();
      int listCall = 0;

      final _ScriptedSendHttpAdapter adapter = _ScriptedSendHttpAdapter(
        onPost: (int count, RequestOptions options) async =>
            ResponseBody.fromString('{"message": "boom"}', 500),
        onListMessages: () async {
          listCall++;
          if (listCall == 1) {
            if (!unseen1Reached.isCompleted) {
              unseen1Reached.complete();
            }
            await unseen1Gate.future;
            return ResponseBody.fromString(
              jsonEncode(<Map<String, Object?>>[
                _serverMessageJson(
                  id: '9101',
                  authorId: 'u1',
                  nonce: retryNonce,
                  content: 'retry content',
                ),
              ]),
              200,
              headers: <String, List<String>>{
                Headers.contentTypeHeader: <String>[Headers.jsonContentType],
              },
            );
          }
          if (!unseen2Reached.isCompleted) {
            unseen2Reached.complete();
          }
          await unseen2Gate.future;
          return ResponseBody.fromString(
            jsonEncode(<Map<String, Object?>>[
              _serverMessageJson(
                id: '9102',
                authorId: 'u1',
                nonce: retryNonce,
                content: 'retry content',
              ),
            ]),
            200,
            headers: <String, List<String>>{
              Headers.contentTypeHeader: <String>[Headers.jsonContentType],
            },
          );
        },
        onFetchMessage: (String messageId) async => ResponseBody.fromString(
          jsonEncode(
            _serverMessageJson(
              id: messageId,
              authorId: 'u1',
              nonce: retryNonce,
              content: 'retry content',
            ),
          ),
          200,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        ),
      );
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapter;
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final ProviderContainer container = _createChatTestContainer(
        db: db,
        dio: dio,
        client: client,
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      container.read(currentUserIdProvider.notifier).set('u1');
      final ChatViewModel chat = container.read(chatViewModelProvider.notifier);
      await chat.switchChannel('c1');
      await unseen1Reached.future;

      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('relogin-u1', issuerBaseUrl: 'https://api.fluxer.test/v1');
      container
          .read(messageUploadSessionsProvider('u1').notifier)
          .createSession(
            nonce: retryNonce,
            channelId: 'c1',
            attachments: const [],
          );
      final Future<void> retryFuture = chat.retryMessageSend(retryNonce);
      await unseen2Reached.future;

      unseen1Gate.complete();
      // The stale lookup's response goes through fakes only: let it settle.
      await pumpEventQueue();

      expect(
        adapter.requests.where((r) => r.$1 == 'GET' && r.$2.endsWith('/9101')),
        isEmpty,
      );
      expect(
        container.read(messageUploadSessionsProvider('u1')),
        contains(retryNonce),
      );
      expect(
        container
            .read(chatViewModelProvider)
            .messages
            .where((Message m) => m.id == '9101'),
        isEmpty,
      );

      unseen2Gate.complete();
      await retryFuture;

      expect(
        container
            .read(chatViewModelProvider)
            .messages
            .where((Message m) => m.id == '9102'),
        hasLength(1),
      );
      expect(container.read(messageUploadSessionsProvider('u1')), isEmpty);
    },
  );

  test(
    'VoiceMessageRecordingService.stop() failure resets recording state, deletes temp files, recovers recorder, and unblocks subsequent recording (F-229, F-237)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final Directory tempDir = Directory.systemTemp.createTempSync(
        'voice-svc-stop-fail-',
      );
      addTearDown(() => tempDir.deleteSync(recursive: true));

      const MethodChannel permChannel = MethodChannel(
        'flutter.baseflow.com/permissions/methods',
      );
      const MethodChannel pathChannel = MethodChannel(
        'plugins.flutter.io/path_provider',
      );
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        ..setMockMethodCallHandler(permChannel, (MethodCall call) async => 1)
        ..setMockMethodCallHandler(pathChannel, (MethodCall call) async {
          if (call.method == 'getTemporaryDirectory') {
            return tempDir.path;
          }
          return null;
        });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          ..setMockMethodCallHandler(permChannel, null)
          ..setMockMethodCallHandler(pathChannel, null);
      });

      final _ScriptedAudioRecorder firstRecorder = _ScriptedAudioRecorder(
        throwOnStop: true,
        pcmByteFill: 11,
      );
      final _ScriptedAudioRecorder secondRecorder = _ScriptedAudioRecorder(
        throwOnStop: false,
        pcmByteFill: 29,
      );
      int created = 0;
      final VoiceMessageRecordingService service = VoiceMessageRecordingService(
        forkRecorderFactory: () {
          created++;
          return created == 1 ? firstRecorder : secondRecorder;
        },
      );
      addTearDown(service.dispose);

      await service.start(maxDurationSeconds: 60);
      expect(service.isRecording, isTrue);
      await waitUntil(
        () => service.capturedDurationMs > 0 && tempDir.listSync().isNotEmpty,
        'the scripted PCM chunk and its temp file',
      );
      final List<String> initialPaths = tempDir
          .listSync()
          .map((FileSystemEntity e) => e.path)
          .toList();
      expect(initialPaths, isNotEmpty);

      await expectLater(service.stop(), throwsA(isA<StateError>()));
      expect(service.isRecording, isFalse);
      expect(firstRecorder.cancelCalls, 1);
      expect(firstRecorder.disposeCalls, 1);
      expect(created, 2);
      for (final String p in initialPaths) {
        expect(File(p).existsSync(), isFalse);
      }

      await service.start(maxDurationSeconds: 60);
      expect(service.isRecording, isTrue);
      // stop() returns no recording without PCM data.
      await waitUntil(
        () => service.capturedDurationMs > 0,
        'the scripted recorder to deliver its PCM chunk',
      );
      final VoiceMessagePreparedRecording? prepared = await service.stop();
      expect(prepared, isNotNull);
      expect(initialPaths.contains(prepared!.filePath), isFalse);
      expect(File(prepared.filePath).existsSync(), isTrue);
      expect(secondRecorder.startStreamCalls, 1);
      expect(service.isRecording, isFalse);
    },
  );

  testWidgets(
    'VoiceMessageRecordingController.stop(send: true) recovers from throwing service stop so next recording succeeds (F-237)',
    (WidgetTester tester) async {
      final Directory tempDir = Directory.systemTemp.createTempSync(
        'voice-ctrl-stop-fail-',
      );
      addTearDown(() => tempDir.deleteSync(recursive: true));

      const MethodChannel permChannel = MethodChannel(
        'flutter.baseflow.com/permissions/methods',
      );
      const MethodChannel pathChannel = MethodChannel(
        'plugins.flutter.io/path_provider',
      );
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        ..setMockMethodCallHandler(permChannel, (MethodCall call) async => 1)
        ..setMockMethodCallHandler(pathChannel, (MethodCall call) async {
          if (call.method == 'getTemporaryDirectory') {
            return tempDir.path;
          }
          return null;
        });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          ..setMockMethodCallHandler(permChannel, null)
          ..setMockMethodCallHandler(pathChannel, null);
      });

      final _ScriptedAudioRecorder firstRecorder = _ScriptedAudioRecorder(
        throwOnStop: true,
        pcmByteFill: 17,
      );
      final _ScriptedAudioRecorder secondRecorder = _ScriptedAudioRecorder(
        throwOnStop: false,
        pcmByteFill: 33,
      );
      int created = 0;
      final VoiceMessageRecordingService service = VoiceMessageRecordingService(
        forkRecorderFactory: () {
          created++;
          return created == 1 ? firstRecorder : secondRecorder;
        },
      );
      final _CountingChat chat = _CountingChat();
      final ProviderContainer container = ProviderContainer(
        overrides: [
          chatViewModelProvider.overrideWith(() => chat),
          maxVoiceMessageDurationSecondsProvider.overrideWith((Ref ref) => 60),
          voiceSessionProvider.overrideWith(_IdleVoiceSession.new),
        ],
      );
      addTearDown(container.dispose);

      late BuildContext hostContext;
      late VoiceMessageRecordingController controller;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: fluxerLocalizationsDelegates,
            supportedLocales: FluxerLocalizations.supportedLocales,
            home: _ControllerHost(
              recordingService: service,
              onReady: (BuildContext ctx, VoiceMessageRecordingController c) {
                hostContext = ctx;
                controller = c;
              },
            ),
          ),
        ),
      );
      container.read(currentUserIdProvider.notifier).set('u1');
      container.read(chatViewModelProvider);
      await tester.pump();

      await tester.runAsync(
        () => controller.startLocked(context: hostContext, channelId: 'c1'),
      );
      await tester.runAsync(
        () => waitUntil(
          () => service.capturedDurationMs > 0,
          'the first scripted recorder to deliver its PCM chunk',
        ),
      );
      controller.durationMs.value = kVoiceMessageMinSendDurationMs + 200;
      await tester.runAsync(() => controller.stop(send: true));

      expect(controller.isRecording, isFalse);
      expect(service.isRecording, isFalse);
      expect(chat.sendCount, 0);
      expect(firstRecorder.cancelCalls, 1);
      expect(firstRecorder.disposeCalls, 1);
      expect(created, 2);

      await tester.runAsync(
        () => controller.startLocked(context: hostContext, channelId: 'c1'),
      );
      // The service's stop() returns no recording without PCM data.
      await tester.runAsync(
        () => waitUntil(
          () => service.capturedDurationMs > 0,
          'the second scripted recorder to deliver its PCM chunk',
        ),
      );
      controller.durationMs.value = kVoiceMessageMinSendDurationMs + 200;
      await tester.runAsync(() => controller.stop(send: true));

      expect(chat.sendCount, 1);
      expect(controller.isRecording, isFalse);
      expect(service.isRecording, isFalse);
      expect(secondRecorder.startStreamCalls, 1);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  test(
    'VoiceMessageRecordingService.dispose() skips replacement allocation and closes stream and recorder even when discard throws (F-230, F-233, F-239)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final Directory tempDir = Directory.systemTemp.createTempSync(
        'voice-svc-dispose-fail-',
      );
      addTearDown(() => tempDir.deleteSync(recursive: true));

      const MethodChannel permChannel = MethodChannel(
        'flutter.baseflow.com/permissions/methods',
      );
      const MethodChannel pathChannel = MethodChannel(
        'plugins.flutter.io/path_provider',
      );
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        ..setMockMethodCallHandler(permChannel, (MethodCall call) async => 1)
        ..setMockMethodCallHandler(pathChannel, (MethodCall call) async {
          if (call.method == 'getTemporaryDirectory') {
            return tempDir.path;
          }
          return null;
        });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          ..setMockMethodCallHandler(permChannel, null)
          ..setMockMethodCallHandler(pathChannel, null);
      });

      final _ScriptedAudioRecorder firstRecorder = _ScriptedAudioRecorder(
        throwOnStop: true,
        pcmByteFill: 15,
      );
      int created = 0;
      final VoiceMessageRecordingService service = VoiceMessageRecordingService(
        forkRecorderFactory: () {
          created++;
          return firstRecorder;
        },
      );

      final Completer<void> streamDone = Completer<void>();
      final StreamSubscription<void> sub = service.onMaxDurationReached.listen(
        (_) {},
        onDone: () {
          if (!streamDone.isCompleted) {
            streamDone.complete();
          }
        },
      );
      addTearDown(sub.cancel);

      await service.start(maxDurationSeconds: 60);
      await waitUntil(
        () => service.capturedDurationMs > 0 && tempDir.listSync().isNotEmpty,
        'the scripted PCM chunk and its temp file',
      );
      expect(tempDir.listSync(), isNotEmpty);

      await service.dispose();

      expect(created, 1);
      expect(firstRecorder.stopCalls, 1);
      expect(firstRecorder.cancelCalls, 1);
      expect(firstRecorder.disposeCalls, 1);
      expect(streamDone.isCompleted, isTrue);
      expect(service.isRecording, isFalse);
      expect(tempDir.listSync(), isEmpty);
    },
  );

  test(
    'text send delivers on same session and aborts cleanly without POST or optimistic message when account switches during preparation (F-225, F-240)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final FluxerDatabase db = openTestDatabase();
      await db.guildDao.upsertServer(
        ServersCompanion.insert(id: 'g1', name: 'Guild 1'),
      );
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(id: 'c1', guildId: 'g1', name: 'guild-1'),
      );
      await db.roleDao.upsertRoles(<RolesCompanion>[
        RolesCompanion.insert(
          id: 'g1',
          guildId: 'g1',
          name: '@everyone',
          permissions: Value(PermissionBits.sendMessages.toString()),
        ),
      ]);
      await db.memberDao.upsertMember(
        MembersCompanion.insert(userId: 'u1', guildId: 'g1'),
      );
      await db.memberDao.upsertMember(
        MembersCompanion.insert(userId: 'u2', guildId: 'g1'),
      );

      final _ScriptedSendHttpAdapter adapter = _ScriptedSendHttpAdapter(
        onPost: (int count, RequestOptions options) async =>
            ResponseBody.fromString(
              jsonEncode(
                _serverMessageJson(
                  id: 'm-$count',
                  authorId: count == 1 ? 'u1' : 'u2',
                  content: count == 1 ? 'control-u1' : 'leaked',
                ),
              ),
              200,
              headers: <String, List<String>>{
                Headers.contentTypeHeader: <String>[Headers.jsonContentType],
              },
            ),
      );
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapter;
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );

      bool pauseNextAccess = false;
      Completer<void> accessReached = Completer<void>();
      Completer<GuildComposerAccess> accessGate =
          Completer<GuildComposerAccess>();

      final ProviderContainer container = _createChatTestContainer(
        db: db,
        dio: dio,
        client: client,
        guildMemberComposerAccessG1: (Ref ref) {
          if (!pauseNextAccess) {
            return Future<GuildComposerAccess>.value(
              GuildComposerAccess.allowed,
            );
          }
          pauseNextAccess = false;
          if (!accessReached.isCompleted) {
            accessReached.complete();
          }
          return accessGate.future;
        },
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      container.read(currentUserIdProvider.notifier).set('u1');
      final ChatViewModel chat = container.read(chatViewModelProvider.notifier);
      await chat.switchChannel('c1');

      // Control: releasing the same gate on the same session sends cleanly.
      pauseNextAccess = true;
      final Future<void> controlSend = chat.sendMessage(text: 'control-u1');
      await accessReached.future;
      accessGate.complete(GuildComposerAccess.allowed);
      await controlSend;
      await waitUntil(
        () => adapter.requests.any(
          (r) => r.$1 == 'POST' && r.$2.endsWith('/messages'),
        ),
        'the control send to POST',
      );
      expect(
        adapter.requests.where(
          (r) => r.$1 == 'POST' && r.$2.endsWith('/messages'),
        ),
        hasLength(1),
      );

      // Account switch while preparation gate is paused must abort cleanly.
      accessReached = Completer<void>();
      accessGate = Completer<GuildComposerAccess>();
      pauseNextAccess = true;
      final Future<void> switchedSend = chat.sendMessage(text: 'from-u1');
      await accessReached.future;

      container.read(currentUserIdProvider.notifier).set('u2');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u2', issuerBaseUrl: 'https://api.fluxer.test/v1');

      accessGate.complete(GuildComposerAccess.allowed);
      await switchedSend;
      // switchedSend covers the whole preparation; a POST it wrongly detached
      // would go through fakes only, so it would reach the adapter by now.
      await pumpEventQueue();

      // Pre-captured composer origin passed after switching accounts also aborts.
      await forkRunWithCapturedSendOrigin((
        channelId: 'c1',
        userId: 'u1',
        sessionEpoch: 0,
        replyingTo: null,
        replyMentioning: true,
      ), () => chat.sendMessage(text: 'from-composer-u1'));
      await pumpEventQueue();

      expect(
        adapter.requests.where(
          (r) => r.$1 == 'POST' && r.$2.endsWith('/messages'),
        ),
        hasLength(1),
      );
      expect(
        container
            .read(chatViewModelProvider)
            .messages
            .where(
              (Message m) =>
                  m.content == 'from-u1' || m.content == 'from-composer-u1',
            ),
        isEmpty,
      );
    },
  );

  test(
    'same-account session bump cancelling 429 retry marks message failed so user can retry cleanly (F-226)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final FluxerDatabase db = openTestDatabase();
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(id: 'c1', guildId: '', name: 'dm-1'),
      );
      final Completer<void> first429Reached = Completer<void>();
      final _ScriptedSendHttpAdapter adapter = _ScriptedSendHttpAdapter(
        onPost: (int count, RequestOptions options) async {
          if (count == 1) {
            if (!first429Reached.isCompleted) {
              first429Reached.complete();
            }
            return ResponseBody.fromString(
              jsonEncode(<String, Object?>{'retry_after': 0.08}),
              429,
              headers: <String, List<String>>{
                Headers.contentTypeHeader: <String>[Headers.jsonContentType],
                'x-ratelimit-reset-after': <String>['0.08'],
              },
            );
          }
          return ResponseBody.fromString(
            jsonEncode(
              _serverMessageJson(
                id: 'm-retried',
                authorId: 'u1',
                content: 'retry-me',
              ),
            ),
            200,
            headers: <String, List<String>>{
              Headers.contentTypeHeader: <String>[Headers.jsonContentType],
            },
          );
        },
      );
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapter;
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final ProviderContainer container = _createChatTestContainer(
        db: db,
        dio: dio,
        client: client,
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      container.read(currentUserIdProvider.notifier).set('u1');
      final ChatViewModel chat = container.read(chatViewModelProvider.notifier);
      await chat.switchChannel('c1');

      final Future<void> sendFuture = chat.sendMessage(text: 'retry-me');
      await first429Reached.future;

      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('relogin-u1', issuerBaseUrl: 'https://api.fluxer.test/v1');

      await sendFuture;
      // After the 429's 0.08 s retry delay the cancelled send is marked failed.
      await waitUntil(
        () => container
            .read(chatViewModelProvider)
            .messages
            .where((Message m) => m.content == 'retry-me')
            .any((Message m) => m.deliveryState == MessageDeliveryState.failed),
        'the cancelled retry to mark the message failed',
      );

      expect(
        adapter.requests.where(
          (r) => r.$1 == 'POST' && r.$2.endsWith('/messages'),
        ),
        hasLength(1),
      );
      final List<Message> failedMessages = container
          .read(chatViewModelProvider)
          .messages
          .where((Message m) => m.content == 'retry-me')
          .toList();
      expect(failedMessages, hasLength(1));
      expect(failedMessages.single.deliveryState, MessageDeliveryState.failed);
      expect(failedMessages.single.hasFailed, isTrue);

      await chat.retryMessageSend(failedMessages.single.id);

      final List<Message> settled = container
          .read(chatViewModelProvider)
          .messages
          .where((Message m) => m.id == 'm-retried')
          .toList();
      expect(settled, hasLength(1));
      expect(settled.single.hasFailed, isFalse);
      expect(settled.single.deliveryState, isNot(MessageDeliveryState.sending));
    },
  );

  test(
    'stale in-flight fetchMessage lookup from prior account visit cannot match or delete restored send after switching away and back (F-227)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final FluxerDatabase db = openTestDatabase();
      final String retryNonce = snowflakeFromDateTime(DateTime.now());
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(id: 'c1', guildId: '', name: 'dm-1'),
      );
      await db.localMessageSendsDao.upsert(
        clientNonce: retryNonce,
        channelId: 'c1',
        authorId: 'u1',
        payloadJson: jsonEncode(<String, Object?>{
          'author_name': 'u1',
          'content': 'restored bounce content',
          'timestamp': DateTime.now().millisecondsSinceEpoch,
          'maybe_created': true,
        }),
      );

      final Completer<void> fetch1Reached = Completer<void>();
      final Completer<void> fetch1Gate = Completer<void>();
      final Completer<void> unseen2Reached = Completer<void>();
      final Completer<void> unseen2Gate = Completer<void>();
      int listCall = 0;

      final _ScriptedSendHttpAdapter adapter = _ScriptedSendHttpAdapter(
        onPost: (int count, RequestOptions options) async =>
            ResponseBody.fromString('{"message": "boom"}', 500),
        onListMessages: () async {
          listCall++;
          if (listCall == 1) {
            return ResponseBody.fromString(
              jsonEncode(<Map<String, Object?>>[
                _serverMessageJson(
                  id: '9101',
                  authorId: 'u1',
                  nonce: retryNonce,
                  content: 'restored bounce content',
                ),
              ]),
              200,
              headers: <String, List<String>>{
                Headers.contentTypeHeader: <String>[Headers.jsonContentType],
              },
            );
          }
          if (!unseen2Reached.isCompleted) {
            unseen2Reached.complete();
          }
          await unseen2Gate.future;
          return ResponseBody.fromString(
            jsonEncode(<Map<String, Object?>>[
              _serverMessageJson(
                id: '9102',
                authorId: 'u1',
                nonce: retryNonce,
                content: 'restored bounce content',
              ),
            ]),
            200,
            headers: <String, List<String>>{
              Headers.contentTypeHeader: <String>[Headers.jsonContentType],
            },
          );
        },
        onFetchMessage: (String messageId) async {
          if (messageId == '9101') {
            if (!fetch1Reached.isCompleted) {
              fetch1Reached.complete();
            }
            await fetch1Gate.future;
          }
          return ResponseBody.fromString(
            jsonEncode(
              _serverMessageJson(
                id: messageId,
                authorId: 'u1',
                nonce: retryNonce,
                content: 'restored bounce content',
              ),
            ),
            200,
            headers: <String, List<String>>{
              Headers.contentTypeHeader: <String>[Headers.jsonContentType],
            },
          );
        },
      );
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapter;
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final ProviderContainer container = _createChatTestContainer(
        db: db,
        dio: dio,
        client: client,
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      container.read(currentUserIdProvider.notifier).set('u1');
      await container.read(chatViewModelProvider.notifier).switchChannel('c1');
      await fetch1Reached.future;

      // Switch away to u2 and back to u1, restoring the same nonce from DB.
      container.read(currentUserIdProvider.notifier).set('u2');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u2', issuerBaseUrl: 'https://api.fluxer.test/v1');
      // Let u2's local-send restore (in-memory database) settle.
      await pumpEventQueue();

      container.read(currentUserIdProvider.notifier).set('u1');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u1-back', issuerBaseUrl: 'https://api.fluxer.test/v1');
      container
          .read(messageUploadSessionsProvider('u1').notifier)
          .createSession(
            nonce: retryNonce,
            channelId: 'c1',
            attachments: const [],
          );
      await container.read(chatViewModelProvider.notifier).switchChannel('c1');
      await unseen2Reached.future;

      fetch1Gate.complete();
      // The stale fetch's response goes through fakes only: let it settle.
      await pumpEventQueue();

      expect(
        container
            .read(chatViewModelProvider)
            .messages
            .where((Message m) => m.id == '9101'),
        isEmpty,
      );
      expect(
        container.read(messageUploadSessionsProvider('u1')),
        contains(retryNonce),
      );

      unseen2Gate.complete();
      await waitUntil(
        () => container
            .read(chatViewModelProvider)
            .messages
            .any((Message m) => m.id == '9102'),
        'the current lookup to adopt 9102',
      );
      // Let the adoption's database writes settle before teardown closes it.
      await pumpEventQueue();

      expect(
        container
            .read(chatViewModelProvider)
            .messages
            .where((Message m) => m.id == '9102'),
        hasLength(1),
      );
      expect(container.read(messageUploadSessionsProvider('u1')), isEmpty);
    },
  );

  test(
    'restored expired-nonce maybeCreated send still reconciles without duplicate POST after failed initial lookup and same-user session change (F-228)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final FluxerDatabase db = openTestDatabase();
      final String expiredNonce = snowflakeFromDateTime(
        DateTime.now().subtract(const Duration(minutes: 10)),
      );
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(id: 'c1', guildId: '', name: 'dm-1'),
      );
      await db.localMessageSendsDao.upsert(
        clientNonce: expiredNonce,
        channelId: 'c1',
        authorId: 'u1',
        payloadJson: jsonEncode(<String, Object?>{
          'author_name': 'u1',
          'content': 'restored-after-epoch',
          'timestamp': DateTime.now()
              .subtract(const Duration(minutes: 10))
              .millisecondsSinceEpoch,
          'maybe_created': true,
        }),
      );

      final Completer<void> firstLookupFailed = Completer<void>();
      int listAttempts = 0;
      final _ScriptedSendHttpAdapter adapter = _ScriptedSendHttpAdapter(
        onPost: (int count, RequestOptions options) async =>
            ResponseBody.fromString('{"message": "unexpected post"}', 500),
        onListMessages: () async {
          listAttempts++;
          if (listAttempts == 1) {
            if (!firstLookupFailed.isCompleted) {
              firstLookupFailed.complete();
            }
            return ResponseBody.fromString('{"message": "transient 500"}', 500);
          }
          return ResponseBody.fromString(
            jsonEncode(<Map<String, Object?>>[
              _serverMessageJson(
                id: '9002',
                authorId: 'u1',
                nonce: expiredNonce,
                content: 'restored-after-epoch',
              ),
            ]),
            200,
            headers: <String, List<String>>{
              Headers.contentTypeHeader: <String>[Headers.jsonContentType],
            },
          );
        },
        onFetchMessage: (String messageId) async => ResponseBody.fromString(
          jsonEncode(
            _serverMessageJson(
              id: messageId,
              authorId: 'u1',
              nonce: expiredNonce,
              content: 'restored-after-epoch',
            ),
          ),
          200,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        ),
      );
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapter;
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final ProviderContainer container = _createChatTestContainer(
        db: db,
        dio: dio,
        client: client,
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      container.read(currentUserIdProvider.notifier).set('u1');
      final ChatViewModel chat = container.read(chatViewModelProvider.notifier);
      await chat.switchChannel('c1');
      await firstLookupFailed.future;
      // Let the failed lookup's 500 settle; its own retry backs off for 2 s.
      await pumpEventQueue();
      expect(listAttempts, 1);

      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('relogin-u1', issuerBaseUrl: 'https://api.fluxer.test/v1');

      await chat.retryMessageSend(expiredNonce);

      expect(listAttempts, 2);
      expect(
        container
            .read(chatViewModelProvider)
            .messages
            .where((Message m) => m.id == '9002'),
        hasLength(1),
      );
      expect(
        adapter.requests.where(
          (r) => r.$1 == 'POST' && r.$2.endsWith('/messages'),
        ),
        isEmpty,
      );
    },
  );

  test(
    'pending send preparation key is scoped by session so another account sending identical text is not deduplicated away (F-241)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final FluxerDatabase db = openTestDatabase();
      await db.guildDao.upsertServer(
        ServersCompanion.insert(id: 'g1', name: 'Guild 1'),
      );
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(id: 'c1', guildId: 'g1', name: 'guild-1'),
      );
      await db.roleDao.upsertRoles(<RolesCompanion>[
        RolesCompanion.insert(
          id: 'g1',
          guildId: 'g1',
          name: '@everyone',
          permissions: Value(PermissionBits.sendMessages.toString()),
        ),
      ]);
      await db.memberDao.upsertMember(
        MembersCompanion.insert(userId: 'u1', guildId: 'g1'),
      );
      await db.memberDao.upsertMember(
        MembersCompanion.insert(userId: 'u2', guildId: 'g1'),
      );

      final _ScriptedSendHttpAdapter adapter = _ScriptedSendHttpAdapter(
        onPost: (int count, RequestOptions options) async =>
            ResponseBody.fromString(
              jsonEncode(
                _serverMessageJson(
                  id: 'm-u2-ok',
                  authorId: 'u2',
                  content: 'OK',
                ),
              ),
              200,
              headers: <String, List<String>>{
                Headers.contentTypeHeader: <String>[Headers.jsonContentType],
              },
            ),
      );
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapter;
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );

      bool pauseNextAccess = false;
      final Completer<void> u1Paused = Completer<void>();
      final Completer<GuildComposerAccess> u1Gate =
          Completer<GuildComposerAccess>();
      final ProviderContainer container = _createChatTestContainer(
        db: db,
        dio: dio,
        client: client,
        guildMemberComposerAccessG1: (Ref ref) {
          if (!pauseNextAccess) {
            return Future<GuildComposerAccess>.value(
              GuildComposerAccess.allowed,
            );
          }
          pauseNextAccess = false;
          if (!u1Paused.isCompleted) {
            u1Paused.complete();
          }
          return u1Gate.future;
        },
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      container.read(currentUserIdProvider.notifier).set('u1');
      final ChatViewModel chat = container.read(chatViewModelProvider.notifier);
      await chat.switchChannel('c1');

      pauseNextAccess = true;
      final Future<void> u1Send = chat.sendMessage(text: 'OK');
      await u1Paused.future;

      container.read(currentUserIdProvider.notifier).set('u2');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u2', issuerBaseUrl: 'https://api.fluxer.test/v1');
      await chat.switchChannel('c1');

      final Future<void> u2Send = chat.sendMessage(text: 'OK');
      u1Gate.complete(GuildComposerAccess.allowed);
      await u1Send;
      await u2Send;
      await waitUntil(
        () => adapter.requests.any(
          (r) => r.$1 == 'POST' && r.$2.endsWith('/messages'),
        ),
        'a send to POST',
      );
      // Let the rest (the send, u2's page refresh) settle in the fakes and the
      // in-memory database before teardown closes it.
      await pumpEventQueue();

      final List<(String, String, String?)> posts = adapter.requests
          .where((r) => r.$1 == 'POST' && r.$2.endsWith('/messages'))
          .toList();
      expect(posts, hasLength(1));
      expect(posts.single.$3, 'tok-u2');
    },
  );

  test(
    'queued reply send keeps original channel reply target even after switching channel and picking another reply (F-242, F-249)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final FluxerDatabase db = openTestDatabase();
      await db.guildDao.upsertServer(
        ServersCompanion.insert(id: 'g1', name: 'Guild 1'),
      );
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(id: 'c1', guildId: 'g1', name: 'guild-1'),
      );
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(id: 'c2', guildId: '', name: 'dm-2'),
      );
      await db.roleDao.upsertRoles(<RolesCompanion>[
        RolesCompanion.insert(
          id: 'g1',
          guildId: 'g1',
          name: '@everyone',
          permissions: Value(PermissionBits.sendMessages.toString()),
        ),
      ]);
      await db.memberDao.upsertMember(
        MembersCompanion.insert(userId: 'u1', guildId: 'g1'),
      );

      final _ScriptedSendHttpAdapter adapter = _ScriptedSendHttpAdapter(
        onPost: (int count, RequestOptions options) async =>
            ResponseBody.fromString(
              jsonEncode(
                _serverMessageJson(
                  id: 'm-reply-sent',
                  authorId: 'u1',
                  content: 'reply body',
                ),
              ),
              200,
              headers: <String, List<String>>{
                Headers.contentTypeHeader: <String>[Headers.jsonContentType],
              },
            ),
      );
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapter;
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );

      bool pauseNextAccess = false;
      final Completer<void> accessReached = Completer<void>();
      final Completer<GuildComposerAccess> accessGate =
          Completer<GuildComposerAccess>();
      final ProviderContainer container = _createChatTestContainer(
        db: db,
        dio: dio,
        client: client,
        guildMemberComposerAccessG1: (Ref ref) {
          if (!pauseNextAccess) {
            return Future<GuildComposerAccess>.value(
              GuildComposerAccess.allowed,
            );
          }
          pauseNextAccess = false;
          if (!accessReached.isCompleted) {
            accessReached.complete();
          }
          return accessGate.future;
        },
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      container.read(currentUserIdProvider.notifier).set('u1');
      final ChatViewModel chat = container.read(chatViewModelProvider.notifier);
      await chat.switchChannel('c1');

      final Message replyC1 = Message(
        id: 'reply-c1',
        channelId: 'c1',
        authorId: 'u2',
        authorName: 'u2',
        content: 'target c1',
        timestamp: DateTime.utc(2026, 11, 27, 12),
      );
      final Message replyC2 = Message(
        id: 'reply-c2',
        channelId: 'c2',
        authorId: 'u3',
        authorName: 'u3',
        content: 'target c2',
        timestamp: DateTime.utc(2026, 11, 27, 12),
      );
      chat.startReply(replyC1);
      await waitUntil(
        () =>
            container.read(chatViewModelProvider).replyingTo?.id == 'reply-c1',
        'startReply to set the c1 reply target',
      );
      expect(container.read(chatViewModelProvider).replyingTo?.id, 'reply-c1');

      pauseNextAccess = true;
      final Future<void> sendFuture = chat.sendMessage(text: 'reply body');
      await accessReached.future;

      await chat.switchChannel('c2');
      chat.startReply(replyC2);
      await waitUntil(
        () =>
            container.read(chatViewModelProvider).replyingTo?.id == 'reply-c2',
        'startReply to set the c2 reply target',
      );
      expect(container.read(chatViewModelProvider).replyingTo?.id, 'reply-c2');

      accessGate.complete(GuildComposerAccess.allowed);
      await sendFuture;
      await waitUntil(
        () => adapter.requests.any(
          (r) => r.$1 == 'POST' && r.$2.endsWith('/messages'),
        ),
        'the queued reply to POST',
      );
      // Let the rest (the send, c2's page refresh) settle in the fakes and the
      // in-memory database before teardown closes it.
      await pumpEventQueue();

      final List<(String, String, String?)> posts = adapter.requests
          .where((r) => r.$1 == 'POST' && r.$2.endsWith('/messages'))
          .toList();
      expect(posts, hasLength(1));
      expect(posts.single.$2, '/channels/c1/messages');
      expect(
        (adapter.postedJsonBodies.single['message_reference']
            as Map<String, dynamic>?)?['message_id'],
        'reply-c1',
      );
    },
  );

  test(
    'receiveTimeout after same-user reauthentication marks maybeCreated so late retry reconciles without duplicate POST (F-243)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final FluxerDatabase db = openTestDatabase();
      final String expiredNonce = snowflakeFromDateTime(
        DateTime.now().subtract(const Duration(minutes: 10)),
      );
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(id: 'c1', guildId: '', name: 'dm-1'),
      );
      await db.localMessageSendsDao.upsert(
        clientNonce: expiredNonce,
        channelId: 'c1',
        authorId: 'u1',
        payloadJson: jsonEncode(<String, Object?>{
          'author_name': 'u1',
          'content': 'timeout across epoch',
          'timestamp': DateTime.now()
              .subtract(const Duration(minutes: 10))
              .millisecondsSinceEpoch,
          'maybe_created': false,
        }),
      );

      final Completer<void> postReached = Completer<void>();
      final Completer<void> postGate = Completer<void>();
      final _ScriptedSendHttpAdapter adapter = _ScriptedSendHttpAdapter(
        onPost: (int count, RequestOptions options) async {
          if (!postReached.isCompleted) {
            postReached.complete();
          }
          await postGate.future;
          throw DioException(
            requestOptions: options,
            type: DioExceptionType.receiveTimeout,
          );
        },
        onListMessages: () async => ResponseBody.fromString(
          jsonEncode(<Map<String, Object?>>[
            _serverMessageJson(
              id: '9003',
              authorId: 'u1',
              nonce: expiredNonce,
              content: 'timeout across epoch',
            ),
          ]),
          200,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        ),
        onFetchMessage: (String messageId) async => ResponseBody.fromString(
          jsonEncode(
            _serverMessageJson(
              id: messageId,
              authorId: 'u1',
              nonce: expiredNonce,
              content: 'timeout across epoch',
            ),
          ),
          200,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        ),
      );
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapter;
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final ProviderContainer container = _createChatTestContainer(
        db: db,
        dio: dio,
        client: client,
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      container.read(currentUserIdProvider.notifier).set('u1');
      final ChatViewModel chat = container.read(chatViewModelProvider.notifier);
      await chat.switchChannel('c1');

      final Future<void> firstRetry = chat.retryMessageSend(expiredNonce);
      await postReached.future;

      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('relogin-u1', issuerBaseUrl: 'https://api.fluxer.test/v1');

      postGate.complete();
      await firstRetry;

      final Message failed = container
          .read(chatViewModelProvider)
          .messages
          .singleWhere((Message m) => m.id == expiredNonce);
      expect(failed.deliveryState, MessageDeliveryState.failed);

      await chat.retryMessageSend(expiredNonce);

      expect(
        adapter.requests.where(
          (r) => r.$1 == 'POST' && r.$2.endsWith('/messages'),
        ),
        hasLength(1),
      );
      expect(
        container
            .read(chatViewModelProvider)
            .messages
            .where((Message m) => m.id == '9003'),
        hasLength(1),
      );
    },
  );

  test(
    'delayed 200 POST response after switching away and back cannot overwrite newer chat state (F-244)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final FluxerDatabase db = openTestDatabase();
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(id: 'c1', guildId: '', name: 'dm-1'),
      );

      final Completer<void> postReached = Completer<void>();
      final Completer<void> postGate = Completer<void>();
      int listCount = 0;

      final _ScriptedSendHttpAdapter adapter = _ScriptedSendHttpAdapter(
        onPost: (int count, RequestOptions options) async {
          if (!postReached.isCompleted) {
            postReached.complete();
          }
          await postGate.future;
          return ResponseBody.fromString(
            jsonEncode(
              _serverMessageJson(id: '9500', authorId: 'u1', content: 'orig'),
            ),
            200,
            headers: <String, List<String>>{
              Headers.contentTypeHeader: <String>[Headers.jsonContentType],
            },
          );
        },
        onLoadPage: (RequestOptions options) async {
          listCount++;
          if (listCount >= 2) {
            return ResponseBody.fromString(
              jsonEncode(<Map<String, Object?>>[
                _serverMessageJson(
                  id: '9500',
                  authorId: 'u1',
                  content: 'edited-on-server',
                ),
              ]),
              200,
              headers: <String, List<String>>{
                Headers.contentTypeHeader: <String>[Headers.jsonContentType],
              },
            );
          }
          return ResponseBody.fromString(
            '[]',
            200,
            headers: <String, List<String>>{
              Headers.contentTypeHeader: <String>[Headers.jsonContentType],
            },
          );
        },
      );
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapter;
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final ProviderContainer container = _createChatTestContainer(
        db: db,
        dio: dio,
        client: client,
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      container.read(currentUserIdProvider.notifier).set('u1');
      await container.read(chatViewModelProvider.notifier).switchChannel('c1');

      await container
          .read(chatViewModelProvider.notifier)
          .sendMessage(text: 'orig');
      await postReached.future;

      container.read(currentUserIdProvider.notifier).set('u2');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u2', issuerBaseUrl: 'https://api.fluxer.test/v1');
      // Let u2's local-send restore (in-memory database) settle.
      await pumpEventQueue();

      container.read(currentUserIdProvider.notifier).set('u1');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u1-back', issuerBaseUrl: 'https://api.fluxer.test/v1');
      await container.read(chatViewModelProvider.notifier).switchChannel('c1');
      await waitUntil(
        () => container
            .read(chatViewModelProvider)
            .messages
            .any((Message m) => m.id == '9500'),
        'the reloaded page to show 9500',
      );
      expect(
        container
            .read(chatViewModelProvider)
            .messages
            .singleWhere((Message m) => m.id == '9500')
            .content,
        'edited-on-server',
      );

      postGate.complete();
      // The stale 200 goes through fakes and the in-memory database only: let
      // it settle before checking it changed nothing.
      await pumpEventQueue();

      expect(
        container
            .read(chatViewModelProvider)
            .messages
            .singleWhere((Message m) => m.id == '9500')
            .content,
        'edited-on-server',
      );
      expect(
        (await db.messageDao.getMessage('c1', '9500'))?.content,
        'edited-on-server',
      );
    },
  );

  test(
    'disposing container during forwarded message 429 retry with comment completes cleanly without reading disposed ref (F-245)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final FluxerDatabase db = openTestDatabase();
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(id: 'c1', guildId: '', name: 'dm-1'),
      );

      final Completer<void> first429Reached = Completer<void>();
      final _ScriptedSendHttpAdapter adapter = _ScriptedSendHttpAdapter(
        onLoadPage: (RequestOptions options) async => ResponseBody.fromString(
          jsonEncode(<Map<String, Object?>>[
            _serverMessageJson(
              id: 'm-src',
              authorId: 'u1',
              content: 'forward source',
            ),
          ]),
          200,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        ),
        onPost: (int count, RequestOptions options) async {
          if (!first429Reached.isCompleted) {
            first429Reached.complete();
          }
          return ResponseBody.fromString(
            jsonEncode(<String, Object?>{'retry_after': 0.08}),
            429,
            headers: <String, List<String>>{
              Headers.contentTypeHeader: <String>[Headers.jsonContentType],
              'x-ratelimit-reset-after': <String>['0.08'],
            },
          );
        },
      );
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapter;
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final ProviderContainer container = _createChatTestContainer(
        db: db,
        dio: dio,
        client: client,
      );
      bool containerDisposed = false;
      addTearDown(() async {
        if (!containerDisposed) {
          container.dispose();
        }
        await db.close();
      });

      container.read(currentUserIdProvider.notifier).set('u1');
      final ChatViewModel chat = container.read(chatViewModelProvider.notifier);
      await chat.switchChannel('c1');
      await waitUntil(
        () => container
            .read(chatViewModelProvider)
            .messages
            .any((Message m) => m.id == 'm-src'),
        'the page with the forward source to load',
      );

      final List<Duration> firedTimers = <Duration>[];
      await _runRecordingFiredTimers(
        firedTimers,
        () => chat.forwardMessage(
          sourceChannelId: 'c1',
          sourceMessageId: 'm-src',
          destinationChannelIds: <String>['c1'],
          comment: 'with comment',
        ),
      );
      await first429Reached.future;

      containerDisposed = true;
      container.dispose();
      // The 429 asks for 0.08 s before the retry, which must then find the
      // container disposed and give up without reading it.
      await waitUntil(
        () => firedTimers.contains(const Duration(milliseconds: 80)),
        'the 429 retry delay to pass',
      );
      await pumpEventQueue();
    },
  );

  test(
    'concurrent VoiceMessageRecordingService.dispose() while discard is paused in recorder recovery allocates no replacement recorder (F-230)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final Directory tempDir = Directory.systemTemp.createTempSync(
        'voice-svc-concurrent-dispose-',
      );
      addTearDown(() => tempDir.deleteSync(recursive: true));

      const MethodChannel permChannel = MethodChannel(
        'flutter.baseflow.com/permissions/methods',
      );
      const MethodChannel pathChannel = MethodChannel(
        'plugins.flutter.io/path_provider',
      );
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        ..setMockMethodCallHandler(permChannel, (MethodCall call) async => 1)
        ..setMockMethodCallHandler(pathChannel, (MethodCall call) async {
          if (call.method == 'getTemporaryDirectory') {
            return tempDir.path;
          }
          return null;
        });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          ..setMockMethodCallHandler(permChannel, null)
          ..setMockMethodCallHandler(pathChannel, null);
      });

      final Completer<void> cancelReached = Completer<void>();
      final Completer<void> cancelGate = Completer<void>();
      final _ScriptedAudioRecorder firstRecorder = _ScriptedAudioRecorder(
        throwOnStop: true,
        pcmByteFill: 11,
        cancelReached: cancelReached,
        cancelGate: cancelGate,
      );
      int created = 0;
      final VoiceMessageRecordingService service = VoiceMessageRecordingService(
        forkRecorderFactory: () {
          created++;
          return firstRecorder;
        },
      );

      await service.start(maxDurationSeconds: 60);
      // The temp file the final check expects to be gone must exist first.
      await waitUntil(
        () => service.capturedDurationMs > 0 && tempDir.listSync().isNotEmpty,
        'the scripted PCM chunk and its temp file',
      );

      final Future<void> discardFuture = expectLater(
        service.discard(),
        throwsA(isA<StateError>()),
      );
      await cancelReached.future;

      final Future<void> disposeFuture = service.dispose();
      cancelGate.complete();
      await discardFuture;
      await disposeFuture;

      expect(created, 1);
      expect(firstRecorder.disposeCalls, 1);
      expect(service.isRecording, isFalse);
      expect(tempDir.listSync(), isEmpty);
    },
  );

  test(
    'forwardMessage with comment settles both HTTP 200 sends and clears local sends without gateway echoes (F-252, F-265)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final FluxerDatabase db = openTestDatabase();
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(id: 'c1', guildId: '', name: 'dm-1'),
      );

      int postCount = 0;
      final _ScriptedSendHttpAdapter adapter = _ScriptedSendHttpAdapter(
        onFetchMessage: (String messageId) async => ResponseBody.fromString(
          jsonEncode(
            _serverMessageJson(
              id: messageId,
              authorId: 'u2',
              content: 'forward source',
            ),
          ),
          200,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>['application/json'],
          },
        ),
        onPost: (int count, RequestOptions options) async {
          postCount++;
          final Object? data = options.data;
          final Map<String, dynamic> body = data is Map<String, dynamic>
              ? data
              : <String, dynamic>{};
          final String? nonce = body['nonce'] as String?;
          final String content = body['content'] as String? ?? '';
          return ResponseBody.fromString(
            jsonEncode(
              _serverMessageJson(
                id: 'm-fwd-$postCount',
                authorId: 'u1',
                nonce: nonce,
                content: content,
              ),
            ),
            200,
            headers: <String, List<String>>{
              Headers.contentTypeHeader: <String>['application/json'],
            },
          );
        },
      );

      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapter;
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final ProviderContainer container = _createChatTestContainer(
        db: db,
        dio: dio,
        client: client,
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u1', issuerBaseUrl: 'https://api.fluxer.test/v1');

      final ChatViewModel chat = container.read(chatViewModelProvider.notifier);
      await chat.switchChannel('c1');
      await chat.forwardMessage(
        sourceChannelId: 'c1',
        sourceMessageId: 'm-src',
        destinationChannelIds: <String>['c1'],
        comment: 'with comment',
      );
      await waitUntil(
        () => <String>['m-fwd-1', 'm-fwd-2'].every(
          (String id) => container
              .read(chatViewModelProvider)
              .messages
              .any((Message m) => m.id == id && !m.isSending),
        ),
        'the forward and its comment to settle',
      );
      // Clearing the local-send rows is in-memory database work: let it land.
      await pumpEventQueue();

      expect(postCount, 2);
      final List<Message> messages = container
          .read(chatViewModelProvider)
          .messages;
      final Message forwardMsg = messages.singleWhere(
        (Message m) => m.id == 'm-fwd-1',
      );
      final Message commentMsg = messages.singleWhere(
        (Message m) => m.id == 'm-fwd-2',
      );
      expect(forwardMsg.isSending, isFalse);
      expect(forwardMsg.hasFailed, isFalse);
      expect(commentMsg.isSending, isFalse);
      expect(commentMsg.hasFailed, isFalse);
      expect(commentMsg.content, 'with comment');
      expect(await db.localMessageSendsDao.getForAuthor('u1'), isEmpty);
    },
  );

  test(
    'voice message returning HTTP 200 across same-account setToken epoch bump settles, clears upload session, and deletes temp WAV (F-253, F-261, F-262, F-266)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final FluxerDatabase db = openTestDatabase();
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(id: 'c1', guildId: '', name: 'dm-1'),
      );

      final Directory tempDir = Directory.systemTemp.createTempSync(
        'voice_epoch_settle_test_',
      );
      addTearDown(() {
        if (tempDir.existsSync()) {
          tempDir.deleteSync(recursive: true);
        }
      });
      final File voiceFile = File('${tempDir.path}/voice.wav')
        ..writeAsBytesSync(<int>[1, 2, 3, 4]);

      final Completer<void> postReached = Completer<void>();
      final Completer<void> postGate = Completer<void>();
      final _ScriptedSendHttpAdapter adapter = _ScriptedSendHttpAdapter(
        onPost: (int count, RequestOptions options) async {
          String? nonce;
          final Object? data = options.data;
          if (data is FormData) {
            for (final MapEntry<String, String> entry in data.fields) {
              if (entry.key == 'payload_json') {
                final Object? decoded = jsonDecode(entry.value);
                if (decoded is Map && decoded['nonce'] is String) {
                  nonce = decoded['nonce'] as String;
                }
              }
            }
          }
          if (!postReached.isCompleted) {
            postReached.complete();
          }
          await postGate.future;
          return ResponseBody.fromString(
            jsonEncode(
              _serverMessageJson(
                id: 'm-voice-epoch',
                authorId: 'u1',
                nonce: nonce,
              ),
            ),
            200,
            headers: <String, List<String>>{
              Headers.contentTypeHeader: <String>['application/json'],
            },
          );
        },
      );

      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapter;
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final ProviderContainer container = _createChatTestContainer(
        db: db,
        dio: dio,
        client: client,
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u1', issuerBaseUrl: 'https://api.fluxer.test/v1');

      final ChatViewModel chat = container.read(chatViewModelProvider.notifier);
      await chat.switchChannel('c1');

      final Future<void> sendFuture = chat.sendVoiceMessage(
        filePath: voiceFile.path,
        duration: 1,
        waveform: 'AA==',
      );
      await postReached.future;
      expect(container.read(messageUploadSessionsProvider('u1')), isNotEmpty);

      final int epochBefore = container.read(forkAuthSessionEpochProvider);
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken(
            'tok-u1-reauth',
            issuerBaseUrl: 'https://api.fluxer.test/v1',
          );
      expect(container.read(forkAuthSessionEpochProvider), epochBefore + 1);
      expect(container.read(currentUserIdProvider), 'u1');

      postGate.complete();
      await sendFuture;
      // Deleting the WAV is the send's last step after the 200; the database
      // writes it started are in-memory work, so let them land too.
      await waitUntil(
        () => !voiceFile.existsSync(),
        'the sent voice message to delete its WAV',
      );
      await pumpEventQueue();

      final List<Message> settled = container
          .read(chatViewModelProvider)
          .messages
          .where((Message m) => m.id == 'm-voice-epoch')
          .toList();
      expect(settled, hasLength(1));
      expect(settled.single.isSending, isFalse);
      expect(settled.single.hasFailed, isFalse);
      expect(container.read(messageUploadSessionsProvider('u1')), isEmpty);
      expect(voiceFile.existsSync(), isFalse);
      expect(await db.localMessageSendsDao.getForAuthor('u1'), isEmpty);
      expect(
        (await db.messageDao.getMessage('c1', 'm-voice-epoch'))?.id,
        'm-voice-epoch',
      );
    },
  );

  test(
    'two rapid identical replies to distinct messages during gated preparation produce two POSTs with distinct message references (F-259)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final FluxerDatabase db = openTestDatabase();
      await db.guildDao.upsertServer(
        ServersCompanion.insert(id: 'g1', name: 'Guild 1'),
      );
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(id: 'c1', guildId: 'g1', name: 'general'),
      );
      await db.roleDao.upsertRoles(<RolesCompanion>[
        RolesCompanion.insert(
          id: 'g1',
          guildId: 'g1',
          name: '@everyone',
          permissions: Value(PermissionBits.sendMessages.toString()),
        ),
      ]);
      await db.memberDao.upsertMember(
        MembersCompanion.insert(userId: 'u1', guildId: 'g1'),
      );

      bool pauseNextAccess = false;
      final Completer<void> accessReached = Completer<void>();
      final Completer<GuildComposerAccess> accessGate =
          Completer<GuildComposerAccess>();
      final List<String?> postedReplyIds = <String?>[];

      final _ScriptedSendHttpAdapter adapter = _ScriptedSendHttpAdapter(
        onPost: (int count, RequestOptions options) async {
          final Map<String, dynamic> body =
              options.data as Map<String, dynamic>;
          final Map<String, dynamic>? refMap =
              body['message_reference'] as Map<String, dynamic>?;
          postedReplyIds.add(refMap?['message_id'] as String?);
          return ResponseBody.fromString(
            jsonEncode(
              _serverMessageJson(
                id: 'm-reply-$count',
                authorId: 'u1',
                nonce: body['nonce'] as String?,
                content: body['content'] as String? ?? '',
              ),
            ),
            200,
            headers: <String, List<String>>{
              Headers.contentTypeHeader: <String>['application/json'],
            },
          );
        },
      );

      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapter;
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final ProviderContainer container = _createChatTestContainer(
        db: db,
        dio: dio,
        client: client,
        guildMemberComposerAccessG1: (Ref ref) {
          if (!pauseNextAccess) {
            return Future<GuildComposerAccess>.value(
              GuildComposerAccess.allowed,
            );
          }
          pauseNextAccess = false;
          if (!accessReached.isCompleted) {
            accessReached.complete();
          }
          return accessGate.future;
        },
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u1', issuerBaseUrl: 'https://api.fluxer.test/v1');

      final ChatViewModel chat = container.read(chatViewModelProvider.notifier);
      await chat.switchChannel('c1');

      final Message replyTarget1 = Message(
        id: 'm-r1',
        channelId: 'c1',
        authorId: 'u2',
        authorName: 'u2',
        content: 'first',
        timestamp: DateTime.utc(2026),
      );
      final Message replyTarget2 = Message(
        id: 'm-r2',
        channelId: 'c1',
        authorId: 'u2',
        authorName: 'u2',
        content: 'second',
        timestamp: DateTime.utc(2026),
      );
      final int epoch = container.read(forkAuthSessionEpochProvider);

      pauseNextAccess = true;
      final Future<void> firstSend = forkRunWithCapturedSendOrigin((
        channelId: 'c1',
        userId: 'u1',
        sessionEpoch: epoch,
        replyingTo: replyTarget1,
        replyMentioning: true,
      ), () => chat.sendMessage(text: 'OK'));
      await accessReached.future;

      final Future<void> secondSend = forkRunWithCapturedSendOrigin((
        channelId: 'c1',
        userId: 'u1',
        sessionEpoch: epoch,
        replyingTo: replyTarget2,
        replyMentioning: true,
      ), () => chat.sendMessage(text: 'OK'));

      accessGate.complete(GuildComposerAccess.allowed);
      await Future.wait(<Future<void>>[firstSend, secondSend]);
      await waitUntil(() => postedReplyIds.length >= 2, 'both replies to POST');
      // Any extra POST would go through fakes only: let it arrive.
      await pumpEventQueue();

      expect(postedReplyIds, <String?>['m-r1', 'm-r2']);
    },
  );

  test(
    'GuildCommandRunner aborts with GuildCommandIgnored and 0 command POSTs on account switch during ensureLoaded (F-255)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final FluxerDatabase db = openTestDatabase();
      final Completer<void> listReached = Completer<void>();
      final Completer<void> listGate = Completer<void>();

      final _ScriptedSendHttpAdapter adapter = _ScriptedSendHttpAdapter();
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapter;
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final _ScriptedGuildCommandsRepository scriptedRepo =
          _ScriptedGuildCommandsRepository(
            client,
            onListMine: () async {
              if (!listReached.isCompleted) {
                listReached.complete();
              }
              await listGate.future;
              return <GuildCommandResponseSchema>[
                GuildCommandResponseSchema.fromJson(<String, Object?>{
                  'id': 'cmd-1',
                  'guild_id': 'g1',
                  'name': 'tuck',
                  'description': 'Tuck someone in',
                  'creator_id': 'u1',
                  'created_at': '2026-01-01T00:00:00Z',
                  'updated_at': '2026-01-01T00:00:00Z',
                }),
              ];
            },
          );

      final ProviderContainer container = _createChatTestContainer(
        db: db,
        dio: dio,
        client: client,
        extraOverrides: <Override>[
          guildCommandsSidebarProvider.overrideWithValue(
            const <({String id, String name})>[(id: 'g1', name: 'Guild One')],
          ),
          guildCommandsRepositoryProvider.overrideWithValue(scriptedRepo),
        ],
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u1', issuerBaseUrl: 'https://api.fluxer.test/v1');

      final int epoch = container.read(forkAuthSessionEpochProvider);
      final Future<GuildCommandRunResult> runFuture = container
          .read(guildCommandRunnerProvider)
          .run(
            channelId: 'c1',
            channelGuildId: 'g1',
            wireText: '/tuck hi',
            resolveEmoji: (String text) => text,
            forkOrigin: (
              channelId: 'c1',
              userId: 'u1',
              sessionEpoch: epoch,
              replyingTo: null,
              replyMentioning: true,
            ),
          );
      await listReached.future;

      container.read(currentUserIdProvider.notifier).set('u2');
      container.read(forkAuthSessionEpochProvider.notifier).bump();
      listGate.complete();

      final GuildCommandRunResult result = await runFuture;
      expect(result, isA<GuildCommandIgnored>());
      expect(scriptedRepo.runCalls, 0);
    },
  );

  test(
    'delayed 200 POST paused inside SQLite translation snapshot lookup cannot overwrite newer state after switching away and back (F-244, F-277)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final _GatedMessageDatabase db = _GatedMessageDatabase();
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(id: 'c1', guildId: '', name: 'dm-1'),
      );

      final Completer<void> postReached = Completer<void>();
      final Completer<void> postGate = Completer<void>();
      int listCount = 0;

      final _ScriptedSendHttpAdapter adapter = _ScriptedSendHttpAdapter(
        onPost: (int count, RequestOptions options) async {
          if (!postReached.isCompleted) {
            postReached.complete();
          }
          await postGate.future;
          return ResponseBody.fromString(
            jsonEncode(
              _serverMessageJson(id: '9500', authorId: 'u1', content: 'orig'),
            ),
            200,
            headers: <String, List<String>>{
              Headers.contentTypeHeader: <String>[Headers.jsonContentType],
            },
          );
        },
        onLoadPage: (RequestOptions options) async {
          listCount++;
          if (listCount >= 2) {
            return ResponseBody.fromString(
              jsonEncode(<Map<String, Object?>>[
                _serverMessageJson(
                  id: '9500',
                  authorId: 'u1',
                  content: 'edited-on-server',
                ),
              ]),
              200,
              headers: <String, List<String>>{
                Headers.contentTypeHeader: <String>[Headers.jsonContentType],
              },
            );
          }
          return ResponseBody.fromString(
            '[]',
            200,
            headers: <String, List<String>>{
              Headers.contentTypeHeader: <String>[Headers.jsonContentType],
            },
          );
        },
      );
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapter;
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final ProviderContainer container = _createChatTestContainer(
        db: db,
        dio: dio,
        client: client,
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      container.read(currentUserIdProvider.notifier).set('u1');
      await container.read(chatViewModelProvider.notifier).switchChannel('c1');

      await container
          .read(chatViewModelProvider.notifier)
          .sendMessage(text: 'orig');
      await postReached.future;

      final _GatedMessageDao gatedDao = db.gatedMessageDao
        ..gateNextSnapshotForId = '9500';
      postGate.complete();
      await gatedDao.snapshotReached.future;

      // Switch away and back while the initial HTTP 200 response is paused in
      // SQLite lookup after passing the initial pre-persist check.
      container.read(currentUserIdProvider.notifier).set('u2');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u2', issuerBaseUrl: 'https://api.fluxer.test/v1');
      // Let u2's local-send restore (in-memory database) settle.
      await pumpEventQueue();

      container.read(currentUserIdProvider.notifier).set('u1');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u1-back', issuerBaseUrl: 'https://api.fluxer.test/v1');
      await container.read(chatViewModelProvider.notifier).switchChannel('c1');
      await waitUntil(
        () => container
            .read(chatViewModelProvider)
            .messages
            .any((Message m) => m.id == '9500'),
        'the reloaded page to show 9500',
      );
      expect(
        container
            .read(chatViewModelProvider)
            .messages
            .singleWhere((Message m) => m.id == '9500')
            .content,
        'edited-on-server',
      );

      gatedDao.snapshotGate.complete();
      // The paused stale write resumes in the in-memory database only: let it
      // settle before checking it changed nothing.
      await pumpEventQueue();

      expect(
        (await db.messageDao.getMessage('c1', '9500'))?.content,
        'edited-on-server',
      );

      // Direct forkUpsertMessagesIfAllowed also rechecks canPersist after async
      // DAO snapshot lookup before batching.
      bool allowDirect = true;
      gatedDao
        ..gateNextSnapshotForId = '9500'
        ..snapshotReached = Completer<void>()
        ..snapshotGate = Completer<void>();
      final Message staleReplacement = Message(
        id: '9500',
        channelId: 'c1',
        authorId: 'u1',
        authorName: 'u1',
        content: 'stale-direct-write',
        timestamp: DateTime.utc(2026, 11, 27, 12),
      );
      final Future<bool> directFuture = db.messageDao
          .forkUpsertMessagesIfAllowed(<MessagesCompanion>[
            staleReplacement.toCompanion(),
          ], canPersist: () => allowDirect);
      await gatedDao.snapshotReached.future;
      allowDirect = false;
      gatedDao.snapshotGate.complete();
      expect(await directFuture, isFalse);
      expect(
        (await db.messageDao.getMessage('c1', '9500'))?.content,
        'edited-on-server',
      );
    },
  );

  test(
    'GuildCommandRunner retry preserves client nonce across same-account reauth and uses a fresh nonce on another account (F-268, F-278)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final FluxerDatabase db = openTestDatabase();
      final List<String> capturedNonces = <String>[];
      int attempt = 0;

      final _ScriptedSendHttpAdapter adapter = _ScriptedSendHttpAdapter();
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapter;
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final _ScriptedGuildCommandsRepository scriptedRepo =
          _ScriptedGuildCommandsRepository(
            client,
            onListMine: () async => <GuildCommandResponseSchema>[
              GuildCommandResponseSchema.fromJson(<String, Object?>{
                'id': 'cmd-1',
                'guild_id': 'g1',
                'name': 'tuck',
                'description': 'Tuck someone in',
                'creator_id': 'u1',
                'created_at': '2026-01-01T00:00:00Z',
                'updated_at': '2026-01-01T00:00:00Z',
              }),
            ],
            onRun: (String nonce) async {
              attempt++;
              capturedNonces.add(nonce);
              if (attempt == 1 || attempt == 3) {
                throw Exception('receive timeout');
              }
            },
          );

      final ProviderContainer container = _createChatTestContainer(
        db: db,
        dio: dio,
        client: client,
        extraOverrides: <Override>[
          guildCommandsSidebarProvider.overrideWithValue(
            const <({String id, String name})>[(id: 'g1', name: 'Guild One')],
          ),
          guildCommandsRepositoryProvider.overrideWithValue(scriptedRepo),
        ],
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u1', issuerBaseUrl: 'https://api.fluxer.test/v1');

      final GuildCommandRunResult first = await container
          .read(guildCommandRunnerProvider)
          .run(
            channelId: 'c1',
            channelGuildId: 'g1',
            wireText: '/tuck hi',
            resolveEmoji: (String text) => text,
          );
      expect(first, isA<GuildCommandFailed>());
      expect(capturedNonces, hasLength(1));

      // Same user reauthenticating bumps session epoch but preserves retry nonce.
      final int epochBefore = container.read(forkAuthSessionEpochProvider);
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken(
            'tok-u1-reauth',
            issuerBaseUrl: 'https://api.fluxer.test/v1',
          );
      expect(container.read(forkAuthSessionEpochProvider), epochBefore + 1);

      final GuildCommandRunResult second = await container
          .read(guildCommandRunnerProvider)
          .run(
            channelId: 'c1',
            channelGuildId: 'g1',
            wireText: '/tuck hi',
            resolveEmoji: (String text) => text,
          );
      expect(second, isA<GuildCommandPosted>());
      expect(capturedNonces, hasLength(2));
      expect(capturedNonces[1], capturedNonces[0]);

      // Start another failing attempt on u1, then switch to u2: u2 must get a fresh nonce.
      final GuildCommandRunResult third = await container
          .read(guildCommandRunnerProvider)
          .run(
            channelId: 'c1',
            channelGuildId: 'g1',
            wireText: '/tuck hi',
            resolveEmoji: (String text) => text,
          );
      expect(third, isA<GuildCommandFailed>());
      expect(capturedNonces, hasLength(3));

      container.read(currentUserIdProvider.notifier).set('u2');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u2', issuerBaseUrl: 'https://api.fluxer.test/v1');
      final GuildCommandRunResult fourth = await container
          .read(guildCommandRunnerProvider)
          .run(
            channelId: 'c1',
            channelGuildId: 'g1',
            wireText: '/tuck hi',
            resolveEmoji: (String text) => text,
          );
      expect(fourth, isA<GuildCommandPosted>());
      expect(capturedNonces, hasLength(4));
      expect(capturedNonces[3], isNot(capturedNonces[2]));
    },
  );

  test(
    'overlapping same-account epochs do not let older guild-command success clear newer retry nonce (F-268, F-291)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final FluxerDatabase db = openTestDatabase();
      final List<String> capturedNonces = <String>[];
      final Completer<void> firstRunReached = Completer<void>();
      final Completer<void> firstRunGate = Completer<void>();
      int attempt = 0;

      final _ScriptedSendHttpAdapter adapter = _ScriptedSendHttpAdapter();
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapter;
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final _ScriptedGuildCommandsRepository scriptedRepo =
          _ScriptedGuildCommandsRepository(
            client,
            onListMine: () async => <GuildCommandResponseSchema>[
              GuildCommandResponseSchema.fromJson(<String, Object?>{
                'id': 'cmd-1',
                'guild_id': 'g1',
                'name': 'tuck',
                'description': 'Tuck someone in',
                'creator_id': 'u1',
                'created_at': '2026-01-01T00:00:00Z',
                'updated_at': '2026-01-01T00:00:00Z',
              }),
            ],
            onRun: (String nonce) async {
              attempt++;
              capturedNonces.add(nonce);
              if (attempt == 1) {
                if (!firstRunReached.isCompleted) {
                  firstRunReached.complete();
                }
                await firstRunGate.future;
              } else if (attempt == 2) {
                throw Exception('receive timeout');
              }
            },
          );

      final ProviderContainer container = _createChatTestContainer(
        db: db,
        dio: dio,
        client: client,
        extraOverrides: <Override>[
          guildCommandsSidebarProvider.overrideWithValue(
            const <({String id, String name})>[(id: 'g1', name: 'Guild One')],
          ),
          guildCommandsRepositoryProvider.overrideWithValue(scriptedRepo),
        ],
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u1', issuerBaseUrl: 'https://api.fluxer.test/v1');

      final Future<GuildCommandRunResult> firstFuture = container
          .read(guildCommandRunnerProvider)
          .run(
            channelId: 'c1',
            channelGuildId: 'g1',
            wireText: '/tuck first',
            resolveEmoji: (String text) => text,
          );
      await firstRunReached.future;

      // User reauthenticates while command A is still awaiting response.
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken(
            'tok-u1-reauth',
            issuerBaseUrl: 'https://api.fluxer.test/v1',
          );

      // Command B runs in the new epoch and times out, storing its retry nonce.
      final GuildCommandRunResult secondAttempt = await container
          .read(guildCommandRunnerProvider)
          .run(
            channelId: 'c1',
            channelGuildId: 'g1',
            wireText: '/tuck second',
            resolveEmoji: (String text) => text,
          );
      expect(secondAttempt, isA<GuildCommandFailed>());
      expect(capturedNonces, hasLength(2));
      expect(capturedNonces[1], isNot(capturedNonces[0]));

      // Older command A completes cleanly afterwards; B's retry nonce must stay.
      firstRunGate.complete();
      expect(await firstFuture, isA<GuildCommandPosted>());

      final GuildCommandRunResult secondRetry = await container
          .read(guildCommandRunnerProvider)
          .run(
            channelId: 'c1',
            channelGuildId: 'g1',
            wireText: '/tuck second',
            resolveEmoji: (String text) => text,
          );
      expect(secondRetry, isA<GuildCommandPosted>());
      expect(capturedNonces, hasLength(3));
      expect(capturedNonces[2], capturedNonces[1]);
    },
  );

  test(
    'two rapid identical messages sent as different personas (or TTS flags) during preparation produce two POSTs (F-270)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final FluxerDatabase db = openTestDatabase();
      await db.guildDao.upsertServer(
        ServersCompanion.insert(id: 'g1', name: 'Guild 1'),
      );
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(id: 'c1', guildId: 'g1', name: 'general'),
      );
      await db.roleDao.upsertRoles(<RolesCompanion>[
        RolesCompanion.insert(
          id: 'g1',
          guildId: 'g1',
          name: '@everyone',
          permissions: Value(PermissionBits.sendMessages.toString()),
        ),
      ]);
      await db.memberDao.upsertMember(
        MembersCompanion.insert(userId: 'u1', guildId: 'g1'),
      );

      bool pauseNextAccess = false;
      Completer<void> accessReached = Completer<void>();
      Completer<GuildComposerAccess> accessGate =
          Completer<GuildComposerAccess>();
      final List<String?> postedPersonaIds = <String?>[];
      final List<bool?> postedTtsFlags = <bool?>[];

      final _ScriptedSendHttpAdapter adapter = _ScriptedSendHttpAdapter(
        onPost: (int count, RequestOptions options) async {
          final Map<String, dynamic> body =
              options.data as Map<String, dynamic>;
          postedPersonaIds.add(body['persona_id'] as String?);
          postedTtsFlags.add(body['tts'] as bool?);
          return ResponseBody.fromString(
            jsonEncode(
              _serverMessageJson(
                id: 'm-persona-$count',
                authorId: 'u1',
                nonce: body['nonce'] as String?,
                content: body['content'] as String? ?? '',
              ),
            ),
            200,
            headers: <String, List<String>>{
              Headers.contentTypeHeader: <String>['application/json'],
            },
          );
        },
      );

      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapter;
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final ProviderContainer container = _createChatTestContainer(
        db: db,
        dio: dio,
        client: client,
        guildMemberComposerAccessG1: (Ref ref) {
          if (!pauseNextAccess) {
            return Future<GuildComposerAccess>.value(
              GuildComposerAccess.allowed,
            );
          }
          pauseNextAccess = false;
          if (!accessReached.isCompleted) {
            accessReached.complete();
          }
          return accessGate.future;
        },
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u1', issuerBaseUrl: 'https://api.fluxer.test/v1');

      final ChatViewModel chat = container.read(chatViewModelProvider.notifier);
      await chat.switchChannel('c1');

      final int epoch = container.read(forkAuthSessionEpochProvider);
      pauseNextAccess = true;
      final Future<void> firstSend = forkRunWithCapturedSendOrigin(
        (
          channelId: 'c1',
          userId: 'u1',
          sessionEpoch: epoch,
          replyingTo: null,
          replyMentioning: true,
        ),
        () => chat.sendMessage(
          text: 'OK',
          personaData: <String, dynamic>{'id': 'p-1', 'name': 'Alice'},
        ),
      );
      await accessReached.future;

      final Future<void> secondSend = forkRunWithCapturedSendOrigin(
        (
          channelId: 'c1',
          userId: 'u1',
          sessionEpoch: epoch,
          replyingTo: null,
          replyMentioning: true,
        ),
        () => chat.sendMessage(
          text: 'OK',
          personaData: <String, dynamic>{'id': 'p-2', 'name': 'Bob'},
        ),
      );

      accessGate.complete(GuildComposerAccess.allowed);
      await Future.wait(<Future<void>>[firstSend, secondSend]);
      await waitUntil(
        () => postedPersonaIds.length >= 2,
        'both persona sends to POST',
      );
      // Any extra POST would go through fakes only: let it arrive.
      await pumpEventQueue();

      expect(postedPersonaIds, <String?>['p-1', 'p-2']);

      // Same persona but differing TTS flags during preparation also produce 2 POSTs.
      accessReached = Completer<void>();
      accessGate = Completer<GuildComposerAccess>();
      pauseNextAccess = true;
      final Future<void> nonTtsSend = forkRunWithCapturedSendOrigin(
        (
          channelId: 'c1',
          userId: 'u1',
          sessionEpoch: epoch,
          replyingTo: null,
          replyMentioning: true,
        ),
        () => chat.sendMessage(
          text: 'ping',
          personaData: <String, dynamic>{'id': 'p-1', 'name': 'Alice'},
        ),
      );
      await accessReached.future;

      final Future<void> ttsSend = forkRunWithCapturedSendOrigin(
        (
          channelId: 'c1',
          userId: 'u1',
          sessionEpoch: epoch,
          replyingTo: null,
          replyMentioning: true,
        ),
        () => chat.sendMessage(
          text: 'ping',
          tts: true,
          personaData: <String, dynamic>{'id': 'p-1', 'name': 'Alice'},
        ),
      );

      accessGate.complete(GuildComposerAccess.allowed);
      await Future.wait(<Future<void>>[nonTtsSend, ttsSend]);
      await waitUntil(
        () => postedTtsFlags.length >= 4,
        'both TTS-flag sends to POST',
      );
      // Any extra POST would go through fakes only: let it arrive.
      await pumpEventQueue();

      expect(postedTtsFlags.sublist(2), <bool?>[null, true]);
    },
  );

  test(
    'forwardMessage aborts cleanly without toast or disposed-container read when session switches or container disposes during _waitForPersonas (F-272)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues(<String, Object>{});

      Future<void> runScenario({required bool disposeContainer}) async {
        final FluxerDatabase db = openTestDatabase();
        await db.channelDao.upsertChannel(
          ChannelsCompanion.insert(id: 'c1', guildId: '', name: 'dm-1'),
        );
        final _GatedForwardPersonas personas = _GatedForwardPersonas();
        final _ScriptedSendHttpAdapter adapter = _ScriptedSendHttpAdapter(
          onLoadPage: (RequestOptions options) async => ResponseBody.fromString(
            jsonEncode(<Map<String, Object?>>[
              _serverMessageJson(
                id: 'm-src',
                authorId: 'u1',
                content: 'forward source',
              ),
            ]),
            200,
            headers: <String, List<String>>{
              Headers.contentTypeHeader: <String>[Headers.jsonContentType],
            },
          ),
        );
        final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
          ..httpClientAdapter = adapter;
        final FluxerClient client = FluxerClient(
          dio,
          baseUrl: 'https://api.fluxer.test/v1',
        );
        final ProviderContainer container = _createChatTestContainer(
          db: db,
          dio: dio,
          client: client,
          extraOverrides: <Override>[
            myPersonasProvider.overrideWith(() => personas),
            userSettingsViewModelProvider.overrideWith(
              _ForwardTestUserSettings.new,
            ),
          ],
        );
        bool disposed = false;
        addTearDown(() {
          if (!disposed) {
            container.dispose();
          }
        });

        container.read(currentUserIdProvider.notifier).set('u1');
        container
            .read(fluxerAuthTokenProvider.notifier)
            .setToken('tok-u1', issuerBaseUrl: 'https://api.fluxer.test/v1');

        final ChatViewModel chat = container.read(
          chatViewModelProvider.notifier,
        );
        await chat.switchChannel('c1');
        await waitUntil(
          () => container
              .read(chatViewModelProvider)
              .messages
              .any((Message m) => m.id == 'm-src'),
          'the page with the forward source to load',
        );

        final Future<void> forwardFuture = chat.forwardMessage(
          sourceChannelId: 'c1',
          sourceMessageId: 'm-src',
          destinationChannelIds: <String>['c1'],
          forwardAs: const ForwardAs.persona(Persona(id: 'p1', name: 'Alice')),
          comment: 'a:hi',
        );
        await personas.waitReached.future;

        if (disposeContainer) {
          disposed = true;
          container.dispose();
        } else {
          container.read(currentUserIdProvider.notifier).set('u2');
          container.read(forkAuthSessionEpochProvider.notifier).bump();
        }
        personas.finishWith(null);
        await forwardFuture;
        // forwardFuture covers the whole forward; anything it wrongly left
        // running would go through fakes only, so it would have landed by now.
        await pumpEventQueue();

        if (!disposeContainer) {
          expect(container.read(toastProvider), isEmpty);
        }
        expect(
          adapter.requests.where(
            (r) => r.$1 == 'POST' && r.$2.endsWith('/messages'),
          ),
          isEmpty,
        );
      }

      await runScenario(disposeContainer: false);
      await runScenario(disposeContainer: true);
    },
  );

  test(
    'ChatViewModel preserves a replacement draft in state and database when send waits (F-298)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final FluxerDatabase db = openTestDatabase();
      await db.guildDao.upsertServer(
        ServersCompanion.insert(id: 'g1', name: 'Guild 1'),
      );
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(id: 'c1', guildId: 'g1', name: 'general'),
      );
      await db.roleDao.upsertRoles(<RolesCompanion>[
        RolesCompanion.insert(
          id: 'g1',
          guildId: 'g1',
          name: '@everyone',
          permissions: Value(PermissionBits.sendMessages.toString()),
        ),
      ]);
      await db.memberDao.upsertMember(
        MembersCompanion.insert(userId: 'u1', guildId: 'g1'),
      );

      bool pauseNextAccess = false;
      final Completer<void> accessReached = Completer<void>();
      final Completer<GuildComposerAccess> accessGate =
          Completer<GuildComposerAccess>();
      final _ScriptedSendHttpAdapter adapter = _ScriptedSendHttpAdapter(
        onPost: (int count, RequestOptions options) async {
          final Map<String, dynamic> body =
              options.data as Map<String, dynamic>;
          return ResponseBody.fromString(
            jsonEncode(
              _serverMessageJson(
                id: 'm-draft-$count',
                authorId: 'u1',
                nonce: body['nonce'] as String?,
                content: body['content'] as String? ?? '',
              ),
            ),
            200,
            headers: <String, List<String>>{
              Headers.contentTypeHeader: <String>['application/json'],
            },
          );
        },
      );

      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapter;
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final ProviderContainer container = _createChatTestContainer(
        db: db,
        dio: dio,
        client: client,
        guildMemberComposerAccessG1: (Ref ref) {
          if (!pauseNextAccess) {
            return Future<GuildComposerAccess>.value(
              GuildComposerAccess.allowed,
            );
          }
          pauseNextAccess = false;
          if (!accessReached.isCompleted) {
            accessReached.complete();
          }
          return accessGate.future;
        },
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u1', issuerBaseUrl: 'https://api.fluxer.test/v1');

      final ChatViewModel chat = container.read(chatViewModelProvider.notifier);
      await chat.switchChannel('c1');
      chat.updateMessageText('original draft');

      final int epoch = container.read(forkAuthSessionEpochProvider);
      pauseNextAccess = true;
      final Future<void> queuedSend = forkRunWithCapturedSendOrigin((
        channelId: 'c1',
        userId: 'u1',
        sessionEpoch: epoch,
        replyingTo: null,
        replyMentioning: true,
      ), () => chat.sendMessage(text: 'original draft'));
      await accessReached.future;

      chat.updateMessageText('replacement draft');
      // ChatViewModel saves the draft after a 0.4 s debounce.
      await _waitUntilRead(
        () async =>
            (await db.composerDraftDao.getDraft('c1'))?.content ==
            'replacement draft',
        'the debounced save of the replacement draft',
      );
      expect(
        (await db.composerDraftDao.getDraft('c1'))?.content,
        'replacement draft',
      );

      accessGate.complete(GuildComposerAccess.allowed);
      await queuedSend;
      await waitUntil(
        () => adapter.postedJsonBodies.any(
          (Map<String, dynamic> body) => body.containsKey('content'),
        ),
        'the queued send to POST',
      );
      // The rest of the send, and any draft write it makes, goes through fakes
      // and the in-memory database: let it settle.
      await pumpEventQueue();

      final List<Map<String, dynamic>> postedMessages = adapter.postedJsonBodies
          .where((Map<String, dynamic> body) => body.containsKey('content'))
          .toList();
      expect(postedMessages, hasLength(1));
      expect(postedMessages.single['content'], 'original draft');
      expect(
        container.read(chatViewModelProvider).messageText,
        'replacement draft',
      );
      expect(
        (await db.composerDraftDao.getDraft('c1'))?.content,
        'replacement draft',
      );
    },
  );

  test(
    'guildCommandRunner retains attempt nonce across a same-account epoch bump for identical command text (F-268)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final FluxerDatabase db = openTestDatabase();
      await db.guildDao.upsertServer(
        ServersCompanion.insert(id: 'g1', name: 'Guild 1'),
      );
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(id: 'c1', guildId: 'g1', name: 'general'),
      );
      await db.roleDao.upsertRoles(<RolesCompanion>[
        RolesCompanion.insert(
          id: 'g1',
          guildId: 'g1',
          name: '@everyone',
          permissions: Value(PermissionBits.sendMessages.toString()),
        ),
      ]);
      await db.memberDao.upsertMember(
        MembersCompanion.insert(userId: 'u1', guildId: 'g1'),
      );

      final Completer<void> firstRunReached = Completer<void>();
      final Completer<void> firstRunGate = Completer<void>();
      bool pauseNextRun = true;
      bool failNextRun = false;
      final List<String> capturedNonces = <String>[];

      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'));
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final _ScriptedGuildCommandsRepository scriptedRepo =
          _ScriptedGuildCommandsRepository(
            client,
            onListMine: () async => <GuildCommandResponseSchema>[
              GuildCommandResponseSchema.fromJson(<String, Object?>{
                'id': 'cmd-1',
                'guild_id': 'g1',
                'name': 'tuck',
                'description': 'Tucks in',
                'kind': 'basic',
                'input_mode': 'optional',
                'input_type': 'text',
                'input_hint': null,
                'creator_id': '1',
                'created_at': '2026-10-30T00:00:00.000Z',
                'updated_at': '2026-10-30T00:00:00.000Z',
              }),
            ],
            onRun: (String nonce) async {
              capturedNonces.add(nonce);
              if (pauseNextRun) {
                pauseNextRun = false;
                if (!firstRunReached.isCompleted) {
                  firstRunReached.complete();
                }
                await firstRunGate.future;
                return;
              }
              if (failNextRun) {
                failNextRun = false;
                throw DioException(
                  requestOptions: RequestOptions(path: '/commands/cmd-1'),
                  response: Response<Object?>(
                    requestOptions: RequestOptions(path: '/commands/cmd-1'),
                    statusCode: 500,
                  ),
                  type: DioExceptionType.badResponse,
                );
              }
            },
          );

      final ProviderContainer container = _createChatTestContainer(
        db: db,
        dio: dio,
        client: client,
        extraOverrides: <Override>[
          guildCommandsRepositoryProvider.overrideWithValue(scriptedRepo),
          guildCommandsSidebarProvider.overrideWithValue(
            const <({String id, String name})>[(id: 'g1', name: 'Guild 1')],
          ),
        ],
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u1', issuerBaseUrl: 'https://api.fluxer.test/v1');

      final Future<GuildCommandRunResult> epoch0Run = container
          .read(guildCommandRunnerProvider)
          .run(
            channelId: 'c1',
            channelGuildId: 'g1',
            wireText: '/tuck first',
            resolveEmoji: (String text) => text,
          );
      await firstRunReached.future;

      container.read(forkAuthSessionEpochProvider.notifier).bump();
      failNextRun = true;
      final GuildCommandRunResult epoch1Fail = await container
          .read(guildCommandRunnerProvider)
          .run(
            channelId: 'c1',
            channelGuildId: 'g1',
            wireText: '/tuck first',
            resolveEmoji: (String text) => text,
          );
      expect(epoch1Fail, isA<GuildCommandFailed>());

      final GuildCommandRunResult epoch1Retry = await container
          .read(guildCommandRunnerProvider)
          .run(
            channelId: 'c1',
            channelGuildId: 'g1',
            wireText: '/tuck first',
            resolveEmoji: (String text) => text,
          );
      expect(epoch1Retry, isA<GuildCommandPosted>());

      firstRunGate.complete();
      expect(await epoch0Run, isA<GuildCommandPosted>());

      final GuildCommandRunResult fourthFreshRun = await container
          .read(guildCommandRunnerProvider)
          .run(
            channelId: 'c1',
            channelGuildId: 'g1',
            wireText: '/tuck first',
            resolveEmoji: (String text) => text,
          );
      expect(fourthFreshRun, isA<GuildCommandPosted>());
      expect(capturedNonces, hasLength(4));
      expect(capturedNonces[1], capturedNonces[0]);
      expect(capturedNonces[2], capturedNonces[1]);
      expect(capturedNonces[3], isNot(capturedNonces[0]));
    },
  );

  test(
    'Completing a queued send in channel c1 does not cancel channel c2 pending draft save timer (F-315, F-322)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final FluxerDatabase db = openTestDatabase();
      await db.guildDao.upsertServer(
        ServersCompanion.insert(id: 'g1', name: 'Guild 1'),
      );
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(id: 'c1', guildId: 'g1', name: 'general'),
      );
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(id: 'c2', guildId: 'g1', name: 'random'),
      );
      await db.roleDao.upsertRoles(<RolesCompanion>[
        RolesCompanion.insert(
          id: 'g1',
          guildId: 'g1',
          name: '@everyone',
          permissions: Value(PermissionBits.sendMessages.toString()),
        ),
      ]);
      await db.memberDao.upsertMember(
        MembersCompanion.insert(userId: 'u1', guildId: 'g1'),
      );

      bool pauseNextAccess = false;
      final Completer<void> accessReached = Completer<void>();
      final Completer<GuildComposerAccess> accessGate =
          Completer<GuildComposerAccess>();
      final _ScriptedSendHttpAdapter adapter = _ScriptedSendHttpAdapter(
        onPost: (int count, RequestOptions options) async {
          final Map<String, dynamic> body =
              options.data as Map<String, dynamic>;
          return ResponseBody.fromString(
            jsonEncode(
              _serverMessageJson(
                id: 'm-cross-$count',
                authorId: 'u1',
                nonce: body['nonce'] as String?,
                content: body['content'] as String? ?? '',
              ),
            ),
            200,
            headers: <String, List<String>>{
              Headers.contentTypeHeader: <String>['application/json'],
            },
          );
        },
      );

      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapter;
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final ProviderContainer container = _createChatTestContainer(
        db: db,
        dio: dio,
        client: client,
        guildMemberComposerAccessG1: (Ref ref) {
          if (!pauseNextAccess) {
            return Future<GuildComposerAccess>.value(
              GuildComposerAccess.allowed,
            );
          }
          pauseNextAccess = false;
          if (!accessReached.isCompleted) {
            accessReached.complete();
          }
          return accessGate.future;
        },
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u1', issuerBaseUrl: 'https://api.fluxer.test/v1');

      final ChatViewModel chat = container.read(chatViewModelProvider.notifier);
      await chat.switchChannel('c1');
      chat.updateMessageText('c1 outgoing');

      final int epoch = container.read(forkAuthSessionEpochProvider);
      pauseNextAccess = true;
      final Future<void> queuedSend = forkRunWithCapturedSendOrigin((
        channelId: 'c1',
        userId: 'u1',
        sessionEpoch: epoch,
        replyingTo: null,
        replyMentioning: true,
      ), () => chat.sendMessage(text: 'c1 outgoing'));
      await accessReached.future;

      await chat.switchChannel('c2');
      chat.updateMessageText('c2 pending draft');

      accessGate.complete(GuildComposerAccess.allowed);
      await queuedSend;
      // c2's draft is saved by its 0.4 s debounce timer, unless the c1 send
      // cancelled it; the c1 draft delete started before queuedSend completed.
      await _waitUntilRead(
        () async =>
            (await db.composerDraftDao.getDraft('c2'))?.content ==
            'c2 pending draft',
        'the debounced save of the c2 draft',
      );

      expect(await db.composerDraftDao.getDraft('c1'), isNull);
      expect(
        (await db.composerDraftDao.getDraft('c2'))?.content,
        'c2 pending draft',
      );
    },
  );

  test(
    'GuildCommandRunner retires nonce when run succeeds across same-account reauth without overlapping failure so next identical command gets a fresh nonce (F-314, F-323)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final FluxerDatabase db = openTestDatabase();
      await db.guildDao.upsertServer(
        ServersCompanion.insert(id: 'g1', name: 'Guild 1'),
      );
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(id: 'c1', guildId: 'g1', name: 'general'),
      );
      await db.roleDao.upsertRoles(<RolesCompanion>[
        RolesCompanion.insert(
          id: 'g1',
          guildId: 'g1',
          name: '@everyone',
          permissions: Value(PermissionBits.sendMessages.toString()),
        ),
      ]);
      await db.memberDao.upsertMember(
        MembersCompanion.insert(userId: 'u1', guildId: 'g1'),
      );

      final Completer<void> firstRunReached = Completer<void>();
      final Completer<void> firstRunGate = Completer<void>();
      bool pauseNextRun = true;
      final List<String> capturedNonces = <String>[];

      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'));
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final _ScriptedGuildCommandsRepository scriptedRepo =
          _ScriptedGuildCommandsRepository(
            client,
            onListMine: () async => <GuildCommandResponseSchema>[
              GuildCommandResponseSchema.fromJson(<String, Object?>{
                'id': 'cmd-1',
                'guild_id': 'g1',
                'name': 'tuck',
                'description': 'Tucks in',
                'kind': 'basic',
                'input_mode': 'optional',
                'input_type': 'text',
                'input_hint': null,
                'creator_id': '1',
                'created_at': '2026-10-30T00:00:00.000Z',
                'updated_at': '2026-10-30T00:00:00.000Z',
              }),
            ],
            onRun: (String nonce) async {
              capturedNonces.add(nonce);
              if (pauseNextRun) {
                pauseNextRun = false;
                if (!firstRunReached.isCompleted) {
                  firstRunReached.complete();
                }
                await firstRunGate.future;
              }
            },
          );

      final ProviderContainer container = _createChatTestContainer(
        db: db,
        dio: dio,
        client: client,
        extraOverrides: <Override>[
          guildCommandsRepositoryProvider.overrideWithValue(scriptedRepo),
          guildCommandsSidebarProvider.overrideWithValue(
            const <({String id, String name})>[(id: 'g1', name: 'Guild 1')],
          ),
        ],
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u1', issuerBaseUrl: 'https://api.fluxer.test/v1');

      final Future<GuildCommandRunResult> epoch0Run = container
          .read(guildCommandRunnerProvider)
          .run(
            channelId: 'c1',
            channelGuildId: 'g1',
            wireText: '/tuck first',
            resolveEmoji: (String text) => text,
          );
      await firstRunReached.future;

      container.read(forkAuthSessionEpochProvider.notifier).bump();
      firstRunGate.complete();
      expect(await epoch0Run, isA<GuildCommandPosted>());

      final GuildCommandRunResult secondIntentionalRun = await container
          .read(guildCommandRunnerProvider)
          .run(
            channelId: 'c1',
            channelGuildId: 'g1',
            wireText: '/tuck first',
            resolveEmoji: (String text) => text,
          );
      expect(secondIntentionalRun, isA<GuildCommandPosted>());
      expect(capturedNonces, hasLength(2));
      expect(capturedNonces[1], isNot(capturedNonces[0]));
    },
  );

  test(
    'GuildCommandRunner retires nonce on overlapping older success after newer retry failure so next intentional run allocates fresh nonce (F-314)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final FluxerDatabase db = openTestDatabase();
      await db.guildDao.upsertServer(
        ServersCompanion.insert(id: 'g1', name: 'Guild 1'),
      );
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(id: 'c1', guildId: 'g1', name: 'general'),
      );
      await db.roleDao.upsertRoles(<RolesCompanion>[
        RolesCompanion.insert(
          id: 'g1',
          guildId: 'g1',
          name: '@everyone',
          permissions: Value(PermissionBits.sendMessages.toString()),
        ),
      ]);
      await db.memberDao.upsertMember(
        MembersCompanion.insert(userId: 'u1', guildId: 'g1'),
      );

      final Completer<void> firstRunReached = Completer<void>();
      final Completer<void> firstRunGate = Completer<void>();
      bool pauseNextRun = true;
      bool failNextRun = false;
      final List<String> capturedNonces = <String>[];

      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'));
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final _ScriptedGuildCommandsRepository scriptedRepo =
          _ScriptedGuildCommandsRepository(
            client,
            onListMine: () async => <GuildCommandResponseSchema>[
              GuildCommandResponseSchema.fromJson(<String, Object?>{
                'id': 'cmd-1',
                'guild_id': 'g1',
                'name': 'tuck',
                'description': 'Tucks in',
                'kind': 'basic',
                'input_mode': 'optional',
                'input_type': 'text',
                'input_hint': null,
                'creator_id': '1',
                'created_at': '2026-10-30T00:00:00.000Z',
                'updated_at': '2026-10-30T00:00:00.000Z',
              }),
            ],
            onRun: (String nonce) async {
              capturedNonces.add(nonce);
              if (pauseNextRun) {
                pauseNextRun = false;
                if (!firstRunReached.isCompleted) {
                  firstRunReached.complete();
                }
                await firstRunGate.future;
                return;
              }
              if (failNextRun) {
                failNextRun = false;
                throw DioException(
                  requestOptions: RequestOptions(path: '/commands/cmd-1'),
                  response: Response<Object?>(
                    requestOptions: RequestOptions(path: '/commands/cmd-1'),
                    statusCode: 500,
                  ),
                  type: DioExceptionType.badResponse,
                );
              }
            },
          );

      final ProviderContainer container = _createChatTestContainer(
        db: db,
        dio: dio,
        client: client,
        extraOverrides: <Override>[
          guildCommandsRepositoryProvider.overrideWithValue(scriptedRepo),
          guildCommandsSidebarProvider.overrideWithValue(
            const <({String id, String name})>[(id: 'g1', name: 'Guild 1')],
          ),
        ],
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u1', issuerBaseUrl: 'https://api.fluxer.test/v1');

      final Future<GuildCommandRunResult> epoch0Run = container
          .read(guildCommandRunnerProvider)
          .run(
            channelId: 'c1',
            channelGuildId: 'g1',
            wireText: '/tuck first',
            resolveEmoji: (String text) => text,
          );
      await firstRunReached.future;

      container.read(forkAuthSessionEpochProvider.notifier).bump();
      failNextRun = true;
      final GuildCommandRunResult epoch1Fail = await container
          .read(guildCommandRunnerProvider)
          .run(
            channelId: 'c1',
            channelGuildId: 'g1',
            wireText: '/tuck first',
            resolveEmoji: (String text) => text,
          );
      expect(epoch1Fail, isA<GuildCommandFailed>());

      firstRunGate.complete();
      expect(await epoch0Run, isA<GuildCommandPosted>());

      final GuildCommandRunResult freshRun = await container
          .read(guildCommandRunnerProvider)
          .run(
            channelId: 'c1',
            channelGuildId: 'g1',
            wireText: '/tuck first',
            resolveEmoji: (String text) => text,
          );
      expect(freshRun, isA<GuildCommandPosted>());
      expect(capturedNonces, hasLength(3));
      expect(capturedNonces[1], capturedNonces[0]);
      expect(capturedNonces[2], isNot(capturedNonces[0]));
    },
  );

  test(
    'GuildCommandRunner retry blocked in ensureLoaded returns GuildCommandIgnored when joined submission already succeeded (F-325)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final FluxerDatabase db = openTestDatabase();
      await db.guildDao.upsertServer(
        ServersCompanion.insert(id: 'g1', name: 'Guild 1'),
      );
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(id: 'c1', guildId: 'g1', name: 'general'),
      );
      await db.roleDao.upsertRoles(<RolesCompanion>[
        RolesCompanion.insert(
          id: 'g1',
          guildId: 'g1',
          name: '@everyone',
          permissions: Value(PermissionBits.sendMessages.toString()),
        ),
      ]);
      await db.memberDao.upsertMember(
        MembersCompanion.insert(userId: 'u1', guildId: 'g1'),
      );

      final Completer<void> firstRunReached = Completer<void>();
      final Completer<void> firstRunGate = Completer<void>();
      final Completer<void> refreshReached = Completer<void>();
      final Completer<void> refreshGate = Completer<void>();
      final List<String> capturedNonces = <String>[];
      final List<GuildCommandResponseSchema> sampleCommands =
          <GuildCommandResponseSchema>[
            GuildCommandResponseSchema.fromJson(<String, Object?>{
              'id': 'cmd-1',
              'guild_id': 'g1',
              'name': 'tuck',
              'description': 'Tucks in',
              'kind': 'basic',
              'input_mode': 'optional',
              'input_type': 'text',
              'input_hint': null,
              'creator_id': '1',
              'created_at': '2026-10-30T00:00:00.000Z',
              'updated_at': '2026-10-30T00:00:00.000Z',
            }),
          ];

      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'));
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final _ScriptedGuildCommandsRepository scriptedRepo =
          _ScriptedGuildCommandsRepository(
            client,
            onListMine: () async => sampleCommands,
            onListForGuild: (String guildId) async {
              if (!refreshReached.isCompleted) {
                refreshReached.complete();
              }
              await refreshGate.future;
              return sampleCommands;
            },
            onRun: (String nonce) async {
              capturedNonces.add(nonce);
              if (capturedNonces.length == 1) {
                if (!firstRunReached.isCompleted) {
                  firstRunReached.complete();
                }
                await firstRunGate.future;
              }
            },
          );

      final ProviderContainer container = _createChatTestContainer(
        db: db,
        dio: dio,
        client: client,
        extraOverrides: <Override>[
          guildCommandsRepositoryProvider.overrideWithValue(scriptedRepo),
          guildCommandsSidebarProvider.overrideWithValue(
            const <({String id, String name})>[(id: 'g1', name: 'Guild 1')],
          ),
        ],
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u1', issuerBaseUrl: 'https://api.fluxer.test/v1');

      final Future<GuildCommandRunResult> epoch0Run = container
          .read(guildCommandRunnerProvider)
          .run(
            channelId: 'c1',
            channelGuildId: 'g1',
            wireText: '/tuck first',
            resolveEmoji: (String text) => text,
          );
      await firstRunReached.future;

      container.read(forkAuthSessionEpochProvider.notifier).bump();
      container.read(guildCommandsProvider.notifier).markStale('g1');

      final Future<GuildCommandRunResult> epoch1Retry = container
          .read(guildCommandRunnerProvider)
          .run(
            channelId: 'c1',
            channelGuildId: 'g1',
            wireText: '/tuck first',
            resolveEmoji: (String text) => text,
          );
      await refreshReached.future;

      firstRunGate.complete();
      expect(await epoch0Run, isA<GuildCommandPosted>());

      refreshGate.complete();
      expect(await epoch1Retry, isA<GuildCommandIgnored>());
      expect(capturedNonces, hasLength(1));
      expect(scriptedRepo.runCalls, 1);
    },
  );

  test(
    'GuildCommandRunner ignores a second Send press while the first awaits stale guild discovery even if another guild becomes stale (F-332)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final FluxerDatabase db = openTestDatabase();
      await db.guildDao.upsertServer(
        ServersCompanion.insert(id: 'g1', name: 'Guild 1'),
      );
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(id: 'c1', guildId: 'g1', name: 'general'),
      );
      await db.roleDao.upsertRoles(<RolesCompanion>[
        RolesCompanion.insert(
          id: 'g1',
          guildId: 'g1',
          name: '@everyone',
          permissions: Value(PermissionBits.sendMessages.toString()),
        ),
      ]);
      await db.memberDao.upsertMember(
        MembersCompanion.insert(userId: 'u1', guildId: 'g1'),
      );

      final Completer<void> refreshG1Reached = Completer<void>();
      final Completer<void> refreshG1Gate = Completer<void>();
      final Completer<void> refreshG2Gate = Completer<void>();
      final List<GuildCommandResponseSchema> sampleCommands =
          <GuildCommandResponseSchema>[
            GuildCommandResponseSchema.fromJson(<String, Object?>{
              'id': 'cmd-1',
              'guild_id': 'g1',
              'name': 'tuck',
              'description': 'Tucks in',
              'kind': 'basic',
              'input_mode': 'optional',
              'input_type': 'text',
              'input_hint': null,
              'creator_id': '1',
              'created_at': '2026-10-30T00:00:00.000Z',
              'updated_at': '2026-10-30T00:00:00.000Z',
            }),
          ];

      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'));
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final _ScriptedGuildCommandsRepository scriptedRepo =
          _ScriptedGuildCommandsRepository(
            client,
            onListMine: () async => sampleCommands,
            onListForGuild: (String guildId) async {
              if (guildId == 'g1') {
                if (!refreshG1Reached.isCompleted) {
                  refreshG1Reached.complete();
                }
                await refreshG1Gate.future;
                return sampleCommands;
              }
              await refreshG2Gate.future;
              return const <GuildCommandResponseSchema>[];
            },
          );

      final ProviderContainer container = _createChatTestContainer(
        db: db,
        dio: dio,
        client: client,
        extraOverrides: <Override>[
          guildCommandsRepositoryProvider.overrideWithValue(scriptedRepo),
          guildCommandsSidebarProvider.overrideWithValue(
            const <({String id, String name})>[
              (id: 'g1', name: 'Guild 1'),
              (id: 'g2', name: 'Guild 2'),
            ],
          ),
        ],
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u1', issuerBaseUrl: 'https://api.fluxer.test/v1');

      await container.read(guildCommandsProvider.notifier).ensureLoaded();
      container.read(guildCommandsProvider.notifier).markStale('g1');

      final Future<GuildCommandRunResult> firstPress = container
          .read(guildCommandRunnerProvider)
          .run(
            channelId: 'c1',
            channelGuildId: 'g1',
            wireText: '/tuck first',
            resolveEmoji: (String text) => text,
          );
      await refreshG1Reached.future;

      container.read(guildCommandsProvider.notifier).markStale('g2');
      final Future<GuildCommandRunResult> secondPress = container
          .read(guildCommandRunnerProvider)
          .run(
            channelId: 'c1',
            channelGuildId: 'g1',
            wireText: '/tuck first',
            resolveEmoji: (String text) => text,
          );

      refreshG1Gate.complete();
      expect(await firstPress, isA<GuildCommandPosted>());

      refreshG2Gate.complete();
      expect(await secondPress, isA<GuildCommandIgnored>());
      expect(scriptedRepo.runCalls, 1);
    },
  );

  test(
    'GuildCommandRunner suppresses late overlapping retry failure after original dispatch has succeeded (F-333, F-334)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final FluxerDatabase db = openTestDatabase();
      await db.guildDao.upsertServer(
        ServersCompanion.insert(id: 'g1', name: 'Guild 1'),
      );
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(id: 'c1', guildId: 'g1', name: 'general'),
      );
      await db.roleDao.upsertRoles(<RolesCompanion>[
        RolesCompanion.insert(
          id: 'g1',
          guildId: 'g1',
          name: '@everyone',
          permissions: Value(PermissionBits.sendMessages.toString()),
        ),
      ]);
      await db.memberDao.upsertMember(
        MembersCompanion.insert(userId: 'u1', guildId: 'g1'),
      );

      final Completer<void> firstRunReached = Completer<void>();
      final Completer<void> firstRunGate = Completer<void>();
      final Completer<void> retryReached = Completer<void>();
      final Completer<void> retryGate = Completer<void>();
      final List<String> capturedNonces = <String>[];

      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'));
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final _ScriptedGuildCommandsRepository scriptedRepo =
          _ScriptedGuildCommandsRepository(
            client,
            onListMine: () async => <GuildCommandResponseSchema>[
              GuildCommandResponseSchema.fromJson(<String, Object?>{
                'id': 'cmd-1',
                'guild_id': 'g1',
                'name': 'tuck',
                'description': 'Tucks in',
                'kind': 'basic',
                'input_mode': 'optional',
                'input_type': 'text',
                'input_hint': null,
                'creator_id': '1',
                'created_at': '2026-10-30T00:00:00.000Z',
                'updated_at': '2026-10-30T00:00:00.000Z',
              }),
            ],
            onRun: (String nonce) async {
              capturedNonces.add(nonce);
              if (capturedNonces.length == 1) {
                if (!firstRunReached.isCompleted) {
                  firstRunReached.complete();
                }
                await firstRunGate.future;
                return;
              }
              if (capturedNonces.length == 2) {
                if (!retryReached.isCompleted) {
                  retryReached.complete();
                }
                await retryGate.future;
              }
            },
          );

      final ProviderContainer container = _createChatTestContainer(
        db: db,
        dio: dio,
        client: client,
        extraOverrides: <Override>[
          guildCommandsRepositoryProvider.overrideWithValue(scriptedRepo),
          guildCommandsSidebarProvider.overrideWithValue(
            const <({String id, String name})>[(id: 'g1', name: 'Guild 1')],
          ),
        ],
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u1', issuerBaseUrl: 'https://api.fluxer.test/v1');

      final Future<GuildCommandRunResult> epoch0Run = container
          .read(guildCommandRunnerProvider)
          .run(
            channelId: 'c1',
            channelGuildId: 'g1',
            wireText: '/tuck first',
            resolveEmoji: (String text) => text,
          );
      await firstRunReached.future;

      container.read(forkAuthSessionEpochProvider.notifier).bump();
      final Future<GuildCommandRunResult> epoch1Retry = container
          .read(guildCommandRunnerProvider)
          .run(
            channelId: 'c1',
            channelGuildId: 'g1',
            wireText: '/tuck first',
            resolveEmoji: (String text) => text,
          );
      await retryReached.future;

      firstRunGate.complete();
      expect(await epoch0Run, isA<GuildCommandPosted>());

      retryGate.completeError(
        DioException(
          requestOptions: RequestOptions(path: '/commands/cmd-1'),
          response: Response<Object?>(
            requestOptions: RequestOptions(path: '/commands/cmd-1'),
            statusCode: 500,
          ),
          type: DioExceptionType.badResponse,
        ),
      );
      expect(await epoch1Retry, isA<GuildCommandIgnored>());

      final GuildCommandRunResult nextIntentionalRun = await container
          .read(guildCommandRunnerProvider)
          .run(
            channelId: 'c1',
            channelGuildId: 'g1',
            wireText: '/tuck first',
            resolveEmoji: (String text) => text,
          );
      expect(nextIntentionalRun, isA<GuildCommandPosted>());
      expect(capturedNonces, hasLength(3));
      expect(capturedNonces[1], capturedNonces[0]);
      expect(capturedNonces[2], isNot(capturedNonces[0]));
    },
  );

  test(
    'GuildCommandRunner preserves retry nonce across unknown command and multiline input checks (F-332)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final FluxerDatabase db = openTestDatabase();
      await db.guildDao.upsertServer(
        ServersCompanion.insert(id: 'g1', name: 'Guild 1'),
      );
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(id: 'c1', guildId: 'g1', name: 'general'),
      );
      await db.roleDao.upsertRoles(<RolesCompanion>[
        RolesCompanion.insert(
          id: 'g1',
          guildId: 'g1',
          name: '@everyone',
          permissions: Value(PermissionBits.sendMessages.toString()),
        ),
      ]);
      await db.memberDao.upsertMember(
        MembersCompanion.insert(userId: 'u1', guildId: 'g1'),
      );

      bool failNextRun = true;
      final List<String> capturedNonces = <String>[];
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'));
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final _ScriptedGuildCommandsRepository scriptedRepo =
          _ScriptedGuildCommandsRepository(
            client,
            onListMine: () async => <GuildCommandResponseSchema>[
              GuildCommandResponseSchema.fromJson(<String, Object?>{
                'id': 'cmd-1',
                'guild_id': 'g1',
                'name': 'tuck',
                'description': 'Tucks in',
                'kind': 'basic',
                'input_mode': 'optional',
                'input_type': 'text',
                'input_hint': null,
                'creator_id': '1',
                'created_at': '2026-10-30T00:00:00.000Z',
                'updated_at': '2026-10-30T00:00:00.000Z',
              }),
            ],
            onRun: (String nonce) async {
              capturedNonces.add(nonce);
              if (failNextRun) {
                failNextRun = false;
                throw DioException(
                  requestOptions: RequestOptions(path: '/commands/cmd-1'),
                  response: Response<Object?>(
                    requestOptions: RequestOptions(path: '/commands/cmd-1'),
                    statusCode: 500,
                  ),
                  type: DioExceptionType.badResponse,
                );
              }
            },
          );

      final ProviderContainer container = _createChatTestContainer(
        db: db,
        dio: dio,
        client: client,
        extraOverrides: <Override>[
          guildCommandsRepositoryProvider.overrideWithValue(scriptedRepo),
          guildCommandsSidebarProvider.overrideWithValue(
            const <({String id, String name})>[(id: 'g1', name: 'Guild 1')],
          ),
        ],
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u1', issuerBaseUrl: 'https://api.fluxer.test/v1');

      final GuildCommandRunResult initialFail = await container
          .read(guildCommandRunnerProvider)
          .run(
            channelId: 'c1',
            channelGuildId: 'g1',
            wireText: '/tuck first',
            resolveEmoji: (String text) => text,
          );
      expect(initialFail, isA<GuildCommandFailed>());

      final GuildCommandRunResult unknownResult = await container
          .read(guildCommandRunnerProvider)
          .run(
            channelId: 'c1',
            channelGuildId: 'g1',
            wireText: '/nosuch hi',
            resolveEmoji: (String text) => text,
          );
      expect(unknownResult, isA<GuildCommandNotACommand>());

      final GuildCommandRunResult multilineResult = await container
          .read(guildCommandRunnerProvider)
          .run(
            channelId: 'c1',
            channelGuildId: 'g1',
            wireText: '/tuck a\nb',
            resolveEmoji: (String text) => text,
          );
      expect(multilineResult, isA<GuildCommandNeedsOneLine>());

      final GuildCommandRunResult retrySuccess = await container
          .read(guildCommandRunnerProvider)
          .run(
            channelId: 'c1',
            channelGuildId: 'g1',
            wireText: '/tuck first',
            resolveEmoji: (String text) => text,
          );
      expect(retrySuccess, isA<GuildCommandPosted>());
      expect(capturedNonces, hasLength(2));
      expect(capturedNonces[1], capturedNonces[0]);
    },
  );

  test(
    'GuildCommandRunner returns GuildCommandNotACommand for unregistered slash text while a command POST is in flight (F-335, F-336)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final FluxerDatabase db = openTestDatabase();
      await db.guildDao.upsertServer(
        ServersCompanion.insert(id: 'g1', name: 'Guild 1'),
      );
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(id: 'c1', guildId: 'g1', name: 'general'),
      );
      await db.roleDao.upsertRoles(<RolesCompanion>[
        RolesCompanion.insert(
          id: 'g1',
          guildId: 'g1',
          name: '@everyone',
          permissions: Value(PermissionBits.sendMessages.toString()),
        ),
      ]);
      await db.memberDao.upsertMember(
        MembersCompanion.insert(userId: 'u1', guildId: 'g1'),
      );

      final Completer<void> firstRunReached = Completer<void>();
      final Completer<void> firstRunGate = Completer<void>();
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'));
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final _ScriptedGuildCommandsRepository scriptedRepo =
          _ScriptedGuildCommandsRepository(
            client,
            onListMine: () async => <GuildCommandResponseSchema>[
              GuildCommandResponseSchema.fromJson(<String, Object?>{
                'id': 'cmd-1',
                'guild_id': 'g1',
                'name': 'tuck',
                'description': 'Tucks in',
                'kind': 'basic',
                'input_mode': 'optional',
                'input_type': 'text',
                'input_hint': null,
                'creator_id': '1',
                'created_at': '2026-10-30T00:00:00.000Z',
                'updated_at': '2026-10-30T00:00:00.000Z',
              }),
            ],
            onRun: (String nonce) async {
              if (!firstRunReached.isCompleted) {
                firstRunReached.complete();
              }
              await firstRunGate.future;
            },
          );

      final ProviderContainer container = _createChatTestContainer(
        db: db,
        dio: dio,
        client: client,
        extraOverrides: <Override>[
          guildCommandsRepositoryProvider.overrideWithValue(scriptedRepo),
          guildCommandsSidebarProvider.overrideWithValue(
            const <({String id, String name})>[(id: 'g1', name: 'Guild 1')],
          ),
        ],
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u1', issuerBaseUrl: 'https://api.fluxer.test/v1');

      final Future<GuildCommandRunResult> pendingCommand = container
          .read(guildCommandRunnerProvider)
          .run(
            channelId: 'c1',
            channelGuildId: 'g1',
            wireText: '/tuck first',
            resolveEmoji: (String text) => text,
          );
      await firstRunReached.future;

      final GuildCommandRunResult unregisteredResult = await container
          .read(guildCommandRunnerProvider)
          .run(
            channelId: 'c1',
            channelGuildId: 'g1',
            wireText: '/nosuch hi',
            resolveEmoji: (String text) => text,
          );
      expect(unregisteredResult, isA<GuildCommandNotACommand>());

      final GuildCommandRunResult duplicateCommandResult = await container
          .read(guildCommandRunnerProvider)
          .run(
            channelId: 'c1',
            channelGuildId: 'g1',
            wireText: '/tuck second',
            resolveEmoji: (String text) => text,
          );
      expect(duplicateCommandResult, isA<GuildCommandIgnored>());

      firstRunGate.complete();
      expect(await pendingCommand, isA<GuildCommandPosted>());
      expect(scriptedRepo.runCalls, 1);
    },
  );

  test(
    'GuildCommandRunner ignores a recognized command submitted during a pending POST even if the POST finishes before stale guild discovery completes (F-337, F-338)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final FluxerDatabase db = openTestDatabase();
      await db.guildDao.upsertServer(
        ServersCompanion.insert(id: 'g1', name: 'Guild 1'),
      );
      await db.channelDao.upsertChannel(
        ChannelsCompanion.insert(id: 'c1', guildId: 'g1', name: 'general'),
      );
      await db.roleDao.upsertRoles(<RolesCompanion>[
        RolesCompanion.insert(
          id: 'g1',
          guildId: 'g1',
          name: '@everyone',
          permissions: Value(PermissionBits.sendMessages.toString()),
        ),
      ]);
      await db.memberDao.upsertMember(
        MembersCompanion.insert(userId: 'u1', guildId: 'g1'),
      );

      final Completer<void> firstRunReached = Completer<void>();
      final Completer<void> firstRunGate = Completer<void>();
      final Completer<void> refreshReached = Completer<void>();
      final Completer<void> refreshGate = Completer<void>();
      final List<GuildCommandResponseSchema> sampleCommands =
          <GuildCommandResponseSchema>[
            GuildCommandResponseSchema.fromJson(<String, Object?>{
              'id': 'cmd-1',
              'guild_id': 'g1',
              'name': 'tuck',
              'description': 'Tucks in',
              'kind': 'basic',
              'input_mode': 'optional',
              'input_type': 'text',
              'input_hint': null,
              'creator_id': '1',
              'created_at': '2026-10-30T00:00:00.000Z',
              'updated_at': '2026-10-30T00:00:00.000Z',
            }),
          ];

      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'));
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final _ScriptedGuildCommandsRepository scriptedRepo =
          _ScriptedGuildCommandsRepository(
            client,
            onListMine: () async => sampleCommands,
            onListForGuild: (String guildId) async {
              if (!refreshReached.isCompleted) {
                refreshReached.complete();
              }
              await refreshGate.future;
              return sampleCommands;
            },
            onRun: (String nonce) async {
              if (!firstRunReached.isCompleted) {
                firstRunReached.complete();
              }
              await firstRunGate.future;
            },
          );

      final ProviderContainer container = _createChatTestContainer(
        db: db,
        dio: dio,
        client: client,
        extraOverrides: <Override>[
          guildCommandsRepositoryProvider.overrideWithValue(scriptedRepo),
          guildCommandsSidebarProvider.overrideWithValue(
            const <({String id, String name})>[(id: 'g1', name: 'Guild 1')],
          ),
        ],
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u1', issuerBaseUrl: 'https://api.fluxer.test/v1');

      final Future<GuildCommandRunResult> firstPost = container
          .read(guildCommandRunnerProvider)
          .run(
            channelId: 'c1',
            channelGuildId: 'g1',
            wireText: '/tuck first',
            resolveEmoji: (String text) => text,
          );
      await firstRunReached.future;

      container.read(guildCommandsProvider.notifier).markStale('g1');
      final Future<GuildCommandRunResult> secondAttempt = container
          .read(guildCommandRunnerProvider)
          .run(
            channelId: 'c1',
            channelGuildId: 'g1',
            wireText: '/tuck  first',
            resolveEmoji: (String text) => text,
          );
      final Future<GuildCommandRunResult> unregisteredDuringPendingPost =
          container
              .read(guildCommandRunnerProvider)
              .run(
                channelId: 'c1',
                channelGuildId: 'g1',
                wireText: '/nosuch hi',
                resolveEmoji: (String text) => text,
              );
      await refreshReached.future;

      firstRunGate.complete();
      expect(await firstPost, isA<GuildCommandPosted>());

      refreshGate.complete();
      expect(await secondAttempt, isA<GuildCommandIgnored>());
      expect(
        await unregisteredDuringPendingPost,
        isA<GuildCommandNotACommand>(),
      );
      expect(scriptedRepo.runCalls, 1);
    },
  );
}

/// Pumps until [done] holds, letting real I/O such as temp file deletes finish
/// between pumps, and fails with [what] after 10 s. Each pump advances the fake
/// clock by [step].
Future<void> _pumpUntil(
  WidgetTester tester,
  bool Function() done,
  String what, {
  Duration? step,
}) async {
  final Stopwatch waited = Stopwatch()..start();
  await tester.pump(step);
  while (!done()) {
    if (waited.elapsed > const Duration(seconds: 10)) {
      fail('Timed out waiting for $what');
    }
    await tester.runAsync(pumpEventQueue);
    await tester.pump(step);
  }
}

/// Like [waitUntil], for a condition that has to be read asynchronously, such
/// as a database row.
Future<void> _waitUntilRead(Future<bool> Function() done, String what) {
  bool lastRead = false;
  Future<void>? reading;
  return waitUntil(() {
    reading ??= done().then((bool value) {
      lastRead = value;
      reading = null;
    });
    return lastRead;
  }, what);
}

/// Runs [body] in a zone that adds the duration of each timer it starts to
/// [fired] once that timer has run, so a test can wait for a real delay in the
/// code under test (such as a 429 retry delay) to pass instead of sleeping.
T _runRecordingFiredTimers<T>(List<Duration> fired, T Function() body) =>
    runZoned<T>(
      body,
      zoneSpecification: ZoneSpecification(
        createTimer:
            (
              Zone self,
              ZoneDelegate parent,
              Zone zone,
              Duration duration,
              void Function() callback,
            ) => parent.createTimer(zone, duration, () {
              callback();
              fired.add(duration);
            }),
      ),
    );

ProviderContainer _createChatTestContainer({
  required FluxerDatabase db,
  required Dio dio,
  required FluxerClient client,
  Future<GuildComposerAccess> Function(Ref ref)? guildMemberComposerAccessG1,
  List<Override> extraOverrides = const <Override>[],
}) {
  final ProviderContainer container = ProviderContainer(
    overrides: [
      instanceRuntimeConfigOverride(
        const InstanceRuntimeConfig(
          productName: InstanceConstants.defaultProductName,
          selfHosted: false,
          stripeEnabled: true,
          emailsEnabled: true,
          voiceEnabled: true,
          presignedAttachmentUploads: false,
          gifEnabled: true,
          blueskyEnabled: true,
          gifAttributionRequired: false,
          singleCommunity: false,
          directMessagesDisabled: false,
          registrationClosed: false,
          adminRegistrationUrlsEnabled: false,
          collectDateOfBirth: true,
        ),
      ),
      maxAttachmentFileBytesProvider.overrideWithValue(25 * 1024 * 1024),
      advancedPreferencesProvider.overrideWithValue(
        const AdvancedPreferencesState(preuploadMessageAttachments: false),
      ),
      fluxerDatabaseProvider.overrideWithValue(db),
      appUiForegroundProvider.overrideWithValue(true),
      fluxerDioProvider.overrideWithValue(dio),
      fluxerClientProvider.overrideWithValue(client),
      currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
      fluxerAuthTokenProvider.overrideWith(_MutableAuthToken.new),
      ackBatcherProvider.overrideWith((Ref ref) {
        final AckBatcher batcher = AckBatcher(
          client: client,
          batchDelay: Duration.zero,
        );
        ref.onDispose(() {
          unawaited(batcher.dispose());
        });
        return batcher;
      }),
      guildMemberHydrationServiceProvider.overrideWithValue(
        NoopGuildMemberHydrationService(database: db),
      ),
      if (guildMemberComposerAccessG1 != null)
        guildMemberComposerAccessProvider(
          'g1',
        ).overrideWith(guildMemberComposerAccessG1),
      ...extraOverrides,
    ],
  );
  dio.interceptors.add(
    SessionAuthInterceptor(
      readToken: () => container.read(fluxerAuthTokenProvider),
      readCurrentUserId: () => container.read(currentUserIdProvider),
      readSessionEpoch: () => container.read(forkAuthSessionEpochProvider),
    ),
  );
  return container;
}

Map<String, Object?> _serverMessageJson({
  required String id,
  required String authorId,
  String? nonce,
  String content = '',
}) => <String, Object?>{
  'id': id,
  'channel_id': 'c1',
  'author': <String, Object?>{
    'id': authorId,
    'username': authorId,
    'discriminator': '0001',
    'global_name': null,
    'avatar': null,
    'avatar_color': null,
    'flags': 0,
  },
  'type': 0,
  'flags': 0,
  'tts': false,
  'content': content,
  'nonce': ?nonce,
  'timestamp': DateTime.utc(2026, 11, 27, 12).toIso8601String(),
  'pinned': false,
  'mention_everyone': false,
  'mentions': <Object?>[],
  'mention_roles': <Object?>[],
};

class _ScriptedSendHttpAdapter implements HttpClientAdapter {
  _ScriptedSendHttpAdapter({
    this.onPost,
    this.onListMessages,
    this.onLoadPage,
    this.onFetchMessage,
  });

  final Future<ResponseBody> Function(int count, RequestOptions options)?
  onPost;
  final Future<ResponseBody> Function()? onListMessages;
  final Future<ResponseBody> Function(RequestOptions options)? onLoadPage;
  final Future<ResponseBody> Function(String messageId)? onFetchMessage;
  int _postCount = 0;
  final List<(String method, String path, String? auth)> requests =
      <(String method, String path, String? auth)>[];
  final List<Map<String, dynamic>> postedJsonBodies = <Map<String, dynamic>>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final String? auth = options.headers['Authorization'] as String?;
    requests.add((options.method, options.path, auth));
    final List<int> bodyBytes = requestStream == null
        ? const <int>[]
        : await requestStream.expand((Uint8List chunk) => chunk).toList();
    if (options.method == 'POST' && bodyBytes.isNotEmpty) {
      try {
        final Object? decoded = jsonDecode(utf8.decode(bodyBytes));
        if (decoded is Map<String, dynamic>) {
          postedJsonBodies.add(decoded);
        }
      } on Object catch (_) {}
    }
    if (options.method == 'POST' && options.path.endsWith('/messages')) {
      _postCount++;
      if (onPost != null) {
        return await onPost!(_postCount, options);
      }
      return ResponseBody.fromString('{"message": "unexpected post"}', 500);
    }
    if (options.method == 'GET' && options.path.endsWith('/messages')) {
      if (options.queryParameters.containsKey('after') &&
          onListMessages != null) {
        return await onListMessages!();
      }
      if (!options.queryParameters.containsKey('after') && onLoadPage != null) {
        return await onLoadPage!(options);
      }
      return ResponseBody.fromString(
        '[]',
        200,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    }
    if (options.method == 'GET' && options.path.contains('/messages/')) {
      final String messageId = options.path.split('/').last;
      if (onFetchMessage != null) {
        return await onFetchMessage!(messageId);
      }
    }
    return ResponseBody.fromString(
      '{}',
      404,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _ScriptedAudioRecorder extends Fake implements AudioRecorder {
  _ScriptedAudioRecorder({
    required this.throwOnStop,
    required this.pcmByteFill,
    this.cancelReached,
    this.cancelGate,
  });

  final bool throwOnStop;
  final int pcmByteFill;
  Completer<void>? cancelReached;
  Completer<void>? cancelGate;
  bool active = false;
  int startStreamCalls = 0;
  int stopCalls = 0;
  int cancelCalls = 0;
  int disposeCalls = 0;
  void Function(RecordConfig config)? onConfigChanged;

  @override
  Future<void> setOnConfigChanged(
    void Function(RecordConfig config)? callback,
  ) async {
    onConfigChanged = callback;
  }

  @override
  Future<Stream<Uint8List>> startStream(RecordConfig config) async {
    startStreamCalls++;
    active = true;
    return Stream<Uint8List>.fromIterable(<Uint8List>[
      Uint8List.fromList(List<int>.filled(1280, pcmByteFill)),
    ]);
  }

  @override
  Future<String?> stop() async {
    stopCalls++;
    if (throwOnStop) {
      throw StateError('recorder stop failed');
    }
    active = false;
    return null;
  }

  @override
  Future<bool> isRecording() async => active;

  @override
  Future<void> cancel() async {
    cancelCalls++;
    final Completer<void>? reached = cancelReached;
    final Completer<void>? gate = cancelGate;
    if (reached != null && !reached.isCompleted) {
      cancelReached = null;
      cancelGate = null;
      reached.complete();
      if (gate != null) {
        await gate.future;
      }
    }
    active = false;
  }

  @override
  Future<void> dispose() async {
    disposeCalls++;
    active = false;
  }
}

class _ScriptedGuildCommandsRepository extends GuildCommandsRepository {
  _ScriptedGuildCommandsRepository(
    super._client, {
    required this.onListMine,
    this.onListForGuild,
    this.onRun,
  });

  final Future<List<GuildCommandResponseSchema>> Function() onListMine;
  final Future<List<GuildCommandResponseSchema>> Function(String guildId)?
  onListForGuild;
  final Future<void> Function(String nonce)? onRun;
  int runCalls = 0;

  @override
  Future<List<GuildCommandResponseSchema>> listMine() => onListMine();

  @override
  Future<List<GuildCommandResponseSchema>> listForGuild(String guildId) =>
      onListForGuild != null ? onListForGuild!(guildId) : onListMine();

  @override
  Future<void> run({
    required String channelId,
    required String commandId,
    required String input,
    required String? personaId,
    required String nonce,
  }) async {
    runCalls++;
    if (onRun != null) {
      await onRun!(nonce);
    }
  }
}

class _GatedMessageDao extends MessageDao {
  _GatedMessageDao(super.attachedDatabase);

  String? gateNextSnapshotForId;
  Completer<void> snapshotReached = Completer<void>();
  Completer<void> snapshotGate = Completer<void>();

  @override
  Future<Map<MessageKey, MessageTranslationSnapshot>> getTranslationSnapshots(
    List<MessageKey> keys,
  ) async {
    final Map<MessageKey, MessageTranslationSnapshot> result = await super
        .getTranslationSnapshots(keys);
    final String? gatedId = gateNextSnapshotForId;
    if (gatedId != null && keys.any((MessageKey k) => k.id == gatedId)) {
      gateNextSnapshotForId = null;
      if (!snapshotReached.isCompleted) {
        snapshotReached.complete();
      }
      await snapshotGate.future;
    }
    return result;
  }
}

class _GatedMessageDatabase extends FluxerDatabase {
  _GatedMessageDatabase() : super.forTesting(NativeDatabase.memory());

  late final _GatedMessageDao gatedMessageDao = _GatedMessageDao(this);

  @override
  MessageDao get messageDao => gatedMessageDao;
}

class _GatedForwardPersonas extends MyPersonasNotifier {
  final Completer<List<Persona>?> _loadCompleter = Completer<List<Persona>?>();
  final Completer<void> waitReached = Completer<void>();

  @override
  AsyncValue<List<Persona>> build() =>
      const AsyncValue<List<Persona>>.loading();

  @override
  bool get hadPersonas => true;

  @override
  List<PersonaTag> get knownTags => const <PersonaTag>[
    PersonaTag(prefix: 'a:', suffix: ''),
  ];

  @override
  Future<List<Persona>?> whenLoaded({
    Duration timeout = const Duration(seconds: 5),
  }) {
    if (!waitReached.isCompleted) {
      waitReached.complete();
    }
    return _loadCompleter.future;
  }

  void finishWith(List<Persona>? result) {
    if (result != null) {
      state = AsyncValue<List<Persona>>.data(result);
    }
    if (!_loadCompleter.isCompleted) {
      _loadCompleter.complete(result);
    }
  }
}

class _ForwardTestUserSettings extends UserSettingsViewModel {
  @override
  UserSettingsViewState build() => const UserSettingsViewState(
    userId: 'u1',
    username: 'tester',
    displayName: 'Tester',
    discriminator: '0001',
    avatar: null,
    avatarColor: null,
    memberSince: null,
    status: 'online',
    messageDisplayCompact: false,
    developerMode: false,
    trustedDomains: <String>[],
  );
}
