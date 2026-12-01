// Fork: Settings > Applications links Fluxer's API documentation only on Fluxer's instance
// (tyne-chat/tyne#1030).

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/instance/instance_runtime_config.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/settings/presentation/widgets/user_applications.dart';
import 'package:fluxer_app/features/settings/providers/view_models/applications_view_model.dart';
import 'package:fluxer_app/features/settings/utils/oauth_authorize_url.dart';
import 'package:fluxer_app/features/ui/text_link/fluxer_text_link.dart';
import 'package:fluxer_app/material_ui.dart';

import '../../helpers/instance_runtime_config_override.dart';
import '../../helpers/message_item_test_overrides.dart';
import '../../helpers/test_l10n.dart';

const InstanceRuntimeConfig _selfHosted = InstanceRuntimeConfig(
  productName: 'Tyne',
  selfHosted: true,
  stripeEnabled: false,
  emailsEnabled: true,
  voiceEnabled: true,
  presignedAttachmentUploads: true,
  gifEnabled: true,
  blueskyEnabled: true,
  gifAttributionRequired: false,
  singleCommunity: false,
  directMessagesDisabled: false,
  registrationClosed: false,
  adminRegistrationUrlsEnabled: false,
  collectDateOfBirth: true,
);

class _NoApplications extends ApplicationsViewModel {
  @override
  ApplicationsViewState build() =>
      const ApplicationsViewState(isLoading: false);
}

Future<void> _pump(WidgetTester tester, InstanceRuntimeConfig config) {
  final colorTheme = buildDarkColorTheme();
  return tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...messageItemTestProviderOverrides(),
        instanceRuntimeConfigOverride(config),
        applicationsViewModelProvider.overrideWith(_NoApplications.new),
      ],
      child: MaterialApp(
        locale: kTestLocale,
        localizationsDelegates: fluxerLocalizationsDelegates,
        supportedLocales: FluxerLocalizations.supportedLocales,
        theme: buildFluxerTheme(
          colorTheme: colorTheme,
          textTheme: FluxerTextTheme.fromColors(colorTheme),
          layoutTheme: FluxerLayoutTheme.scaled(),
        ),
        home: const Scaffold(body: UserApplications()),
      ),
    ),
  );
}

void main() {
  final String docsLabel = testL10n.applicationsDocsLink(
    kApplicationDocsDomain,
  );

  testWidgets('a self-hosted instance shows no link to the docs', (
    WidgetTester tester,
  ) async {
    await _pump(tester, _selfHosted);
    await tester.pumpAndSettle();

    expect(find.text(testL10n.applicationsCreate), findsOneWidget);
    expect(find.text(docsLabel), findsNothing);
    expect(find.byType(FluxerTextLink), findsNothing);
  });

  testWidgets("Fluxer's instance links its docs", (WidgetTester tester) async {
    await _pump(tester, InstanceRuntimeConfig.defaults);
    await tester.pumpAndSettle();

    final FluxerTextLink link = tester.widget<FluxerTextLink>(
      find.byType(FluxerTextLink),
    );
    expect(link.text, docsLabel);
    expect(link.url, kApplicationDocsUrl);
  });
}
