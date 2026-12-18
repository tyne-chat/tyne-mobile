// SPDX-License-Identifier: AGPL-3.0-or-later

// tyne-chat/tyne#1267: the persona editor keeps its unsaved edits on the
// device and offers them back; tyne-chat/tyne#1258: a changed copy's Cancel
// asks first; tyne-chat/tyne#1270: the editor's sheet is marked while it holds
// unsaved edits, so a route change or a failed connection leaves it open.

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/api/fluxer_client_provider.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/features/profile/data/persona_edit_drafts.dart';
import 'package:fluxer_app/features/profile/domain/persona.dart';
import 'package:fluxer_app/features/profile/domain/persona_group.dart';
import 'package:fluxer_app/features/profile/domain/public_persona.dart';
import 'package:fluxer_app/features/profile/presentation/sheets/edit_persona_sheet.dart';
import 'package:fluxer_app/features/profile/providers/persona_groups_provider.dart';
import 'package:fluxer_app/features/profile/providers/persona_providers.dart';
import 'package:fluxer_app/features/settings/providers/view_models/user_settings_view_model.dart';
import 'package:fluxer_app/features/ui/bottom_sheet/fork_unsaved_sheets.dart';
import 'package:fluxer_app/features/ui/input/fluxer_input.dart';
import 'package:fluxer_app/features/ui/settings/fluxer_save_bar.dart';
import 'package:fluxer_app/features/ui/settings/fork_discard_changes_sheet.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/utils/image_utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../fork_support/discard_changes.dart';
import '../../../../helpers/open_test_database.dart';
import '../../../../helpers/pump_fluxer_app.dart';
import '../../../../helpers/test_account_user_id.dart';

class _NoPersonaGroups extends PersonaGroupsNotifier {
  @override
  List<PersonaGroup> build() => const <PersonaGroup>[];
}

