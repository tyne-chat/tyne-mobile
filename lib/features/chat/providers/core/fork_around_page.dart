// Fork: tyne-chat/tyne#199. A jump inside the open channel (a notification
// tapped while its channel is open, the jump to the first unread message, a
// reply preview) loads the page around its target. The server fills that page
// with up to half the limit of newer messages, the target, and older ones up
// to the limit, and does not make up for a short side on the other
// (`visible_around` in the server's fluxer_messages). Upstream read a page
// shorter than the limit as the start of the channel, so a jump to a message
// with few newer ones, such as the newest, showed the start-of-channel header
// 24 messages above it and stopped loading older history.
import 'package:fluxer_app/core/talker.dart';
import 'package:fluxer_app/features/channels/data/read_state_utils.dart';
import 'package:fluxer_app/features/chat/data/message_repository.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/providers/core/pagination.dart';
import 'package:fluxer_app/features/chat/utils/messages/message_page_sync.dart';

/// Whether messages older than [page] may exist, for a page loaded around
/// [targetId] with [limit]: only when its older side is full. A shorter older
/// side is the start of the channel. Upstream's web app decides the same way
/// (`calculateAroundPaginationState`), and `aroundPageReachesLiveTail` is the
/// same rule for the newer side.
bool forkAroundPageHasOlder(
  List<Message> page, {
  required String targetId,
  required int limit,
}) {
  final int olderLimit = limit - 1 - limit ~/ 2;
  int older = 0;
  for (final Message message in page) {
    if (compareSnowflakeIds(message.id, targetId) < 0) {
      older++;
    }
  }
  return olderLimit > 0 && older >= olderLimit;
}

/// The channel's newest message, when one of the [pages] loaded around a window
/// reaches it; [asked] are the requests they answer, in the same order. Null
/// when none does, and the pages say nothing about what comes after them.
String? forkNewestIfReached(
  List<VisibleWindowReconcileParams> asked,
  List<List<Message>> pages,
) {
  String? newest;
  for (int i = 0; i < asked.length && i < pages.length; i++) {
    if (aroundPageReachesLiveTail(
          anchorId: asked[i].aroundId,
          page: pages[i],
          limit: asked[i].limit,
        ) &&
        compareSnowflakeIds(pages[i].last.id, newest) > 0) {
      newest = pages[i].last.id;
    }
  }
  return newest;
}

/// The same for the channel's oldest message.
String? forkOldestIfReached(
  List<VisibleWindowReconcileParams> asked,
  List<List<Message>> pages,
) {
  String? oldest;
  for (int i = 0; i < asked.length && i < pages.length; i++) {
    if (pages[i].isNotEmpty &&
        !forkAroundPageHasOlder(
          pages[i],
          targetId: asked[i].aroundId,
          limit: asked[i].limit,
        ) &&
        (oldest == null ||
            compareSnowflakeIds(pages[i].first.id, oldest) < 0)) {
      oldest = pages[i].first.id;
    }
  }
  return oldest;
}

/// The messages at the ends of [window] that are gone: deleted while the phone
/// was away, so that no event told of it (tyne-chat/tyne#1409, #1435). [pages]
/// are the answers to a reload [asked] for around the messages of [window];
/// upstream takes them to say nothing of what comes before their first message
/// and after their last.
///
/// When they reach the channel's newest message and [window] shows later ones,
/// the server is asked once more, for what comes after it: those it does not
/// name are gone. The same for the channel's oldest message. Otherwise no
/// request is made.
///
/// If a question fails, none count as gone, and the reload shows the pages it
/// got (tyne-chat/tyne#1421). An error that is [retryable] goes on to the caller,
/// which tries the whole reload again.
Future<Set<String>> forkFindGoneEnds(
  MessageRepository repo,
  String channelId, {
  required List<Message> window,
  required List<VisibleWindowReconcileParams> asked,
  required List<List<Message>> pages,
  required bool Function(Exception error) retryable,
  int limit = kPageSize,
}) async {
  if (!pages.any(
    (List<Message> page) =>
        page.isNotEmpty &&
        networkPageOverlapsWindow(window: window, networkPage: page),
  )) {
    // Nothing is left of the window, which the caller sees for itself.
    return const <String>{};
  }
  Future<Set<String>> goneBeyond(String? edge, {required bool newer}) async {
    if (edge == null) {
      return const <String>{};
    }
    bool isBeyond(String id, String of) => newer
        ? compareSnowflakeIds(id, of) > 0
        : compareSnowflakeIds(id, of) < 0;
    final Set<String> gone = <String>{
      for (final Message message in window)
        if (!isLocalOnlyMessage(message) && isBeyond(message.id, edge))
          message.id,
    };
    if (gone.isEmpty) {
      return gone;
    }
    final List<Message> there;
    try {
      there = (await repo.loadMessagePage(
        channelId: channelId,
        before: newer ? null : edge,
        after: newer ? edge : null,
        limit: limit,
      )).messages;
    } on Exception catch (error) {
      if (retryable(error)) {
        rethrow;
      }
      talker.warning(
        '[ChatViewModel] Could not ask for deleted messages: $error',
      );
      return const <String>{};
    }
    for (final Message message in there) {
      gone.remove(message.id);
    }
    if (there.length >= limit) {
      // A full page says nothing of what comes beyond it.
      final String end = newer ? there.last.id : there.first.id;
      gone.removeWhere((String id) => isBeyond(id, end));
    }
    return gone;
  }

  return <String>{
    ...await goneBeyond(forkNewestIfReached(asked, pages), newer: true),
    ...await goneBeyond(forkOldestIfReached(asked, pages), newer: false),
  };
}
