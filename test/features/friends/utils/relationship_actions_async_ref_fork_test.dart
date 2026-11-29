// SPDX-License-Identifier: AGPL-3.0-or-later

// Fork: friend request and relationship action helpers must not touch a
// disposed WidgetRef after awaiting network calls (tyne-chat/tyne#969).
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/friends/data/friend_repository.dart';
import 'package:fluxer_app/features/friends/domain/friend.dart';
import 'package:fluxer_app/features/friends/providers/friend_providers.dart';
import 'package:fluxer_app/features/friends/utils/relationship_actions.dart';
import 'package:fluxer_app/features/ui/ui.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:riverpod/src/framework.dart' show Override;

import '../../../helpers/test_l10n.dart';

class _GatedFriendRepository implements FriendRepository {
  final Completer<void> requestGate = Completer<void>();
  int watchCalls = 0;

  @override
  Stream<List<Friend>> watchRelationships() {
    watchCalls++;
    return Stream<List<Friend>>.value(const <Friend>[]);
  }

  @override
  Future<void> sendFriendRequest(String userId) => requestGate.future;

  @override
  Future<void> acceptFriendRequest(String userId) => requestGate.future;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets(
    'sendFriendRequestTo shows toast cleanly when widget unmounts mid-request',
    (WidgetTester tester) async {
      final _GatedFriendRepository repo = _GatedFriendRepository();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[friendRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);

      late Future<void> callFuture;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: Consumer(
            builder: (BuildContext context, WidgetRef ref, _) {
              callFuture = sendFriendRequestTo(ref, testL10n, 'target_1');
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      await tester.pumpWidget(const SizedBox.shrink());
      repo.requestGate.complete();
      await tester.pump();
      await callFuture;
      expect(
        container.read(toastProvider).single.toast.message,
        testL10n.dmFriendRequestSentToast,
      );
      await tester.pump(const Duration(seconds: 5));
    },
  );

  testWidgets(
    'acceptFriendRequestFrom invalidates friendsListProvider cleanly after unmount',
    (WidgetTester tester) async {
      final _GatedFriendRepository repo = _GatedFriendRepository();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[friendRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);
      final ProviderSubscription<AsyncValue<List<Friend>>> sub = container
          .listen<AsyncValue<List<Friend>>>(friendsListProvider, (_, _) {});
      addTearDown(sub.close);
      expect(repo.watchCalls, 1);

      final ValueNotifier<bool> mountCaller = ValueNotifier<bool>(true);
      addTearDown(mountCaller.dispose);

      late Future<void> callFuture;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: ValueListenableBuilder<bool>(
            valueListenable: mountCaller,
            builder: (_, bool mounted, _) {
              if (!mounted) {
                return const SizedBox.shrink();
              }
              return Consumer(
                builder: (BuildContext context, WidgetRef ref, _) {
                  callFuture = acceptFriendRequestFrom(ref, 'target_1');
                  return const SizedBox.shrink();
                },
              );
            },
          ),
        ),
      );

      mountCaller.value = false;
      await tester.pump();
      repo.requestGate.complete();
      await tester.pump();
      await callFuture;
      await tester.pump();

      expect(repo.watchCalls, 2);
    },
  );
}