class _FakeUserSettings extends UserSettingsViewModel {
  @override
  UserSettingsViewState build() => const UserSettingsViewState(
    userId: '1',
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

class _FakeMyPersonasNotifier extends MyPersonasNotifier {
  @override
  AsyncValue<List<Persona>> build() => const AsyncData(<Persona>[]);

  @override
  Future<void> reloadSilently() async {}
}

class _FakeSystemDisplayTagNotifier extends SystemDisplayTagNotifier {
  @override
  SystemDisplayTag build() => const SystemDisplayTag(text: 'SYS');
}

/// Answers every request with what it was sent, and counts the persona
/// ones.
class _PersonaApi implements HttpClientAdapter {
  final List<String> requests = <String>[];

  /// While set, a persona save waits for it.
  Completer<void>? holdSaves;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path.startsWith('/users/@me/personas')) {
      requests.add('${options.method} ${options.path}');
      await holdSaves?.future;
    }
    final Object? sent = options.data;
    return ResponseBody.fromString(
      jsonEncode(<String, Object?>{
        if (sent is Map<String, dynamic>) ...sent,
        'id': 'p1',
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

/// A two-frame GIF: an animated image skips the cropper.
final Uint8List _animatedGif = Uint8List.fromList(<int>[
  ...ascii.encode('GIF89a'),
  0x01, 0x00, 0x01, 0x00, 0x80, 0x00, 0x00, //
  0xFF, 0xFF, 0xFF, 0x00, 0x00, 0x00, //
  for (int frame = 0; frame < 2; frame++) ...<int>[
    0x21, 0xF9, 0x04, 0x00, 0x0A, 0x00, 0x00, 0x00, //
    0x2C, 0x00, 0x00, 0x00, 0x00, 0x01, 0x00, 0x01, 0x00, 0x00, //
    0x02, 0x02, 0x44, 0x01, 0x00, //
  ],
  0x3B,
]);

void main() {
  const PublicPersona lyra = PublicPersona(
    id: 'p1',
    name: 'Lyra',
    bio: 'Saved bio',
  );

  late _PersonaApi api;
  late PublicPersona? opened;
  late PublicPersona? copyOf;

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    api = _PersonaApi();
    opened = lyra;
    copyOf = null;
  });

  Future<void> pumpEditorHost(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(800, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = api;
    await tester.pumpWidget(
      pumpFluxerApp(
        overrides: [
          // One database for the whole test: the editor opens twice.
          fluxerDatabaseProvider.overrideWithValue(openTestDatabase()),
          fluxerDioProvider.overrideWithValue(dio),
          userSettingsViewModelProvider.overrideWith(_FakeUserSettings.new),
          myPersonasProvider.overrideWith(_FakeMyPersonasNotifier.new),
          systemDisplayTagProvider.overrideWith(
            _FakeSystemDisplayTagNotifier.new,
          ),
          personaGroupsProvider.overrideWith(_NoPersonaGroups.new),
        ],
        child: Builder(
          builder: (BuildContext context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => EditPersonaSheet.show(
                  context,
                  persona: opened,
                  copyOf: copyOf,
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> openEditor(WidgetTester tester) async {
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  /// Closes the editor past its guard, as a route change or a removed page
  /// does.
  Future<void> closeEditorUnasked(WidgetTester tester) async {
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.descendant(
    of: find.widgetWithText(FluxerInput, label),
    matching: find.byType(TextField),
  );

  /// Scrolls the form until the field labelled [label] is built and shown.
  Future<void> showField(WidgetTester tester, String label) async {
    await tester.scrollUntilVisible(
      field(label),
      300,
      scrollable: find
          .descendant(
            of: find.byType(ListView).first,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
  }

  Future<String> fieldText(WidgetTester tester, String label) async {
    await showField(tester, label);
    return tester.widget<TextField>(field(label)).controller!.text;
  }

  Future<void> type(WidgetTester tester, String label, String text) async {
    await showField(tester, label);
    await tester.enterText(field(label), text);
    // Past the moment the editor waits before writing the draft.
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<PersonaEditDraft?> stored(String key) =>
      readPersonaEditDraft(kTestAccountUserId, key);

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).last);
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  bool saveBarVisible(WidgetTester tester) =>
      tester.widget<FluxerSaveBar>(find.byType(FluxerSaveBar)).visible;

  testWidgets('edits left in a closed editor come back when it opens again', (
    tester,
  ) async {
    await pumpEditorHost(tester);
    await openEditor(tester);
    await type(tester, 'About me', 'A bio not saved yet');
    expect((await stored('persona:p1'))?.form['bio'], 'A bio not saved yet');

    await closeEditorUnasked(tester);
    await openEditor(tester);

    expect(await fieldText(tester, 'About me'), 'A bio not saved yet');
    expect(saveBarVisible(tester), isTrue);
    expect(
      find.textContaining(RegExp(r'^Restored unsaved changes \(.+\)\.$')),
      findsOneWidget,
    );

    // The next edit replaces the notice.
    await type(tester, 'About me', 'A bio not saved yet, longer');
    expect(find.textContaining('Restored unsaved changes'), findsNothing);
  });

  testWidgets('a field changed elsewhere since keeps its new value', (
    tester,
  ) async {
    await savePersonaEditDraft(
      kTestAccountUserId,
      'persona:p1',
      PersonaEditDraft(
        form: const <String, Object?>{'name': 'Lyra', 'bio': 'Draft bio'},
        base: const <String, Object?>{'name': 'Lyra', 'bio': 'Saved bio'},
        savedAt: DateTime.now(),
      ),
    );
    opened = lyra.copyWith(name: 'Lyra (renamed elsewhere)');
    await pumpEditorHost(tester);
    await openEditor(tester);

    // Display Name first: the form scrolls down only.
    expect(await fieldText(tester, 'Display Name'), 'Lyra (renamed elsewhere)');
    expect(await fieldText(tester, 'About me'), 'Draft bio');
  });

  testWidgets('a draft that changes nothing any more is dropped', (
    tester,
  ) async {
    await savePersonaEditDraft(
      kTestAccountUserId,
      'persona:p1',
      PersonaEditDraft(
        form: const <String, Object?>{'bio': 'Saved bio'},
        base: const <String, Object?>{'bio': 'Old bio'},
        savedAt: DateTime.now(),
      ),
    );
    await pumpEditorHost(tester);
    await openEditor(tester);

    expect(saveBarVisible(tester), isFalse);
    expect(await stored('persona:p1'), isNull);
  });

  testWidgets('an edit made just before the editor goes is kept', (
    tester,
  ) async {
    await pumpEditorHost(tester);
    await openEditor(tester);
    await showField(tester, 'About me');
    await tester.enterText(field('About me'), 'Typed a moment ago');
    await tester.pump();

    // Gone at once, before the editor's own moment to write has come.
    await tester.pumpWidget(const SizedBox());
    expect((await stored('persona:p1'))?.form['bio'], 'Typed a moment ago');
  });

  testWidgets('the app leaving the foreground writes the draft at once', (
    tester,
  ) async {
    addTearDown(
      () => tester.binding.handleAppLifecycleStateChanged(
        AppLifecycleState.resumed,
      ),
    );
    await pumpEditorHost(tester);
    await openEditor(tester);
    await showField(tester, 'About me');
    await tester.enterText(field('About me'), 'Typed a moment ago');
    await tester.pump();

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    expect((await stored('persona:p1'))?.form['bio'], 'Typed a moment ago');
  });

  testWidgets('a save that ends after the editor closed drops the draft', (
    tester,
  ) async {
    await pumpEditorHost(tester);
    await openEditor(tester);
    await type(tester, 'About me', 'New bio');
    api.holdSaves = Completer<void>();

    await tester.tap(find.text('Save'));
    await tester.pump();
    await closeEditorUnasked(tester);
    expect(await stored('persona:p1'), isNotNull);

    api.holdSaves!.complete();
    await tester.pumpAndSettle();
    expect(api.requests, contains('PATCH /users/@me/personas/p1'));
    expect(await stored('persona:p1'), isNull);
  });

  testWidgets('Save drops the draft', (tester) async {
    await pumpEditorHost(tester);
    await openEditor(tester);
    await type(tester, 'About me', 'New bio');
    expect(await stored('persona:p1'), isNotNull);

    await tapText(tester, 'Save');
    expect(api.requests, contains('PATCH /users/@me/personas/p1'));
    expect(await stored('persona:p1'), isNull);
  });

  testWidgets('a confirmed Reset drops the draft; Keep editing keeps it', (
    tester,
  ) async {
    await pumpEditorHost(tester);
    await openEditor(tester);
    await type(tester, 'About me', 'New bio');

    await tapText(tester, 'Reset');
    await tapText(tester, 'Keep editing');
    expect(await fieldText(tester, 'About me'), 'New bio');
    expect(await stored('persona:p1'), isNotNull);

    await tapText(tester, 'Reset');
    await pressDiscardChanges(tester);
    expect(await fieldText(tester, 'About me'), 'Saved bio');
    expect(await stored('persona:p1'), isNull);
  });

  testWidgets('a new persona keeps its draft too', (tester) async {
    opened = null;
    await pumpEditorHost(tester);
    await openEditor(tester);
    await type(tester, 'Display Name', 'Nova');
    await closeEditorUnasked(tester);
    expect((await stored('new'))?.form['name'], 'Nova');

    await openEditor(tester);
    expect(await fieldText(tester, 'Display Name'), 'Nova');
  });

  testWidgets('new pictures are not kept, and the notice says so', (
    tester,
  ) async {
    EditPersonaSheet.pickImage = () async =>
        (bytes: _animatedGif, name: 'picked.gif');
    addTearDown(() => EditPersonaSheet.pickImage = ImageUtils.pickImage);
    await pumpEditorHost(tester);
    await openEditor(tester);
    await tapText(tester, 'Upload Avatar');
    await type(tester, 'About me', 'New bio');
    expect((await stored('persona:p1'))?.droppedPictures, isTrue);

    await closeEditorUnasked(tester);
    await openEditor(tester);
    expect(await fieldText(tester, 'About me'), 'New bio');
    expect(find.textContaining(', without the new pictures.'), findsOneWidget);
    expect(api.requests, isEmpty);
  });

  group('a copy', () {
    setUp(() {
      opened = null;
      copyOf = lyra;
    });

    testWidgets('keeps its draft until Cancel discards it', (tester) async {
      await pumpEditorHost(tester);
      await openEditor(tester);
      await type(tester, 'About me', 'Copy bio');
      expect(await stored('copy:p1'), isNotNull);

      await tapText(tester, 'Cancel');
      await tapText(tester, 'Keep editing');
      expect(find.text('Copy of Lyra'), findsOneWidget);
      expect(await fieldText(tester, 'About me'), 'Copy bio');

      await tapText(tester, 'Cancel');
      await pressDiscardChanges(tester);
      expect(find.text('Copy of Lyra'), findsNothing);
      expect(await stored('copy:p1'), isNull);
      expect(api.requests, isEmpty);
    });
  });

  testWidgets('the sheet is marked while it holds unsaved edits', (
    tester,
  ) async {
    await pumpEditorHost(tester);
    await openEditor(tester);
    expect(forkUnsavedSheets.isEmpty, isTrue);

    await type(tester, 'About me', 'New bio');
    expect(forkUnsavedSheets.isEmpty, isFalse);

    await tapText(tester, 'Reset');
    await pressDiscardChanges(tester);
    expect(forkUnsavedSheets.isEmpty, isTrue);

    await type(tester, 'About me', 'Again');
    expect(forkUnsavedSheets.isEmpty, isFalse);
    await closeEditorUnasked(tester);
    expect(forkUnsavedSheets.isEmpty, isTrue);
  });

  testWidgets('a notification asks first; Discard drops the edits and goes', (
    tester,
  ) async {
    await pumpEditorHost(tester);
    await openEditor(tester);
    await type(tester, 'About me', 'New bio');
    int left = 0;

    expect(forkAskBeforeLeavingUnsavedSheets(() => left++), isTrue);
    await tester.pumpAndSettle();
    expect(find.byType(ForkDiscardChangesBody), findsOneWidget);
    await tapText(tester, 'Keep editing');
    expect(left, 0);
    expect(await fieldText(tester, 'About me'), 'New bio');
    expect(await stored('persona:p1'), isNotNull);

    expect(forkAskBeforeLeavingUnsavedSheets(() => left++), isTrue);
    await pressDiscardChanges(tester);
    expect(left, 1);
    expect(find.byType(FluxerSaveBar), findsNothing);
    expect(find.text('New bio'), findsNothing);
    expect(await stored('persona:p1'), isNull);
    expect(forkUnsavedSheets.isEmpty, isTrue);
    expect(api.requests, isEmpty);
  });
}
