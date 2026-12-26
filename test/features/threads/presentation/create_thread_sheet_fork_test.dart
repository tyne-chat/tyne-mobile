// Fork: tyne-chat/tyne#946 — regression test for CreateThreadSheet swiped
// closed while thread creation is in flight (ensuring the created thread is
// persisted locally and its starter message is still sent without StateError).
import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/api/fork_session_request_guard.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' as db;
import 'package:fluxer_app/core/permissions/thread_permissions.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/channels/domain/channel.dart';
import 'package:fluxer_app/features/chat/data/message_repository.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_providers.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/utils/composer/composer_persona_resolution.dart';
import 'package:fluxer_app/features/friends/providers/blocked_user_ids_provider.dart';
import 'package:fluxer_app/features/profile/data/persona_prefs.dart';
import 'package:fluxer_app/features/profile/domain/persona.dart';
import 'package:fluxer_app/features/profile/providers/persona_providers.dart';
import 'package:fluxer_app/features/threads/data/threads_repository.dart';
import 'package:fluxer_app/features/threads/presentation/create_thread_sheet.dart';
import 'package:fluxer_app/features/threads/providers/thread_ui_providers.dart';
import 'package:fluxer_app/features/ui/toast/toast_provider.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_dart/constants.dart';
import 'package:fluxer_dart/export.dart' hide ChannelType;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/core_test_provider_overrides.dart';
import '../../../helpers/open_test_database.dart';
import '../../../helpers/test_account_user_id.dart';
import '../../../helpers/test_l10n.dart';

const String _guildId = '800';
const String _parentId = '1500';
const String _createdThreadId = '1999';

const Channel _parent = Channel(
  id: _parentId,
  guildId: _guildId,
  name: 'general',
);

Map<String, Object?> _createdThreadJson() => <String, Object?>{
  'id': _createdThreadId,
  'type': 11,
  'guild_id': _guildId,
  'parent_id': _parentId,
  'owner_id': '42',
  'name': 'Release Checklist',
  'message_count': 0,
  'total_message_sent': 0,
  'member_count': 1,
  'thread_metadata': <String, Object?>{
    'archived': false,
    'auto_archive_duration': 4320,
    'archive_timestamp': '2026-11-26T12:00:00.000Z',
    'locked': false,
    'create_timestamp': '2026-11-26T12:00:00.000Z',
  },
};

class _SlowThreadsRepository extends ThreadsRepository {
  _SlowThreadsRepository(db.FluxerDatabase database)
    : super(FluxerClient(Dio()), database);

  int createCalls = 0;
  final List<StartThreadRequestBody> startBodies = <StartThreadRequestBody>[];
  final Completer<StartForumThreadResponse> createCompleter =
      Completer<StartForumThreadResponse>();

  @override
  Future<StartForumThreadResponse> start({
    required String guildId,
    required String channelId,
    required StartThreadRequestBody body,
  }) {
    createCalls++;
    startBodies.add(body);
    return createCompleter.future;
  }
}

class _RecordingMessageRepository extends Fake implements MessageRepository {
  final List<(String, String)> sentMessages = <(String, String)>[];
  final List<Map<String, dynamic>?> sentPersonas = <Map<String, dynamic>?>[];

  @override
  Future<Message> sendMessage({
    required String channelId,
    required String content,
    String? replyToId,
    bool replyMention = true,
    String? clientNonce,
    List<String> stickerIds = const [],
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
    sentMessages.add((channelId, content));
    sentPersonas.add(personaData);
    return Message(
      id: 'm-starter',
      channelId: channelId,
      authorId: '42',
      authorName: 'Alice',
      content: content,
      timestamp: DateTime.utc(2026, 11, 26, 12),
    );
  }
}

class _FakeChatViewModel extends ChatViewModel {
  final List<String> forgotten = <String>[];

  @override
  void forgetChannel(String channelId) => forgotten.add(channelId);

