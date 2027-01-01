// Fork: regression test proving ShareMediaSender captures ProviderContainer
// before awaiting so dismissing ShareMediaSheet mid-send does not fail on an
// unmounted WidgetRef (tyne-chat/tyne#955).

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/api/fluxer_client_provider.dart';
import 'package:fluxer_app/core/api/fork_session_request_guard.dart';
import 'package:fluxer_app/core/api/session_auth_interceptor.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart'
    show ChannelsCompanion, FluxerDatabase;
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/chat/data/attachment_upload_client.dart';
import 'package:fluxer_app/features/chat/data/message_repository.dart';
import 'package:fluxer_app/features/chat/data/prepared_attachments.dart';
import 'package:fluxer_app/features/chat/domain/cloud_composer_attachments.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/domain/pending_attachment.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_providers.dart';
import 'package:fluxer_app/features/chat/providers/messages/upload_sessions_provider.dart';
import 'package:fluxer_app/features/chat/providers/slowmode/immunity_provider.dart';
import 'package:fluxer_app/features/chat/providers/slowmode/slowmode_tracker.dart';
import 'package:fluxer_app/features/chat/providers/upload/attachment_upload_client_provider.dart';
import 'package:fluxer_app/features/chat/providers/upload/cloud_upload_controller.dart';
import 'package:fluxer_app/features/chat/providers/upload/user_upload_limits_provider.dart';
import 'package:fluxer_app/features/chat/services/share_media_sender.dart';
import 'package:fluxer_app/features/chat/utils/attachments/file_upload_validator.dart';
import 'package:fluxer_app/features/chat/utils/composer/upload_file.dart';
import 'package:fluxer_app/features/settings/providers/preferences/advanced_preferences_provider.dart';
import 'package:fluxer_app/l10n_fork/fork_localizations_x.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_dart/export.dart';

import '../../../fork_support/wait_until.dart';
import '../../../helpers/instance_runtime_config_override.dart';
import '../../../helpers/open_test_database.dart';
import '../../../helpers/test_l10n.dart';

class _RecordingMessageRepository extends Fake implements MessageRepository {
  _RecordingMessageRepository({
    this.sendGate,
    this.sendReached,
    this.sendError,
  });

  final Completer<void>? sendGate;
  final Completer<void>? sendReached;
  final Exception? sendError;
  final List<(String, String)> sent = <(String, String)>[];

  @override
  Future<Message> sendMessage({
    required String channelId,
    required String content,
    String? replyToId,
    bool replyMention = true,
    String? clientNonce,
    List<String> stickerIds = const <String>[],
    String? favoriteItemId,
    List<dynamic>? attachmentMetadata,
    List<dynamic>? attachmentFiles,
    int? messageFlags,
    bool tts = false,
    dynamic poll,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    Map<String, dynamic>? personaData,
  }) async {
    if (sendReached != null && !sendReached!.isCompleted) {
      sendReached!.complete();
    }
    if (sendGate != null) {
      await sendGate!.future;
    }
    if (sendError != null) {
      throw sendError!;
    }
    sent.add((channelId, content));
    return Message(
      id: 'm1',
      channelId: channelId,
      authorId: 'u1',
      authorName: 'User',
      content: content,
      timestamp: DateTime.utc(2026, 11, 27, 12),
    );
  }
}

class _GatedXFile extends XFile {
  _GatedXFile({required this.bytes, required this.gate, required this.reached})
    : super(
        'nonexistent_staged_photo.jpg',
        name: 'staged_photo.jpg',
        mimeType: 'image/jpeg',
      );

  final Uint8List bytes;
  final Completer<void> gate;
  final Completer<void> reached;

  @override
  Future<int> length() async => bytes.length;

  @override
  Future<Uint8List> readAsBytes() async {
    if (!reached.isCompleted) {
      reached.complete();
    }
    await gate.future;
    return bytes;
  }

  @override
  Stream<Uint8List> openRead([int? start, int? end]) =>
      Stream<Uint8List>.value(bytes);
}

Future<void> _pumpUntil(WidgetTester tester, bool Function() isDone) =>
    pumpUntil(tester, isDone, 'the share to finish');

class _MutableCurrentUserId extends CurrentUserId {
  void clear() {
    state = null;
  }
}

class _SlowmodeTracker extends SlowmodeTracker {
  @override
  Map<String, int> build() => const <String, int>{};
}

class _FakeCloudUploadController extends CloudUploadController {
  _FakeCloudUploadController({this.prepareGate, this.prepareReached});

  final Completer<void>? prepareGate;
  final Completer<void>? prepareReached;
  final List<String> cancelledNonces = <String>[];
  final List<String> removedNonces = <String>[];
  final List<(int id, ComposerUploadFile file)> _files =
      <(int id, ComposerUploadFile file)>[];
  int _nextId = 1;

  @override
  CloudComposerAttachments build(String accountUserId, String channelId) =>
      CloudComposerAttachments.empty;

  @override
  Future<FileUploadValidationResult> addFiles(
    List<ComposerUploadFile> files,
  ) async {
    final (FileUploadValidationResult validation, List<int> _) =
        await forkAddFilesReturningIds(files);
    return validation;
  }

  @override
  Future<(FileUploadValidationResult, List<int>)> forkAddFilesReturningIds(
    List<ComposerUploadFile> files, {
    int? forkSessionEpoch,
    List<int>? liveCreatedIdsOut,
  }) async {
    final List<int> addedIds = <int>[];
    for (final ComposerUploadFile f in files) {
      final int id = _nextId++;
      _files.add((id, f));
      addedIds.add(id);
      liveCreatedIdsOut?.add(id);
    }
    return (const FileUploadValidationResult.success(), addedIds);
  }

  @override
  Future<void> removeAttachment(int attachmentId) async {
    _files.removeWhere(
      ((int id, ComposerUploadFile file) e) => e.$1 == attachmentId,
    );
  }

  @override
  List<PendingAttachment> claimForMessage(String nonce) =>
      forkClaimAttachmentsByIds(
        nonce,
        _files.map(((int id, ComposerUploadFile file) e) => e.$1).toList(),
      );

