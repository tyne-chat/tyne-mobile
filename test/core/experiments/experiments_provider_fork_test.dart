// Fork: regression test proving Experiments resets _pollInterval to default
// across account/instance rebuilds rather than carrying a prior account's
// interval into a failing first refresh (tyne-chat/tyne#955).

import 'package:dio/dio.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/api/fluxer_client_provider.dart';
import 'package:fluxer_app/core/experiments/experiments_provider.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_dart/export.dart';

class _ScriptedExperimentsApi extends Fake implements ExperimentsApi {
  int callCount = 0;
  Future<ExperimentAssignmentsResponse> Function()? nextResponse;

  @override
  Future<ExperimentAssignmentsResponse> getExperiments() {
    callCount++;
    return nextResponse!();
  }
}

class _FakeFluxerClient extends FluxerClient {
  _FakeFluxerClient(this._experiments) : super(Dio());

  final ExperimentsApi _experiments;

  @override
  ExperimentsApi get experiments => _experiments;
}

void main() {
  test(
    'resets _pollInterval to 300s default on account rebuild when first refresh fails',
    () {
      fakeAsync((FakeAsync async) {
        final _ScriptedExperimentsApi api = _ScriptedExperimentsApi()
          ..nextResponse = () async => const ExperimentAssignmentsResponse(
            pollIntervalSeconds: 30,
            pollJitterPercent: 0,
            assignments: ExperimentAssignmentsResponseAssignments(),
          );
        final ProviderContainer container = ProviderContainer(
          overrides: [
            fluxerClientProvider.overrideWithValue(_FakeFluxerClient(api)),
          ],
        );
        addTearDown(container.dispose);

        final ProviderSubscription<ExperimentAssignmentsResponseAssignments?>
        sub = container.listen(experimentsProvider, (_, _) {});
        addTearDown(sub.close);

        // User 1 sets _pollInterval to 30s.
        container.read(currentUserIdProvider.notifier).set('u1');
        container.read(experimentsProvider);
        async
          ..elapse(Duration.zero)
          ..flushMicrotasks();
        expect(api.callCount, 1);

        // Switch to User 2 whose initial refresh fails; rebuild must reset _pollInterval to 300s.
        api.nextResponse = () async => throw Exception('offline');
        container.read(currentUserIdProvider.notifier).set('u2');
        container.read(experimentsProvider);
        async
          ..elapse(Duration.zero)
          ..flushMicrotasks();
        expect(api.callCount, 2);

        // Passing 30s (or even 120s) must not trigger a retry at User 1's 30s interval.
        async.elapse(const Duration(seconds: 120));
        expect(api.callCount, 2);

        // At 300s total, the default retry timer fires cleanly.
        async.elapse(const Duration(seconds: 180));
        expect(api.callCount, 3);
      });
    },
  );
}
