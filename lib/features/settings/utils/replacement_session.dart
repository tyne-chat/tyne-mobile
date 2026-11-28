import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/api/fluxer_client_provider.dart';
import 'package:fluxer_app/core/providers/gateway/connection_provider.dart';
import 'package:fluxer_app/features/auth/providers/auth_providers.dart';
import 'package:fluxer_app/features/auth/providers/current_auth_session_provider.dart';

// Fork imports.
// ignore: directives_ordering // Fork: keep fork imports below upstream imports.
import 'dart:async';
// ignore: directives_ordering // Fork: keep fork imports below upstream imports.
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:fluxer_app/core/api/fork_session_request_guard.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/core/talker.dart';
import 'package:fluxer_app/features/auth/data/auth_repository.dart'
    show
        AuthRepository,
        ForkTokenPersistOutcome,
        ForkUserScopedTokenPersistence;
import 'package:fluxer_dart/gateway.dart' show GatewayConnection;

const Symbol _forkReplacementOriginZoneKey = #forkReplacementSessionOrigin;

final Expando<_ForkContainerRotationQueue> _forkContainerQueues =
    Expando<_ForkContainerRotationQueue>('forkContainerRotationQueues');

final Provider<void> _forkRotationQueueDisposeProvider = Provider<void>((
  Ref ref,
) {
  final _ForkContainerRotationQueue? queue =
      _forkContainerQueues[ref.container];
  ref.onDispose(() => queue?.dispose());
});

@visibleForTesting
Duration Function(int attempt)? debugForkStorageRetryDelayOverride;

const List<Duration> _kForkStorageRetryDelays = <Duration>[
  Duration(milliseconds: 50),
  Duration(milliseconds: 100),
  Duration(milliseconds: 200),
  Duration(milliseconds: 400),
  Duration(milliseconds: 800),
  Duration(seconds: 2),
];

class _ForkContainerRotationQueue {
  Future<void> tail = Future<void>.value();
  final Map<(String userId, int sessionEpoch), String> lastAcceptedTokens =
      <(String userId, int sessionEpoch), String>{};
  final Map<(String userId, int sessionEpoch), Set<String>> knownSessionTokens =
      <(String userId, int sessionEpoch), Set<String>>{};
  final Map<(String userId, int sessionEpoch), Timer> retryTimers =
      <(String userId, int sessionEpoch), Timer>{};
  int latestHashSeq = 0;
  int latestAppliedHashSeq = 0;
  bool disposed = false;

  void dispose() {
    disposed = true;
    for (final Timer timer in retryTimers.values) {
      timer.cancel();
    }
    retryTimers.clear();
  }
}

_ForkContainerRotationQueue _forkGetRotationQueue(ProviderContainer container) {
  final _ForkContainerRotationQueue? existing = _forkContainerQueues[container];
  if (existing != null) {
    return existing;
  }
  final _ForkContainerRotationQueue created = _ForkContainerRotationQueue();
  _forkContainerQueues[container] = created;
  try {
    container.read(_forkRotationQueueDisposeProvider);
    // Fork: ProviderContainer exposes no public disposed getter; reading throws StateError after disposal.
    // ignore: avoid_catching_errors
  } on StateError catch (_) {
    created.dispose();
  }
  return created;
}

class ForkReplacementSessionOrigin {
  ForkReplacementSessionOrigin({
    required this.container,
    required this.userId,
    required this.apiBaseUrl,
    required this.sessionEpoch,
    required this.authRepository,
    this.initialToken,
    Set<String>? acceptedPreviousTokens,
  }) : acceptedPreviousTokens = <String>{
         ...?acceptedPreviousTokens,
         if (initialToken != null && initialToken.isNotEmpty) initialToken,
       };

  final ProviderContainer container;
  final String? userId;
  final String apiBaseUrl;
  final int sessionEpoch;

  // Fork: read when the request starts. Switching accounts can close this account's session, and
  // its container with it, before the server answers; the new token must still be stored then,
  // since the server has already dropped the old one.
  final AuthRepository authRepository;
  final String? initialToken;
  final Set<String> acceptedPreviousTokens;

