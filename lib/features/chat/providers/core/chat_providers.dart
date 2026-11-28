import 'package:fluxer_app/core/api/fluxer_client_provider.dart';
import 'package:fluxer_app/core/gateway/message_mention_context_cache.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/providers/gateway/connection_provider.dart';
import 'package:fluxer_app/core/providers/gateway/performance_providers.dart';
import 'package:fluxer_app/features/chat/data/message_repository.dart';
import 'package:fluxer_app/features/favorites/providers/rollout_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

// Fork imports.
// ignore: directives_ordering // Fork: keep fork imports below upstream imports.
import 'package:fluxer_app/core/api/fork_session_request_guard.dart';

part 'chat_providers.g.dart';

@Riverpod(keepAlive: true)
MessageRepository messageRepository(Ref ref) {
  final client = ref.watch(fluxerClientProvider);
  final dio = ref.watch(fluxerDioProvider);
  final db = ref.watch(fluxerDatabaseProvider);
  final String? currentUserId = accountUserIdOrNull(ref, watch: true);
  final int authSessionEpoch = ref.watch(forkAuthSessionEpochProvider);
  final MessageMentionContextCache mentionCache = currentUserId == null
      ? MessageMentionContextCache(database: db)
      : ref.watch(messageMentionContextCacheProvider(currentUserId));
  return MessageRepository(
    client,
    dio,
    db,
    currentUserId,
    forkExpectedSessionEpoch: authSessionEpoch,
    mentionContextCache: mentionCache,
    gatewaySessionId: () => readGatewaySessionId(ref),
    withSavedState: () => ref.read(favoritesEnabledProvider),
  );
}
