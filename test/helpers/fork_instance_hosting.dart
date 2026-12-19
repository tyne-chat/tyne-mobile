// Fork: an active instance as its `.well-known` describes who hosts it, for
// the tests of what the app links only on Fluxer's instance
// (tyne-chat/tyne#1021, #1022, #1023).

import 'package:fluxer_app/core/instance/config_snapshot.dart';
import 'package:fluxer_app/core/instance/runtime_config.dart';
import 'package:fluxer_app/core/providers/instance/runtime_config_provider.dart';
import 'package:riverpod/src/framework.dart' show Override;

import 'well_known_fixture.dart';

/// An instance whose `.well-known` is not known yet ([selfHosted] null), or
/// says it is self-hosted, or that Fluxer hosts it.
InstanceConfigSnapshot forkInstanceSaying({required bool? selfHosted}) =>
    InstanceConfigSnapshot(
      apiBaseUrl: 'https://chat.example/api',
      gatewayUrl: 'wss://chat.example/gateway',
      displayDomain: 'chat.example',
      wellKnown: selfHosted == null
          ? null
          : wellKnownFixture(
              media: 'https://chat.example/media',
              staticCdn: 'https://chat.example/static',
              selfHosted: selfHosted,
            ),
    );

/// Makes the active instance's runtime config that of [forkInstanceSaying].
Override forkActiveInstanceSaying({required bool selfHosted}) =>
    instanceRuntimeConfigProvider.overrideWithValue(
      InstanceRuntimeConfig.fromWellKnown(
        forkInstanceSaying(selfHosted: selfHosted).wellKnown,
      ),
    );
