import 'package:fluxer_app/core/instance/instance_endpoints.dart';
import 'package:fluxer_app/features/ui/ui.dart';
import 'package:fluxer_app/material_ui.dart';

/// Stands in for the `FluxerTextLink` of upstream's `AttachmentExpiryFootnote`,
/// which links every "Expires on ..." footnote to Fluxer's help article on
/// attachment expiry. That article is about Fluxer's instance only, so on a
/// self-hosted instance the text stays and the link goes; the web links no
/// help article there either (tyne-chat/tyne#1023). It reads the instance's
/// `.well-known` as last applied ([InstanceEndpoints.selfHosted]), as
/// upstream's invite links do, so that a message row watches no provider for
/// it.
class ForkAttachmentExpiryLink extends StatelessWidget {
  const ForkAttachmentExpiryLink({
    required this.text,
    required this.url,
    this.color,
    this.style,
    super.key,
  });

  final String text;
  final String url;
  final Color? color;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    if (!InstanceEndpoints.selfHosted) {
      return FluxerTextLink(text: text, url: url, color: color, style: style);
    }
    return Text(
      text,
      style: (style ?? DefaultTextStyle.of(context).style).copyWith(
        color: color,
      ),
    );
  }
}
