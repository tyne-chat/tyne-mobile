import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Which account and session started a send. `attemptToken` tells one attempt from the next.
typedef ForkSendOrigin = ({
  String? userId,
  int sessionEpoch,
  Object attemptToken,
});

/// What a look-up of a send the server may have stored found.
typedef ForkMaybeCreatedLookup = ({bool adopted, Object? error});

// Fork (tyne-chat/tyne#955): who started each unsent message, for every chat view of the account.
//
// Upstream's split view gives each pane a view model of its own while the unsent messages are
// shared, so either pane can retry a send the other one started. A send without its origin counts
// as not stored on the server and is posted again, so the origins are shared like the messages:
// this provider is left out of the side pane's overrides.
class ForkSendOriginStore {
  final Map<String, ForkSendOrigin> maybeCreatedOrigins =
      <String, ForkSendOrigin>{};

  final Map<String, ForkSendOrigin> sendOriginsByMessageId =
      <String, ForkSendOrigin>{};

  ({String? userId, int sessionEpoch})? _session;

  /// Drops the origins whose message is gone. A view model that starts or resets calls this, and the
  /// messages another pane still holds keep theirs.
  void dropGone({
    required bool Function(String messageId) isMaybeCreated,
    required bool Function(String messageId) isUnsent,
  }) {
    maybeCreatedOrigins.removeWhere((String id, _) => !isMaybeCreated(id));
    sendOriginsByMessageId.removeWhere((String id, _) => !isUnsent(id));
  }

  /// Whether the caller is the first to move the origins to this session. Every pane hears of a new
  /// session, a paused one late: moving them again would cancel the look-ups started since.
  bool enterSession({required String? userId, required int sessionEpoch}) {
    final ({String? userId, int sessionEpoch}) next = (
      userId: userId,
      sessionEpoch: sessionEpoch,
    );
    if (_session == next) {
      return false;
    }
    _session = next;
    return true;
  }
}

final Provider<ForkSendOriginStore> forkSendOriginStoreProvider =
    Provider<ForkSendOriginStore>((Ref ref) => ForkSendOriginStore());
