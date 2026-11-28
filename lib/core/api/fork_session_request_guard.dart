import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Fork: request `extra` keys binding an in-flight API call to the initiating
/// authenticated user and session epoch so account switches mid-preparation
/// cannot send credentials for a different session (tyne-chat/tyne#955).
const String kForkExpectedSessionUserIdKey = 'fork_expected_session_user_id';
const String kForkExpectedSessionEpochKey = 'fork_expected_session_epoch';
const String kForkDispatchedTokensSinkKey =
    'fork_dispatched_session_tokens_sink';

const Symbol _forkExpectedSessionZoneKey = #forkExpectedRequestSession;

typedef ForkExpectedRequestSession = ({
  String? userId,
  int? sessionEpoch,
  Set<String>? dispatchedTokens,
  bool Function()? canPersistResponse,
});

/// Runs [action] inside a [Zone] bound to [userId] and [sessionEpoch] so nested
/// API clients (such as `AttachmentUploadClient`) inherit expected-session
/// metadata without changing upstream method signatures (tyne-chat/tyne#955).
Future<T> forkRunWithExpectedSession<T>({
  required String? userId,
  required int? sessionEpoch,
  required Future<T> Function() action,
  Set<String>? dispatchedTokens,
  bool Function()? canPersistResponse,
}) => runZoned(
  action,
  zoneValues: <Object?, Object?>{
    _forkExpectedSessionZoneKey: (
      userId: userId,
      sessionEpoch: sessionEpoch,
      dispatchedTokens: dispatchedTokens,
      canPersistResponse: canPersistResponse,
    ),
  },
);

/// Whether the active Zone allows persisting the HTTP response of an in-flight
/// send into local storage (`false` once the originating attempt lost ownership).
bool forkCanPersistExpectedSessionResponse() {
  final Object? raw = Zone.current[_forkExpectedSessionZoneKey];
  final ForkExpectedRequestSession? bound = raw is ForkExpectedRequestSession
      ? raw
      : null;
  return bound?.canPersistResponse?.call() ?? true;
}

/// Builds [Options] merged with any Zone-bound expected session metadata.
Options? forkSessionExtraOptions({
  Duration? receiveTimeout,
  Map<String, Object?>? extra,
}) {
  final Object? raw = Zone.current[_forkExpectedSessionZoneKey];
  final ForkExpectedRequestSession? bound = raw is ForkExpectedRequestSession
      ? raw
      : null;
  final String? boundUserId = bound?.userId;
  final int? boundEpoch = bound?.sessionEpoch;
  final Set<String>? boundSink = bound?.dispatchedTokens;
  final Map<String, Object?> mergedExtra = <String, Object?>{...?extra};
  if (boundUserId != null && boundUserId.isNotEmpty) {
    mergedExtra[kForkExpectedSessionUserIdKey] = boundUserId;
  }
  if (boundEpoch != null) {
    mergedExtra[kForkExpectedSessionEpochKey] = boundEpoch;
  }
  if (boundSink != null &&
      !mergedExtra.containsKey(kForkDispatchedTokensSinkKey)) {
    mergedExtra[kForkDispatchedTokensSinkKey] = boundSink;
  }
  if (receiveTimeout == null && mergedExtra.isEmpty) {
    return null;
  }
  return Options(
    receiveTimeout: receiveTimeout,
    extra: mergedExtra.isEmpty ? null : mergedExtra,
  );
}

/// Populates `options.extra` with Zone-bound expected-session keys if not
/// already present so downstream retries (such as `SudoInterceptor` retries)
/// preserve the initiating user/epoch across account switches (tyne-chat/tyne#955).
void forkBindExpectedSessionFromZone(RequestOptions options) {
  final Object? raw = Zone.current[_forkExpectedSessionZoneKey];
  final ForkExpectedRequestSession? bound = raw is ForkExpectedRequestSession
      ? raw
      : null;
  if (bound == null) {
    return;
  }
  final String? boundUserId = bound.userId;
  final int? boundEpoch = bound.sessionEpoch;
  final Set<String>? boundSink = bound.dispatchedTokens;
  final bool needUserId =
      boundUserId != null &&
      boundUserId.isNotEmpty &&
      !options.extra.containsKey(kForkExpectedSessionUserIdKey);
  final bool needEpoch =
      boundEpoch != null &&
      !options.extra.containsKey(kForkExpectedSessionEpochKey);
  final bool needSink =
      boundSink != null &&
      !options.extra.containsKey(kForkDispatchedTokensSinkKey);
  if (!needUserId && !needEpoch && !needSink) {
    return;
  }
  options.extra = <String, dynamic>{
    ...options.extra,
    if (needUserId) kForkExpectedSessionUserIdKey: boundUserId,
    if (needEpoch) kForkExpectedSessionEpochKey: boundEpoch,
    if (needSink) kForkDispatchedTokensSinkKey: boundSink,
  };
}

