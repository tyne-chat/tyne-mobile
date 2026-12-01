import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' as db;
import 'package:fluxer_app/core/synced_preferences/engine/synced_field_adapter.dart';
import 'package:fluxer_app/core/synced_preferences/fields/favorites_synced_field.dart';
import 'package:fluxer_app/core/synced_preferences/fields/guild_folders_synced_field.dart';
import 'package:fluxer_app/core/synced_preferences/fields/local_spam_overrides_synced_field.dart';
import 'package:fluxer_app/core/synced_preferences/fields/unread_channels_synced_field.dart';
import 'package:fluxer_app/core/synced_preferences/generated/fluxer/user/preferences/v1/preferences.pb.dart'
    as pb;
import 'package:protobuf/protobuf.dart' as $pb;

/// A field this build does not know, as a newer web or phone would write it.
const int _laterField = 4000;
final Int64 _laterValue = Int64(7);

// Fork: a phone save of favourites, guild folders, spam overrides or unread
// channels keeps what another client wrote in fields this build does not
// declare, and still sends exactly the phone's own values for the rest
// (tyne-chat/tyne#341).
void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
  });

  tearDown(() => container.dispose());

  A adapterOf<A extends SyncedFieldAdapter<Object?>>(A Function(Ref) create) {
    return container.read(Provider<A>((Ref ref) => create(ref)));
  }

  /// The server's blob after a round trip through bytes, as the store reads it.
  pb.SyncedPreferences fromServer(pb.SyncedPreferences wire) {
    return pb.SyncedPreferences.fromBuffer(wire.writeToBuffer());
  }

  /// What the store sends for [adapter] (`SyncedPreferencesStore._buildPushValueBytes`).
  P pushed<P extends $pb.GeneratedMessage, T>(
    SyncedFieldAdapter<T> adapter,
    T local,
    pb.SyncedPreferences wire,
    P Function(List<int>) decode,
  ) {
    final $pb.GeneratedMessage message = adapter.toProtoMessageForPush(
      local,
      wireSubMessage: adapter.readWireSubMessage(wire),
    );
    return decode(message.writeToBuffer());
  }

  void expectLaterFieldKept($pb.GeneratedMessage message) {
    expect(message.unknownFields.getField(_laterField)?.varints, <Int64>[
      _laterValue,
    ]);
  }

  test('favourites', () {
    final FavoritesSyncedField adapter = adapterOf(FavoritesSyncedField.new);
    final pb.SyncedPreferences wire = fromServer(
      pb.SyncedPreferences(
        favorites: pb.FavoritesState(
          channels: <pb.FavoriteChannel>[
            pb.FavoriteChannel(channelId: 'old', guildId: 'g', position: 0),
          ],
          categories: <pb.FavoriteCategory>[
            pb.FavoriteCategory(id: 'old-cat', name: 'Old', position: 0),
          ],
          collapsedCategoryIds: <String>['old-cat'],
          hideMutedChannels: true,
          muted: true,
        )..unknownFields.mergeVarintField(_laterField, _laterValue),
      ),
    );
    const FavoritesLocalState local = FavoritesLocalState(
      channels: <db.FavoriteChannel>[
        db.FavoriteChannel(channelId: 'new', guildId: 'g', position: 0),
      ],
      categories: <db.FavoriteCategory>[
        db.FavoriteCategory(id: 'new-cat', name: 'New', position: 0),
      ],
      collapsedCategoryIds: <String>[],
      hideMutedChannels: false,
      muted: false,
    );

    final pb.FavoritesState sent = pushed(
      adapter,
      local,
      wire,
      pb.FavoritesState.fromBuffer,
    );

    expectLaterFieldKept(sent);
    expect(sent.channels.map((c) => c.channelId), <String>['new']);
    expect(sent.categories.map((c) => c.id), <String>['new-cat']);
    expect(sent.collapsedCategoryIds, isEmpty);
    expect(sent.hideMutedChannels, isFalse);
    expect(sent.muted, isFalse);
  });

  test('guild folders', () {
    final GuildFoldersSyncedField adapter = adapterOf(
      GuildFoldersSyncedField.new,
    );
    final pb.SyncedPreferences wire = fromServer(
      pb.SyncedPreferences(
        guildFolders: pb.GuildFolderExpandedState(
          expandedFolderIds: <Int64>[Int64(1)],
        )..unknownFields.mergeVarintField(_laterField, _laterValue),
      ),
    );

    final pb.GuildFolderExpandedState sent = pushed(
      adapter,
      <int>{2},
      wire,
      pb.GuildFolderExpandedState.fromBuffer,
    );

    expectLaterFieldKept(sent);
    expect(sent.expandedFolderIds, <Int64>[Int64(2)]);
  });

  test('local spam overrides', () {
    final LocalSpamOverridesSyncedField adapter = adapterOf(
      LocalSpamOverridesSyncedField.new,
    );
    final pb.SyncedPreferences wire = fromServer(
      pb.SyncedPreferences(
        localSpamOverrides: pb.LocalUserSpamOverrides(
          spammerUserIds: <String>['old-spammer'],
          notSpammerUserIds: <String>['old-friend'],
        )..unknownFields.mergeVarintField(_laterField, _laterValue),
      ),
    );
    const LocalSpamOverridesLocalState local = LocalSpamOverridesLocalState(
      spammerUserIds: <String>['new-spammer'],
      notSpammerUserIds: <String>[],
    );

    final pb.LocalUserSpamOverrides sent = pushed(
      adapter,
      local,
      wire,
      pb.LocalUserSpamOverrides.fromBuffer,
    );

    expectLaterFieldKept(sent);
    expect(sent.spammerUserIds, <String>['new-spammer']);
    expect(sent.notSpammerUserIds, isEmpty);
  });

  test('unread channels', () {
    final UnreadChannelsSyncedField adapter = adapterOf(
      UnreadChannelsSyncedField.new,
    );
    final pb.SyncedPreferences wire = fromServer(
      pb.SyncedPreferences(
        unreadChannels: pb.UnreadChannelsState(
          collapsedChannelIds: <String>['old'],
        )..unknownFields.mergeVarintField(_laterField, _laterValue),
      ),
    );
    const UnreadChannelsLocalState local = UnreadChannelsLocalState(
      collapsedChannelIds: <String>['new'],
    );

    final pb.UnreadChannelsState sent = pushed(
      adapter,
      local,
      wire,
      pb.UnreadChannelsState.fromBuffer,
    );

    expectLaterFieldKept(sent);
    expect(sent.collapsedChannelIds, <String>['new']);
  });

  test('with no server copy yet, sends only the local values', () {
    final UnreadChannelsSyncedField adapter = adapterOf(
      UnreadChannelsSyncedField.new,
    );
    const UnreadChannelsLocalState local = UnreadChannelsLocalState(
      collapsedChannelIds: <String>['new'],
    );

    final pb.UnreadChannelsState sent = pushed(
      adapter,
      local,
      fromServer(pb.SyncedPreferences()),
      pb.UnreadChannelsState.fromBuffer,
    );

    expect(sent.unknownFields.isEmpty, isTrue);
    expect(sent.collapsedChannelIds, <String>['new']);
  });
}
