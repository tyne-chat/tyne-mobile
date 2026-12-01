// Fork: the "Expires on ..." footnote links Fluxer's help article only on
// Fluxer's instance; on a self-hosted one the text stays without the link
// (tyne-chat/tyne#1023).

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/instance/instance_endpoints.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/attachments/attachment_expiry_footnote.dart';
import 'package:fluxer_app/features/ui/text_link/fluxer_text_link.dart';

import '../../../../../helpers/fork_instance_hosting.dart';
import '../../../../../helpers/pump_fluxer_app.dart';

const String _text = 'Expires on 1 January 2027';

void main() {
  tearDown(InstanceEndpoints.resetToDefaults);

  testWidgets('a self-hosted instance shows the text without the link', (
    WidgetTester tester,
  ) async {
    InstanceEndpoints.apply(forkInstanceSaying(selfHosted: true).wellKnown!);
    await tester.pumpWidget(
      pumpFluxerApp(child: const AttachmentExpiryFootnote(text: _text)),
    );

    expect(find.text(_text), findsOneWidget);
    expect(find.byType(FluxerTextLink), findsNothing);
  });

  testWidgets("Fluxer's instance keeps upstream's link", (
    WidgetTester tester,
  ) async {
    InstanceEndpoints.apply(forkInstanceSaying(selfHosted: false).wellKnown!);
    await tester.pumpWidget(
      pumpFluxerApp(child: const AttachmentExpiryFootnote(text: _text)),
    );

    expect(find.text(_text), findsOneWidget);
    expect(
      tester.widget<FluxerTextLink>(find.byType(FluxerTextLink)).url,
      attachmentExpiryHelpUrl,
    );
  });
}
