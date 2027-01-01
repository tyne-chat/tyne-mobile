import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/media/fork_kept_images_setting.dart';
import 'package:fluxer_app/features/settings/providers/preferences/fork_kept_images_provider.dart';
import 'package:fluxer_app/features/ui/ui.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/l10n_fork/fork_localizations_x.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/utils/file_size.dart';

/// Fork: "Keep unused emoji and avatars for", below upstream's "Keep unused
/// media for", which is about everything else, with the space they take
/// (tyne-chat/tyne#1508).
class ForkMediaCacheKeepSmallSelect extends ConsumerWidget {
  const ForkMediaCacheKeepSmallSelect({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final int? bytes = ref.watch(forkKeptImagesUsageProvider).value;
    return FluxerSettingsCompactSelectRow<int>(
      label: l10n.fork.advancedSettingKeepSmallImagesLabel,
      description: <String>[
        l10n.fork.advancedSettingKeepSmallImagesDescription,
        if (bytes != null)
          l10n.advancedSettingMediaCacheUsage(fileSizeLabel(l10n, bytes)),
      ].join('\n'),
      controlWidth: FluxerSettingsSelectWidth.small,
      value: ref.watch(forkKeptImagesDaysProvider),
      items: <FluxerSelectItem<int>>[
        for (final int days in kForkKeptImagesDayChoices)
          FluxerSelectItem<int>(
            value: days,
            label: days == kForkKeptImagesYearDays
                ? l10n.fork.advancedSettingKeepSmallImagesYear
                : l10n.advancedSettingMediaCacheKeepDays(days),
          ),
      ],
      onChanged: (int days) =>
          unawaited(ref.read(forkKeptImagesDaysProvider.notifier).choose(days)),
    );
  }
}
