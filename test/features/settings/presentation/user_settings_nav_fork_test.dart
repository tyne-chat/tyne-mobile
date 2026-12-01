// Fork: the settings rows that open Fluxer's pages on Tyne's own instance
// (tyne-chat/tyne#1021, #1022). "Give feedback" stays, and opens Tyne's issues
// on a self-hosted instance; "Join Fluxer Labs" is for Fluxer's instance only;
// the app's privacy policy is Tyne's, on every instance.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/instance/instance_constants.dart';
import 'package:fluxer_app/core/providers/instance/active_instance_provider.dart';
import 'package:fluxer_app/features/settings/presentation/user_settings_nav.dart';
import 'package:fluxer_app/features/settings/presentation/user_settings_nav_fork.dart';
import 'package:fluxer_app/features/ui/settings/fluxer_settings_nav_list.dart';
import 'package:fluxer_app/l10n_fork/fork_localizations_x.dart';
import 'package:fluxer_app/material_ui.dart';

import '../../../helpers/fork_instance_hosting.dart';
import '../../../helpers/test_l10n.dart';

/// What [read] answers on this build's default API base URL (Tyne's
/// instance), with [selfHosted] as the instance's word.
Future<T> _readOn<T>(
  WidgetTester tester, {
  required bool selfHosted,
  required T Function(WidgetRef ref) read,
}) async {
  late T value;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        forkActiveInstanceSaying(selfHosted: selfHosted),
        fluxerBaseUrlProvider.overrideWithValue(
          InstanceConstants.defaultApiBaseUrl,
        ),
      ],
      child: Consumer(
        builder: (BuildContext context, WidgetRef ref, Widget? child) {
          value = read(ref);
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return value;
}

void main() {
  testWidgets("Tyne's own instance is not taken for Fluxer's main instance", (
    WidgetTester tester,
  ) async {
    expect(
      await _readOn(
        tester,
        selfHosted: true,
        read: userSettingsIsMainFluxerInstance,
      ),
      isFalse,
    );
    expect(
      await _readOn(
        tester,
        selfHosted: false,
        read: userSettingsIsMainFluxerInstance,
      ),
      isTrue,
    );
  });

  testWidgets('"Give feedback" is offered on every instance', (
    WidgetTester tester,
  ) async {
    for (final bool selfHosted in <bool>[true, false]) {
      expect(
        await _readOn(
          tester,
          selfHosted: selfHosted,
          read: userSettingsShowGiveFeedbackNav,
        ),
        isTrue,
        reason: 'self_hosted $selfHosted',
      );
    }
  });

  testWidgets("and opens Tyne's issues on a self-hosted instance", (
    WidgetTester tester,
  ) async {
    expect(
      await _readOn(tester, selfHosted: true, read: forkFeedbackUrl),
      'https://github.com/tyne-chat/tyne/issues',
    );
    expect(
      await _readOn(tester, selfHosted: false, read: forkFeedbackUrl),
      kFluxerFeedbackUrl,
    );
  });

  testWidgets("the app's privacy policy is offered on every instance", (
    WidgetTester tester,
  ) async {
    for (final bool selfHosted in <bool>[true, false]) {
      expect(
        await _readOn(
          tester,
          selfHosted: selfHosted,
          read: userSettingsShowFluxerAppPrivacyNav,
        ),
        isTrue,
        reason: 'self_hosted $selfHosted',
      );
    }
    expect(
      kForkAppPrivacyPolicyUrl,
      'https://github.com/tyne-chat/tyne-mobile/blob/tyne/PRIVACY.md',
    );
  });

  test("and is named for Tyne's app in both layouts", () {
    final String tyneApp = testL10n.fork.userSettingsNavTyneAppPrivacyPolicy;
    expect(tyneApp, 'Tyne app privacy policy');

    final List<FluxerSettingsNavItem> phone = <FluxerSettingsNavItem>[
      for (final FluxerSettingsNavGroup group
          in buildUserSettingsMobileNavGroups(
            l10n: testL10n,
            onOpenSection: (_) {},
            onOpenAppLogs: () {},
            showAppLogs: false,
            onOpenWhatsNew: () {},
            onJoinFluxerLabs: () {},
            onGiveFeedback: () {},
            onOpenHelp: () {},
            onLogout: () {},
            showBilling: false,
            showGiveFeedback: true,
            showHelp: false,
            showJoinFluxerLabs: false,
            isTouchPrimary: true,
            onOpenFluxerAppPrivacyPolicy: () {},
          ))
        ...group.items,
    ];
    final List<String> labels = <String>[
      for (final FluxerSettingsNavItem item in phone) item.label,
    ];
    expect(labels, contains(tyneApp));
    expect(
      labels,
      isNot(contains(testL10n.userSettingsNavFluxerAppPrivacyPolicy)),
    );

    final UserSettingsDesktopNavEntry desktop =
        buildUserSettingsDesktopNav(
          showBilling: false,
          showGiveFeedback: true,
          showHelp: false,
          showJoinFluxerLabs: false,
          isTouchPrimary: false,
          showFluxerAppPrivacyPolicy: true,
        ).singleWhere(
          (UserSettingsDesktopNavEntry entry) => entry.isFluxerAppPrivacyPolicy,
        );
    expect(desktop.displayLabel(testL10n), tyneApp);
    expect(desktop.toSidebarItem(testL10n).label, tyneApp);
  });
}
