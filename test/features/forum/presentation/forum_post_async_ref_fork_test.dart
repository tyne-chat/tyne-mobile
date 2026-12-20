// Fork: tyne-chat/tyne#946 — regression tests for ForumPostComposerSheet
// dismissed mid-create, updateForumPost caller unmount, and
// toggleForumDefaultReaction caller unmount.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/api/fluxer_client_provider.dart';
import 'package:fluxer_app/core/api/fork_session_request_guard.dart';
import 'package:fluxer_app/core/api/session_auth_interceptor.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' as db;
import 'package:fluxer_app/core/permissions/thread_permissions.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/channels/domain/channel.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/utils/composer/composer_persona_resolution.dart';
import 'package:fluxer_app/features/forum/data/forum_repository.dart';
import 'package:fluxer_app/features/forum/presentation/post_actions.dart';
import 'package:fluxer_app/features/forum/presentation/sheets/post_composer_sheet.dart';
import 'package:fluxer_app/features/forum/presentation/widgets/post_card.dart';
import 'package:fluxer_app/features/forum/providers/first_messages_provider.dart';
import 'package:fluxer_app/features/profile/data/persona_prefs.dart';
import 'package:fluxer_app/features/profile/domain/persona.dart';
import 'package:fluxer_app/features/profile/providers/persona_providers.dart';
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

const String _guildId = 'g1';
const String _forumId = 'f1';
const String _postId = 'post-101';

final Channel _forum = Channel(
  id: _forumId,
  guildId: _guildId,
  name: 'questions',
  type: ChannelType.guildForum,
  rateLimitPerUser: 30,
  defaultReactionEmojiJson: jsonEncode(<String, Object?>{
    'emoji_id': null,
    'emoji_name': '❤️',
  }),
);

const Channel _post = Channel(
  id: _postId,
  guildId: _guildId,
  parentId: _forumId,
  name: 'How to test?',
  type: ChannelType.publicThread,
);

class _SlowForumRepository extends Fake implements ForumRepository {
  int createCalls = 0;
  final List<ForumPostDraft> submittedDrafts = <ForumPostDraft>[];
  final Completer<({String postId, Message? firstMessage})> createCompleter =
      Completer<({String postId, Message? firstMessage})>();
  final Completer<Channel> updateCompleter = Completer<Channel>();
  final Completer<void> reactCompleter = Completer<void>();

  @override
  Future<({String postId, Message? firstMessage})> createPost({
    required String guildId,
    required String forumId,
    required ForumPostDraft draft,
  }) {
    createCalls++;
    submittedDrafts.add(draft);
    return createCompleter.future;
  }

  @override
  Future<Channel> updatePost({
    required String guildId,
    required String postId,
    required Map<String, Object?> patch,
  }) => updateCompleter.future;

  @override
  Future<void> reactToPost({
    required String guildId,
    required String postId,
    required String emoji,
    required bool add,
  }) => reactCompleter.future;
}