/// Records the session [token] attached to an outgoing authorized request into
/// any request/Zone-bound sink so replacement persistence recognizes valid
/// in-session SSO rotations (tyne-chat/tyne#955).
void forkRecordDispatchedSessionToken(RequestOptions options, String? token) {
  if (token == null || token.isEmpty) {
    return;
  }
  final Object? extraSink = options.extra[kForkDispatchedTokensSinkKey];
  if (extraSink is Set<String>) {
    extraSink.add(token);
  }
  final Object? raw = Zone.current[_forkExpectedSessionZoneKey];
  final ForkExpectedRequestSession? bound = raw is ForkExpectedRequestSession
      ? raw
      : null;
  bound?.dispatchedTokens?.add(token);
}

/// Monotonic epoch incremented on non-rotation session token changes
/// (`FluxerAuthToken.setToken`), preserved across `forkRotateToken`.
class ForkAuthSessionEpoch extends Notifier<int> {
  @override
  int build() => 0;

  void bump() {
    state++;
  }
}

final NotifierProvider<ForkAuthSessionEpoch, int> forkAuthSessionEpochProvider =
    NotifierProvider<ForkAuthSessionEpoch, int>(ForkAuthSessionEpoch.new);

/// Rejects [options] with a cancellation [DioException] when the active session
/// no longer matches [kForkExpectedSessionUserIdKey] or
/// [kForkExpectedSessionEpochKey].
bool forkRejectMismatchedRequestSession(
  RequestOptions options,
  RequestInterceptorHandler handler, {
  String? Function()? readCurrentUserId,
  int Function()? readSessionEpoch,
}) {
  final Object? expectedUser = options.extra[kForkExpectedSessionUserIdKey];
  if (expectedUser is String &&
      expectedUser.isNotEmpty &&
      readCurrentUserId != null &&
      readCurrentUserId() != expectedUser) {
    handler.reject(
      DioException.requestCancelled(
        requestOptions: options,
        reason: 'Session user changed before request dispatch',
      ),
    );
    return true;
  }

  final Object? expectedEpoch = options.extra[kForkExpectedSessionEpochKey];
  if (expectedEpoch is int &&
      readSessionEpoch != null &&
      readSessionEpoch() != expectedEpoch) {
    handler.reject(
      DioException.requestCancelled(
        requestOptions: options,
        reason: 'Session epoch changed before request dispatch',
      ),
    );
    return true;
  }

  return false;
}

const Symbol _forkCapturedSendOriginZoneKey = #forkCapturedComposerSendOrigin;

typedef ForkCapturedComposerSendOrigin = ({
  String channelId,
  String? userId,
  int sessionEpoch,
  Object? replyingTo,
  bool replyMentioning,
});

class _ForkCapturedSendOriginSlot {
  _ForkCapturedSendOriginSlot(this._origin);
  ForkCapturedComposerSendOrigin? _origin;

  ForkCapturedComposerSendOrigin? take() {
    final ForkCapturedComposerSendOrigin? captured = _origin;
    _origin = null;
    return captured;
  }
}

/// Runs [action] inside a one-shot [Zone] carrying [origin] so composer send
/// entrypoints pass tap-captured session/channel/reply context into
/// `ChatViewModel` without altering upstream method signatures (tyne-chat/tyne#955).
T forkRunWithCapturedSendOrigin<T>(
  ForkCapturedComposerSendOrigin origin,
  T Function() action,
) => runZoned(
  action,
  zoneValues: <Object?, Object?>{
    _forkCapturedSendOriginZoneKey: _ForkCapturedSendOriginSlot(origin),
  },
);

/// Synchronously consumes any pending [ForkCapturedComposerSendOrigin] bound by
/// [forkRunWithCapturedSendOrigin].
ForkCapturedComposerSendOrigin? forkTakeCapturedSendOrigin() {
  final Object? raw = Zone.current[_forkCapturedSendOriginZoneKey];
  return raw is _ForkCapturedSendOriginSlot ? raw.take() : null;
}
