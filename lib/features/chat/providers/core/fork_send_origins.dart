part of 'outbox.dart';

// Fork: pins sends, forwards, voice messages and maybe-created lookups to the
// account and auth session that started them, so work begun before an account
// switch or re-login cannot land in the next session (tyne-chat/tyne#955).
// Upstream split ChatViewModel into services; this was its fork block. A part
// of outbox.dart so it can reach the outbox's maybe-created bookkeeping.
class ForkSendOrigins {
  ForkSendOrigins(this._ctx, this._outbox);

  final ViewModelContext _ctx;

  final Outbox _outbox;

  ChatViewState get state => _ctx.state;

  Ref get ref => _ctx.ref;

  final Map<String, int> channelDraftRevisions = <String, int>{};

  late final ForkSendOriginStore _store = ref.read(forkSendOriginStoreProvider);

  Map<String, ForkSendOrigin> get maybeCreatedOrigins =>
      _store.maybeCreatedOrigins;

  Map<String, ForkSendOrigin> get sendOriginsByMessageId =>
      _store.sendOriginsByMessageId;

  /// Call after the outbox reset its messages.
  void clear() {
    final Set<String> unsentIds = <String>{
      for (final Message message in _outbox.localSends.values) message.id,
      for (final Message message in _outbox.inFlightOptimisticMessages.values)
        message.id,
    };
    _store.dropGone(
      isMaybeCreated: _outbox._maybeCreatedSends.containsKey,
      isUnsent: unsentIds.contains,
    );
  }

  bool isAttachmentSendSessionValid(
    String clientNonce,
    String? expectedUserId,
    int expectedEpoch,
  ) {
    if (!ref.mounted || expectedUserId == null || expectedUserId.isEmpty) {
      return false;
    }
    if (accountUserIdOrNull(ref) != expectedUserId) {
      return false;
    }
    if (ref.read(forkAuthSessionEpochProvider) != expectedEpoch) {
      return false;
    }
    return _outbox.isMessageUploadSessionActive(
      clientNonce,
      expectedUserId: expectedUserId,
    );
  }

  void handleSessionEpochChange(int nextEpoch) {
    final String? activeUserId = accountUserIdOrNull(ref);
    if (!_store.enterSession(userId: activeUserId, sessionEpoch: nextEpoch)) {
      return;
    }
    _outbox._maybeCreatedLookups.clear();
    _outbox._maybeCreatedResolvers.clear();
    if (activeUserId == null || activeUserId.isEmpty) {
      _outbox._maybeCreatedSends.clear();
      maybeCreatedOrigins.clear();
      return;
    }
    final List<String> removeIds = <String>[];
    for (final String id in _outbox._maybeCreatedSends.keys) {
      final String? ownerId =
          maybeCreatedOrigins[id]?.userId ?? _outbox.localSends[id]?.authorId;
      if (ownerId == activeUserId) {
        maybeCreatedOrigins[id] = (
          userId: activeUserId,
          sessionEpoch: nextEpoch,
          attemptToken: Object(),
        );
      } else {
        removeIds.add(id);
      }
    }
    for (final String id in removeIds) {
      _outbox._maybeCreatedSends.remove(id);
      maybeCreatedOrigins.remove(id);
    }
  }

  void clearSendOriginIfMatches(
    String optimisticMessageId,
    Object attemptToken,
  ) {
    final ({String? userId, int sessionEpoch, Object attemptToken})? current =
        sendOriginsByMessageId[optimisticMessageId];
    if (current != null && identical(current.attemptToken, attemptToken)) {
      sendOriginsByMessageId.remove(optimisticMessageId);
    }
  }

  bool ownsActiveSameAccountSend(
    String optimisticMessageId,
    String? expectedUserId,
    Object attemptToken,
  ) {
    if (!ref.mounted || accountUserIdOrNull(ref) != expectedUserId) {
      return false;
    }
    final ({String? userId, int sessionEpoch, Object attemptToken})? owner =
        sendOriginsByMessageId[optimisticMessageId];
    return owner != null && identical(owner.attemptToken, attemptToken);
  }

