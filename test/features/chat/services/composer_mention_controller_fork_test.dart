// Fork: tests the fork adds, kept out of upstream's composer_mention_controller_test.dart so that file stays as
// upstream has it.
// Root ProviderScope built by a helper; the lint only exempts a
// ProviderScope written inline in pumpWidget.
// ignore_for_file: riverpod_lint/scoped_providers_should_specify_dependencies

import 'dart:async';

import 'package:flutter/widgets.dart' as widgets;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/database/daos/role_dao.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart'
    show FluxerDatabase, KnownPersona, Role, RolesCompanion;
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/chat/services/composer_mention_controller.dart';
import 'package:fluxer_app/features/profile/data/known_personas.dart';
import 'package:fluxer_app/features/profile/domain/persona.dart';
import 'package:fluxer_app/features/profile/providers/persona_providers.dart';
import 'package:fluxer_app/features/profile/providers/public_persona_provider.dart';
import 'package:fluxer_app/l10n/fluxer_localizations_delegates.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';

import '../../../fork_support/wait_until.dart';
import '../../../helpers/open_test_database.dart';
import 'composer_mention_controller_test.dart' hide main;

const String _kUserId = '1481621807877361924';
const String _kOwnPersonaId = '1550229100331794432';
const String _kKnownPersonaId = '1550229100331794433';
const String _kUnknownPersonaId = '1550229100331794434';

class _FakeMyPersonasNotifier extends MyPersonasNotifier {
  @override
  AsyncValue<List<Persona>> build() => const AsyncValue.data(<Persona>[
    Persona(id: _kOwnPersonaId, name: 'Own', color: 0x00AAFF),
  ]);
}

