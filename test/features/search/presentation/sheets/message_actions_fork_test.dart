// Fork: tyne-chat/tyne#946 — deleting a message from the search results keeps
// working when the result's tile unmounts while the confirmation is open.
// Root ProviderScope built by a helper; the lint only exempts a
// ProviderScope written inline in pumpWidget.
// ignore_for_file: riverpod_lint/scoped_providers_should_specify_dependencies

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' as db;
import 'package:fluxer_app/core/experiments/experiments_provider.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/core/router/route_state_providers.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/chat/data/message_repository.dart';
import 'package:fluxer_app/features/chat/domain/favorite_meme.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_providers.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/providers/messages/saved_message_provider.dart';
import 'package:fluxer_app/features/chat/providers/messages/translation_provider.dart';
import 'package:fluxer_app/features/chat/providers/pickers/favorite_media_provider.dart';
import 'package:fluxer_app/features/profile/providers/persona_providers.dart';
import 'package:fluxer_app/features/search/domain/result_entry.dart';
import 'package:fluxer_app/features/search/presentation/sheets/message_actions.dart';
import 'package:fluxer_app/features/settings/providers/preferences/chat_preferences_provider.dart';
import 'package:fluxer_app/features/ui/button/fluxer_button.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_dart/export.dart';

import '../../../../helpers/core_test_provider_overrides.dart';
import '../../../../helpers/fork_no_personas.dart';
import '../../../../helpers/open_test_database.dart';
import '../../../../helpers/test_account_user_id.dart';
import '../../../../helpers/test_l10n.dart';

const String _searchChannelId = 'dm-1';

Message _ownMessage({required String id, required String channelId}) {
  return Message(
    id: id,
    channelId: channelId,
    authorId: kTestAccountUserId,
    authorName: 'Me',
    content: 'found it',
    timestamp: DateTime.utc(2026, 12, 15),
  );
}

class _RecordingChatViewModel extends ChatViewModel {
  final List<String> deletedIds = <String>[];

  @override
  ChatViewState build() =>
      ChatViewState.empty.copyWith(channelId: _searchChannelId);

  @override
  Future<void> deleteMessage(String messageId) async {
    deletedIds.add(messageId);
  }
}

class _RecordingMessageRepository extends MessageRepository {
  _RecordingMessageRepository(db.FluxerDatabase database)
    : super(FluxerClient(Dio()), Dio(), database, kTestAccountUserId);

  final List<(String channelId, String messageId)> deleted =
      <(String channelId, String messageId)>[];

  @override
  Future<void> deleteMessage({
    required String channelId,
    required String messageId,
  }) async {
    deleted.add((channelId, messageId));
  }
}

class _ResultTileHost extends StatefulWidget {
  const _ResultTileHost({required this.entry, required this.onDeleted});

  final MessageSearchResultEntry entry;
  final VoidCallback onDeleted;

  @override
  State<_ResultTileHost> createState() => _ResultTileHostState();
}

class _ResultTileHostState extends State<_ResultTileHost> {
  bool _showTile = true;

  void hideTile() => setState(() => _showTile = false);

  @override
  Widget build(BuildContext context) {
    if (!_showTile) {
      return const SizedBox.shrink();
    }
    // The tile is a ConsumerWidget upstream (ChannelSearchResultTile): its
    // context and ref go away together.
    return Consumer(
      builder: (BuildContext tileContext, WidgetRef tileRef, _) {
        return ElevatedButton(
          onPressed: () => unawaited(
            showSearchMessageActions(
              tileContext,
              tileRef,
              entry: widget.entry,
              searchChannelId: _searchChannelId,
              onJump: () {},
              onDeleted: widget.onDeleted,
            ),
          ),
          child: const Text('Open'),
        );
      },
    );
  }
}

Finder get _deleteAction => find.text(testL10n.chatMessageDelete);

