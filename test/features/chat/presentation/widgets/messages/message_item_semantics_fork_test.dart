// Fork: what screen readers say and offer for a persona's message and a
// server command's message, now that upstream's message semantics hide the
// author header with the persona badge and the command chip
// (tyne-chat/tyne#1117).

import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart'
    show FluxerDatabase;
import 'package:fluxer_app/core/permissions/channel_permission_cache_provider.dart';
import 'package:fluxer_app/core/permissions/permission.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/messages/message_item.dart';
import 'package:fluxer_app/features/settings/providers/preferences/chat_preferences_provider.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_dart/export.dart' show RenderSpoilers;

import '../../../../../helpers/instance_runtime_config_override.dart';
import '../../../../../helpers/message_item_test_overrides.dart';
import '../../../../../helpers/open_test_database.dart';
import '../../../../../helpers/test_l10n.dart';

const String _me = '900000000000000001';

Message _message({
  String? personaName,
  String? personaTag,
  String? commandName,
}) => Message(
  id: '1',
  channelId: 'c1',
  authorId: '123456789012345678',
  authorName: 'Moonbells',
  content: 'hello world',
  timestamp: DateTime.utc(2026, 1, 1, 12),
  personaId: personaName == null ? null : '555',
  personaName: personaName,
  personaTag: personaTag,
  commandId: commandName == null ? null : '777',
  commandGuildId: commandName == null ? null : 'g1',
  commandName: commandName,
);

const MessageRenderSettings _settings = MessageRenderSettings(
  activeGuildId: null,
  renderEmbeds: false,
  renderReactions: false,
  inlineAttachmentMedia: false,
  renderSpoilers: RenderSpoilers.onClick,
  revealSpoilers: false,
  chatPreferences: ChatPreferencesState(),
  messageGroupSpacing: 16,
);

late FluxerDatabase _database;

Future<void> _pumpMessage(
  WidgetTester tester,
  Message message, {
  int channelPermissions = 0,
}) async {
  final colorTheme = buildDarkColorTheme();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        fluxerDatabaseProvider.overrideWithValue(_database),
        instanceRuntimeConfigOverride(),
        ...messageItemTestProviderOverrides(),
        currentUserIdProvider.overrideWithValue(_me),
        channelPermissionCacheProvider(_me).overrideWithValue(
          ChannelPermissionCaches(
            effective: <String, int>{'c1': channelPermissions},
          ),
        ),
      ],
      child: MaterialApp(
        locale: kTestLocale,
        localizationsDelegates: fluxerLocalizationsDelegates,
        supportedLocales: FluxerLocalizations.supportedLocales,
        theme: buildFluxerTheme(
          colorTheme: colorTheme,
          textTheme: FluxerTextTheme.fromColors(colorTheme),
          layoutTheme: FluxerLayoutTheme.scaled(),
        ),
        home: Scaffold(
          body: MessageItem(
            message: message,
            renderSettings: _settings,
            onReply: () {},
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

SemanticsData _messageNode(String labelStart) => find.semantics
    .byLabel(RegExp('^$labelStart'))
    .evaluate()
    .single
    .getSemanticsData();

List<String> _actions(SemanticsData data) => <String>[
  for (final int id in data.customSemanticsActionIds ?? <int>[])
    CustomSemanticsAction.getAction(id)!.label!,
];

void main() {
  setUp(() {
    _database = openTestDatabase();
  });

  messageItemTestWidgets(
    'a persona message says its tag after the name and offers its account '
    'right after the persona profile',
    (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await _pumpMessage(
        tester,
        _message(personaName: 'Ash', personaTag: 'The Moonbells'),
      );

      final SemanticsData data = _messageNode('Ash, The Moonbells, hello');
      final List<String> actions = _actions(data);
      final int profile = actions.indexOf("View Ash's profile");
      expect(profile, isNonNegative, reason: actions.join(' | '));
      expect(actions[profile + 1], 'Account: Moonbells');
      handle.dispose();
    },
  );

  messageItemTestWidgets(
    'a persona without a tag adds nothing to the label but still offers its '
    'account',
    (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await _pumpMessage(tester, _message(personaName: 'Ash'));

      final SemanticsData data = _messageNode('Ash, hello world');
      expect(_actions(data), contains('Account: Moonbells'));
      handle.dispose();
    },
  );

  messageItemTestWidgets(
    "an account's own message has neither a tag nor an account action",
    (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await _pumpMessage(tester, _message());

      final SemanticsData data = _messageNode('Moonbells, hello world');
      expect(
        _actions(data).where((String a) => a.startsWith('Account:')),
        isEmpty,
      );
      handle.dispose();
    },
  );

  messageItemTestWidgets(
    'a command message says which command made it, and offers its editor '
    'only to those who may manage commands',
    (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await _pumpMessage(
        tester,
        _message(personaName: 'Ash', commandName: 'roll'),
        channelPermissions: Permission.manageCommands.value,
      );
      final SemanticsData manager = _messageNode('Ash, Made with /roll, hello');
      expect(_actions(manager), contains('Edit /roll'));

      await _pumpMessage(
        tester,
        _message(personaName: 'Ash', commandName: 'roll'),
      );
      final SemanticsData member = _messageNode('Ash, Made with /roll, hello');
      expect(_actions(member), isNot(contains('Edit /roll')));
      handle.dispose();
    },
  );
}