  void failInterruptedSameAccountSend({
    required String optimisticMessageId,
    required String? clientNonce,
    required String? expectedUserId,
    required Object attemptToken,
    Object? error,
    bool allowMaybeCreated = false,
  }) {
    if (!ref.mounted || accountUserIdOrNull(ref) != expectedUserId) {
      return;
    }
    final ({String? userId, int sessionEpoch, Object attemptToken})? owner =
        sendOriginsByMessageId[optimisticMessageId];
    if (owner != null && !identical(owner.attemptToken, attemptToken)) {
      return;
    }
    Message? target;
    if (clientNonce != null && _outbox.localSends.containsKey(clientNonce)) {
      target = _outbox.localSends[clientNonce];
    }
    if (target == null) {
      for (final Message m in state.messages) {
        if (m.id == optimisticMessageId) {
          target = m;
          break;
        }
      }
    }
    if (target == null) {
      return;
    }
    if (allowMaybeCreated && error != null && sendMaybeCreated(error)) {
      _outbox._maybeCreatedSends[optimisticMessageId] = const <String>[];
      recordMaybeCreatedOrigin(
        optimisticMessageId,
        userId: expectedUserId,
        sessionEpoch: ref.read(forkAuthSessionEpochProvider),
      );
    }
    _ctx.sender.forkMarkLocalSendFailed(target);
  }

  void markSameAccountCancelledSendFailed(
    String optimisticMessageId,
    String? clientNonce,
    String? expectedUserId,
    Object attemptToken,
  ) => failInterruptedSameAccountSend(
    optimisticMessageId: optimisticMessageId,
    clientNonce: clientNonce,
    expectedUserId: expectedUserId,
    attemptToken: attemptToken,
  );

  void recordMaybeCreatedOrigin(
    String optimisticMessageId, {
    String? userId,
    int? sessionEpoch,
  }) {
    final ({String? userId, int sessionEpoch, Object attemptToken})?
    sendOrigin = sendOriginsByMessageId.remove(optimisticMessageId);
    unawaited(_outbox._maybeCreatedLookups.remove(optimisticMessageId));
    _outbox._maybeCreatedResolvers.remove(optimisticMessageId);
    maybeCreatedOrigins[optimisticMessageId] = (
      userId: userId ?? sendOrigin?.userId ?? accountUserIdOrNull(ref),
      sessionEpoch:
          sessionEpoch ??
          sendOrigin?.sessionEpoch ??
          ref.read(forkAuthSessionEpochProvider),
      attemptToken: Object(),
    );
  }

  /// A queued resend whose chat closed before the answer came may be stored on
  /// the server. Without its origin the next chat to resend it would skip the
  /// lookup and post it twice. Reads nothing from the closed chat's `ref`.
  void recordAbandonedResend(
    String optimisticMessageId,
    String? userId,
    int sessionEpoch,
  ) {
    if (userId == null ||
        maybeCreatedOrigins.containsKey(optimisticMessageId)) {
      return;
    }
    recordMaybeCreatedOrigin(
      optimisticMessageId,
      userId: userId,
      sessionEpoch: sessionEpoch,
    );
  }

  bool matchesMaybeCreatedOrigin(
    String optimisticMessageId, {
    ({String? userId, int sessionEpoch, Object attemptToken})? expectedOrigin,
  }) {
    final ({String? userId, int sessionEpoch, Object attemptToken})? current =
        maybeCreatedOrigins[optimisticMessageId];
    if (current == null) {
      return false;
    }
    final ({String? userId, int sessionEpoch, Object attemptToken}) target =
        expectedOrigin ?? current;
    if (!identical(current.attemptToken, target.attemptToken)) {
      return false;
    }
    return ref.mounted &&
        accountUserIdOrNull(ref) == target.userId &&
        ref.read(forkAuthSessionEpochProvider) == target.sessionEpoch;
  }

  void releaseMaybeCreatedResolver(
    String optimisticMessageId,
    Object? attemptToken,
  ) {
    final Object? currentAttemptToken =
        maybeCreatedOrigins[optimisticMessageId]?.attemptToken;
    if (currentAttemptToken == null ||
        identical(currentAttemptToken, attemptToken)) {
      _outbox._maybeCreatedResolvers.remove(optimisticMessageId);
    }
  }

  bool matchesExpectedSession(String? expectedUserId, int expectedEpoch) =>
      ref.mounted &&
      accountUserIdOrNull(ref) == expectedUserId &&
      ref.read(forkAuthSessionEpochProvider) == expectedEpoch;

  Future<Message> sendWithSessionRetry(
    String? expectedUserId,
    int expectedEpoch,
    Future<Message> Function() send, {
    bool Function()? canPersistResponse,
  }) => sendWithRateLimitRetry(
    () => forkRunWithExpectedSession(
      userId: expectedUserId,
      sessionEpoch: expectedEpoch,
      canPersistResponse: canPersistResponse,
      action: send,
    ),
    isStillSending: () => matchesExpectedSession(expectedUserId, expectedEpoch),
  );