  bool get matchesCurrentSession {
    try {
      final String? activeUserId = accountUserIdOrNull(container);
      if (userId != null && userId!.isNotEmpty) {
        if (activeUserId != userId) {
          return false;
        }
      } else if (activeUserId != null && activeUserId.isNotEmpty) {
        return false;
      }
      return container.read(fluxerBaseUrlProvider) == apiBaseUrl &&
          container.read(forkAuthSessionEpochProvider) == sessionEpoch;
    } on Object catch (error) {
      if (error is! StateError) {
        rethrow;
      }
      return false;
    }
  }
}

ForkReplacementSessionOrigin captureForkReplacementSessionOrigin(
  ProviderContainer container,
) => ForkReplacementSessionOrigin(
  container: container,
  userId: accountUserIdOrNull(container),
  apiBaseUrl: container.read(fluxerBaseUrlProvider),
  sessionEpoch: container.read(forkAuthSessionEpochProvider),
  authRepository: container.read(authRepositoryProvider),
  initialToken: container.read(fluxerAuthTokenProvider),
);

Future<T> forkRunWithReplacementSessionOrigin<T>(
  ForkReplacementSessionOrigin origin,
  Future<T> Function() action,
) => runZoned(
  action,
  zoneValues: <Object?, Object?>{_forkReplacementOriginZoneKey: origin},
);

ForkReplacementSessionOrigin? forkZoneReplacementSessionOrigin() {
  final Object? raw = Zone.current[_forkReplacementOriginZoneKey];
  return raw is ForkReplacementSessionOrigin ? raw : null;
}

Future<bool> applyReplacementSession(
  WidgetRef ref, {
  required String token,
  required String authSessionIdHash,
  ForkReplacementSessionOrigin? forkOrigin,
}) => applyReplacementSessionInContainer(
  ref.container,
  token: token,
  authSessionIdHash: authSessionIdHash,
  forkOrigin: forkOrigin,
);

Future<bool> applyReplacementSessionInContainer(
  ProviderContainer container, {
  required String token,
  required String authSessionIdHash,
  ForkReplacementSessionOrigin? forkOrigin,
}) => _forkEnqueueContainerRotation(
  container,
  origin: forkOrigin ?? captureForkReplacementSessionOrigin(container),
  token: token,
  authSessionIdHash: authSessionIdHash,
  requireMatchingSessionBeforePersist: false,
  allowRetryOnStorageError: true,
);

// Fork: serialize SSO reauthentication and gateway AUTH_SESSION_CHANGE token
// rotations on the container FIFO queue so overlapping rotations advance
// monotonically in both memory and storage (tyne-chat/tyne#955).
Future<bool> forkApplyInSessionTokenRotation(
  ProviderContainer container, {
  required ForkReplacementSessionOrigin forkOrigin,
  required String token,
}) => _forkEnqueueContainerRotation(
  container,
  origin: forkOrigin,
  token: token,
  requireMatchingSessionBeforePersist: true,
  allowRetryOnStorageError: true,
);

Future<bool> forkApplyGatewayTokenRotation(
  ProviderContainer container, {
  required ForkReplacementSessionOrigin forkOrigin,
  required String? token,
  required GatewayConnection gatewayConnection,
  String? authSessionIdHash,
  bool updateAuthSessionIdHash = false,
}) {
  if (token != null && token.isNotEmpty) {
    return _forkEnqueueContainerRotation(
      container,
      origin: forkOrigin,
      token: token,
      authSessionIdHash: authSessionIdHash,
      updateAuthSessionIdHash: updateAuthSessionIdHash,
      requireMatchingSessionBeforePersist: true,
      gatewayConnection: gatewayConnection,
      allowRetryOnStorageError: true,
    );
  }
  final _ForkContainerRotationQueue queue = _forkGetRotationQueue(container);
  final bool wantsHashUpdate =
      updateAuthSessionIdHash || authSessionIdHash != null;
  final int enqueuedHashSeq = queue.latestHashSeq;
  final int hashSeq = wantsHashUpdate ? ++queue.latestHashSeq : enqueuedHashSeq;
  final Future<void> prev = queue.tail;
  final Completer<bool> completer = Completer<bool>();
  queue.tail = () async {
    try {
      await prev;
    } on Object catch (_) {}
    try {
      if (!forkOrigin.matchesCurrentSession) {
        completer.complete(false);
        return;
      }
      if (wantsHashUpdate && hashSeq > queue.latestAppliedHashSeq) {
        queue.latestAppliedHashSeq = hashSeq;
        container
            .read(currentAuthSessionIdHashProvider.notifier)
            .update(authSessionIdHash);
      }
      completer.complete(forkOrigin.matchesCurrentSession);
    } on Object catch (error, stackTrace) {
      if (!completer.isCompleted) {
        completer.completeError(error, stackTrace);
      }
    }
  }();
  return completer.future;
}

