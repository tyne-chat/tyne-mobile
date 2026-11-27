// Fork: tyne-chat/tyne#946 — regression tests for self-unmounting nagbars
// (GiftInventoryNagbar, PremiumOnboardingNagbar)
// and nagbar_user_updates.
import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/api/fluxer_client_provider.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' as db;
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/core/theme/fluxer_layout_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_text_theme.dart';
import 'package:fluxer_app/core/theme/fluxer_theme.dart';
import 'package:fluxer_app/core/theme/themes/dark.dart';
import 'package:fluxer_app/features/shell/presentation/widgets/nagbars/gift_inventory_nagbar.dart';
import 'package:fluxer_app/features/shell/presentation/widgets/nagbars/premium_onboarding_nagbar.dart';
import 'package:fluxer_app/features/shell/providers/nagbar/nagbar_providers.dart';
import 'package:fluxer_app/features/shell/providers/user/current_user_private_provider.dart';
import 'package:fluxer_app/features/ui/nagbar/fluxer_nagbar_content.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_dart/export.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../../helpers/core_test_provider_overrides.dart';
import '../../../../../helpers/open_test_database.dart';
import '../../../../../helpers/test_account_user_id.dart';
import '../../../../../helpers/test_l10n.dart';

final UserPrivateResponse _privateProfile = UserPrivateResponse.fromJson(
  <String, Object?>{'id': kTestAccountUserId, 'username': 'neo'},
);

class _SlowNagbarUsersApi implements UsersApi {
  final Completer<UserUpdateResponse> updateCompleter =
      Completer<UserUpdateResponse>();
  final List<UserUpdateWithVerificationRequest?> updateBodies =
      <UserUpdateWithVerificationRequest?>[];
  int getCurrentUserCalls = 0;

  @override
  Future<UserUpdateResponse> updateCurrentUser({
    UserUpdateWithVerificationRequest? body,
  }) {
    updateBodies.add(body);
    return updateCompleter.future;
  }

  @override
  Future<UserPrivateResponse> getCurrentUser() async {
    getCurrentUserCalls++;
    return _privateProfile;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NagbarTestClient extends FluxerClient {
  _NagbarTestClient({this.usersOverride}) : super(Dio());

  final UsersApi? usersOverride;

  @override
  UsersApi get users => usersOverride ?? super.users;
}

Widget _wrapNagbar(ProviderContainer container, Widget child) {
  final colorTheme = buildDarkColorTheme();
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      navigatorKey: rootNavigatorKey,
      locale: kTestLocale,
      localizationsDelegates: fluxerLocalizationsDelegates,
      supportedLocales: FluxerLocalizations.supportedLocales,
      theme: buildFluxerTheme(
        colorTheme: colorTheme,
        textTheme: FluxerTextTheme.fromColors(colorTheme),
        layoutTheme: FluxerLayoutTheme.scaled(),
      ),
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets(
    'GiftInventoryNagbar dismissing itself clears server flag and refreshes private user without StateError after unmounting',
    (WidgetTester tester) async {
      final db.FluxerDatabase database = openTestDatabase();
      final _SlowNagbarUsersApi usersApi = _SlowNagbarUsersApi();
      final ProviderContainer container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: database,
          extra: [
            fluxerClientProvider.overrideWithValue(
              _NagbarTestClient(usersOverride: usersApi),
            ),
          ],
        ),
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        _wrapNagbar(
          container,
          Consumer(
            builder: (_, WidgetRef ref, _) =>
                ref.watch(nagbarDismissalsProvider).giftInventoryDismissed
                ? const SizedBox.shrink()
                : const GiftInventoryNagbar(),
          ),
        ),
      );

      final FluxerNagbarContent content = tester.widget<FluxerNagbarContent>(
        find.byType(FluxerNagbarContent),
      );
      content.onDismiss!.call();
      await tester.pump();

      // Dismissing synchronously updates nagbarDismissalsProvider and unmounts
      // GiftInventoryNagbar before updateCurrentUser completes!
      expect(find.byType(GiftInventoryNagbar), findsNothing);
      expect(usersApi.updateBodies.single?.hasUnreadGiftInventory, isFalse);

      usersApi.updateCompleter.complete(
        UserUpdateResponse.fromJson(<String, Object?>{
          'id': kTestAccountUserId,
          'username': 'neo',
        }),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));

      expect(tester.takeException(), isNull);
      expect(usersApi.getCurrentUserCalls, 1);
      expect(
        container.read(currentUserPrivateReadProvider(kTestAccountUserId))?.id,
        kTestAccountUserId,
      );
    },
  );

  testWidgets(
    'PremiumOnboardingNagbar dismissing itself persists server flag and refreshes private user without StateError after unmounting',
    (WidgetTester tester) async {
      final db.FluxerDatabase database = openTestDatabase();
      final _SlowNagbarUsersApi usersApi = _SlowNagbarUsersApi();
      final ProviderContainer container = ProviderContainer(
        overrides: coreTestProviderOverrides(
          database: database,
          extra: [
            fluxerClientProvider.overrideWithValue(
              _NagbarTestClient(usersOverride: usersApi),
            ),
          ],
        ),
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        _wrapNagbar(
          container,
          Consumer(
            builder: (_, WidgetRef ref, _) =>
                ref.watch(nagbarDismissalsProvider).premiumOnboardingDismissed
                ? const SizedBox.shrink()
                : const PremiumOnboardingNagbar(),
          ),
        ),
      );

      final FluxerNagbarContent content = tester.widget<FluxerNagbarContent>(
        find.byType(FluxerNagbarContent),
      );
      content.onDismiss!.call();
      await tester.pump();

      expect(find.byType(PremiumOnboardingNagbar), findsNothing);
      expect(
        usersApi.updateBodies.single?.hasDismissedPremiumOnboarding,
        isTrue,
      );

      usersApi.updateCompleter.complete(
        UserUpdateResponse.fromJson(<String, Object?>{
          'id': kTestAccountUserId,
          'username': 'neo',
        }),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));

      expect(tester.takeException(), isNull);
      expect(usersApi.getCurrentUserCalls, 1);
      expect(
        container.read(currentUserPrivateReadProvider(kTestAccountUserId))?.id,
        kTestAccountUserId,
      );
    },
  );
}