  Future<MaybeCreatedLookup> _runMaybeCreatedLookup(
    String optimisticMessageId,
  ) async {
    const MaybeCreatedLookup absent = (adopted: false, error: null);
    final ({String? userId, int sessionEpoch, Object attemptToken})? origin =
        maybeCreatedOrigins[optimisticMessageId];
    final List<String>? attachmentFilenames =
        _outbox._maybeCreatedSends[optimisticMessageId];
    final Message? local = _outbox._unsentLocalMessage(optimisticMessageId);
    final String? nonce = local?.clientNonce;
    if (origin == null ||
        attachmentFilenames == null ||
        local == null ||
        nonce == null ||
        !matchesMaybeCreatedOrigin(
          optimisticMessageId,
          expectedOrigin: origin,
        )) {
      return absent;
    }
    final MessageRepository repository = ref.read(messageRepositoryProvider);
    bool handleStaleOrSuperseded() {
      final ({String? userId, int sessionEpoch, Object attemptToken})? current =
          maybeCreatedOrigins[optimisticMessageId];
      if (current == null ||
          !identical(current.attemptToken, origin.attemptToken)) {
        return true;
      }
      if (!matchesMaybeCreatedOrigin(
        optimisticMessageId,
        expectedOrigin: origin,
      )) {
        _outbox._maybeCreatedSends.remove(optimisticMessageId);
        maybeCreatedOrigins.remove(optimisticMessageId);
        if (ref.mounted && origin.userId != null && origin.userId!.isNotEmpty) {
          ref
              .read(
                cloudUploadControllerProvider(
                  origin.userId!,
                  local.channelId,
                ).notifier,
              )
              .removeMessageUpload(nonce);
        }
        return true;
      }
      return false;
    }

    try {
      final String? messageId = await forkRunWithExpectedSession(
        userId: origin.userId,
        sessionEpoch: origin.sessionEpoch,
        action: () => repository.findUnseenOwnSend(
          channelId: local.channelId,
          clientNonce: nonce,
          content: local.content,
          attachmentFilenames: attachmentFilenames,
          forkTakeStoredCopy: true,
        ),
      );
      if (handleStaleOrSuperseded() || messageId == null) {
        return absent;
      }
      final Message sent = await forkRunWithExpectedSession(
        userId: origin.userId,
        sessionEpoch: origin.sessionEpoch,
        action: () async => await repository.forkRememberSendNonce(
          await repository.fetchMessage(
            channelId: local.channelId,
            messageId: messageId,
          ),
          nonce,
        ),
      );
      if (handleStaleOrSuperseded() ||
          _outbox._maybeCreatedSends.remove(optimisticMessageId) == null) {
        return absent;
      }
      maybeCreatedOrigins.remove(optimisticMessageId);
      _outbox.retrySendOptions.remove(optimisticMessageId);
      _outbox._queuedSends.remove(optimisticMessageId);
      if (origin.userId != null && origin.userId!.isNotEmpty) {
        ref
            .read(
              cloudUploadControllerProvider(
                origin.userId!,
                local.channelId,
              ).notifier,
            )
            .removeMessageUpload(nonce);
      }
      _outbox
        ..clearInFlightOptimisticSend(nonce)
        ..commitDeliveredOptimisticSend(
          channelId: local.channelId,
          optimisticMessageId: optimisticMessageId,
          sent: sent,
        );
      return (adopted: true, error: null);
    } on Object catch (error) {
      talker.warning('[ChatViewModel] maybe-created lookup failed: $error');
      if (!matchesMaybeCreatedOrigin(
        optimisticMessageId,
        expectedOrigin: origin,
      )) {
        return absent;
      }
      return (adopted: false, error: error);
    }
  }

  // Fork: verify a queued voice send still matches its initiating channel, account, and epoch.

  bool voiceSessionMatches({
    required String forkExpectedChannelId,
    required String? forkExpectedUserId,
    required int forkExpectedEpoch,
  }) {
    if (!ref.mounted ||
        forkExpectedUserId == null ||
        forkExpectedUserId.isEmpty) {
      return false;
    }
    return state.channelId == forkExpectedChannelId &&
        accountUserIdOrNull(ref) == forkExpectedUserId &&
        ref.read(forkAuthSessionEpochProvider) == forkExpectedEpoch;
  }

  Future<void> deleteVoiceTempFile(String filePath) async {
    try {
      final File tempFile = File(filePath);
      if (tempFile.existsSync()) {
        await tempFile.delete();
      }
    } on Object catch (_) {}
  }
}