void main() {
  testWidgets(
    'dismissing ForumPostComposerSheet while createPost awaits still caches firstMessage and starts cooldown without StateError',
    (WidgetTester tester) async {
      final db.FluxerDatabase database = openTestDatabase();
      final _SlowForumRepository repo = _SlowForumRepository();
      final ProviderContainer container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: database,
          extra: [
            forumRepositoryProvider.overrideWithValue(repo),
            parentThreadActorProvider(_guildId, _forumId).overrideWithValue(
              const ThreadActor(
                permissions:
                    PermissionBits.viewChannel |
                    PermissionBits.sendMessages |
                    ThreadPermissionBits.createPublicThreads,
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
                        showForumPostComposerSheet(context, ref, forum: _forum),
                    child: const Text('New Post'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('New Post'));
      await tester.pumpAndSettle();

      final Finder fields = find.byType(EditableText);
      await tester.enterText(fields.at(0), 'How to test?');
      await tester.enterText(fields.at(1), 'Details inside');
      await tester.pump();

      await tester.ensureVisible(find.text(testL10n.forumPostSubmit));
      await tester.pumpAndSettle();
      await tester.tap(find.text(testL10n.forumPostSubmit));
      await tester.pump();

      // Dismiss the sheet while `createPost` is in flight.
      Navigator.of(tester.element(find.byType(EditableText).first)).pop();
      await tester.pumpAndSettle();

      final Message starter = Message(
        id: _postId,
        channelId: _postId,
        authorId: '42',
        authorName: 'Alice',
        content: 'Details inside',
        timestamp: DateTime.utc(2026, 11, 26, 12),
      );
      repo.createCompleter.complete((postId: _postId, firstMessage: starter));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(tester.takeException(), isNull);
      final String uid = readAccountUserId(container);
      expect(
        container.read(forumFirstMessagesProvider(uid))[_postId]?.content,
        'Details inside',
      );
      expect(
        container
            .read(threadCreateCooldownsProvider.notifier)
            .remainingSeconds(_forumId),
        greaterThan(0),
      );
    },
  );

  testWidgets(
    'updateForumPost and toggleForumDefaultReaction show toasts without StateError when caller unmounts mid-request',
    (WidgetTester tester) async {
      final db.FluxerDatabase database = openTestDatabase();
      final _SlowForumRepository repo = _SlowForumRepository();
      final ValueNotifier<bool> mountCaller = ValueNotifier<bool>(true);
      addTearDown(mountCaller.dispose);
      final ProviderContainer container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: database,
          extra: [forumRepositoryProvider.overrideWithValue(repo)],
        ),
      );
      addTearDown(container.dispose);

      Object? updateErr;
      bool? updateResult;
      Object? reactErr;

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
              body: ValueListenableBuilder<bool>(
                valueListenable: mountCaller,
                builder: (_, bool mounted, _) {
                  if (!mounted) {
                    return const SizedBox.shrink();
                  }
                  return Consumer(
                    builder: (BuildContext context, WidgetRef ref, _) => Column(
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            unawaited(
                              updateForumPost(
                                context,
                                ref,
                                _post,
                                const <String, Object?>{'flags': 2},
                                successMessage: 'Post pinned',
                              ).then(
                                (bool ok) => updateResult = ok,
                                onError: (Object e) => updateErr = e,
                              ),
                            );
                            unawaited(
                              toggleForumDefaultReaction(
                                context,
                                ref,
                                _forum,
                                ForumPostCardData(
                                  forum: _forum,
                                  post: _post,
                                  firstMessageLoaded: true,
                                  firstMessage: Message(
                                    id: _postId,
                                    channelId: _postId,
                                    authorId: '42',
                                    authorName: 'Alice',
                                    content: 'hello',
                                    timestamp: DateTime.utc(2026, 11, 26),
                                  ),
                                ),
                              ).catchError((Object e) {
                                reactErr = e;
                              }),
                            );
                          },
                          child: const Text('Run Actions'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Run Actions'));
      await tester.pump();

      mountCaller.value = false;
      await tester.pump();

      repo.updateCompleter.complete(_post);
      await tester.pump();
      expect(updateErr, isNull);
      expect(updateResult, isTrue);
      expect(container.read(toastProvider).last.toast.message, 'Post pinned');

      repo.reactCompleter.completeError(Exception('rate limited'));
      await tester.pump();
      expect(reactErr, isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'held forum post Send-as-account toast refuses to mark or submit after the draft is edited (F-280)',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        PersonaPref.hadPersonas.keyFor(kTestAccountUserId): true,
      });
      final db.FluxerDatabase database = openTestDatabase();
      final _SlowForumRepository repo = _SlowForumRepository();
      final ProviderContainer container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: database,
          extra: [
            forumRepositoryProvider.overrideWithValue(repo),
            myPersonasProvider.overrideWith(_HeldForumPersonas.new),
            activePersonaProvider.overrideWith(_HeldForumActivePersona.new),
            parentThreadActorProvider(_guildId, _forumId).overrideWithValue(
              const ThreadActor(
                permissions:
                    PermissionBits.viewChannel |
                    PermissionBits.sendMessages |
                    ThreadPermissionBits.createPublicThreads,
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
                        showForumPostComposerSheet(context, ref, forum: _forum),
                    child: const Text('New Post'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('New Post'));
      await tester.pumpAndSettle();

      final Finder fields = find.byType(EditableText);
      await tester.enterText(fields.at(0), 'Original title');
      await tester.enterText(fields.at(1), 'Original body');
      await tester.pump();

      await tester.ensureVisible(find.text(testL10n.forumPostSubmit));
      await tester.pumpAndSettle();
      await tester.tap(find.text(testL10n.forumPostSubmit));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(repo.createCalls, 0);
      final List<ToastEntry> toasts = container.read(toastProvider);
      expect(toasts, hasLength(1));
      final VoidCallback? toastAction = toasts.single.toast.action?.onPressed;
      expect(toastAction, isNotNull);

      // User edits the post while the held toast is visible.
      await tester.enterText(fields.at(1), 'Replacement body');
      await tester.pump();

      toastAction!();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(container.read(personaSendAsAccountOnceProvider), isEmpty);
      expect(repo.createCalls, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'ForumPostComposerSheet proceeds when channel persona states finish loading during submit (F-308/F-311)',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final db.FluxerDatabase database = openTestDatabase();
      final _SlowForumRepository repo = _SlowForumRepository();
      final _DelayedChannelStateForumPersona activePersonas =
          _DelayedChannelStateForumPersona();
      final ProviderContainer container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: database,
          extra: [
            forumRepositoryProvider.overrideWithValue(repo),
            myPersonasProvider.overrideWith(_LoadedForumPersonas.new),
            activePersonaProvider.overrideWith(() => activePersonas),
            parentThreadActorProvider(_guildId, _forumId).overrideWithValue(
              const ThreadActor(
                permissions:
                    PermissionBits.viewChannel |
                    PermissionBits.sendMessages |
                    ThreadPermissionBits.createPublicThreads,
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
                        showForumPostComposerSheet(context, ref, forum: _forum),
                    child: const Text('New Post'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('New Post'));
      await tester.pumpAndSettle();

      final Finder fields = find.byType(EditableText);
      await tester.enterText(fields.at(0), 'Saved Persona Title');
      await tester.enterText(fields.at(1), 'Saved Persona Body');
      await tester.pump();

      await tester.ensureVisible(find.text(testL10n.forumPostSubmit));
      await tester.pumpAndSettle();
      await tester.tap(find.text(testL10n.forumPostSubmit));
      await tester.pump();

      await activePersonas.waitReached.future;
      expect(repo.createCalls, 0);

      activePersonas.finishLoading('p_alpha');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(repo.createCalls, 1);
      expect(repo.submittedDrafts.single.personaData?['id'], 'p_alpha');

      Navigator.of(tester.element(find.byType(EditableText).first)).pop();
      await tester.pumpAndSettle();
      repo.createCompleter.complete((postId: _postId, firstMessage: null));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'ForumPostComposerSheet and ForumRepository cancel multipart upload and skip DB writes on account switch (F-297)',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final db.FluxerDatabase database = openTestDatabase();
      const String notePath = '/tmp/forum-f297-note.txt';
      final FilePickerPlatform priorPicker = FilePickerPlatform.instance;
      FilePickerPlatform.instance = _FakeForumFilePicker(<PlatformFile>[
        _FakeForumPlatformFile(notePath, name: 'note.txt'),
      ]);
      addTearDown(() => FilePickerPlatform.instance = priorPicker);

      final _GatedFakeFile gatedFile = _GatedFakeFile(notePath);
      final _RecordingForumHttpAdapter adapter = _RecordingForumHttpAdapter();
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapter;
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final ProviderContainer container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: database,
          extra: [
            fluxerDioProvider.overrideWithValue(dio),
            fluxerClientProvider.overrideWithValue(client),
            currentUserIdProvider.overrideWith(_MutableForumUserId.new),
            fluxerAuthTokenProvider.overrideWith(_MutableForumAuthToken.new),
            parentThreadActorProvider(_guildId, _forumId).overrideWithValue(
              const ThreadActor(
                permissions:
                    PermissionBits.viewChannel |
                    PermissionBits.sendMessages |
                    ThreadPermissionBits.createPublicThreads,
              ),
            ),
          ],
        ),
      );
      addTearDown(container.dispose);
      dio.interceptors.add(
        SessionAuthInterceptor(
          readToken: () => container.read(fluxerAuthTokenProvider),
          readCurrentUserId: () => container.read(currentUserIdProvider),
          readSessionEpoch: () => container.read(forkAuthSessionEpochProvider),
        ),
      );

      final colorTheme = buildDarkColorTheme();
      await IOOverrides.runZoned(() async {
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
                      onPressed: () => showForumPostComposerSheet(
                        context,
                        ref,
                        forum: _forum,
                      ),
                      child: const Text('New Post'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('New Post'));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text(testL10n.forumPostAddFile));
        await tester.pumpAndSettle();
        await tester.tap(find.text(testL10n.forumPostAddFile));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.text('note.txt'), findsOneWidget);

        final Finder fields = find.byType(EditableText);
        await tester.enterText(fields.at(0), 'Attachment Title');
        await tester.enterText(fields.at(1), 'Attachment Body');
        await tester.pump();

        await tester.ensureVisible(find.text(testL10n.forumPostSubmit));
        await tester.pumpAndSettle();
        await tester.tap(find.text(testL10n.forumPostSubmit));
        await tester.pump();
        for (int i = 0; i < 40 && !gatedFile.lengthReached.isCompleted; i++) {
          await tester.pump(const Duration(milliseconds: 5));
        }
        expect(gatedFile.lengthReached.isCompleted, isTrue);
        expect(adapter.threadPosts, isEmpty);

        (container.read(currentUserIdProvider.notifier) as _MutableForumUserId)
            .set('u2');
        (container.read(fluxerAuthTokenProvider.notifier)
                as _MutableForumAuthToken)
            .setToken('tok-u2', issuerBaseUrl: 'https://api.fluxer.test/v1');
        container.read(forkAuthSessionEpochProvider.notifier).bump();

        gatedFile.lengthGate.complete();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(adapter.threadPosts, isEmpty);
        expect(await database.channelDao.getChannelById(_postId), isNull);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      }, createFile: (String p) => p == notePath ? gatedFile : File(p));
    },
  );

  test(
    'ForumRepository.createPost skips _storePosts when account switches during HTTP wait (F-297)',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final db.FluxerDatabase database = openTestDatabase();
      final _RecordingForumHttpAdapter adapter = _RecordingForumHttpAdapter();
      final Completer<void> postReached = Completer<void>();
      final Completer<void> postGate = Completer<void>();
      adapter.beforePost = () async {
        if (!postReached.isCompleted) {
          postReached.complete();
        }
        await postGate.future;
      };
      final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.fluxer.test/v1'))
        ..httpClientAdapter = adapter;
      final FluxerClient client = FluxerClient(
        dio,
        baseUrl: 'https://api.fluxer.test/v1',
      );
      final ProviderContainer container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: database,
          extra: [
            fluxerDioProvider.overrideWithValue(dio),
            fluxerClientProvider.overrideWithValue(client),
            currentUserIdProvider.overrideWith(_MutableForumUserId.new),
            fluxerAuthTokenProvider.overrideWith(_MutableForumAuthToken.new),
          ],
        ),
      );
      addTearDown(container.dispose);
      dio.interceptors.add(
        SessionAuthInterceptor(
          readToken: () => container.read(fluxerAuthTokenProvider),
          readCurrentUserId: () => container.read(currentUserIdProvider),
          readSessionEpoch: () => container.read(forkAuthSessionEpochProvider),
        ),
      );

      (container.read(currentUserIdProvider.notifier) as _MutableForumUserId)
          .set('u2');
      (container.read(fluxerAuthTokenProvider.notifier)
              as _MutableForumAuthToken)
          .setToken('tok-u2', issuerBaseUrl: 'https://api.fluxer.test/v1');

      final int epoch2 = container.read(forkAuthSessionEpochProvider);
      final Future<({String postId, Message? firstMessage})> inflight =
          forkRunWithExpectedSession(
            userId: 'u2',
            sessionEpoch: epoch2,
            canPersistResponse: () =>
                container.read(currentUserIdProvider) == 'u2' &&
                container.read(forkAuthSessionEpochProvider) == epoch2,
            action: () => container
                .read(forumRepositoryProvider)
                .createPost(
                  guildId: _guildId,
                  forumId: _forumId,
                  draft: const ForumPostDraft(
                    name: 'In-flight',
                    content: 'Body',
                  ),
                ),
          );
      await postReached.future;
      expect(adapter.threadPosts, hasLength(1));
      expect(adapter.threadPosts.single.$3, 'tok-u2');

      (container.read(currentUserIdProvider.notifier) as _MutableForumUserId)
          .set('u3');
      container.read(forkAuthSessionEpochProvider.notifier).bump();
      postGate.complete();
      await inflight;

      expect(await database.channelDao.getChannelById(_postId), isNull);
    },
  );
}

class _HeldForumPersonas extends MyPersonasNotifier {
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

class _HeldForumActivePersona extends ActivePersonaNotifier {
  @override
  ActivePersonaState build() => const ActivePersonaState(
    mode: PersonaMode.last,
    scope: PersonaScope.channel,
    channelPersonaIds: <String, String>{_forumId: 'p_alpha'},
  );

  @override
  bool get channelStatesLoaded => true;
}

class _LoadedForumPersonas extends MyPersonasNotifier {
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

class _DelayedChannelStateForumPersona extends ActivePersonaNotifier {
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
        channelPersonaIds: <String, String>{_forumId: personaId},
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

class _MutableForumUserId extends CurrentUserId {
  @override
  String? build() => 'u1';
}

class _MutableForumAuthToken extends FluxerAuthToken {
  @override
  String? build() => 'tok-u1';
}

base class _FakeForumPlatformFile extends PlatformFile {
  _FakeForumPlatformFile(String filePath, {required this.name})
    : uri = Uri.file(filePath),
      _xFile = XFile(filePath, name: name);

  @override
  final String name;

  @override
  final Uri uri;

  final XFile _xFile;

  @override
  XFile get xFile => _xFile;

  @override
  int? lengthSync() => 5;

  @override
  Future<int> length() async => 5;

  @override
  Future<Uint8List> readAsBytes() async =>
      Uint8List.fromList(const <int>[104, 101, 108, 108, 111]);

  @override
  Stream<Uint8List> readAsByteStream() => Stream<Uint8List>.value(
    Uint8List.fromList(const <int>[104, 101, 108, 108, 111]),
  );
}

class _FakeForumFilePicker extends FilePickerPlatform {
  _FakeForumFilePicker(this._files);

  final List<PlatformFile> _files;

  @override
  Future<List<PlatformFile>> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    dynamic Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async => _files;
}

class _GatedFakeFile extends Fake implements File {
  _GatedFakeFile(this._path);

  final String _path;
  final Completer<void> lengthReached = Completer<void>();
  final Completer<void> lengthGate = Completer<void>();

  @override
  String get path => _path;

  @override
  bool existsSync() => true;

  @override
  Future<bool> exists() async => true;

  @override
  Future<int> length() async {
    if (!lengthReached.isCompleted) {
      lengthReached.complete();
    }
    await lengthGate.future;
    return 5;
  }

  @override
  Stream<List<int>> openRead([int? start, int? end]) =>
      Stream<List<int>>.value(const <int>[104, 101, 108, 108, 111]);
}

class _RecordingForumHttpAdapter implements HttpClientAdapter {
  final List<(String method, String path, String? auth)> threadPosts =
      <(String method, String path, String? auth)>[];
  Future<void> Function()? beforePost;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (requestStream != null) {
      await requestStream.drain<void>();
    }
    if (options.method != 'POST' ||
        options.path != '/channels/$_forumId/threads') {
      return ResponseBody.fromString(
        '{}',
        404,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    }
    threadPosts.add((
      options.method,
      options.path,
      options.headers['Authorization'] as String?,
    ));
    await beforePost?.call();
    return ResponseBody.fromString(
      jsonEncode(<String, Object?>{
        'id': _postId,
        'type': 11,
        'guild_id': _guildId,
        'parent_id': _forumId,
        'owner_id': 'u2',
        'name': 'In-flight',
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
      }),
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
