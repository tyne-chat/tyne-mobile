import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
// ignore: unused_import // Fork: upstream's import, unused since the fork's changes.
import 'package:fluxer_app/features/ui/ui.dart';
import 'package:fluxer_app/material_ui.dart';

// Fork imports.
// ignore: directives_ordering
import 'package:fluxer_app/features/chat/presentation/widgets/attachments/attachment_expiry_footnote_fork.dart';

const String attachmentExpiryHelpUrl =
    'https://fluxer.com/help/attachment-expiry';

class AttachmentExpiryFootnote extends StatelessWidget {
  const AttachmentExpiryFootnote({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: ForkAttachmentExpiryLink(
        text: text,
        url: attachmentExpiryHelpUrl,
        color: context.colors.textChatMuted,
        style: context.textStyles.smallText.copyWith(fontSize: 10, height: 1.2),
      ),
    );
  }
}
