// Fork (tyne-chat/tyne#1310): the link a channel mention opens in a background tab. A thread of a DM
// has no community id.
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/channels/domain/channel.dart';
import 'package:fluxer_app/features/channels/providers/channel_providers.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/messages/message_mention.dart';
import 'package:fluxer_app/features/shell/presentation/widgets/location_tabs/new_tab_click_area.dart';
import 'package:fluxer_app/features/threads/fork_dm_threads/dm_threads.dart';
import 'package:fluxer_app/material_ui.dart';

import '../../../../../helpers/pump_fluxer_app.dart';

void main() {
  for (final (String where, String guildId, String route)
      in <(String, String, String)>[
        ('a DM', forkDmThreadGuildKey, '/channels/@me/900'),
        ('a community', '100', '/channels/100/900'),
      ]) {
    testWidgets('a mention of a thread in $where links to the thread', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        pumpFluxerApp(
          overrides: [
            channelByIdProvider('900').overrideWith(
              (_) => Stream<Channel?>.value(
                Channel(
                  id: '900',
                  guildId: guildId,
                  name: 'Plans',
                  type: ChannelType.publicThread,
                  parentId: '500',
                ),
              ),
            ),
          ],
          child: const Scaffold(body: ChannelMention(channelId: '900')),
        ),
      );
      await pumpFluxerFrames(tester);

      expect(
        tester.widget<NewTabClickArea>(find.byType(NewTabClickArea)).route,
        route,
      );
    });
  }
}
