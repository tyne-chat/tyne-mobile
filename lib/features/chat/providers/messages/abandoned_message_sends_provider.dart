import 'dart:async';

import 'package:fluxer_app/core/talker.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

// Fork imports.
// ignore: directives_ordering // Fork: keep fork imports below upstream imports.
import 'package:fluxer_app/core/api/fork_session_request_guard.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';

part 'abandoned_message_sends_provider.g.dart';

const List<Duration> _kUnseenLookupBackoff = <Duration>[
  Duration(seconds: 2),
  Duration(seconds: 5),
  Duration(seconds: 15),
  Duration(seconds: 30),
  Duration(minutes: 1),
  Duration(minutes: 2),
];

@Riverpod(keepAlive: true)
class AbandonedMessageSends extends _$AbandonedMessageSends {
  final Map<String, Future<void>> _reclaims = <String, Future<void>>{};
  final Map<String, ({String? userId, int sessionEpoch})> _forkNonceOwners =
      <String, ({String? userId, int sessionEpoch})>{};

  @override
  Set<String> build() {
    _forkNonceOwners.clear();
    _reclaims.clear();
    return const <String>{};
  }

  void abandon(String nonce) {
    forkAbandonForUser(
      nonce,
      userId: accountUserIdOrNull(ref),
      sessionEpoch: ref.read(forkAuthSessionEpochProvider),
    );
  }

  // Fork: record initiating session owner for [nonce] so abandonment checks,
  // reclaims, and unseen lookups never spill across accounts (tyne-chat/tyne#955).
  void forkAbandonForUser(
    String nonce, {
    required String? userId,
    int? sessionEpoch,
  }) {
    final String? resolvedUser = userId ?? accountUserIdOrNull(ref);
    final int resolvedEpoch =
        sessionEpoch ?? ref.read(forkAuthSessionEpochProvider);
    _forkNonceOwners[nonce] = (
      userId: resolvedUser,
      sessionEpoch: resolvedEpoch,
    );
    state = <String>{...state, nonce};
  }

  bool _forkMatchesCurrentSession(String nonce) {
    final owner = _forkNonceOwners[nonce];
    if (owner == null) {
      return false;
    }
    return owner.userId == accountUserIdOrNull(ref) &&
        owner.sessionEpoch == ref.read(forkAuthSessionEpochProvider);
  }

  bool isAbandoned(String? nonce) =>
      nonce != null &&
      state.contains(nonce) &&
      _forkMatchesCurrentSession(nonce);

  Future<void> reclaim({
    required String nonce,
    required String channelId,
    required String messageId,
  }) {
    if (!state.contains(nonce) || !_forkMatchesCurrentSession(nonce)) {
      return Future<void>.value();
    }
    final owner = _forkNonceOwners[nonce]!;
    return _reclaims[nonce] ??= forkRunWithExpectedSession(
      userId: owner.userId,
      sessionEpoch: owner.sessionEpoch,
      action: () => _delete(nonce, channelId, messageId),
    );
  }

  Future<void> reclaimUnseen({
    required String nonce,
    required String channelId,
    required String content,
    required List<String> attachmentFilenames,
  }) async {
    abandon(nonce);
    final owner = _forkNonceOwners[nonce]!;
    for (final Duration delay in _kUnseenLookupBackoff) {
      if (!ref.mounted ||
          !_forkMatchesCurrentSession(nonce) ||
          _reclaims.containsKey(nonce)) {
        return;
      }
      try {
        final String? messageId = await forkRunWithExpectedSession(
          userId: owner.userId,
          sessionEpoch: owner.sessionEpoch,
          action: () => ref
              .read(messageRepositoryProvider)
              .findUnseenOwnSend(
                channelId: channelId,
                clientNonce: nonce,
                content: content,
                attachmentFilenames: attachmentFilenames,
              ),
        );
        if (!ref.mounted || !_forkMatchesCurrentSession(nonce)) {
          return;
        }
        if (messageId == null) {
          return;
        }
        await reclaim(nonce: nonce, channelId: channelId, messageId: messageId);
        if (!ref.mounted || _reclaims.containsKey(nonce)) {
          return;
        }
      } on Object catch (error) {
        talker.warning('[AbandonedMessageSends] lookup failed: $error');
      }
      await Future<void>.delayed(delay);
    }
  }

  Future<void> _delete(String nonce, String channelId, String messageId) async {
    try {
      await ref
          .read(messageRepositoryProvider)
          .deleteMessage(channelId: channelId, messageId: messageId);
    } on Object catch (error) {
      unawaited(_reclaims.remove(nonce));
      talker.warning('[AbandonedMessageSends] delete failed: $error');
    }
  }
}
