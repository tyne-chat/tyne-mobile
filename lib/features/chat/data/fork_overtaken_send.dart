// Fork (tyne-chat/tyne#1413): a send whose answer arrives in a later session
// than the send began in.
//
// The answer to a send is the message as it was created. If the connection was
// lost for long meanwhile, READY begins a new session, and what the last one
// missed never comes as events. The reload after READY shows the channel as it
// is, but the late answer then put back a message that had been deleted.
//
// Nothing on the phone can tell that message from one that the server stored
// only after the reload's page was read. That is an ordinary slow send, and must
// not vanish. Nor does a copy in the database settle it: a pin announced after
// the deletion puts the message there again. So `MessageRepository` asks the
// server for the message as it is now, once for each send that a new session
// has overtaken. Until it knows, the message stays on the screen as pending.
//
// "Not found" is as good as a MESSAGE_DELETE, except where the member may not
// read the channel's history: there the server says it of every message, so the
// phone does not ask. If it cannot find out, the answer counts, as before:
// losing sight of a message that was sent would be worse.
import 'package:fluxer_app/core/database/fluxer_database.dart';
import 'package:fluxer_app/core/permissions/channel_permission_reads.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/features/bookmarks/providers/bookmark_items_provider.dart';
import 'package:fluxer_app/features/chat/providers/messages/realtime_events.dart';
import 'package:fluxer_app/features/chat/providers/messages/realtime_provider.dart';
import 'package:fluxer_dart/constants.dart';
import 'package:fluxer_dart/gateway.dart';
import 'package:riverpod/riverpod.dart';

/// How long the phone waits to hear whether the message still exists.
const Duration kForkOvertakenSendTimeout = Duration(seconds: 10);

/// What `MessageRepository` needs from the rest of the app for such a send.
class ForkOvertakenSends {
  const ForkOvertakenSends(this._ref);

  final Ref _ref;

  /// Whether "not found" says that a message in the channel is gone.
  Future<bool> canReadHistory(String channelId) async {
    final FluxerDatabase db = _ref.read(fluxerDatabaseProvider);
    final Channel? channel = await db.channelDao.getChannelById(channelId);
    if (channel == null || channel.guildId.isEmpty) {
      // A conversation has no permissions.
      return channel != null ||
          await db.dmChannelDao.getDmChannelById(channelId) != null;
    }
    final int permissions = await readEffectiveGuildChannelPermissionBitsRef(
      ref: _ref,
      channelId: channelId,
    );
    return permissions & PermissionBits.readMessageHistory != 0;
  }

  /// Tells the app what a MESSAGE_DELETE would have told it.
  void hearDeleted(String channelId, String messageId) {
    if (!_ref.mounted) {
      return;
    }
    _ref.read(bookmarkItemsProvider.notifier).markMessagesGone(<String>[
      messageId,
    ]);
    _ref
        .read(messageRealtimeBusProvider)
        .emit(
          MessageDeleted(
            MessageDeleteEvent(channelId: channelId, messageId: messageId),
          ),
        );
  }
}
