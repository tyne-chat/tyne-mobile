import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/api/fluxer_client_provider.dart';
import 'package:fluxer_app/core/instance/instance_config_snapshot.dart';
import 'package:fluxer_app/core/instance/instance_endpoint_normalizer.dart';
import 'package:fluxer_app/core/instance/instance_endpoints.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/providers/instance/well_known_provider.dart';
import 'package:fluxer_app/features/auth/data/auth_repository.dart';
import 'package:fluxer_app/features/auth/data/auth_token_storage.dart';
import 'package:fluxer_app/features/auth/providers/auth_providers.dart';
import 'package:fluxer_dart/export.dart';

import '../../helpers/open_test_database.dart';
import '../../helpers/well_known_fixture.dart';

// Fork: a discovery fetch for the instance the user just left must not apply
// or save its endpoints once a switch has rebuilt WellKnown. The notifier
// outlives the rebuild and its `ref` is the element's current one, so
// `ref.mounted` alone stays true for the superseded build (tyne-chat/tyne#912).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(InstanceEndpoints.resetToDefaults);

  test(
    'a late fetch for the previous instance neither applies nor saves its endpoints',
    () async {
      const String selfHostedMedia = 'https://chat.example/media';
      final Completer<void> officialStarted = Completer<void>();
      final Completer<void> releaseOfficial = Completer<void>();
      final _HeldOfficialAdapter adapter = _HeldOfficialAdapter(
        official: wellKnownFixture(
          api: 'https://fluxer.com/api/v1',
          gateway: 'wss://gateway.fluxer.com',
          media: InstanceEndpoints.defaultMedia,
          staticCdn: InstanceEndpoints.defaultStaticCdn,
          selfHosted: false,
        ),
        selfHosted: wellKnownFixture(
          media: selfHostedMedia,
          staticCdn: 'https://chat.example/static',
        ),
        officialStarted: officialStarted,
        releaseOfficial: releaseOfficial,
      );
      final _RecordingAuthRepository repository = _RecordingAuthRepository();

      final ProviderContainer container = ProviderContainer(
        overrides: [
          sessionAccountIdProvider.overrideWithValue('1'),
          fluxerDatabaseProvider.overrideWithValue(openTestDatabase()),
          authTokenStorageProvider.overrideWithValue(MapAuthTokenStorage()),
          authRepositoryProvider.overrideWithValue(repository),
          fluxerDioProvider.overrideWith((Ref ref) {
            return Dio(BaseOptions(baseUrl: ref.watch(fluxerBaseUrlProvider)))
              ..httpClientAdapter = adapter;
          }),
        ],
      );
      addTearDown(container.dispose);

      unawaited(container.read(wellKnownProvider.future));
      await officialStarted.future;
      container
          .read(activeInstanceProvider.notifier)
          .applySnapshot(selfHostedInstanceSnapshot(includeWellKnown: false));
      await container.read(wellKnownProvider.future);
      expect(
        InstanceEndpoints.media,
        selfHostedMedia,
        reason: 'after the switch',
      );

      releaseOfficial.complete();
      await adapter.officialServed.future;
      await pumpEventQueue();

      expect(
        InstanceEndpoints.media,
        selfHostedMedia,
        reason: 'after the late fetch',
      );
      expect(
        repository.persisted.map(
          (InstanceConfigSnapshot snapshot) =>
              snapshot.wellKnown?.endpoints.media,
        ),
        allOf(isNotEmpty, everyElement(selfHostedMedia)),
      );
    },
  );
}

class _HeldOfficialAdapter implements HttpClientAdapter {
  _HeldOfficialAdapter({
    required this.official,
    required this.selfHosted,
    required this.officialStarted,
    required this.releaseOfficial,
  });

  final WellKnownFluxerResponse official;
  final WellKnownFluxerResponse selfHosted;
  final Completer<void> officialStarted;
  final Completer<void> releaseOfficial;
  final Completer<void> officialServed = Completer<void>();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final bool isOfficial = const InstanceEndpointNormalizer()
        .isOfficialInstanceInput(options.uri.host);
    if (isOfficial) {
      if (!officialStarted.isCompleted) {
        officialStarted.complete();
      }
      await releaseOfficial.future;
    }
    final ResponseBody body = ResponseBody.fromString(
      jsonEncode((isOfficial ? official : selfHosted).toJson()),
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
    if (isOfficial && !officialServed.isCompleted) {
      officialServed.complete();
    }
    return body;
  }

  @override
  void close({bool force = false}) {}
}

class _RecordingAuthRepository implements AuthRepository {
  final List<InstanceConfigSnapshot> persisted = <InstanceConfigSnapshot>[];

  @override
  Future<void> persistInstanceSnapshot({
    required String userId,
    required InstanceConfigSnapshot snapshot,
  }) async {
    persisted.add(snapshot);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