  @override
  ChatViewState build() => const ChatViewState(
    channelId: _parentId,
    messages: <Message>[],
    replyingTo: null,
    replyMentioning: false,
    editingMessage: null,
    messageText: '',
    scrollToBottomSignal: 0,
    isLoading: false,
    isSyncingMessages: false,
    isLoadingMore: false,
    isLoadingNewer: false,
    hasMoreMessages: false,
    hasMoreNewerMessages: false,
    errorMessage: null,
  );
}

void main() {
  testWidgets(
    'dismissing CreateThreadSheet while thread creation is in flight still persists the thread and sends the starter message without StateError',
    (WidgetTester tester) async {
      final db.FluxerDatabase database = openTestDatabase();
      final _SlowThreadsRepository threads = _SlowThreadsRepository(database);
      final _RecordingMessageRepository messages =
          _RecordingMessageRepository();
      final _FakeChatViewModel chat = _FakeChatViewModel();
      final colorTheme = buildDarkColorTheme();

      await tester.pumpWidget(
        ProviderScope(
          overrides: coreTestProviderOverrides(
            database: database,
            extra: [
              blockedUserIdsProvider.overrideWithValue(const <String>{}),
              threadsRepositoryProvider.overrideWithValue(threads),
              messageRepositoryProvider.overrideWithValue(messages),
              chatViewModelProvider.overrideWith(() => chat),
              parentThreadActorProvider(_guildId, _parentId).overrideWithValue(
                const ThreadActor(
                  permissions:
                      PermissionBits.viewChannel |
                      PermissionBits.sendMessages |
                      PermissionBits.readMessageHistory |
                      ThreadPermissionBits.createPublicThreads |
                      ThreadPermissionBits.sendMessagesInThreads,
                ),
              ),
            ],
          ),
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
            home: Scaffold(
              body: Consumer(
                builder: (BuildContext context, WidgetRef ref, _) => Center(
                  child: ElevatedButton(
                    onPressed: () =>
                        showCreateThreadSheet(context, ref, parent: _parent),
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      final Finder textFields = find.byType(EditableText);
      expect(textFields, findsNWidgets(2));
      await tester.enterText(textFields.at(0), 'Release Checklist');
      await tester.enterText(textFields.at(1), 'Starter details here');
      await tester.pump();

      await tester.tap(find.text(testL10n.threadCreate).last);
      await tester.pump();

      // User swipes down / pops the bottom sheet while POST /threads is still
      // awaiting network completion.
      rootNavigatorKey.currentState!.pop();
      await tester.pumpAndSettle();

      // Now POST /threads resolves on the server.
      threads.createCompleter.complete(
        StartForumThreadResponse.fromJson(_createdThreadJson()),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final db.Channel? saved = await database.channelDao.getChannelById(
        _createdThreadId,
      );
      expect(saved, isNotNull);
      expect(chat.forgotten, <String>[_createdThreadId]);
      expect(messages.sentMessages, <(String, String)>[
        (_createdThreadId, 'Starter details here'),
      ]);
    },
  );

  testWidgets(
    'held CreateThreadSheet Send-as-account toast refuses to mark or create thread after edits (F-280)',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        PersonaPref.hadPersonas.keyFor(kTestAccountUserId): true,
      });
      final db.FluxerDatabase database = openTestDatabase();
      final _SlowThreadsRepository threads = _SlowThreadsRepository(database);
      final _RecordingMessageRepository messages =
          _RecordingMessageRepository();
      final _FakeChatViewModel chat = _FakeChatViewModel();
      final ProviderContainer container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: database,
          extra: [
            blockedUserIdsProvider.overrideWithValue(const <String>{}),
            threadsRepositoryProvider.overrideWithValue(threads),
            messageRepositoryProvider.overrideWithValue(messages),
            chatViewModelProvider.overrideWith(() => chat),
            myPersonasProvider.overrideWith(_HeldThreadPersonas.new),
            activePersonaProvider.overrideWith(_HeldThreadActivePersona.new),
            parentThreadActorProvider(_guildId, _parentId).overrideWithValue(
              const ThreadActor(
                permissions:
                    PermissionBits.viewChannel |
                    PermissionBits.sendMessages |
                    PermissionBits.readMessageHistory |
                    ThreadPermissionBits.createPublicThreads |
                    ThreadPermissionBits.sendMessagesInThreads,
              ),
            ),
          ],
        ),
      );
      addTearDown(container.dispose);
      final colorTheme = buildDarkColorTheme();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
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
            home: Scaffold(
              body: Consumer(
                builder: (BuildContext context, WidgetRef ref, _) => Center(
                  child: ElevatedButton(
                    onPressed: () =>
                        showCreateThreadSheet(context, ref, parent: _parent),
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      final Finder textFields = find.byType(EditableText);
      expect(textFields, findsNWidgets(2));
      await tester.enterText(textFields.at(0), 'Original Thread');
      await tester.enterText(textFields.at(1), 'Original starter');
      await tester.pump();

      await tester.tap(find.text(testL10n.threadCreate).last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(threads.createCalls, 0);
      final List<ToastEntry> toasts = container.read(toastProvider);
      expect(toasts, hasLength(1));
      final VoidCallback? toastAction = toasts.single.toast.action?.onPressed;
      expect(toastAction, isNotNull);

      // Edit thread starter text after the held toast appeared.
      await tester.enterText(textFields.at(1), 'Modified starter');
      await tester.pump();

      toastAction!();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(container.read(personaSendAsAccountOnceProvider), isEmpty);
      expect(threads.createCalls, 0);
      expect(messages.sentMessages, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'CreateThreadSheet creates a private thread when user only has createPrivateThreads permission (F-295/F-307/F-310)',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final db.FluxerDatabase database = openTestDatabase();
      final _SlowThreadsRepository threads = _SlowThreadsRepository(database);
      final _RecordingMessageRepository messages =
          _RecordingMessageRepository();
      final _FakeChatViewModel chat = _FakeChatViewModel();
      final colorTheme = buildDarkColorTheme();

      await tester.pumpWidget(
        ProviderScope(
          overrides: coreTestProviderOverrides(
            database: database,
            extra: [
              blockedUserIdsProvider.overrideWithValue(const <String>{}),
              threadsRepositoryProvider.overrideWithValue(threads),
              messageRepositoryProvider.overrideWithValue(messages),
              chatViewModelProvider.overrideWith(() => chat),
              parentThreadActorProvider(_guildId, _parentId).overrideWithValue(
                const ThreadActor(
                  permissions:
                      PermissionBits.viewChannel |
                      PermissionBits.sendMessages |
                      PermissionBits.readMessageHistory |
                      ThreadPermissionBits.createPrivateThreads |
                      ThreadPermissionBits.sendMessagesInThreads,
                ),
              ),
            ],
          ),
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
            home: Scaffold(
              body: Consumer(
                builder: (BuildContext context, WidgetRef ref, _) => Center(
                  child: ElevatedButton(
                    onPressed: () =>
                        showCreateThreadSheet(context, ref, parent: _parent),
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text(testL10n.threadPrivate), findsNothing);
      final Finder textFields = find.byType(EditableText);
      expect(textFields, findsNWidgets(2));
      await tester.enterText(textFields.at(0), 'Private Checklist');
      await tester.enterText(textFields.at(1), 'Private starter');
      await tester.pump();

      await tester.tap(find.text(testL10n.threadCreate).last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(threads.createCalls, 1);
      expect(threads.startBodies.single.toJson()['type'], 12);

      rootNavigatorKey.currentState!.pop();
      await tester.pumpAndSettle();

      threads.createCompleter.complete(
        StartForumThreadResponse.fromJson(<String, Object?>{
          ..._createdThreadJson(),
          'type': 12,
        }),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(messages.sentMessages, <(String, String)>[
        (_createdThreadId, 'Private starter'),
      ]);
    },
  );

  testWidgets(
    'CreateThreadSheet proceeds when channel persona states finish loading during submit (F-308/F-311)',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final db.FluxerDatabase database = openTestDatabase();
      final _SlowThreadsRepository threads = _SlowThreadsRepository(database);
      final _RecordingMessageRepository messages =
          _RecordingMessageRepository();
      final _FakeChatViewModel chat = _FakeChatViewModel();
      final _DelayedChannelStateThreadPersona activePersonas =
          _DelayedChannelStateThreadPersona();
      final ProviderContainer container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: database,
          extra: [
            blockedUserIdsProvider.overrideWithValue(const <String>{}),
            threadsRepositoryProvider.overrideWithValue(threads),
            messageRepositoryProvider.overrideWithValue(messages),
            chatViewModelProvider.overrideWith(() => chat),
            myPersonasProvider.overrideWith(_LoadedThreadPersonas.new),
            activePersonaProvider.overrideWith(() => activePersonas),
            parentThreadActorProvider(_guildId, _parentId).overrideWithValue(
              const ThreadActor(
                permissions:
                    PermissionBits.viewChannel |
                    PermissionBits.sendMessages |
                    PermissionBits.readMessageHistory |
                    ThreadPermissionBits.createPublicThreads |
                    ThreadPermissionBits.sendMessagesInThreads,
              ),
            ),
          ],
        ),
      );
      addTearDown(container.dispose);
      final colorTheme = buildDarkColorTheme();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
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
            home: Scaffold(
              body: Consumer(
                builder: (BuildContext context, WidgetRef ref, _) => Center(
                  child: ElevatedButton(
                    onPressed: () =>
                        showCreateThreadSheet(context, ref, parent: _parent),
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      final Finder textFields = find.byType(EditableText);
      await tester.enterText(textFields.at(0), 'Saved Persona Thread');
      await tester.enterText(textFields.at(1), 'Plain starter');
      await tester.pump();

      await tester.tap(find.text(testL10n.threadCreate).last);
      await tester.pump();
      await activePersonas.waitReached.future;
      expect(threads.createCalls, 0);

      activePersonas.finishLoading('p_alpha');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(threads.createCalls, 1);
      expect(threads.startBodies.single.toJson()['persona_id'], 'p_alpha');

      rootNavigatorKey.currentState!.pop();
      await tester.pumpAndSettle();

      threads.createCompleter.complete(
        StartForumThreadResponse.fromJson(_createdThreadJson()),
      );
      await tester.pumpAndSettle();

      expect(messages.sentMessages, <(String, String)>[
        (_createdThreadId, 'Plain starter'),
      ]);
      expect(messages.sentPersonas.single?['id'], 'p_alpha');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'a thread without a first message is started as the selected persona (tyne-chat/tyne#358)',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final db.FluxerDatabase database = openTestDatabase();
      final _SlowThreadsRepository threads = _SlowThreadsRepository(database);
      final _RecordingMessageRepository messages =
          _RecordingMessageRepository();
      final _FakeChatViewModel chat = _FakeChatViewModel();
      final ProviderContainer container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: database,
          extra: [
            blockedUserIdsProvider.overrideWithValue(const <String>{}),
            threadsRepositoryProvider.overrideWithValue(threads),
            messageRepositoryProvider.overrideWithValue(messages),
            chatViewModelProvider.overrideWith(() => chat),
            myPersonasProvider.overrideWith(_LoadedThreadPersonas.new),
            activePersonaProvider.overrideWith(_SelectedThreadPersona.new),
            parentThreadActorProvider(_guildId, _parentId).overrideWithValue(
              const ThreadActor(
                permissions:
                    PermissionBits.viewChannel |
                    PermissionBits.sendMessages |
                    PermissionBits.readMessageHistory |
                    ThreadPermissionBits.createPublicThreads |
                    ThreadPermissionBits.sendMessagesInThreads,
              ),
            ),
          ],
        ),
      );
      addTearDown(container.dispose);
      final colorTheme = buildDarkColorTheme();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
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
            home: Scaffold(
              body: Consumer(
                builder: (BuildContext context, WidgetRef ref, _) => Center(
                  child: ElevatedButton(
                    onPressed: () =>
                        showCreateThreadSheet(context, ref, parent: _parent),
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      final Finder textFields = find.byType(EditableText);
      await tester.enterText(textFields.at(0), 'Quiet Thread');
      await tester.pump();

      await tester.tap(find.text(testL10n.threadCreate).last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(threads.createCalls, 1);
      expect(threads.startBodies.single.toJson()['persona_id'], 'p_alpha');

      rootNavigatorKey.currentState!.pop();
      await tester.pumpAndSettle();

      threads.createCompleter.complete(
        StartForumThreadResponse.fromJson(_createdThreadJson()),
      );
      await tester.pumpAndSettle();

      expect(messages.sentMessages, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'switching accounts while CreateThreadSheet awaits _create skips DB writes and starter sendMessage (F-296)',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final db.FluxerDatabase database = openTestDatabase();
      final _SlowThreadsRepository threads = _SlowThreadsRepository(database);
      final _RecordingMessageRepository messages =
          _RecordingMessageRepository();
      final _FakeChatViewModel chat = _FakeChatViewModel();
      final ProviderContainer container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: database,
          extra: [
            currentUserIdProvider.overrideWith(_MutableThreadUserId.new),
            blockedUserIdsProvider.overrideWithValue(const <String>{}),
            threadsRepositoryProvider.overrideWithValue(threads),
            messageRepositoryProvider.overrideWithValue(messages),
            chatViewModelProvider.overrideWith(() => chat),
            parentThreadActorProvider(_guildId, _parentId).overrideWithValue(
              const ThreadActor(
                permissions:
                    PermissionBits.viewChannel |
                    PermissionBits.sendMessages |
                    PermissionBits.readMessageHistory |
                    ThreadPermissionBits.createPublicThreads |
                    ThreadPermissionBits.sendMessagesInThreads,
              ),
            ),
          ],
        ),
      );
      addTearDown(container.dispose);
      final colorTheme = buildDarkColorTheme();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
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
            home: Scaffold(
              body: Consumer(
                builder: (BuildContext context, WidgetRef ref, _) => Center(
                  child: ElevatedButton(
                    onPressed: () =>
                        showCreateThreadSheet(context, ref, parent: _parent),
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      final Finder textFields = find.byType(EditableText);
      await tester.enterText(textFields.at(0), 'Account A Thread');
      await tester.enterText(textFields.at(1), 'Account A starter');
      await tester.pump();

      await tester.tap(find.text(testL10n.threadCreate).last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(threads.createCalls, 1);

      (container.read(currentUserIdProvider.notifier) as _MutableThreadUserId)
          .set('u2');
      container.read(forkAuthSessionEpochProvider.notifier).bump();

      threads.createCompleter.complete(
        StartForumThreadResponse.fromJson(_createdThreadJson()),
      );
      await tester.pumpAndSettle();

      expect(
        await database.channelDao.getChannelById(_createdThreadId),
        isNull,
      );
      expect(chat.forgotten, isEmpty);
      expect(messages.sentMessages, isEmpty);
      expect(container.read(toastProvider), isEmpty);
      expect(tester.takeException(), isNull);
    },
  );
}

class _HeldThreadPersonas extends MyPersonasNotifier {
  @override
  AsyncValue<List<Persona>> build() =>
      const AsyncValue<List<Persona>>.loading();

  @override
  bool get hadPersonas => true;

  @override
  Future<List<Persona>?> whenLoaded({
    Duration timeout = const Duration(seconds: 5),
  }) async => null;
}

class _HeldThreadActivePersona extends ActivePersonaNotifier {
  @override
  ActivePersonaState build() => const ActivePersonaState(
    mode: PersonaMode.last,
    scope: PersonaScope.channel,
    channelPersonaIds: <String, String>{_parentId: 'p_alpha'},
  );

  @override
  bool get channelStatesLoaded => true;
}

class _LoadedThreadPersonas extends MyPersonasNotifier {
  static const List<Persona> _items = <Persona>[
    Persona(id: 'p_alpha', name: 'Alpha'),
  ];

  @override
  AsyncValue<List<Persona>> build() =>
      const AsyncValue<List<Persona>>.data(_items);

  @override
  bool get hadPersonas => true;

  @override
  Future<List<Persona>?> whenLoaded({
    Duration timeout = const Duration(seconds: 5),
  }) async => _items;
}

class _DelayedChannelStateThreadPersona extends ActivePersonaNotifier {
  bool _loaded = false;
  final Completer<void> waitReached = Completer<void>();
  final Completer<void> _stateGate = Completer<void>();
  String? _loadedPersonaId;

  @override
  ActivePersonaState build() => const ActivePersonaState(
    mode: PersonaMode.last,
    scope: PersonaScope.channel,
  );

  @override
  bool get channelStatesLoaded => _loaded;

  @override
  Future<bool> whenChannelStatesLoaded({
    Duration timeout = const Duration(seconds: 5),
  }) async {
    if (!waitReached.isCompleted) {
      waitReached.complete();
    }
    await _stateGate.future;
    _loaded = true;
    final String? personaId = _loadedPersonaId;
    if (personaId != null) {
      state = state.copyWith(
        channelPersonaIds: <String, String>{_parentId: personaId},
      );
    }
    return true;
  }

  void finishLoading(String personaId) {
    _loadedPersonaId = personaId;
    if (!_stateGate.isCompleted) {
      _stateGate.complete();
    }
  }
}

class _SelectedThreadPersona extends ActivePersonaNotifier {
  @override
  ActivePersonaState build() => const ActivePersonaState(
    scope: PersonaScope.channel,
    channelPersonaIds: <String, String>{_parentId: 'p_alpha'},
  );

  @override
  bool get channelStatesLoaded => true;
}

class _MutableThreadUserId extends CurrentUserId {
  @override
  String? build() => 'u1';
}