Finder get _confirmButton =>
    find.widgetWithText(FluxerButton, testL10n.chatMessageDelete);

Finder get _confirmDescription =>
    find.text(testL10n.chatMessageDeleteConfirmDescription);

Future<void> _deleteAfterTileUnmounts(
  WidgetTester tester, {
  required Message message,
  required _RecordingChatViewModel chat,
  required _RecordingMessageRepository repository,
  required db.FluxerDatabase database,
  required VoidCallback onDeleted,
}) async {
  final colorTheme = buildDarkColorTheme();
  await tester.pumpWidget(
    ProviderScope(
      overrides: coreTestProviderOverrides(
        database: database,
        extra: [
          // No requests: the test's HTTP answers 400 to everything.
          experimentsProvider.overrideWithValue(null),
          myPersonasProvider.overrideWith(ForkNoPersonas.new),
          activeGuildIdProvider.overrideWithValue(null),
          chatPreferencesProvider.overrideWithValue(
            const ChatPreferencesState(),
          ),
          chatViewModelProvider.overrideWith(() => chat),
          messageRepositoryProvider.overrideWithValue(repository),
          isMessageSavedProvider(
            message.id,
          ).overrideWith((ref) => Stream<bool>.value(false)),
          favoriteMemesProvider.overrideWith(
            (ref) => Stream<List<FavoriteMeme>>.value(const <FavoriteMeme>[]),
          ),
          messageTranslationAvailableProvider.overrideWith(
            (ref) => Future<bool>.value(false),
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
          body: _ResultTileHost(
            // A DM result: no guild, so no permission read before the sheet.
            entry: MessageSearchResultEntry(message: message),
            onDeleted: onDeleted,
          ),
        ),
      ),
    ),
  );

  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(_deleteAction);
  await tester.pumpAndSettle();
  await tester.tap(_deleteAction);
  await tester.pumpAndSettle();
  expect(_confirmDescription, findsOneWidget);

  tester.state<_ResultTileHostState>(find.byType(_ResultTileHost)).hideTile();
  await tester.pump();
  expect(find.text('Open'), findsNothing);

  await tester.tap(_confirmButton);
  await tester.pumpAndSettle();
  expect(_confirmDescription, findsNothing);
}

void main() {
  late db.FluxerDatabase database;

  setUp(() {
    database = openTestDatabase();
  });

  testWidgets(
    'deletes a result from the searched channel after its tile unmounts',
    (tester) async {
      final _RecordingChatViewModel chat = _RecordingChatViewModel();
      final _RecordingMessageRepository repository =
          _RecordingMessageRepository(database);
      int deletedCalls = 0;
      try {
        await _deleteAfterTileUnmounts(
          tester,
          message: _ownMessage(id: 'm-same', channelId: _searchChannelId),
          chat: chat,
          repository: repository,
          database: database,
          onDeleted: () => deletedCalls++,
        );

        expect(chat.deletedIds, <String>['m-same']);
        expect(repository.deleted, isEmpty);
        expect(deletedCalls, 1);
      } finally {
        await releaseTestWidgetTree(tester);
      }
    },
  );

  testWidgets("deletes another channel's result after its tile unmounts", (
    tester,
  ) async {
    final _RecordingChatViewModel chat = _RecordingChatViewModel();
    final _RecordingMessageRepository repository = _RecordingMessageRepository(
      database,
    );
    int deletedCalls = 0;
    try {
      await _deleteAfterTileUnmounts(
        tester,
        message: _ownMessage(id: 'm-other', channelId: 'dm-2'),
        chat: chat,
        repository: repository,
        database: database,
        onDeleted: () => deletedCalls++,
      );

      expect(repository.deleted, <(String, String)>[('dm-2', 'm-other')]);
      expect(chat.deletedIds, isEmpty);
      expect(deletedCalls, 1);
    } finally {
      await releaseTestWidgetTree(tester);
    }
  });
}