  @override
  List<PendingAttachment> forkClaimAttachmentsByIds(
    String nonce,
    List<int> attachmentIds,
  ) {
    final Set<int> idSet = attachmentIds.toSet();
    final List<PendingAttachment> claimed = <PendingAttachment>[];
    for (final (int id, ComposerUploadFile f) in _files) {
      if (idSet.contains(id)) {
        claimed.add(
          PendingAttachment(
            id: id,
            channelId: 'c1',
            file: f.file,
            filename: 'photo.jpg',
            size: 4,
            contentType: 'image/jpeg',
            status: PendingAttachmentStatus.pending,
            uploadProgress: 1,
          ),
        );
      }
    }
    return claimed;
  }

  @override
  Future<PreparedAttachments> prepareSessionForSend({
    required String nonce,
    required bool favoritePayload,
    int? forkSessionEpoch,
  }) async {
    if (prepareReached != null && !prepareReached!.isCompleted) {
      prepareReached!.complete();
    }
    if (prepareGate != null) {
      await prepareGate!.future;
    }
    return PreparedAttachments(
      attachmentFiles: <XFile>[
        for (final (int _, ComposerUploadFile f) in _files) f.file,
      ],
    );
  }

  @override
  void cancelMessageUpload(String nonce) {
    cancelledNonces.add(nonce);
  }

  @override
  void removeMessageUpload(String nonce) {
    removedNonces.add(nonce);
  }
}