void forkApplyImmediateAuthSessionHash(
  ProviderContainer container,
  String? authSessionIdHash,
) {
  final _ForkContainerRotationQueue queue = _forkGetRotationQueue(container);
  final int hashSeq = ++queue.latestHashSeq;
  queue.latestAppliedHashSeq = hashSeq;
  container
      .read(currentAuthSessionIdHashProvider.notifier)
      .update(authSessionIdHash);
}

Future<bool> _forkEnqueueContainerRotation(
  ProviderContainer container, {
  required ForkReplacementSessionOrigin origin,
  required String token,
  required bool requireMatchingSessionBeforePersist,
  String? authSessionIdHash,
  bool updateAuthSessionIdHash = false,
  GatewayConnection? gatewayConnection,
  bool allowRetryOnStorageError = false,
}) {
  final _ForkContainerRotationQueue queue = _forkGetRotationQueue(container);
  final bool wantsHashUpdate =
      updateAuthSessionIdHash || authSessionIdHash != null;
  final int enqueuedHashSeq = queue.latestHashSeq;
  final int hashSeq = wantsHashUpdate ? ++queue.latestHashSeq : enqueuedHashSeq;
  final Future<void> prev = queue.tail;
  final Completer<bool> completer = Completer<bool>();
  queue.tail = () async {
    try {
      await prev;
    } on Object catch (_) {}
    try {
      if (requireMatchingSessionBeforePersist &&
          !origin.matchesCurrentSession) {
        completer.complete(false);
        return;
      }
      final bool stillLiveBefore = origin.matchesCurrentSession;
      final String? liveTokenBeforeRotate = stillLiveBefore
          ? container.read(fluxerAuthTokenProvider)
          : null;
      final String? userId = origin.userId;
      final (String, int)? slotKey = userId != null && userId.isNotEmpty
          ? (userId, origin.sessionEpoch)
          : null;
      final Set<String> priorKnown = slotKey == null
          ? const <String>{}
          : queue.knownSessionTokens[slotKey] ?? const <String>{};
      final Set<String> expectedTokens = <String>{
        ...origin.acceptedPreviousTokens,
        ...priorKnown,
        if (origin.initialToken != null && origin.initialToken!.isNotEmpty)
          origin.initialToken!,
        if (stillLiveBefore &&
            liveTokenBeforeRotate != null &&
            liveTokenBeforeRotate.isNotEmpty)
          liveTokenBeforeRotate,
      };
      ForkTokenPersistOutcome outcome =
          ForkTokenPersistOutcome.rejectedMismatch;
      final Object authRepo = origin.authRepository;
      if (authRepo is ForkUserScopedTokenPersistence && slotKey != null) {
        outcome = await authRepo.forkPersistSessionTokenForUser(
          userId: slotKey.$1,
          token: token,
          expectedPreviousToken: origin.initialToken,
          expectedPreviousTokens: expectedTokens,
        );
      } else if (stillLiveBefore) {
        if (slotKey != null) {
          await origin.authRepository.persistRotatedToken(
            userId: slotKey.$1,
            token: token,
          );
        }
        outcome = ForkTokenPersistOutcome.persisted;
      }
      if (outcome == ForkTokenPersistOutcome.rejectedMismatch) {
        completer.complete(false);
        return;
      }
      if (slotKey != null) {
        queue.retryTimers.remove(slotKey)?.cancel();
        queue.lastAcceptedTokens[slotKey] = token;
        (queue.knownSessionTokens[slotKey] ??= <String>{})
          ..addAll(expectedTokens)
          ..add(token);
      }
      if (outcome == ForkTokenPersistOutcome.storageError &&
          allowRetryOnStorageError &&
          slotKey != null &&
          !queue.disposed) {
        _forkScheduleStorageRetry(
          container,
          queue: queue,
          slotKey: slotKey,
          origin: origin,
          token: token,
        );
      }
      if (!origin.matchesCurrentSession) {
        completer.complete(false);
        return;
      }
      (gatewayConnection ??
              container.read<GatewayConnection>(gatewayConnectionProvider))
          .setToken(token);
      final String? existingHashBeforeRotate = container.read(
        currentAuthSessionIdHashProvider,
      );
      container
          .read(fluxerAuthTokenProvider.notifier)
          .forkRotateToken(token, issuerBaseUrl: origin.apiBaseUrl);
      if (wantsHashUpdate && hashSeq > queue.latestAppliedHashSeq) {
        queue.latestAppliedHashSeq = hashSeq;
        container
            .read(currentAuthSessionIdHashProvider.notifier)
            .update(authSessionIdHash);
      } else if (queue.latestAppliedHashSeq > hashSeq &&
          existingHashBeforeRotate != null &&
          container.read(currentAuthSessionIdHashProvider) == null &&
          origin.matchesCurrentSession) {
        container
            .read(currentAuthSessionIdHashProvider.notifier)
            .update(existingHashBeforeRotate);
      }
      completer.complete(origin.matchesCurrentSession);
    } on Object catch (error, stackTrace) {
      if (!completer.isCompleted) {
        completer.completeError(error, stackTrace);
      }
    }
  }();
  return completer.future;
}