/// Upstream's pump helper with the persona providers this file needs. A
/// widget watches the known persona, as a message mentioning it does in the
/// chat, so the composer finds it when it reads it.
Future<(ComposerMentionController, ProviderContainer)> _pumpWithPersonas(
  WidgetTester tester,
) async {
  final colorTheme = buildDarkColorTheme();
  ComposerMentionController? controller;
  late ProviderContainer container;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        myPersonasProvider.overrideWith(_FakeMyPersonasNotifier.new),
        knownPersonaProvider.overrideWith(
          (ref, String personaId) => Stream.value(
            personaId == _kKnownPersonaId
                ? const KnownPersona(
                    id: _kKnownPersonaId,
                    name: 'Known',
                    color: 0xFF8800,
                  )
                : null,
          ),
        ),
      ],
      child: MaterialApp(
        theme: buildFluxerTheme(
          colorTheme: colorTheme,
          textTheme: FluxerTextTheme.fromColors(colorTheme),
          layoutTheme: FluxerLayoutTheme.scaled(),
        ),
        localizationsDelegates: fluxerLocalizationsDelegates,
        supportedLocales: FluxerLocalizations.supportedLocales,
        home: Scaffold(
          body: Consumer(
            builder: (BuildContext context, WidgetRef ref, Widget? _) {
              container = ProviderScope.containerOf(context);
              ref
                ..watch(myPersonasProvider)
                ..watch(knownPersonaProvider(_kKnownPersonaId));
              controller ??= ComposerMentionController(ref: ref);
              return TextField(controller: controller);
            },
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  addTearDown(() => controller?.dispose());
  return (controller!, container);
}

Color? _mentionColour(WidgetTester tester, String label) =>
    tester.widget<widgets.Text>(find.text(label)).style?.color;

Color _linkColour(WidgetTester tester) =>
    tester.element(find.byType(TextField)).colors.textLink;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'stores persona mention display label and renders wire text with personaId',
    (WidgetTester tester) async {
      final ComposerMentionController controller = await forkUpstream
          .pumpController(tester);

      controller.insertUserMentionPlaceholder(
        matchStart: 0,
        matchEnd: 0,
        userId: '1481621807877361924',
        personaId: '1550229100331794432',
        displayName: 'Bob the Fox',
      );
      await tester.pump();

      expect(find.text('@Bob the Fox'), findsOneWidget);
      expect(
        controller.toWireText().trim(),
        '<@1481621807877361924:1550229100331794432>',
      );
    },
  );

  testWidgets(
    'insertUserMentionPlaceholder with personaId replaces full autocomplete range',
    (WidgetTester tester) async {
      final ComposerMentionController controller = await forkUpstream
          .pumpController(tester);

      controller
        ..text = '@bob'
        ..selection = const TextSelection.collapsed(offset: 4)
        ..insertUserMentionPlaceholder(
          matchStart: 0,
          matchEnd: 4,
          userId: '1481621807877361924',
          personaId: '1550229100331794432',
          displayName: 'Bob the Fox',
        );
      await tester.pump();

      expect(find.text('@Bob the Fox'), findsOneWidget);
      expect(
        controller.toWireText().trim(),
        '<@1481621807877361924:1550229100331794432>',
      );
    },
  );

  // A persona mention in the composer takes the persona's colour, as in
  // messages (tyne-chat/tyne#241).
  testWidgets('a timestamp past the last date stays plain text', (
    WidgetTester tester,
  ) async {
    final ComposerMentionController controller = await forkUpstream
        .pumpController(tester);

    await controller.applyWireText('<t:99999999999999> <t:0:f>', force: true);
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(controller.text, '<t:99999999999999> <t:0:f>');
  });

  testWidgets('a persona picked in the autocomplete is drawn in its colour', (
    WidgetTester tester,
  ) async {
    final (ComposerMentionController controller, _) = await _pumpWithPersonas(
      tester,
    );

    controller.insertUserMentionPlaceholder(
      matchStart: 0,
      matchEnd: 0,
      userId: _kUserId,
      personaId: _kUnknownPersonaId,
      displayName: 'Picked',
      personaColor: 0x112233,
    );
    await tester.pump();

    expect(_mentionColour(tester, '@Picked'), const Color(0xFF112233));
  });

  testWidgets('a draft names its persona mentions in their colours', (
    WidgetTester tester,
  ) async {
    final (ComposerMentionController controller, _) = await _pumpWithPersonas(
      tester,
    );

    await controller.applyWireText(
      '<@$_kUserId:$_kOwnPersonaId> <@$_kUserId:$_kKnownPersonaId>',
    );
    await tester.pump();

    expect(_mentionColour(tester, '@Own'), const Color(0xFF00AAFF));
    expect(_mentionColour(tester, '@Known'), const Color(0xFFFF8800));
  });

  testWidgets('a persona without a colour keeps the usual mention colour and '
      'nothing is fetched for it', (WidgetTester tester) async {
    final (ComposerMentionController controller, ProviderContainer container) =
        await _pumpWithPersonas(tester);

    controller.insertUserMentionPlaceholder(
      matchStart: 0,
      matchEnd: 0,
      userId: _kUserId,
      personaId: _kUnknownPersonaId,
      displayName: 'Plain',
    );
    await tester.pump();

    expect(_mentionColour(tester, '@Plain'), _linkColour(tester));
    expect(
      container.read(
        publicPersonaProvider((
          userId: _kUserId,
          personaId: _kUnknownPersonaId,
        )).exists,
      ),
      isFalse,
    );
  });

  testWidgets('a mention of an account keeps the usual mention colour', (
    WidgetTester tester,
  ) async {
    final (ComposerMentionController controller, _) = await _pumpWithPersonas(
      tester,
    );

    controller.insertUserMentionPlaceholder(
      matchStart: 0,
      matchEnd: 0,
      userId: _kUserId,
      displayName: 'account',
    );
    await tester.pump();

    expect(_mentionColour(tester, '@account'), _linkColour(tester));
  });

  testWidgets(
    'disposing controller in host State.dispose during pending roleDao lookup safely aborts applyWireText and chip replacement',
    (WidgetTester tester) async {
      const String kRoleId = '123456789012345678';
      final FluxerDatabase innerDb = openTestDatabase();
      await innerDb.roleDao.upsertRoles(<RolesCompanion>[
        RolesCompanion.insert(id: kRoleId, guildId: 'g1', name: 'Mods'),
      ]);
      final Completer<void> lookupGate = Completer<void>();
      final Completer<void> lookupEntered = Completer<void>();
      final _BlockingRoleDatabase blockingDb = _BlockingRoleDatabase(
        innerDb,
        lookupGate,
        entered: lookupEntered,
      );
      final colorTheme = buildDarkColorTheme();
      final ValueNotifier<bool> mounted = ValueNotifier<bool>(true);
      addTearDown(mounted.dispose);
      late ComposerMentionController controller;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            fluxerDatabaseProvider.overrideWithValue(blockingDb),
            myPersonasProvider.overrideWith(_FakeMyPersonasNotifier.new),
          ],
          child: MaterialApp(
            theme: buildFluxerTheme(
              colorTheme: colorTheme,
              textTheme: FluxerTextTheme.fromColors(colorTheme),
              layoutTheme: FluxerLayoutTheme.scaled(),
            ),
            localizationsDelegates: fluxerLocalizationsDelegates,
            supportedLocales: FluxerLocalizations.supportedLocales,
            home: Scaffold(
              body: ValueListenableBuilder<bool>(
                valueListenable: mounted,
                builder: (BuildContext context, bool visible, Widget? _) {
                  if (!visible) {
                    return const SizedBox.shrink();
                  }
                  return _OwnedMentionHost(
                    onCreated: (ComposerMentionController created) {
                      controller = created;
                    },
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final Future<void> applyFuture = controller.applyWireText(
        '<@&$kRoleId> <@$_kUserId:$_kOwnPersonaId>',
      );
      await lookupEntered.future;
      expect(lookupEntered.isCompleted, isTrue);
      // Unmount host so _OwnedMentionHostState.dispose() disposes controller mid-lookup.
      mounted.value = false;
      await tester.pump();
      lookupGate.complete();
      await applyFuture;
      await tester.pump();
      expect(tester.takeException(), isNull);

      // Repeat for _replaceWithChips triggered by typing a numeric wire role mention.
      final Completer<void> chipGate = Completer<void>();
      final Completer<void> chipEntered = Completer<void>();
      final _BlockingRoleDatabase chipDb = _BlockingRoleDatabase(
        innerDb,
        chipGate,
        entered: chipEntered,
      );
      mounted.value = true;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            fluxerDatabaseProvider.overrideWithValue(chipDb),
            myPersonasProvider.overrideWith(_FakeMyPersonasNotifier.new),
          ],
          child: MaterialApp(
            theme: buildFluxerTheme(
              colorTheme: colorTheme,
              textTheme: FluxerTextTheme.fromColors(colorTheme),
              layoutTheme: FluxerLayoutTheme.scaled(),
            ),
            localizationsDelegates: fluxerLocalizationsDelegates,
            supportedLocales: FluxerLocalizations.supportedLocales,
            home: Scaffold(
              body: ValueListenableBuilder<bool>(
                valueListenable: mounted,
                builder: (BuildContext context, bool visible, Widget? _) {
                  if (!visible) {
                    return const SizedBox.shrink();
                  }
                  return _OwnedMentionHost(
                    onCreated: (ComposerMentionController created) {
                      controller = created;
                    },
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      controller.value = const TextEditingValue(
        text: '<@&$kRoleId>',
        selection: TextSelection.collapsed(offset: kRoleId.length + 4),
      );
      await chipEntered.future;
      expect(chipEntered.isCompleted, isTrue);
      mounted.value = false;
      await tester.pump();
      chipGate.complete();
      await tester.runAsync(
        () => waitUntil(
          () => chipDb.returned > 0,
          'the blocked role lookup to return',
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );
}

class _OwnedMentionHost extends ConsumerStatefulWidget {
  const _OwnedMentionHost({required this.onCreated});

  final ValueChanged<ComposerMentionController> onCreated;

  @override
  ConsumerState<_OwnedMentionHost> createState() => _OwnedMentionHostState();
}

class _OwnedMentionHostState extends ConsumerState<_OwnedMentionHost> {
  late final ComposerMentionController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ComposerMentionController(ref: ref);
    widget.onCreated(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(controller: _controller);
}

class _BlockingRoleDao extends Fake implements RoleDao {
  _BlockingRoleDao(this._inner, this._gate, this._entered, this._onReturn);

  final RoleDao _inner;
  final Completer<void> _gate;
  final Completer<void>? _entered;
  final void Function() _onReturn;

  @override
  Future<Role?> getRoleById(String id) async {
    if (_entered != null && !_entered.isCompleted) {
      _entered.complete();
    }
    await _gate.future;
    final Role? role = await _inner.getRoleById(id);
    _onReturn();
    return role;
  }
}

class _BlockingRoleDatabase extends Fake implements FluxerDatabase {
  _BlockingRoleDatabase(this._inner, this._gate, {this.entered});

  final FluxerDatabase _inner;
  final Completer<void> _gate;
  final Completer<void>? entered;

  /// How many blocked lookups have returned.
  int returned = 0;

  @override
  RoleDao get roleDao =>
      _BlockingRoleDao(_inner.roleDao, _gate, entered, () => returned++);
}
