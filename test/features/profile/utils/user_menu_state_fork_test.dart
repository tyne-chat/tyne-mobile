// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/database/daos/member_dao.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' as db;
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/features/friends/data/friend_repository.dart';
import 'package:fluxer_app/features/friends/domain/friend.dart';
import 'package:fluxer_app/features/friends/providers/friend_providers.dart';
import 'package:fluxer_app/features/guilds/domain/guild.dart';
import 'package:fluxer_app/features/guilds/providers/guild_list_view_model.dart';
import 'package:fluxer_app/features/profile/domain/imported_placeholder.dart';
import 'package:fluxer_app/features/profile/domain/user_menu_target.dart';
import 'package:fluxer_app/features/profile/utils/user_menu_state.dart';
import 'package:fluxer_app/features/settings/providers/view_models/user_settings_view_model.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_dart/export.dart';
import 'package:riverpod/src/framework.dart' show Override;

import '../../../helpers/instance_runtime_config_override.dart';

UserPartialResponse _user({int flags = 0, bool system = false}) =>
    UserPartialResponse(
      id: '2',
      username: 'other',
      discriminator: '0002',
      globalName: null,
      avatar: null,
      avatarColor: null,
      flags: flags,
      system: system,
    );

class _FakeFriendRepository implements FriendRepository {
  @override
  Stream<List<Friend>> watchRelationships() =>
      Stream<List<Friend>>.value(const <Friend>[]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeUserSettings extends UserSettingsViewModel {
  @override
  UserSettingsViewState build() => const UserSettingsViewState(
    userId: '1',
    username: 'self',
    displayName: 'Self',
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

class _OneGuildList extends GuildListViewModel {
  @override
  GuildListViewState build() => const GuildListViewState(
    guilds: <Guild>[Guild(id: 'g1', name: 'Guild One')],
  );
}

class _SpyDatabase implements db.FluxerDatabase {
  int memberDaoAccesses = 0;

  @override
  MemberDao get memberDao {
    memberDaoAccesses++;
    throw StateError('resolveCommunityInviteCandidates should not run');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('UserMenuState imported placeholder restrictions', () {
    test('marks imported placeholders and system users as restricted', () {
      const ordinary = UserMenuState(
        target: UserMenuTarget(
          user: UserPartialResponse(
            id: '2',
            username: 'u',
            discriminator: '0001',
            globalName: null,
            avatar: null,
            avatarColor: null,
            flags: 0,
          ),
        ),
        isSelf: false,
        relationship: null,
        canMention: true,
        developerMode: false,
        directMessagesDisabled: false,
        inviteCandidates: [],
        displayName: 'U',
        tag: 'u#0001',
        avatarUrl: null,
      );
      expect(ordinary.isRestricted, isFalse);

      final imported = UserMenuState(
        target: UserMenuTarget(user: _user(flags: kForkUserFlagImported)),
        isSelf: false,
        relationship: null,
        canMention: true,
        developerMode: false,
        directMessagesDisabled: false,
        inviteCandidates: const [],
        displayName: 'Imported',
        tag: 'other#0002',
        avatarUrl: null,
      );
      expect(imported.isRestricted, isTrue);

      final sys = UserMenuState(
        target: UserMenuTarget(user: _user(system: true)),
        isSelf: false,
        relationship: null,
        canMention: true,
        developerMode: false,
        directMessagesDisabled: false,
        inviteCandidates: const [],
        displayName: 'System',
        tag: 'other#0002',
        avatarUrl: null,
      );
      expect(sys.isRestricted, isTrue);
    });

    testWidgets(
      'resolveUserMenuState skips invite lookup for imported placeholders',
      (WidgetTester tester) async {
        final _SpyDatabase spyDb = _SpyDatabase();
        late UserMenuState state;
        final Completer<void> done = Completer<void>();

        await tester.pumpWidget(
          ProviderScope(
            overrides: <Override>[
              currentUserIdProvider.overrideWithValue('1'),
              instanceRuntimeConfigOverride(),
              fluxerDatabaseProvider.overrideWithValue(spyDb),
              friendRepositoryProvider.overrideWithValue(
                _FakeFriendRepository(),
              ),
              userSettingsViewModelProvider.overrideWith(_FakeUserSettings.new),
              guildListViewModelProvider.overrideWith(_OneGuildList.new),
            ],
            child: Consumer(
              builder: (BuildContext context, WidgetRef ref, _) {
                unawaited(
                  resolveUserMenuState(
                    ref,
                    UserMenuTarget(user: _user(flags: kForkUserFlagImported)),
                  ).then((UserMenuState resolved) {
                    state = resolved;
                    done.complete();
                  }),
                );
                return const SizedBox.shrink();
              },
            ),
          ),
        );

        await tester.runAsync(() => done.future);
        expect(state.isRestricted, isTrue);
        expect(state.inviteCandidates, isEmpty);
        expect(spyDb.memberDaoAccesses, 0);
      },
    );
  });
}
