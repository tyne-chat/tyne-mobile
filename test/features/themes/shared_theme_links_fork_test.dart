// Fork: Fluxer's theme links are this instance's themes only on Fluxer's instance
// (tyne-chat/tyne#1029).

import 'package:fluxer_app/core/instance/instance_endpoints.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/themes/utils/shared_theme_links.dart';
import 'package:test/test.dart';

void main() {
  tearDown(InstanceEndpoints.resetToDefaults);

  const String content =
      'try https://chat.example/theme/neon or https://web.fluxer.app/theme/coal2 '
      'or https://fluxer.com/theme/ash3';

  test('a self-hosted instance finds its own theme links only', () {
    InstanceEndpoints.selfHosted = true;
    InstanceEndpoints.webApp = 'https://chat.example';

    expect(findSharedThemeIds(content), <String>['neon']);
    expect(
      Message(
        id: '1',
        channelId: '2',
        authorId: '3',
        authorName: 'author',
        content: content,
        timestamp: DateTime.utc(2026),
      ).themes,
      <String>['neon'],
    );
  });

  test("Fluxer's instance still finds Fluxer's theme links", () {
    InstanceEndpoints.selfHosted = false;
    InstanceEndpoints.webApp = 'https://web.fluxer.app';

    expect(findSharedThemeIds(content), <String>['coal2', 'ash3']);
  });
}
