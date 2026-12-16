// Fork: tyne-chat/tyne#1254. _GuildRolesSettingsWidgetState read its role
// repository through a getter over the page's WidgetRef between the requests
// of a save or a duplicate. When the page closed during one of them, the next
// read threw, the catch returned on !mounted, and the remaining requests were
// never sent: a duplicated role kept the defaults instead of its source's
// hoist and mentionable settings, and its place in the list.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' as db;
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/guilds/domain/guild.dart';
import 'package:fluxer_app/features/guilds/providers/guild_providers.dart';
import 'package:fluxer_app/features/guilds/providers/self_assignable_roles_provider.dart';
import 'package:fluxer_app/features/members/providers/guild_roles_provider.dart';
import 'package:fluxer_app/features/members/providers/member_providers.dart';
import 'package:fluxer_app/features/settings/data/guild_role_settings_repository.dart';
import 'package:fluxer_app/features/settings/domain/guild/roles/role_icon_field_update.dart';
import 'package:fluxer_app/features/settings/domain/guild/roles/role_order.dart';
import 'package:fluxer_app/features/settings/presentation/widgets/guild/roles/mobile_role_list.dart';
import 'package:fluxer_app/features/settings/presentation/widgets/guild/roles/roles_settings_widget.dart';
import 'package:fluxer_app/features/settings/providers/guild/role_settings_repository_provider.dart';
import 'package:fluxer_app/features/settings/providers/guild/settings_tab_providers.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_dart/constants.dart';
import 'package:fluxer_dart/export.dart';

import '../../../../../../helpers/core_test_provider_overrides.dart';
import '../../../../../../helpers/open_test_database.dart';
import '../../../../../../helpers/test_l10n.dart';

const String _guildId = '100';

db.Role _role(String id, String name, int position, {bool hoist = false}) =>
    db.Role(
      id: id,
      guildId: _guildId,
      name: name,
      color: 0,
      position: position,
      hoist: hoist,
      mentionable: true,
      permissions: '0',
    );

class _SuspendingRoleRepository implements GuildRoleSettingsRepository {
  final Completer<GuildRoleResponse> created = Completer<GuildRoleResponse>();
  final List<String> calls = <String>[];

  @override
  Future<GuildRoleResponse> createRole({
    required String guildId,
    required String name,
    int color = 0,
    int? permissions,
    String? iconSourceRoleId,
  }) {
    calls.add('create $name');
    return created.future;
  }

  @override
  Future<GuildRoleResponse> updateRole({
    required String guildId,
    required String roleId,
    String? name,
    int? color,
    bool? hoist,
    bool? mentionable,
    int? permissions,
    GuildRoleIconFieldUpdate? iconField,
  }) async {
    calls.add('update $roleId hoist=$hoist mentionable=$mentionable');
    return GuildRoleResponse.fromJson(<String, Object?>{'id': roleId});
  }

  @override
  Future<void> updateRolePositions({
    required String guildId,
    required List<GuildRolePositionPayloadItem> items,
  }) async {
    calls.add('positions');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets(
    'duplicating a role finishes its requests when the page closes meanwhile (tyne-chat/tyne#1254)',
    (WidgetTester tester) async {
      final _SuspendingRoleRepository repository = _SuspendingRoleRepository();
      final ProviderContainer container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: openTestDatabase(),
          extra: <Override>[
            guildRolesByIdProvider(_guildId).overrideWith(
              (Ref ref) => Stream<Map<String, db.Role>>.value(<String, db.Role>{
                _guildId: _role(_guildId, '@everyone', 0),
                '200': _role('200', 'Moderator', 2, hoist: true),
                '201': _role('201', 'Helper', 1),
              }),
            ),
            guildByIdProvider(
              _guildId,
            ).overrideWith((Ref ref) => Future<Guild?>.value()),
            guildSettingsPermissionsProvider(
              _guildId,
            ).overrideWithValue(PermissionBits.manageRoles),
            currentUserMemberIdentityProvider(_guildId).overrideWith(
              (Ref ref) => const Stream<CurrentUserMemberIdentity?>.empty(),
            ),
            selfAssignableRolesProvider.overrideWith((ref, guildId) => null),
            guildRoleSettingsRepositoryProvider.overrideWithValue(repository),
          ],
        ),
      );
      addTearDown(container.dispose);
      final ValueNotifier<bool> mountPage = ValueNotifier<bool>(true);
      addTearDown(mountPage.dispose);

      final colorTheme = buildDarkColorTheme();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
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
              body: ValueListenableBuilder<bool>(
                valueListenable: mountPage,
                builder: (_, bool mounted, _) => mounted
                    ? const GuildRolesSettingsWidget(guildId: _guildId)
                    : const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final GuildMobileRoleList list = tester.widget<GuildMobileRoleList>(
        find.byType(GuildMobileRoleList),
      );
      list.roleMenuActions!('200').onDuplicate!();
      await tester.pump();
      expect(repository.calls, hasLength(1));

      mountPage.value = false;
      await tester.pump();
      repository.created.complete(
        GuildRoleResponse.fromJson(<String, Object?>{
          'id': '300',
          'name': repository.calls.single.substring('create '.length),
        }),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(repository.calls.skip(1), <String>[
        'update 300 hoist=true mentionable=true',
        'positions',
      ]);
    },
  );
}
