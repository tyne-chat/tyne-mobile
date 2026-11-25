import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
// ignore: unused_import // Fork: upstream's import, unused since the fork's changes.
import 'package:fluxer_app/features/chat/presentation/widgets/media/chat_network_image.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/media/media_load_error_placeholder.dart';
import 'package:fluxer_app/features/chat/utils/media/hdr_aware_image_url.dart';
import 'package:fluxer_app/features/settings/providers/preferences/appearance_preferences_provider.dart';
import 'package:fluxer_app/features/ui/media_viewer/attachment_item.dart';
import 'package:fluxer_app/material_ui.dart';

// Fork imports.
// ignore: directives_ordering
import 'package:fluxer_app/features/ui/media_viewer/fork_viewer_progressive_image.dart';

class MediaViewerThumbnailImage extends ConsumerWidget {
  const MediaViewerThumbnailImage({
    required this.item,
    required this.side,
    super.key,
  });

  final AttachmentMediaViewerItem item;
  final double side;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final HdrDisplayMode hdrDisplayMode = ref.watch(
      appearancePreferencesProvider.select(
        (AppearancePreferencesState state) => state.hdrDisplayMode,
      ),
    );
    final String imageUrl = buildHdrAwareDisplayImageUrl(
      url: item.url,
      proxyUrl: item.proxyUrl,
      mode: hdrDisplayMode,
      contentType: item.contentType,
    );
    const Widget errorPlaceholder = MediaLoadErrorPlaceholder(showLabel: false);
    final String? localPath = item.localPath;
    if (localPath != null) {
      return Image.file(
        File(localPath),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, _, _) => errorPlaceholder,
      );
    }
    if (imageUrl.isEmpty) {
      return errorPlaceholder;
    }
    final int? decodeCap = item.mayBeAnimated
        ? null
        : (side * MediaQuery.devicePixelRatioOf(context)).ceil();
    final bool isLandscape = (item.width ?? 0) > (item.height ?? 0);
    // Fork: the thumbnail the chat already cached, else a sized one
    // (tyne-chat/tyne#887).
    return ForkViewerStripThumbnail(
      item: item,
      hdrDisplayMode: hdrDisplayMode,
      decodeCap: decodeCap,
      isLandscape: isLandscape,
      devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
    );
  }
}