void _forkScheduleStorageRetry(
  ProviderContainer container, {
  required _ForkContainerRotationQueue queue,
  required (String, int) slotKey,
  required ForkReplacementSessionOrigin origin,
  required String token,
  int attempt = 0,
}) {
  if (queue.disposed || queue.lastAcceptedTokens[slotKey] != token) {
    return;
  }
  final int clampedIndex = attempt < _kForkStorageRetryDelays.length
      ? attempt
      : _kForkStorageRetryDelays.length - 1;
  final Duration delay =
      debugForkStorageRetryDelayOverride?.call(attempt) ??
      _kForkStorageRetryDelays[clampedIndex];
  queue.retryTimers.remove(slotKey)?.cancel();
  queue.retryTimers[slotKey] = Timer(delay, () {
    queue.retryTimers.remove(slotKey);
    if (queue.disposed || queue.lastAcceptedTokens[slotKey] != token) {
      return;
    }
    final Future<void> prev = queue.tail;
    queue.tail = () async {
      try {
        await prev;
      } on Object catch (_) {}
      try {
        if (queue.disposed || queue.lastAcceptedTokens[slotKey] != token) {
          return;
        }
        final Object authRepo = origin.authRepository;
        if (authRepo is! ForkUserScopedTokenPersistence) {
          return;
        }
        final Set<String> expectedTokens = <String>{
          ...origin.acceptedPreviousTokens,
          ...?queue.knownSessionTokens[slotKey],
        };
        final ForkTokenPersistOutcome retryOutcome = await authRepo
            .forkPersistSessionTokenForUser(
              userId: slotKey.$1,
              token: token,
              expectedPreviousToken: origin.initialToken,
              expectedPreviousTokens: expectedTokens,
            );
        if (retryOutcome == ForkTokenPersistOutcome.storageError &&
            !queue.disposed &&
            queue.lastAcceptedTokens[slotKey] == token) {
          _forkScheduleStorageRetry(
            container,
            queue: queue,
            slotKey: slotKey,
            origin: origin,
            token: token,
            attempt: attempt + 1,
          );
        }
      } on Object catch (error, stackTrace) {
        talker.warning(
          '[ReplacementSession] Deferred token storage retry failed',
          error,
          stackTrace,
        );
        if (error is! StateError &&
            !queue.disposed &&
            queue.lastAcceptedTokens[slotKey] == token) {
          _forkScheduleStorageRetry(
            container,
            queue: queue,
            slotKey: slotKey,
            origin: origin,
            token: token,
            attempt: attempt + 1,
          );
        }
      }
    }();
  });
}
