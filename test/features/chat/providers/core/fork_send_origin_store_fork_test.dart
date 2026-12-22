// Fork (tyne-chat/tyne#955): the origins of unsent messages when more than one chat view uses them.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/providers/core/fork_send_origin_store.dart';

ForkSendOrigin _origin() =>
    (userId: 'me', sessionEpoch: 1, attemptToken: Object());

void main() {
  test('a view that starts keeps the origins of messages still unsent', () {
    final ForkSendOriginStore store = ForkSendOriginStore();
    store.maybeCreatedOrigins
      ..['kept'] = _origin()
      ..['gone'] = _origin();
    store.sendOriginsByMessageId
      ..['sending'] = _origin()
      ..['delivered'] = _origin();

    store.dropGone(
      isMaybeCreated: <String>{'kept'}.contains,
      isUnsent: <String>{'sending'}.contains,
    );

    expect(store.maybeCreatedOrigins.keys, <String>['kept']);
    expect(store.sendOriginsByMessageId.keys, <String>['sending']);
  });

  test('a session is entered once, however many views hear of it', () {
    final ForkSendOriginStore store = ForkSendOriginStore();
    expect(store.enterSession(userId: 'me', sessionEpoch: 1), isTrue);
    expect(store.enterSession(userId: 'me', sessionEpoch: 1), isFalse);
    expect(store.enterSession(userId: 'me', sessionEpoch: 2), isTrue);
    expect(store.enterSession(userId: 'you', sessionEpoch: 2), isTrue);
    expect(store.enterSession(userId: null, sessionEpoch: 2), isTrue);
  });

  test('a container made for a second view shares the store', () {
    final ProviderContainer root = ProviderContainer();
    final ProviderContainer side = ProviderContainer(parent: root);
    addTearDown(root.dispose);
    addTearDown(side.dispose);
    expect(
      identical(
        side.read(forkSendOriginStoreProvider),
        root.read(forkSendOriginStoreProvider),
      ),
      isTrue,
    );
  });
}
