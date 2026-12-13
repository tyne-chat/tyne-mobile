// Fork: the `/gif` autocomplete searches once typing pauses, not on every
// keystroke (tyne-chat/tyne#911). Upstream's field skips its typing debounce
// while its list is open and for a `/gif` command's query field, so each
// letter sent its own `GET /gifs/search`. The requests are counted here.
// Kept out of upstream's autocomplete_field_test.dart so that file stays as
// upstream has it.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/api/fluxer_client_provider.dart';
import 'package:fluxer_app/features/chat/domain/composer_slash_command.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/composer/autocomplete_field.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/composer/slash_command_composer.dart';
import 'package:fluxer_app/features/guild_commands/providers/guild_commands_providers.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_dart/export.dart';

import '../../../../../helpers/composer_channel_textarea_harness.dart';
import '../../../../../helpers/open_test_database.dart';

/// Answers `GET /gifs/search` with no GIFs (or [status]) and records the
/// query of each search. Anything else (the composer's own start-up
/// requests) is answered 404.
class _GifApi implements HttpClientAdapter {
  final List<String> searches = <String>[];
  int status = 200;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (!options.uri.path.endsWith('/gifs/search')) {
      return ResponseBody.fromString('Not found', 404);
    }
    searches.add(options.uri.queryParameters['q'] ?? '');
    return ResponseBody.fromString(
      status == 200
          ? '[]'
          : jsonEncode(<String, Object?>{
              'code': 'RATE_LIMITED',
              'message': 'Slow down',
            }),
      status,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// The built-in commands only, without asking the server for community ones.
class _BuiltInCommands extends GuildCommandsNotifier {
  @override
  Future<void> loadForList() async {}

  @override
  List<ComposerSlashCommand> composerCommands(
    List<ComposerSlashCommand> builtIns, {
    required String? channelGuildId,
    required int channelPermissionBits,
  }) => builtIns;
}

/// Less than the field's 300 ms typing debounce: a person typing steadily.
const Duration _letterGap = Duration(milliseconds: 120);

void main() {
  late _GifApi api;

  setUp(() {
    api = _GifApi();
  });

  Future<void> pumpComposer(WidgetTester tester) async {
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://test.fluxer.invalid'))
      ..httpClientAdapter = api;
    await pumpComposerChannelTextareaHarness(
      tester,
      database: openTestDatabase(),
      extraOverrides: [
        fluxerDioProvider.overrideWithValue(dio),
        fluxerClientProvider.overrideWithValue(
          FluxerClient(dio, baseUrl: 'https://test.fluxer.invalid'),
        ),
        guildCommandsProvider.overrideWith(_BuiltInCommands.new),
      ],
    );
  }

  /// Lets the field's debounce and any search it starts run to the end.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
  }

  /// Types [letters] after [prefix] one at a time, [_letterGap] apart.
  Future<void> typeLetters(
    WidgetTester tester,
    Finder field,
    String prefix,
    String letters,
  ) async {
    for (int i = 1; i <= letters.length; i++) {
      await tester.enterText(field, prefix + letters.substring(0, i));
      await tester.pump(_letterGap);
    }
  }

  ComposerAutocompleteFieldState field(WidgetTester tester) =>
      tester.state<ComposerAutocompleteFieldState>(
        find.byType(ComposerAutocompleteField),
      );

  Future<void> finish(WidgetTester tester) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump(const Duration(milliseconds: 400));
    await releaseTestWidgetTree(tester);
  }

  /// Opens the GIF list for an empty query: `/gif ` searches nothing yet.
  Future<void> openGifList(WidgetTester tester) async {
    await tester.enterText(channelComposerField(), '/gif ');
    await settle(tester);
    expect(field(tester).hasOpenMenu, isTrue);
    expect(api.searches, isEmpty);
  }

  testWidgets('typing a /gif query searches once, when typing pauses', (
    WidgetTester tester,
  ) async {
    await pumpComposer(tester);
    await openGifList(tester);

    await typeLetters(tester, channelComposerField(), '/gif ', 'cats');
    expect(api.searches, isEmpty);

    await settle(tester);
    expect(api.searches, <String>['cats']);
    await finish(tester);
  });

  testWidgets(
    "a /gif command's query field searches once, when typing pauses",
    (WidgetTester tester) async {
      await pumpComposer(tester);
      await tester.enterText(channelComposerField(), '/gi');
      await settle(tester);
      await tester.tap(find.text('/gif'));
      await settle(tester);
      final Finder query = find.descendant(
        of: find.byType(SlashCommandComposer),
        matching: find.byType(TextField),
      );
      expect(query, findsOneWidget);

      await typeLetters(tester, query, '', 'cats');
      expect(api.searches, isEmpty);

      await settle(tester);
      expect(api.searches, <String>['cats']);
      await finish(tester);
    },
  );

  testWidgets('a /gif query taken back out before typing pauses is not '
      'searched', (WidgetTester tester) async {
    await pumpComposer(tester);
    await openGifList(tester);

    await typeLetters(tester, channelComposerField(), '/gif ', 'ca');
    await tester.enterText(channelComposerField(), 'hello');
    await settle(tester);

    expect(api.searches, isEmpty);
    expect(field(tester).hasOpenMenu, isFalse);
    await finish(tester);
  });

  testWidgets('a failed /gif search is not retried until the query changes', (
    WidgetTester tester,
  ) async {
    await pumpComposer(tester);
    await openGifList(tester);
    api.status = 429;

    // Upstream's field lets the failure escape its sync as an uncaught error;
    // in the app the zone handler in main.dart drops a 429 as a transient
    // network error. Only the typing runs in this zone, not the expectations.
    final List<Object> uncaught = <Object>[];
    await runZonedGuarded(() async {
      await typeLetters(tester, channelComposerField(), '/gif ', 'cats');
      await settle(tester);
      await tester.pump(const Duration(seconds: 5));
    }, (Object error, StackTrace _) => uncaught.add(error));
    expect(uncaught.single, isA<DioException>());
    expect(api.searches, <String>['cats']);

    api.status = 200;
    await typeLetters(tester, channelComposerField(), '/gif cats', '!');
    await settle(tester);
    expect(api.searches, <String>['cats', 'cats!']);
    await finish(tester);
  });
}
