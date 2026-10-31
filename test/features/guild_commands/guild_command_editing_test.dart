import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/permissions/permission.dart';
import 'package:fluxer_app/features/guild_commands/providers/guild_command_editing.dart';
import 'package:fluxer_app/features/settings/domain/guild/guild_settings_tab.dart';
import 'package:fluxer_app/features/settings/domain/guild/roles/guild_role_permission_spec.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations_en.dart';
import 'package:fluxer_dart/constants.dart';

void main() {
  group('who may edit a command', () {
    bool canEdit(int permissions, String creatorId) => canEditGuildCommand(
      permissions: permissions,
      creatorId: creatorId,
      currentUserId: 'me',
    );

    test("Manage Commands edits anyone's", () {
      expect(canEdit(PermissionBits.manageCommands, 'other'), isTrue);
    });

    test("Create Commands edits only one's own", () {
      expect(canEdit(PermissionBits.createCommands, 'me'), isTrue);
      expect(canEdit(PermissionBits.createCommands, 'other'), isFalse);
    });

    test("neither edits nothing, even one's own", () {
      expect(canEdit(PermissionBits.useExternalCommands, 'me'), isFalse);
    });

    test('the community owner, with every bit, edits anything', () {
      expect(canEdit(allPermissions, 'other'), isTrue);
    });
  });

  group('the permission bits', () {
    test('match the server', () {
      expect(PermissionBits.createCommands, 1 << 62);
      expect(PermissionBits.manageCommands, 1 << 61);
      expect(PermissionBits.useExternalCommands, 1 << 59);
    });

    test('are all inside the mask, and new roles may use external ones', () {
      for (final int permission in <int>[
        PermissionBits.createCommands,
        PermissionBits.manageCommands,
        PermissionBits.useExternalCommands,
      ]) {
        expect(allPermissions & permission, permission);
      }
      expect(defaultPermissions & PermissionBits.useExternalCommands, isNot(0));
    });

    test('have labels in the role editor', () {
      final FluxerLocalizationsEn l10n = FluxerLocalizationsEn();
      for (final int permission in <int>[
        PermissionBits.createCommands,
        PermissionBits.manageCommands,
        PermissionBits.useExternalCommands,
      ]) {
        expect(permissionTitle(l10n, permission), isNotEmpty);
        expect(permissionDescription(l10n, permission), isNotNull);
      }
    });
  });

  group('a basic template in the preview', () {
    test('fills in the person and the input, however they are spaced', () {
      expect(
        fillBasicGuildCommandTemplate(
          '# {{ person }} hugs {{input}} <:tuck:5>',
          person: '<@1>',
          input: 'you',
        ),
        '# <@1> hugs you <:tuck:5>',
      );
    });
  });

  test('the Commands tab survives a round trip through its query', () {
    expect(
      guildSettingsTabFromQuery(
        guildSettingsTabQuery(GuildSettingsTab.commands),
      ),
      GuildSettingsTab.commands,
    );
    expect(
      guildSettingsTabPath('1', GuildSettingsTab.commands),
      endsWith('/commands'),
    );
  });

  test("a chip's request to open a command is taken once", () {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(guildCommandEditRequestProvider.notifier).request('g', '7');
    expect(container.read(guildCommandEditRequestProvider), (
      guildId: 'g',
      commandId: '7',
    ));
    container.read(guildCommandEditRequestProvider.notifier).consume();
    expect(container.read(guildCommandEditRequestProvider), isNull);
  });

  // The same cases as classifyGuildCommandTemplate's in the server's tests.
  group('isGuildCommandScript', () {
    test('is false for text and the two plain outputs', () {
      expect(isGuildCommandScript('Just text'), isFalse);
      expect(isGuildCommandScript('{{ person }} and {{input}}'), isFalse);
    });

    test('is true for anything else in braces', () {
      expect(isGuildCommandScript('{{ target }}'), isTrue);
      expect(isGuildCommandScript('{{ person.name }}'), isTrue);
      expect(isGuildCommandScript('{% if target %}x{% endif %}'), isTrue);
      expect(isGuildCommandScript('{{ input | upcase }}'), isTrue);
    });
  });

  test('knows which scripts pick at random', () {
    expect(guildCommandPicksAtRandom('{% random %}a{% endrandom %}'), isTrue);
    expect(guildCommandPicksAtRandom('{%- random %}a{% endrandom %}'), isTrue);
    expect(guildCommandPicksAtRandom('{{ "a" | one_of: "b" }}'), isTrue);
    expect(guildCommandPicksAtRandom('{{ randomly }}'), isFalse);
  });
}
