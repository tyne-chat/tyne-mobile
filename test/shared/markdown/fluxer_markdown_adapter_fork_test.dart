// Fork: fluxer: links name this instance's channels, and Fluxer's https channel links are ordinary
// links on a self-hosted instance (tyne-chat/tyne#1025).

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/instance/instance_endpoints.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/messages/message_mention.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/markdown/fluxer_markdown_adapter.dart';
import 'package:fluxer_markdown/fluxer_markdown.dart';

import '../../helpers/instance_runtime_config_override.dart';

void main() {
  const String guildId = '123456789012345678';
  const String channelId = '987654321098765432';
  const TextStyle style = TextStyle();

  setUp(() {
    InstanceEndpoints.selfHosted = true;
    InstanceEndpoints.webApp = 'https://chat.example';
  });
  tearDown(InstanceEndpoints.resetToDefaults);

  Future<BuildContext> pumpContext(WidgetTester tester) async {
    late BuildContext captured;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [instanceRuntimeConfigOverride()],
        child: Builder(
          builder: (BuildContext context) {
            captured = context;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    return captured;
  }

  testWidgets("fluxer: channel links are pills for this instance's channels", (
    WidgetTester tester,
  ) async {
    final BuildContext context = await pumpContext(tester);
    final FluxerLinkWidgetBuilder builder =
        createFluxerMarkdownConfig().linkWidgetBuilder!;

    for (final String href in <String>[
      'fluxer:/channels/$guildId/$channelId',
      'fluxer:channels/$guildId/$channelId',
    ]) {
      final Widget? pill = builder(context, href, style);
      expect(pill, isA<ChannelJumpLinkMention>(), reason: href);
      final ChannelJumpLinkMention mention = pill! as ChannelJumpLinkMention;
      expect(mention.link.scope, guildId, reason: href);
      expect(mention.link.channelId, channelId, reason: href);
    }
  });

  testWidgets("Fluxer's https channel links are ordinary links", (
    WidgetTester tester,
  ) async {
    final BuildContext context = await pumpContext(tester);
    final FluxerLinkWidgetBuilder builder =
        createFluxerMarkdownConfig().linkWidgetBuilder!;

    expect(
      builder(
        context,
        'https://fluxer.app/channels/$guildId/$channelId',
        style,
      ),
      isNull,
    );
    expect(
      builder(
        context,
        'https://chat.example/channels/$guildId/$channelId',
        style,
      ),
      isA<ChannelJumpLinkMention>(),
    );
  });
}
