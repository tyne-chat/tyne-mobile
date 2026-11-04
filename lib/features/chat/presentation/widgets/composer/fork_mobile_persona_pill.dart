import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/features/chat/domain/cloud_composer_attachments.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/composer/persona_composer_pill.dart';
import 'package:fluxer_app/features/chat/providers/upload/cloud_upload_controller.dart';
import 'package:fluxer_app/features/chat/services/composer_context.dart';
import 'package:fluxer_app/features/profile/providers/persona_providers.dart';
import 'package:fluxer_app/material_ui.dart';

/// The persona pill at the start of the mobile composer row, hidden while the
/// user has no personas.
class ForkMobilePersonaPill extends ConsumerWidget {
  const ForkMobilePersonaPill({
    required this.composer,
    required this.channelId,
    super.key,
  });

  final ComposerContext composer;
  final String channelId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListenableBuilder(
      listenable: composer.controller,
      builder: (BuildContext context, Widget? _) {
        final bool hasPersonas = ref.watch(
          myPersonasProvider.select(
            (v) => (v.asData?.value ?? const []).isNotEmpty,
          ),
        );
        if (!hasPersonas) {
          return const SizedBox.shrink();
        }
        final bool hasAttachments = ref.watch(
          cloudUploadControllerProvider(
            watchAccountUserId(ref),
            channelId,
          ).select((CloudComposerAttachments a) => a.items.isNotEmpty),
        );
        return Padding(
          padding: const EdgeInsets.only(bottom: 2, right: 6),
          child: PersonaComposerPill(
            text: composer.send.sendableWireText(),
            hasAttachments: hasAttachments,
            channelId: channelId,
          ),
        );
      },
    );
  }
}
