import 'package:flutter/foundation.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart' as mkv;

// Fork imports.
// ignore: directives_ordering
import 'package:fluxer_app/core/instance/instance_constants.dart';

const int gifPreviewPlayerBufferSize = 4 * 1024 * 1024;

const PlayerConfiguration gifPreviewPlayerConfiguration = PlayerConfiguration(
  muted: true,
  bufferSize: gifPreviewPlayerBufferSize,
  title: '${InstanceConstants.defaultProductName} GIF preview',
  iosManageAudioSession: false,
);

mkv.VideoControllerConfiguration gifPreviewVideoControllerConfiguration() =>
    gifPreviewVideoControllerConfigurationFor(defaultTargetPlatform);

mkv.VideoControllerConfiguration gifPreviewVideoControllerConfigurationFor(
  TargetPlatform platform,
) => switch (platform) {
  TargetPlatform.android => const mkv.VideoControllerConfiguration(
    vo: 'gpu',
    hwdec: 'auto-safe',
  ),
  _ => const mkv.VideoControllerConfiguration(),
};
