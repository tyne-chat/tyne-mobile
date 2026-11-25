import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/features/mature_content/providers/agreements_provider.dart';
import 'package:fluxer_app/features/ui/media_viewer/attachment_item.dart';

// Fork imports.
import 'package:fluxer_app/features/ui/media_viewer/fork_viewer_items.dart';

Set<int> watchHiddenMediaViewerItems(
  WidgetRef ref, {
  required List<AttachmentMediaViewerItem> items,
  required String? channelId,
}) {
  if (channelId == null) {
    // Fork: mature media stays hidden without a channel (tyne-chat/tyne#887).
    return forkMatureIndexesWithoutChannel(items);
  }
  return <int>{
    for (final (int index, AttachmentMediaViewerItem item) in items.indexed)
      if (item.isMatureMedia ||
          watchMatureMediaConcealed(
            ref,
            channelId: channelId,
            isMatureMedia: false,
            mediaUrl: item.effectiveUrl,
          ))
        index,
  };
}
