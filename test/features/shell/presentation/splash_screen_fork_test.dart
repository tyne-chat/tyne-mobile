// Fork: tests the fork adds, kept out of upstream's splash_screen_test.dart so
// that file stays as upstream has it.
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/providers/app/app_startup_provider.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/providers/instance/active_instance_provider.dart';
import 'package:fluxer_app/features/shell/presentation/splash_screen.dart';
import 'package:fluxer_app/features/shell/providers/service_status/service_status_incident_provider.dart';
import 'package:fluxer_app/l10n_fork/fork_localizations_x.dart';
import 'package:riverpod/src/framework.dart' show Override;

import '../../../helpers/open_test_database.dart';
import '../../../helpers/pump_fluxer_app.dart';
import '../../../helpers/test_l10n.dart';
import 'splash_screen_test.dart' hide main;

const String _domain = 'chat.example.com';

void main() {
  // The splash screen's outage copy is the reconnecting screen's: upstream's
  // "Can't reach {domain}" and Tyne's own body (tyne-chat/tyne#1005).
  testWidgets(
    '503 startup shows the reconnecting screen title and Tyne outage body',
    (tester) async {
      await tester.pumpWidget(
        pumpFluxerApp(
          retry: (int retryCount, Object error) => null,
          overrides: forkUpstream.splashOverrides(<Override>[
            fluxerDatabaseProvider.overrideWithValue(openTestDatabase()),
            appStartupProvider.overrideWith(forkUpstream.unavailableAppStartup),
            serviceStatusIncidentReadProvider.overrideWith(
              forkUpstream.noopIncidentRead,
            ),
            activeInstanceDisplayDomainProvider.overrideWithValue(_domain),
          ]),
          child: const SplashScreen(),
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(
        find.text(testL10n.instanceUnavailableTitle(_domain)),
        findsOneWidget,
      );
      expect(find.text(testL10n.fork.instanceOutageBody), findsOneWidget);
      expect(find.text(testL10n.splashConnectionLost), findsNothing);
      expect(find.text(testL10n.reconnectingBody), findsNothing);
      expect(find.text(testL10n.instanceUnavailableBody), findsNothing);
      await releaseTestWidgetTree(tester);
    },
  );
}
