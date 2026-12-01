// Fork: the Accessibility preview message links an example address, not Fluxer's site
// (tyne-chat/tyne#1031).

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/settings/presentation/widgets/user_accessibility_preview.dart';

void main() {
  test('the preview links example.com, as the web app does', () {
    expect(kAccessibilityLinkPreviewExampleUrl, 'https://example.com');
  });
}