class _CapturingHttpAdapter implements HttpClientAdapter {
  final List<(String method, String path, String? auth)> requests =
      <(String method, String path, String? auth)>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add((
      options.method,
      options.path,
      options.headers['Authorization'] as String?,
    ));
    await requestStream?.drain<void>();
    if (!options.path.endsWith('/messages')) {
      return ResponseBody.fromString(
        jsonEncode(<String, Object?>{'message': 'not mocked'}),
        400,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>['application/json'],
        },
      );
    }
    return ResponseBody.fromString(
      jsonEncode(<String, Object?>{
        'id': 'm-live',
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
        'content': 'ok',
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

class _PausedLengthFile implements File {
  _PausedLengthFile({
    required this.inner,
    required this.reached,
    required this.gate,
  });

  final File inner;
  final Completer<void> reached;
  final Completer<void> gate;

  @override
  Future<int> length() async {
    if (!reached.isCompleted) {
      reached.complete();
    }
    await gate.future;
    return inner.lengthSync();
  }

  @override
  Stream<List<int>> openRead([int? start, int? end]) {
    final Uint8List bytes = inner.readAsBytesSync();
    return Stream<List<int>>.value(bytes.sublist(start ?? 0, end));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => _forwardToInner(invocation);

  dynamic _forwardToInner(Invocation invocation) {
    if (invocation.memberName == #path) {
      return inner.path;
    }
    if (invocation.memberName == #existsSync) {
      return inner.existsSync();
    }
    if (invocation.memberName == #lengthSync) {
      return inner.lengthSync();
    }
    return super.noSuchMethod(invocation);
  }
}

typedef _FakeSlowmodeTracker = _SlowmodeTracker;

void main() {
  testWidgets(
    'completes send without error when caller WidgetRef unmounts during await',
    (WidgetTester tester) async {
      final FluxerDatabase db = openTestDatabase();
      await tester.runAsync(
        () => db.channelDao.upsertChannel(
          ChannelsCompanion.insert(id: 'c1', guildId: 'g1', name: 'general'),
        ),
      );
      final _RecordingMessageRepository repo = _RecordingMessageRepository();
      final Completer<bool> immuneCompleter = Completer<bool>();
      final ValueNotifier<bool> showSheet = ValueNotifier<bool>(true);
      addTearDown(showSheet.dispose);
      late ShareMediaSender sender;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            fluxerDatabaseProvider.overrideWithValue(db),
            messageRepositoryProvider.overrideWithValue(repo),
            slowmodeTrackerProvider.overrideWith(_FakeSlowmodeTracker.new),
            currentUserIdProvider.overrideWithValue('u1'),
            isSlowmodeImmuneProvider(
              'c1',
            ).overrideWith((ref) => immuneCompleter.future),
          ],
          child: MaterialApp(
            home: ValueListenableBuilder<bool>(
              valueListenable: showSheet,
              builder: (BuildContext context, bool visible, Widget? _) {
                if (!visible) {
                  return const SizedBox.shrink();
                }
                return Consumer(
                  builder: (BuildContext context, WidgetRef ref, Widget? _) {
                    sender = ShareMediaSender(ref: ref);
                    return const SizedBox.shrink();
                  },
                );
              },
            ),
          ),
        ),
      );

      final Future<int> sendFuture = sender.send(
        channelIds: const <String>['c1'],
        files: const [],
        message: 'hello after unmount',
      );
      await tester.pump();

      // Dismiss the sheet / unmount the Consumer before immunity resolves.
      showSheet.value = false;
      await tester.pump();
      immuneCompleter.complete(false);
      await tester.pump();

      final int sentCount = await sendFuture;
      expect(sentCount, 1);
      expect(repo.sent, <(String, String)>[('c1', 'hello after unmount')]);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('a file refused in two channels is named once, after the sheet', (
    WidgetTester tester,
  ) async {
    final Directory tempDir = Directory.systemTemp.createTempSync(
      'share-media-refused-test-',
    );
    addTearDown(() => tempDir.deleteSync(recursive: true));
    final File mediaFile = File('${tempDir.path}/photo.jpg')
      ..writeAsBytesSync(<int>[1, 2, 3, 4]);
    final RequestOptions request = RequestOptions(path: '/messages');
    final _RecordingMessageRepository repo = _RecordingMessageRepository(
      sendError: DioException(
        requestOptions: request,
        response: Response<Object?>(
          requestOptions: request,
          statusCode: 400,
          data: <String, Object?>{
            'code': 'ATTACHMENT_CANNOT_BE_PROCESSED',
            'filename': 'photo.jpg',
            'media_type': 'image',
          },
        ),
      ),
    );
    final colorTheme = buildDarkColorTheme();
    late ShareMediaSender sender;
    late BuildContext sheet;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          fluxerDatabaseProvider.overrideWithValue(openTestDatabase()),
          messageRepositoryProvider.overrideWithValue(repo),
          slowmodeTrackerProvider.overrideWith(_FakeSlowmodeTracker.new),
          currentUserIdProvider.overrideWithValue('u1'),
          for (final String channel in <String>['c1', 'c2']) ...[
            isSlowmodeImmuneProvider(
              channel,
            ).overrideWith((Ref ref) => Future<bool>.value(true)),
            cloudUploadControllerProvider(
              'u1',
              channel,
            ).overrideWith(_FakeCloudUploadController.new),
          ],
        ],
        child: MaterialApp(
          navigatorKey: rootNavigatorKey,
          locale: kTestLocale,
          localizationsDelegates: fluxerLocalizationsDelegates,
          supportedLocales: FluxerLocalizations.supportedLocales,
          theme: buildFluxerTheme(
            colorTheme: colorTheme,
            textTheme: FluxerTextTheme.fromColors(colorTheme),
            layoutTheme: FluxerLayoutTheme.scaled(),
          ),
          home: const Scaffold(),
        ),
      ),
    );
    showModalBottomSheet<void>(
      context: rootNavigatorKey.currentContext!,
      builder: (BuildContext context) => Consumer(
        builder: (BuildContext context, WidgetRef ref, Widget? _) {
          sender = ShareMediaSender(ref: ref);
          sheet = context;
          return const Text('sheet');
        },
      ),
    ).ignore();
    await tester.pumpAndSettle();

    final int sentCount = await sender.send(
      channelIds: const <String>['c1', 'c2'],
      files: <XFile>[XFile(mediaFile.path)],
    );
    expect(sentCount, 0);
    await tester.pumpAndSettle();
    final Finder dialog = find.text(
      testL10n.fork.fileNotSentPicture('photo.jpg'),
    );
    expect(dialog, findsNothing);

    Navigator.of(sheet).pop();
    await tester.pumpAndSettle();
    expect(dialog, findsOneWidget);
    await tester.tap(find.text(testL10n.uiUnderstood));
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);
  });

  testWidgets('sends text-only share even when currentUserIdProvider is null', (
    WidgetTester tester,
  ) async {
    final FluxerDatabase db = openTestDatabase();
    await tester.runAsync(
      () => db.channelDao.upsertChannel(
        ChannelsCompanion.insert(id: 'c1', guildId: 'g1', name: 'general'),
      ),
    );
    final _RecordingMessageRepository repo = _RecordingMessageRepository();
    late ShareMediaSender sender;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          fluxerDatabaseProvider.overrideWithValue(db),
          messageRepositoryProvider.overrideWithValue(repo),
          slowmodeTrackerProvider.overrideWith(_FakeSlowmodeTracker.new),
          currentUserIdProvider.overrideWithValue(null),
          isSlowmodeImmuneProvider(
            'c1',
          ).overrideWith((Ref ref) => Future<bool>.value(true)),
        ],
        child: MaterialApp(
          home: Consumer(
            builder: (BuildContext context, WidgetRef ref, Widget? _) {
              sender = ShareMediaSender(ref: ref);
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
    await tester.pump();

    final int sentCount = await sender.send(
      channelIds: const <String>['c1'],
      files: const <XFile>[],
      message: 'text without account',
    );
    expect(sentCount, 1);
    expect(repo.sent, <(String, String)>[('c1', 'text without account')]);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'completes attachment send after caller WidgetRef unmounts on same session',
    (WidgetTester tester) async {
      final Directory tempDir = Directory.systemTemp.createTempSync(
        'share-media-sender-test-',
      );
      addTearDown(() => tempDir.deleteSync(recursive: true));
      final File mediaFile = File('${tempDir.path}/photo.jpg')
        ..writeAsBytesSync(<int>[1, 2, 3, 4]);
      final FluxerDatabase db = openTestDatabase();
      await tester.runAsync(
        () => db.channelDao.upsertChannel(
          ChannelsCompanion.insert(id: 'c1', guildId: 'g1', name: 'general'),
        ),
      );
      final _RecordingMessageRepository repo = _RecordingMessageRepository();
      final Completer<void> prepareGate = Completer<void>();
      final _FakeCloudUploadController uploads = _FakeCloudUploadController(
        prepareGate: prepareGate,
      );
      final ValueNotifier<bool> showSheet = ValueNotifier<bool>(true);
      addTearDown(showSheet.dispose);
      late ShareMediaSender sender;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            fluxerDatabaseProvider.overrideWithValue(db),
            messageRepositoryProvider.overrideWithValue(repo),
            slowmodeTrackerProvider.overrideWith(_FakeSlowmodeTracker.new),
            currentUserIdProvider.overrideWithValue('u1'),
            isSlowmodeImmuneProvider(
              'c1',
            ).overrideWith((Ref ref) => Future<bool>.value(true)),
            cloudUploadControllerProvider(
              'u1',
              'c1',
            ).overrideWith(() => uploads),
          ],
          child: MaterialApp(
            home: ValueListenableBuilder<bool>(
              valueListenable: showSheet,
              builder: (BuildContext context, bool visible, Widget? _) {
                if (!visible) {
                  return const SizedBox.shrink();
                }
                return Consumer(
                  builder: (BuildContext context, WidgetRef ref, Widget? _) {
                    sender = ShareMediaSender(ref: ref);
                    return const SizedBox.shrink();
                  },
                );
              },
            ),
          ),
        ),
      );
      await tester.pump();

      final Future<int> sendFuture = sender.send(
        channelIds: const <String>['c1'],
        files: <XFile>[XFile(mediaFile.path)],
        message: 'photo after unmount',
      );
      await tester.pump();

      showSheet.value = false;
      await tester.pump();
      prepareGate.complete();
      await tester.pump();

      final int sentCount = await sendFuture;
      expect(sentCount, 1);
      expect(repo.sent, <(String, String)>[('c1', 'photo after unmount')]);
      expect(uploads.removedNonces, hasLength(1));
      expect(uploads.cancelledNonces, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'aborts text-only and attachment sends when active account switches mid-await',
    (WidgetTester tester) async {
      final Directory tempDir = Directory.systemTemp.createTempSync(
        'share-media-switch-test-',
      );
      addTearDown(() => tempDir.deleteSync(recursive: true));
      final File mediaFile = File('${tempDir.path}/photo.jpg')
        ..writeAsBytesSync(<int>[1, 2, 3, 4]);
      final FluxerDatabase db = openTestDatabase();
      await tester.runAsync(
        () => db.channelDao.upsertChannel(
          ChannelsCompanion.insert(id: 'c1', guildId: 'g1', name: 'general'),
        ),
      );
      await tester.runAsync(
        () => db.channelDao.upsertChannel(
          ChannelsCompanion.insert(id: 'c2', guildId: 'g1', name: 'random'),
        ),
      );
      final _RecordingMessageRepository repo = _RecordingMessageRepository();
      final Completer<bool> immuneGate = Completer<bool>();
      final Completer<void> reachedImmunity = Completer<void>();
      final Completer<void> prepareGate = Completer<void>();
      final Completer<void> reachedPrepare = Completer<void>();
      final _FakeCloudUploadController uploads = _FakeCloudUploadController(
        prepareGate: prepareGate,
        prepareReached: reachedPrepare,
      );
      final ProviderContainer container = ProviderContainer(
        overrides: [
          fluxerDatabaseProvider.overrideWithValue(db),
          messageRepositoryProvider.overrideWithValue(repo),
          slowmodeTrackerProvider.overrideWith(_FakeSlowmodeTracker.new),
          isSlowmodeImmuneProvider('c1').overrideWith((Ref ref) {
            if (!reachedImmunity.isCompleted) {
              reachedImmunity.complete();
            }
            return immuneGate.future;
          }),
          isSlowmodeImmuneProvider(
            'c2',
          ).overrideWith((Ref ref) => Future<bool>.value(true)),
          cloudUploadControllerProvider('u1', 'c2').overrideWith(() => uploads),
        ],
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      await tester.pump();
      late ShareMediaSender textSender;

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Consumer(
              builder: (BuildContext context, WidgetRef ref, Widget? _) {
                textSender = ShareMediaSender(ref: ref);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      await tester.pump();

      final Future<int> textFuture = textSender.send(
        channelIds: const <String>['c1', 'c2'],
        files: const <XFile>[],
        message: 'stale user A text',
      );
      await tester.pump();
      expect(reachedImmunity.isCompleted, isTrue);

      container.read(currentUserIdProvider.notifier).set('u2');
      immuneGate.complete(false);
      await tester.pump();

      expect(await textFuture, 0);
      expect(repo.sent, isEmpty);

      // Attachment switch: cancel in-flight upload when session changes during prepare.
      container.read(currentUserIdProvider.notifier).set('u1');
      await tester.pump();
      late ShareMediaSender fileSender;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Consumer(
              builder: (BuildContext context, WidgetRef ref, Widget? _) {
                fileSender = ShareMediaSender(ref: ref);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      final Future<int> fileFuture = fileSender.send(
        channelIds: const <String>['c2'],
        files: <XFile>[XFile(mediaFile.path)],
        message: 'stale user A attachment',
      );
      await tester.pump();
      expect(reachedPrepare.isCompleted, isTrue);

      container.read(currentUserIdProvider.notifier).set('u2');
      prepareGate.complete();
      await tester.pump();

      expect(await fileFuture, 0);
      expect(repo.sent, isEmpty);
      expect(uploads.cancelledNonces, hasLength(1));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'cleans up real CloudUploadController staged temp files when active account switches or signs out during addFiles',
    (WidgetTester tester) async {
      final String? prevFallback = accountUserIdTestFallback;
      addTearDown(() => accountUserIdTestFallback = prevFallback);
      final FluxerDatabase db = openTestDatabase();
      await tester.runAsync(
        () => db.channelDao.upsertChannel(
          ChannelsCompanion.insert(id: 'c1', guildId: 'g1', name: 'general'),
        ),
      );
      for (final String? nextAccount in <String?>['u2', null]) {
        accountUserIdTestFallback = prevFallback;
        final _RecordingMessageRepository repo = _RecordingMessageRepository();
        final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
          ..httpClientAdapter = _CapturingHttpAdapter();
        final Completer<void> fileReached = Completer<void>();
        final Completer<void> fileGate = Completer<void>();
        final ProviderContainer container = ProviderContainer(
          overrides: [
            instanceRuntimeConfigOverride(),
            fluxerDatabaseProvider.overrideWithValue(db),
            fluxerDioProvider.overrideWithValue(dio),
            currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
            messageRepositoryProvider.overrideWithValue(repo),
            slowmodeTrackerProvider.overrideWith(_FakeSlowmodeTracker.new),
            maxAttachmentFileBytesProvider.overrideWithValue(25 * 1024 * 1024),
            advancedPreferencesProvider.overrideWithValue(
              const AdvancedPreferencesState(),
            ),
            isSlowmodeImmuneProvider(
              'c1',
            ).overrideWith((Ref ref) => Future<bool>.value(true)),
          ],
        );
        addTearDown(container.dispose);

        final List<String> stagedPaths = <String>[];
        container.listen(cloudUploadControllerProvider('u1', 'c1'), (
          CloudComposerAttachments? _,
          CloudComposerAttachments next,
        ) {
          for (final PendingAttachment item in next.items) {
            stagedPaths.add(item.file.path);
          }
        });

        container.read(currentUserIdProvider.notifier).set('u1');
        await tester.pump();
        late ShareMediaSender sender;
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              home: Consumer(
                builder: (BuildContext context, WidgetRef ref, Widget? _) {
                  sender = ShareMediaSender(ref: ref);
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        );
        await tester.pump();

        final _GatedXFile gatedFile = _GatedXFile(
          bytes: Uint8List.fromList(<int>[1, 2, 3, 4]),
          gate: fileGate,
          reached: fileReached,
        );
        final Future<int> sendFuture = sender.send(
          channelIds: const <String>['c1'],
          files: <XFile>[gatedFile],
          message: 'account switched during addFiles',
        );
        final Completer<int> sendDone = Completer<int>();
        unawaited(
          sendFuture.then(sendDone.complete, onError: sendDone.completeError),
        );
        await _pumpUntil(tester, () => fileReached.isCompleted);

        if (nextAccount == null) {
          accountUserIdTestFallback = null;
          (container.read(currentUserIdProvider.notifier)
                  as _MutableCurrentUserId)
              .clear();
        } else {
          container.read(currentUserIdProvider.notifier).set(nextAccount);
        }
        await tester.pump();
        fileGate.complete();

        await _pumpUntil(tester, () => sendDone.isCompleted);
        expect(await sendDone.future, 0);
        expect(repo.sent, isEmpty);
        expect(stagedPaths, isNotEmpty);
        for (final String stagedPath in stagedPaths) {
          expect(File(stagedPath).existsSync(), isFalse);
        }
        expect(
          container.read(cloudUploadControllerProvider('u1', 'c1')).items,
          isEmpty,
        );
        expect(container.read(messageUploadSessionsProvider('u1')), isEmpty);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'cleans up real CloudUploadController message upload session when sendMessage fails after account switch or sign-out',
    (WidgetTester tester) async {
      final String? prevFallback = accountUserIdTestFallback;
      addTearDown(() => accountUserIdTestFallback = prevFallback);
      final FluxerDatabase db = openTestDatabase();
      await tester.runAsync(
        () => db.channelDao.upsertChannel(
          ChannelsCompanion.insert(id: 'c1', guildId: 'g1', name: 'general'),
        ),
      );
      for (final String? nextAccount in <String?>['u2', null]) {
        accountUserIdTestFallback = prevFallback;
        final Completer<void> sendReached = Completer<void>();
        final Completer<void> sendGate = Completer<void>();
        final _RecordingMessageRepository repo = _RecordingMessageRepository(
          sendGate: sendGate,
          sendReached: sendReached,
          sendError: Exception('network aborted'),
        );
        final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
          ..httpClientAdapter = _CapturingHttpAdapter();
        final ProviderContainer container = ProviderContainer(
          overrides: [
            instanceRuntimeConfigOverride(),
            fluxerDatabaseProvider.overrideWithValue(db),
            fluxerDioProvider.overrideWithValue(dio),
            currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
            messageRepositoryProvider.overrideWithValue(repo),
            slowmodeTrackerProvider.overrideWith(_FakeSlowmodeTracker.new),
            maxAttachmentFileBytesProvider.overrideWithValue(25 * 1024 * 1024),
            advancedPreferencesProvider.overrideWithValue(
              const AdvancedPreferencesState(),
            ),
            isSlowmodeImmuneProvider(
              'c1',
            ).overrideWith((Ref ref) => Future<bool>.value(true)),
          ],
        );
        addTearDown(container.dispose);

        container.read(currentUserIdProvider.notifier).set('u1');
        await tester.pump();
        late ShareMediaSender sender;
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              home: Consumer(
                builder: (BuildContext context, WidgetRef ref, Widget? _) {
                  sender = ShareMediaSender(ref: ref);
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        );
        await tester.pump();

        final XFile memoryFile = XFile.fromData(
          Uint8List.fromList(<int>[9, 8, 7, 6]),
          path: 'photo.jpg',
          mimeType: 'image/jpeg',
        );
        final Future<int> sendFuture = sender.send(
          channelIds: const <String>['c1'],
          files: <XFile>[memoryFile],
          message: 'account switched during sendMessage',
        );
        final Completer<int> sendDone = Completer<int>();
        unawaited(
          sendFuture.then(sendDone.complete, onError: sendDone.completeError),
        );
        await _pumpUntil(tester, () => sendReached.isCompleted);
        expect(
          container.read(messageUploadSessionsProvider('u1')),
          hasLength(1),
        );

        if (nextAccount == null) {
          accountUserIdTestFallback = null;
          (container.read(currentUserIdProvider.notifier)
                  as _MutableCurrentUserId)
              .clear();
        } else {
          container.read(currentUserIdProvider.notifier).set(nextAccount);
        }
        await tester.pump();
        sendGate.complete();

        await _pumpUntil(tester, () => sendDone.isCompleted);
        expect(await sendDone.future, 0);
        expect(repo.sent, isEmpty);
        expect(container.read(messageUploadSessionsProvider('u1')), isEmpty);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'blocks multipart sends on real MessageRepository + SessionAuthInterceptor across account switch while permitting same-session token rotation (F-124)',
    (WidgetTester tester) async {
      final Directory tempDir = Directory.systemTemp.createTempSync(
        'share-media-multipart-session-',
      );
      addTearDown(() => tempDir.deleteSync(recursive: true));
      final File stagedPhoto = File('${tempDir.path}/multipart.jpg')
        ..writeAsBytesSync(<int>[1, 2, 3, 4]);
      final FluxerDatabase db = openTestDatabase();
      await tester.runAsync(
        () => db.channelDao.upsertChannel(
          ChannelsCompanion.insert(id: 'c1', guildId: 'g1', name: 'general'),
        ),
      );

      final _CapturingHttpAdapter adapter = _CapturingHttpAdapter();
      final Completer<void> reachedLength = Completer<void>();
      final Completer<void> gateLength = Completer<void>();
      final _FakeCloudUploadController uploads = _FakeCloudUploadController();

      late ProviderContainer container;
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapter
        ..interceptors.add(
          SessionAuthInterceptor(
            readCurrentUserId: () => accountUserIdOrNull(container),
            readSessionEpoch: () =>
                container.read(forkAuthSessionEpochProvider),
            readToken: () => container.read(fluxerAuthTokenProvider),
          ),
        );

      container = ProviderContainer(
        overrides: [
          fluxerDatabaseProvider.overrideWithValue(db),
          fluxerDioProvider.overrideWithValue(dio),
          fluxerClientProvider.overrideWithValue(
            FluxerClient(dio, baseUrl: 'https://api.fluxer.test/v1'),
          ),
          currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
          slowmodeTrackerProvider.overrideWith(_FakeSlowmodeTracker.new),
          isSlowmodeImmuneProvider(
            'c1',
          ).overrideWith((Ref ref) => Future<bool>.value(true)),
          cloudUploadControllerProvider('u1', 'c1').overrideWith(() => uploads),
        ],
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('token_a', issuerBaseUrl: 'https://api.fluxer.test/v1');
      await tester.pump();

      late ShareMediaSender sender;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Consumer(
              builder: (BuildContext context, WidgetRef ref, Widget? _) {
                sender = ShareMediaSender(ref: ref);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      await tester.pump();
      final Zone outerZone = Zone.current;

      await IOOverrides.runZoned(
        () async {
          final Future<int> sendFuture = sender.send(
            channelIds: const <String>['c1'],
            files: <XFile>[XFile(stagedPhoto.path)],
            message: 'switch during multipart prep',
          );
          final Completer<int> sendDone = Completer<int>();
          unawaited(
            sendFuture.then(sendDone.complete, onError: sendDone.completeError),
          );
          await _pumpUntil(tester, () => reachedLength.isCompleted);

          container.read(currentUserIdProvider.notifier).set('u2');
          container
              .read(fluxerAuthTokenProvider.notifier)
              .setToken('token_b', issuerBaseUrl: 'https://api.fluxer.test/v1');
          await tester.pump();
          gateLength.complete();

          await _pumpUntil(tester, () => sendDone.isCompleted);
          expect(await sendDone.future, 0);
        },
        createFile: (String p) {
          final File raw = outerZone.run(() => File(p));
          if (p == stagedPhoto.path) {
            return _PausedLengthFile(
              inner: raw,
              reached: reachedLength,
              gate: gateLength,
            );
          }
          return raw;
        },
      );

      expect(adapter.requests, isEmpty);
      expect(uploads.cancelledNonces, hasLength(1));

      // Direct MessageRepository.sendMessage without CancelToken also rejects epoch drift.
      container.read(currentUserIdProvider.notifier).set('u1');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('token_a', issuerBaseUrl: 'https://api.fluxer.test/v1');
      await tester.pump();
      final MessageRepository boundRepo = container.read(
        messageRepositoryProvider,
      );
      final Completer<void> directReached = Completer<void>();
      final Completer<void> directGate = Completer<void>();
      await IOOverrides.runZoned(
        () async {
          final Future<Message> directFuture = boundRepo.sendMessage(
            channelId: 'c1',
            content: 'no cancel token switch',
            attachmentFiles: <XFile>[XFile(stagedPhoto.path)],
          );
          Object? directError;
          unawaited(
            directFuture.then((_) {}, onError: (Object e) => directError = e),
          );
          await _pumpUntil(tester, () => directReached.isCompleted);
          container
              .read(fluxerAuthTokenProvider.notifier)
              .setToken('token_b', issuerBaseUrl: 'https://api.fluxer.test/v1');
          directGate.complete();
          await _pumpUntil(tester, () => directError != null);
          expect(directError, isA<DioException>());
        },
        createFile: (String p) {
          final File raw = outerZone.run(() => File(p));
          return p == stagedPhoto.path
              ? _PausedLengthFile(
                  inner: raw,
                  reached: directReached,
                  gate: directGate,
                )
              : raw;
        },
      );
      expect(adapter.requests, isEmpty);

      // Same-session token rotation keeps forkSessionEpoch constant and succeeds.
      final MessageRepository sameSessionRepo = container.read(
        messageRepositoryProvider,
      );
      final Completer<void> rotReached = Completer<void>();
      final Completer<void> rotGate = Completer<void>();
      late Message rotatedSent;
      bool rotDone = false;
      await IOOverrides.runZoned(
        () async {
          unawaited(
            sameSessionRepo
                .sendMessage(
                  channelId: 'c1',
                  content: 'rotated token ok',
                  attachmentFiles: <XFile>[XFile(stagedPhoto.path)],
                )
                .then((Message m) {
                  rotatedSent = m;
                  rotDone = true;
                }),
          );
          await _pumpUntil(tester, () => rotReached.isCompleted);
          container
              .read(fluxerAuthTokenProvider.notifier)
              .forkRotateToken(
                'token_a_rotated',
                issuerBaseUrl: 'https://api.fluxer.test/v1',
              );
          rotGate.complete();
          await _pumpUntil(tester, () => rotDone);
        },
        createFile: (String p) {
          final File raw = outerZone.run(() => File(p));
          return p == stagedPhoto.path
              ? _PausedLengthFile(
                  inner: raw,
                  reached: rotReached,
                  gate: rotGate,
                )
              : raw;
        },
      );
      expect(rotatedSent.id, 'm-live');
      expect(adapter.requests, <(String, String, String?)>[
        ('POST', '/channels/c1/messages', 'token_a_rotated'),
      ]);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'preserves pre-existing and concurrently added composer attachments when share abort rolls back staged uploads (F-113, F-125)',
    (WidgetTester tester) async {
      final String? prevFallback = accountUserIdTestFallback;
      addTearDown(() => accountUserIdTestFallback = prevFallback);
      accountUserIdTestFallback = prevFallback;
      final FluxerDatabase db = openTestDatabase();
      await tester.runAsync(
        () => db.channelDao.upsertChannel(
          ChannelsCompanion.insert(id: 'c1', guildId: 'g1', name: 'general'),
        ),
      );
      final _RecordingMessageRepository repo = _RecordingMessageRepository();
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = _CapturingHttpAdapter();
      final Completer<void> shareReached = Completer<void>();
      final Completer<void> shareGate = Completer<void>();
      final ProviderContainer container = ProviderContainer(
        overrides: [
          instanceRuntimeConfigOverride(),
          fluxerDatabaseProvider.overrideWithValue(db),
          fluxerDioProvider.overrideWithValue(dio),
          currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
          messageRepositoryProvider.overrideWithValue(repo),
          slowmodeTrackerProvider.overrideWith(_FakeSlowmodeTracker.new),
          maxAttachmentFileBytesProvider.overrideWithValue(25 * 1024 * 1024),
          advancedPreferencesProvider.overrideWithValue(
            const AdvancedPreferencesState(),
          ),
          isSlowmodeImmuneProvider(
            'c1',
          ).overrideWith((Ref ref) => Future<bool>.value(true)),
        ],
      );
      addTearDown(container.dispose);

      final ProviderSubscription<CloudComposerAttachments> uploadSub = container
          .listen(cloudUploadControllerProvider('u1', 'c1'), (_, _) {});
      addTearDown(uploadSub.close);

      container.read(currentUserIdProvider.notifier).set('u1');
      await tester.pump();
      final CloudUploadController controller = container.read(
        cloudUploadControllerProvider('u1', 'c1').notifier,
      );
      await tester.runAsync(
        () => controller.addFiles(<ComposerUploadFile>[
          composerUploadFile(
            XFile.fromData(
              Uint8List.fromList(<int>[10, 20]),
              path: 'composer_before.jpg',
              name: 'composer_before.jpg',
              mimeType: 'image/jpeg',
            ),
          ),
        ]),
      );

      late ShareMediaSender sender;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Consumer(
              builder: (BuildContext context, WidgetRef ref, Widget? _) {
                sender = ShareMediaSender(ref: ref);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      await tester.pump();

      final _GatedXFile shareFile = _GatedXFile(
        bytes: Uint8List.fromList(<int>[1, 2, 3, 4]),
        gate: shareGate,
        reached: shareReached,
      );
      final Future<int> sendFuture = sender.send(
        channelIds: const <String>['c1'],
        files: <XFile>[shareFile],
        message: 'aborted share',
      );
      final Completer<int> sendDone = Completer<int>();
      unawaited(
        sendFuture.then(sendDone.complete, onError: sendDone.completeError),
      );
      await _pumpUntil(tester, () => shareReached.isCompleted);

      // Concurrently stage a composer attachment while ShareMediaSender is paused.
      await tester.runAsync(
        () => controller.addFiles(<ComposerUploadFile>[
          composerUploadFile(
            XFile.fromData(
              Uint8List.fromList(<int>[30, 40]),
              path: 'composer_concurrent.jpg',
              name: 'composer_concurrent.jpg',
              mimeType: 'image/jpeg',
            ),
          ),
        ]),
      );
      expect(
        container.read(cloudUploadControllerProvider('u1', 'c1')).items,
        hasLength(2),
      );

      // Abort the share via account switch, then unblock staging.
      container.read(currentUserIdProvider.notifier).set('u2');
      await tester.pump();
      shareGate.complete();
      await _pumpUntil(tester, () => sendDone.isCompleted);

      expect(await sendDone.future, 0);
      expect(repo.sent, isEmpty);
      final List<PendingAttachment> remaining = container
          .read(cloudUploadControllerProvider('u1', 'c1'))
          .items;
      expect(remaining, hasLength(2));
      expect(
        remaining.map((PendingAttachment a) => a.filename).toList(),
        <String>['composer_before.jpg', 'composer_concurrent.jpg'],
      );
      for (final PendingAttachment item in remaining) {
        expect(File(item.file.path).existsSync(), isTrue);
      }
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'cancels in-flight presigned multipart upload and blocks /attachments/complete under SessionAuthInterceptor when session changes (F-137, F-143, F-147, F-149)',
    (WidgetTester tester) async {
      final String? prevFallback = accountUserIdTestFallback;
      addTearDown(() => accountUserIdTestFallback = prevFallback);
      accountUserIdTestFallback = prevFallback;

      final FluxerDatabase db = openTestDatabase();
      await tester.runAsync(
        () => db.channelDao.upsertChannel(
          ChannelsCompanion.insert(id: 'c1', guildId: 'g1', name: 'general'),
        ),
      );
      final _RecordingMessageRepository repo = _RecordingMessageRepository();
      final _PresignedShareApiAdapter apiAdapter = _PresignedShareApiAdapter();
      final Dio apiDio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = apiAdapter;

      final Completer<void> partReached = Completer<void>();
      final Completer<void> partCancelled = Completer<void>();
      final Completer<void> partGate = Completer<void>();
      final _PresignedUploadPutAdapter putAdapter = _PresignedUploadPutAdapter(
        reached: partReached,
        gate: partGate,
        cancelled: partCancelled,
        ignoreCancellation: false,
      );
      final Dio uploadDio = Dio()..httpClientAdapter = putAdapter;

      final ProviderContainer container = ProviderContainer(
        overrides: [
          instanceRuntimeConfigOverride(),
          fluxerDatabaseProvider.overrideWithValue(db),
          fluxerDioProvider.overrideWithValue(apiDio),
          attachmentUploadClientProvider.overrideWithValue(
            AttachmentUploadClient(apiDio: apiDio, uploadDio: uploadDio),
          ),
          currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
          messageRepositoryProvider.overrideWithValue(repo),
          slowmodeTrackerProvider.overrideWith(_FakeSlowmodeTracker.new),
          maxAttachmentFileBytesProvider.overrideWithValue(25 * 1024 * 1024),
          advancedPreferencesProvider.overrideWithValue(
            const AdvancedPreferencesState(),
          ),
          isSlowmodeImmuneProvider(
            'c1',
          ).overrideWith((Ref ref) => Future<bool>.value(true)),
        ],
      );
      addTearDown(container.dispose);

      apiDio.interceptors.add(
        SessionAuthInterceptor(
          readToken: () => container.read(fluxerAuthTokenProvider),
          readCurrentUserId: () => container.read(currentUserIdProvider),
          readSessionEpoch: () => container.read(forkAuthSessionEpochProvider),
        ),
      );

      container.read(currentUserIdProvider.notifier).set('u1');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u1', issuerBaseUrl: 'https://api.fluxer.test/v1');
      await tester.pump();

      late ShareMediaSender sender;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Consumer(
              builder: (BuildContext context, WidgetRef ref, Widget? _) {
                sender = ShareMediaSender(ref: ref);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      await tester.pump();

      final XFile partFile = XFile.fromData(
        Uint8List.fromList(<int>[1, 2, 3, 4]),
        path: 'presigned_cancel.bin',
        name: 'presigned_cancel.bin',
        mimeType: 'application/octet-stream',
      );
      final Completer<int> sendDone = Completer<int>();
      unawaited(
        sender
            .send(
              channelIds: const <String>['c1'],
              files: <XFile>[partFile],
              message: 'presigned share',
            )
            .then(sendDone.complete, onError: sendDone.completeError),
      );
      await _pumpUntil(tester, () => partReached.isCompleted);

      // Part 1: switching to u2 immediately cancels the active pre-upload PUT.
      container.read(currentUserIdProvider.notifier).set('u2');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u2', issuerBaseUrl: 'https://api.fluxer.test/v1');
      await _pumpUntil(
        tester,
        () => partCancelled.isCompleted && sendDone.isCompleted,
      );
      expect(await sendDone.future, 0);
      expect(apiAdapter.completeRequests, isEmpty);
      expect(repo.sent, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'SessionAuthInterceptor blocks /attachments/complete with forkSessionExtraOptions even if presigned PUT ignores CancelToken on account switch (F-137, F-147, F-149)',
    (WidgetTester tester) async {
      final String? prevFallback = accountUserIdTestFallback;
      addTearDown(() => accountUserIdTestFallback = prevFallback);
      accountUserIdTestFallback = prevFallback;

      final FluxerDatabase db = openTestDatabase();
      await tester.runAsync(
        () => db.channelDao.upsertChannel(
          ChannelsCompanion.insert(id: 'c1', guildId: 'g1', name: 'general'),
        ),
      );
      final _RecordingMessageRepository repo = _RecordingMessageRepository();
      final _PresignedShareApiAdapter apiAdapter = _PresignedShareApiAdapter();
      final Dio apiDio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = apiAdapter;

      final Completer<void> partReached = Completer<void>();
      final Completer<void> partCancelled = Completer<void>();
      final Completer<void> partGate = Completer<void>();
      final _PresignedUploadPutAdapter putAdapter = _PresignedUploadPutAdapter(
        reached: partReached,
        gate: partGate,
        cancelled: partCancelled,
        ignoreCancellation: true,
      );
      final Dio uploadDio = Dio()..httpClientAdapter = putAdapter;

      final ProviderContainer container = ProviderContainer(
        overrides: [
          instanceRuntimeConfigOverride(),
          fluxerDatabaseProvider.overrideWithValue(db),
          fluxerDioProvider.overrideWithValue(apiDio),
          attachmentUploadClientProvider.overrideWithValue(
            AttachmentUploadClient(apiDio: apiDio, uploadDio: uploadDio),
          ),
          currentUserIdProvider.overrideWith(_MutableCurrentUserId.new),
          messageRepositoryProvider.overrideWithValue(repo),
          slowmodeTrackerProvider.overrideWith(_FakeSlowmodeTracker.new),
          maxAttachmentFileBytesProvider.overrideWithValue(25 * 1024 * 1024),
          advancedPreferencesProvider.overrideWithValue(
            const AdvancedPreferencesState(preuploadMessageAttachments: false),
          ),
          isSlowmodeImmuneProvider(
            'c1',
          ).overrideWith((Ref ref) => Future<bool>.value(true)),
        ],
      );
      addTearDown(container.dispose);

      apiDio.interceptors.add(
        SessionAuthInterceptor(
          readToken: () => container.read(fluxerAuthTokenProvider),
          readCurrentUserId: () => container.read(currentUserIdProvider),
          readSessionEpoch: () => container.read(forkAuthSessionEpochProvider),
        ),
      );

      container.read(currentUserIdProvider.notifier).set('u1');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u1', issuerBaseUrl: 'https://api.fluxer.test/v1');
      await tester.pump();

      late ShareMediaSender sender;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Consumer(
              builder: (BuildContext context, WidgetRef ref, Widget? _) {
                sender = ShareMediaSender(ref: ref);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      await tester.pump();

      final XFile partFile = XFile.fromData(
        Uint8List.fromList(<int>[1, 2, 3, 4]),
        path: 'presigned_complete.bin',
        name: 'presigned_complete.bin',
        mimeType: 'application/octet-stream',
      );
      final Completer<int> sendDone = Completer<int>();
      unawaited(
        sender
            .send(
              channelIds: const <String>['c1'],
              files: <XFile>[partFile],
              message: 'presigned complete',
            )
            .then(sendDone.complete, onError: sendDone.completeError),
      );
      await _pumpUntil(tester, () => partReached.isCompleted);

      // Switch to u2 while PUT is in-flight, then allow PUT to finish 200 anyway.
      container.read(currentUserIdProvider.notifier).set('u2');
      container
          .read(fluxerAuthTokenProvider.notifier)
          .setToken('tok-u2', issuerBaseUrl: 'https://api.fluxer.test/v1');
      partGate.complete();
      await _pumpUntil(tester, () => sendDone.isCompleted);

      expect(await sendDone.future, 0);
      expect(putAdapter.completedPutCount, 1);
      expect(apiAdapter.completeRequests, isEmpty);
      expect(repo.sent, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );
}

class _PresignedShareApiAdapter implements HttpClientAdapter {
  final List<(String method, String path, String? auth)> completeRequests =
      <(String method, String path, String? auth)>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await requestStream?.drain<void>();
    if (options.path.endsWith('/attachments')) {
      return ResponseBody.fromString(
        jsonEncode(<String, Object?>{
          'attachments': <Map<String, Object?>>[
            <String, Object?>{
              'id': 0,
              'filename': 'presigned.bin',
              'file_size': 4,
              'content_type': 'application/octet-stream',
              'upload_filename': 'stored/parted.bin',
              'upload_mode': 'multipart',
              'upload_id': 'up-1',
              'part_size': 4,
              'parts': <Map<String, Object?>>[
                <String, Object?>{
                  'part_number': 1,
                  'upload_url': 'https://upload.fluxer.test/part1',
                },
              ],
            },
          ],
        }),
        200,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>['application/json'],
        },
      );
    }
    if (options.path.endsWith('/attachments/complete')) {
      completeRequests.add((
        options.method,
        options.path,
        options.headers['Authorization'] as String?,
      ));
      return ResponseBody.fromString(
        '{}',
        200,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>['application/json'],
        },
      );
    }
    return ResponseBody.fromString(
      '{}',
      404,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _PresignedUploadPutAdapter implements HttpClientAdapter {
  _PresignedUploadPutAdapter({
    required this.reached,
    required this.gate,
    required this.cancelled,
    required this.ignoreCancellation,
  });

  final Completer<void> reached;
  final Completer<void> gate;
  final Completer<void> cancelled;
  final bool ignoreCancellation;
  int completedPutCount = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await requestStream?.drain<void>();
    if (!reached.isCompleted) {
      reached.complete();
    }
    if (cancelFuture != null) {
      unawaited(
        cancelFuture.then((_) {
          if (!cancelled.isCompleted) {
            cancelled.complete();
          }
        }),
      );
    }
    if (ignoreCancellation) {
      await gate.future;
      completedPutCount++;
      return ResponseBody.fromString('', 200);
    }
    final Completer<ResponseBody> result = Completer<ResponseBody>();
    if (cancelFuture != null) {
      unawaited(
        cancelFuture.then((_) {
          if (!result.isCompleted) {
            result.completeError(
              DioException.requestCancelled(
                requestOptions: options,
                reason: 'cancelled in test',
              ),
            );
          }
        }),
      );
    }
    unawaited(
      gate.future.then((_) {
        if (!result.isCompleted) {
          completedPutCount++;
          result.complete(ResponseBody.fromString('', 200));
        }
      }),
    );
    return await result.future;
  }

  @override
  void close({bool force = false}) {}
}
