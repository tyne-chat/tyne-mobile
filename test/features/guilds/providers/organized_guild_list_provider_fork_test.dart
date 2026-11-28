// Fork: regression tests proving OrganizedGuildList clears
// _serverFoldersAtLocalOrder across account switches and reconciles joined/left
// guilds while preserving local reorder state (tyne-chat/tyne#955).

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/features/guilds/data/guild_order_repository.dart';
import 'package:fluxer_app/features/guilds/domain/guild.dart';
import 'package:fluxer_app/features/guilds/providers/guild_list_view_model.dart';
import 'package:fluxer_app/features/guilds/providers/organized_guild_list_provider.dart';
import 'package:fluxer_dart/export.dart';

class _NoopGuildOrderRepository extends Fake implements GuildOrderRepository {
  @override
  void saveGuildFolders(List<GuildNavbarItem> items) {}
}

class _MutableGuildListViewModel extends GuildListViewModel {
  _MutableGuildListViewModel(this._initial);

  final List<Guild> _initial;

  @override
  GuildListViewState build() => GuildListViewState(guilds: _initial);

  void setGuilds(List<Guild> guilds) {
    state = GuildListViewState(guilds: guilds);
  }
}

Guild _guild(String id) => Guild(id: id, name: 'Guild $id');

void main() {
  test(
    'clears optimistic folder guard on currentUserIdProvider switch so User B does not inherit User A guilds',
    () async {
      final StreamController<List<UserSettingsResponseGuildFolders>> folders =
          StreamController<List<UserSettingsResponseGuildFolders>>();
      addTearDown(folders.close);
      final _MutableGuildListViewModel guildList = _MutableGuildListViewModel(
        <Guild>[_guild('a'), _guild('b'), _guild('c')],
      );

      final ProviderContainer container = ProviderContainer(
        overrides: [
          guildOrderRepositoryProvider.overrideWithValue(
            _NoopGuildOrderRepository(),
          ),
          guildListViewModelProvider.overrideWith(() => guildList),
          guildFoldersProvider.overrideWith((Ref ref) => folders.stream),
        ],
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      final ProviderSubscription<List<GuildNavbarItem>> sub = container.listen(
        organizedGuildListProvider,
        (_, _) {},
      );
      addTearDown(sub.close);

      List<String> order() => flattenOrganizedGuildList(
        container.read(organizedGuildListProvider),
      ).map((Guild g) => g.id).toList();

      folders.add(const <UserSettingsResponseGuildFolders>[]);
      await pumpEventQueue();
      expect(order(), <String>['a', 'b', 'c']);

      // Local reorder records _serverFoldersAtLocalOrder = '[]'.
      container
          .read(organizedGuildListProvider.notifier)
          .reorder(sourceId: 'a', targetId: 'c', insertAfter: false);
      expect(order(), <String>['b', 'a', 'c']);

      // Switch to User B whose server folders are also [] and guilds are ['x', 'y'].
      container.read(currentUserIdProvider.notifier).set('u2');
      guildList.setGuilds(<Guild>[_guild('x'), _guild('y')]);
      folders.add(const <UserSettingsResponseGuildFolders>[]);
      await pumpEventQueue();

      expect(order(), <String>['x', 'y']);
    },
  );

  test(
    'reconciles newly joined and left guilds while local optimistic order holds',
    () async {
      final StreamController<List<UserSettingsResponseGuildFolders>> folders =
          StreamController<List<UserSettingsResponseGuildFolders>>();
      addTearDown(folders.close);
      final _MutableGuildListViewModel guildList = _MutableGuildListViewModel(
        <Guild>[_guild('a'), _guild('b'), _guild('c')],
      );

      final ProviderContainer container = ProviderContainer(
        overrides: [
          guildOrderRepositoryProvider.overrideWithValue(
            _NoopGuildOrderRepository(),
          ),
          guildListViewModelProvider.overrideWith(() => guildList),
          guildFoldersProvider.overrideWith((Ref ref) => folders.stream),
        ],
      );
      addTearDown(container.dispose);

      container.read(currentUserIdProvider.notifier).set('u1');
      final ProviderSubscription<List<GuildNavbarItem>> sub = container.listen(
        organizedGuildListProvider,
        (_, _) {},
      );
      addTearDown(sub.close);

      List<String> order() => flattenOrganizedGuildList(
        container.read(organizedGuildListProvider),
      ).map((Guild g) => g.id).toList();

      folders.add(const <UserSettingsResponseGuildFolders>[]);
      await pumpEventQueue();
      container
          .read(organizedGuildListProvider.notifier)
          .reorder(sourceId: 'a', targetId: 'c', insertAfter: false);
      expect(order(), <String>['b', 'a', 'c']);

      // Leave 'c' and join 'd' while server folders remain [].
      guildList.setGuilds(<Guild>[_guild('a'), _guild('b'), _guild('d')]);
      await pumpEventQueue();

      expect(order(), <String>['b', 'a', 'd']);
    },
  );
}
