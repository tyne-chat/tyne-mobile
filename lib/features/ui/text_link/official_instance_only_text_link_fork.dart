// Fork: upstream links that only make sense on Fluxer's own instance, such as its API
// documentation on fluxer.dev in Settings > Applications (tyne-chat/tyne#1030). Those docs lack the
// instance's own endpoints and use Fluxer's API host, so a self-hosted instance such as Tyne's shows
// nothing in their place. The web app does the same (`OfficialInstanceOnlyLink`). It takes the place
// of the `FluxerTextLink` call, so the upstream lines inside it stay as they are.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/instance/runtime_config.dart';
import 'package:fluxer_app/core/providers/instance/runtime_config_provider.dart';
import 'package:fluxer_app/features/ui/text_link/fluxer_text_link.dart';
import 'package:fluxer_app/material_ui.dart';

/// A [FluxerTextLink] shown only when the instance is not self-hosted.
class ForkOfficialInstanceOnlyTextLink extends ConsumerWidget {
  const ForkOfficialInstanceOnlyTextLink({
    required this.text,
    this.url,
    super.key,
  });

  final String text;
  final String? url;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool selfHosted = ref.watch(
      instanceRuntimeConfigProvider.select(
        (InstanceRuntimeConfig config) => config.selfHosted,
      ),
    );
    if (selfHosted) {
      return const SizedBox.shrink();
    }
    return FluxerTextLink(text: text, url: url);
  }
}
