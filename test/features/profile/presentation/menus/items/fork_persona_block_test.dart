// Fork: Block persona in the long-press menu on a persona's message, just
// before the account's Block (tyne-chat/tyne#1234). Built through upstream's
// buildUserSafetyItems, so the hook in safety.dart is held too.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/utils/messages/fork_blocked_persona.dart';
import 'package:fluxer_app/features/profile/domain/user_menu_target.dart';
import 'package:fluxer_app/features/profile/presentation/menus/items/safety.dart';
import 'package:fluxer_app/features/profile/presentation/menus/items/scope.dart';
import 'package:fluxer_app/features/profile/providers/persona_blocks_provider.dart';
import 'package:fluxer_app/features/profile/utils/user_menu_state.dart';
import 'package:fluxer_app/features/ui/action_menu/fluxer_action_menu.dart';
import 'package:fluxer_app/features/ui/button/fluxer_button.dart';
import 'package:fluxer_app/l10n_fork/fork_localizations_x.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_dart/export.dart';

import '../../../../../helpers/test_l10n.dart';

class _SpyPersonaBlocks extends PersonaBlocksNotifier {
  _SpyPersonaBlocks(this.initial);

  final Set<String> initial;
  final List<String> calls = <String>[];

  @override
  Set<String> build() => initial;

  @override
  Future<void> block(String userId, String personaId) async {
    calls.add('block $userId:$personaId');
    replaceKeys(<String>{...state, personaBlockKey(userId, personaId)});
  }

  @override
  Future<void> unblock(String userId, String personaId) async {
    calls.add('unblock $userId:$personaId');
    replaceKeys(<String>{...state}..remove(personaBlockKey(userId, personaId)));
  }
}

const UserPartialResponse _owner = UserPartialResponse(
  id: '1001',
  username: 'owner',
  discriminator: '0001',
  globalName: 'Owner Name',
  avatar: null,
  avatarColor: null,
  flags: 0,
);

Message _message({String? personaId, String? personaName}) => Message(
  id: '2001',
  channelId: '3001',
  authorId: _owner.id,
  authorName: 'owner',
  content: 'hello',
  timestamp: DateTime.utc(2026, 12, 13),
  personaId: personaId,
  personaName: personaName,
);

void main() {
  Future<_SpyPersonaBlocks> pumpSafetyItems(
    WidgetTester tester,
    Message? message, {
    Set<String> blocked = const <String>{},
  }) async {
    final _SpyPersonaBlocks blocks = _SpyPersonaBlocks(blocked);
    final colorTheme = buildDarkColorTheme();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [blockedPersonaKeysProvider.overrideWith(() => blocks)],
        child: MaterialApp(
          locale: kTestLocale,
          localizationsDelegates: FluxerLocalizations.localizationsDelegates,
          supportedLocales: FluxerLocalizations.supportedLocales,
          theme: buildFluxerTheme(
            colorTheme: colorTheme,
            textTheme: FluxerTextTheme.fromColors(colorTheme),
            layoutTheme: FluxerLayoutTheme.scaled(),
          ),
          home: Scaffold(
            body: Consumer(
              builder: (BuildContext context, WidgetRef ref, _) => ListView(
                children: buildUserSafetyItems(
                  UserMenuScope(
                    hostContext: context,
                    ref: ref,
                    close: () {},
                    l10n: FluxerLocalizations.of(context),
                    state: UserMenuState(
                      target: UserMenuTarget(user: _owner, message: message),
                      isSelf: false,
                      relationship: null,
                      canMention: false,
                      developerMode: false,
                      directMessagesDisabled: false,
                      inviteCandidates: const [],
                      displayName: 'Owner Name',
                      tag: 'owner',
                      avatarUrl: null,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return blocks;
  }

  List<String> labels(WidgetTester tester) => tester
      .widgetList<FluxerMenuItem>(find.byType(FluxerMenuItem))
      .map((FluxerMenuItem item) => item.label)
      .toList();

  testWidgets("puts Block persona just before the account's Block, and asks "
      'before blocking', (tester) async {
    final _SpyPersonaBlocks blocks = await pumpSafetyItems(
      tester,
      _message(personaId: 'p1', personaName: 'Ada'),
    );

    final List<String> shown = labels(tester);
    expect(
      shown.indexOf(testL10n.fork.personaBlockConfirmTitle),
      shown.indexOf(testL10n.userMenuBlock) - 1,
    );

    await tester.tap(find.text(testL10n.fork.personaBlockConfirmTitle));
    await tester.pumpAndSettle();
    expect(
      find.text(
        testL10n.fork.personaBlockConfirmDescription('Ada', 'Owner Name'),
      ),
      findsOneWidget,
    );
    expect(blocks.calls, isEmpty);
    await tester.tap(
      find.widgetWithText(FluxerButton, testL10n.fork.personaBlockButton),
    );
    await tester.pumpAndSettle();

    expect(blocks.calls, <String>['block ${_owner.id}:p1']);
  });

  testWidgets('says Unblock persona while the persona is blocked', (
    tester,
  ) async {
    await pumpSafetyItems(
      tester,
      _message(personaId: 'p1', personaName: 'Ada'),
      blocked: <String>{personaBlockKey(_owner.id, 'p1')},
    );

    expect(labels(tester), contains(testL10n.fork.personaUnblockConfirmTitle));
    expect(
      labels(tester),
      isNot(contains(testL10n.fork.personaBlockConfirmTitle)),
    );
  });

  testWidgets('adds nothing on a message without a persona, or with none', (
    tester,
  ) async {
    await pumpSafetyItems(tester, _message());
    expect(labels(tester), contains(testL10n.userMenuBlock));
    expect(
      labels(tester),
      isNot(contains(testL10n.fork.personaBlockConfirmTitle)),
    );

    await pumpSafetyItems(tester, null);
    expect(
      labels(tester),
      isNot(contains(testL10n.fork.personaBlockConfirmTitle)),
    );
  });
}
