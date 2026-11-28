import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/api/api_exception.dart';
import 'package:fluxer_app/core/api/fork_session_request_guard.dart';
import 'package:fluxer_app/core/permissions/channel_permission_cache_provider.dart';
import 'package:fluxer_app/core/providers/app/account_user_id.dart';
import 'package:fluxer_app/features/chat/utils/messages/client_nonce.dart';
import 'package:fluxer_app/features/guild_commands/data/guild_commands_repository.dart';
import 'package:fluxer_app/features/guild_commands/providers/guild_commands_providers.dart';
import 'package:fluxer_app/features/profile/providers/persona_providers.dart';
import 'package:fluxer_dart/export.dart';

/// What the composer does after a send was offered to [GuildCommandRunner].
sealed class GuildCommandRunResult {
  const GuildCommandRunResult();
}

/// Not a command: the composer sends the text as usual.
final class GuildCommandNotACommand extends GuildCommandRunResult {
  const GuildCommandNotACommand();
}

/// A run for this channel is still out, so this press does nothing.
final class GuildCommandIgnored extends GuildCommandRunResult {
  const GuildCommandIgnored();
}

/// Posted. The message arrives through the gateway, as any other message does.
final class GuildCommandPosted extends GuildCommandRunResult {
  const GuildCommandPosted();
}

/// Input may not span lines: the server refuses it.
final class GuildCommandNeedsOneLine extends GuildCommandRunResult {
  const GuildCommandNeedsOneLine(this.name);

  final String name;
}

final class GuildCommandFailed extends GuildCommandRunResult {
  const GuildCommandFailed(this.name, {required this.broken, this.detail});

  final String name;

  /// The command's own script has a problem.
  final bool broken;

  /// The server's message, already in the user's language.
  final String? detail;
}

final RegExp _commandText = RegExp(r'^/([a-z0-9_-]{1,32})(?:\s+([\s\S]*))?$');

/// A retry of the same text in this time keeps its nonce, so it cannot post twice.
const Duration _nonceLifetime = Duration(minutes: 2);

/// One logical command dispatch lifecycle shared across retries of the same text
/// within [_nonceLifetime], even across same-account session epoch bumps.
class _CommandSubmission {
  _CommandSubmission({
    required this.text,
    required this.nonce,
    required this.at,
  });

  final String text;
  final String nonce;
  final DateTime at;
  bool succeeded = false;
}

/// Fork: runs `/name input` when the composer sends
/// (the server repository's docs/design/server-commands.md, "The composer").
class GuildCommandRunner {
  GuildCommandRunner(this._ref);

  final Ref _ref;
  final Set<String> _inFlight = <String>{};
  final Set<String> _inFlightDiscovery = <String>{};
  final Map<String, int> _completedDispatches = <String, int>{};
  final Map<String, _CommandSubmission> _attempts =
      <String, _CommandSubmission>{};

  String _attemptKey(
    String? expectedUserId,
    int expectedEpoch,
    String channelId,
  ) => '${expectedUserId ?? ''}\u0000$expectedEpoch\u0000$channelId';

  String _nonceKey(String? expectedUserId, String channelId) =>
      '${expectedUserId ?? ''}\u0000$channelId';

  _CommandSubmission? _activeSubmission(
    String nonceKey,
    String wireText,
    DateTime now,
  ) {
    final _CommandSubmission? sub = _attempts[nonceKey];
    if (sub != null &&
        !sub.succeeded &&
        sub.text == wireText &&
        now.difference(sub.at) < _nonceLifetime) {
      return sub;
    }
    return null;
  }

  /// [resolveEmoji] turns typed `:name:` into custom emoji, as a normal send does.
  Future<GuildCommandRunResult> run({
    required String channelId,
    required String? channelGuildId,
    required String wireText,
    required String Function(String text) resolveEmoji,
    ForkCapturedComposerSendOrigin? forkOrigin,
    bool Function()? isOriginValid,
  }) async {
    final RegExpMatch? match = _commandText.firstMatch(wireText.trim());
    if (match == null) {
      return const GuildCommandNotACommand();
    }
    final String? expectedUserId = forkOrigin != null
        ? forkOrigin.userId
        : accountUserIdOrNull(_ref);
    final int expectedEpoch =
        forkOrigin?.sessionEpoch ?? _ref.read(forkAuthSessionEpochProvider);
    final String? initialPersonaId = _ref
        .read(activePersonaProvider)
        .latchedIdFor(channelId);
    final String attemptKey = _attemptKey(
      expectedUserId,
      expectedEpoch,
      channelId,
    );
    final String discoveryKey = '$attemptKey\u0000$wireText';
    if (!_inFlightDiscovery.add(discoveryKey)) {
      return const GuildCommandIgnored();
    }
    final bool dispatchBusyAtEntry = _inFlight.contains(attemptKey);
    final int completedDispatchesAtEntry =
        _completedDispatches[attemptKey] ?? 0;
    final String nonceKey = _nonceKey(expectedUserId, channelId);
    final _CommandSubmission? joinedSubmission = _activeSubmission(
      nonceKey,
      wireText,
      _ref.read(guildCommandsClockProvider)(),
    );
    try {
      final String name = match.group(1)!;
      final GuildCommandsNotifier commands = _ref.read(
        guildCommandsProvider.notifier,
      );
      // The list may not have loaded yet: `/tuck @Yami` must not go out as text.
      await commands.ensureLoaded();
      if (!_ref.mounted ||
          accountUserIdOrNull(_ref) != expectedUserId ||
          _ref.read(forkAuthSessionEpochProvider) != expectedEpoch ||
          (isOriginValid != null && !isOriginValid()) ||
          (joinedSubmission != null && joinedSubmission.succeeded)) {
        return const GuildCommandIgnored();
      }
      final String userKey =
          (expectedUserId != null && expectedUserId.isNotEmpty)
          ? expectedUserId
          : readAccountUserId(_ref);
      final GuildCommandResponseSchema? command = commands.resolve(
        name,
        channelGuildId: channelGuildId,
        channelPermissionBits:
            _ref.read(channelPermissionCacheProvider(userKey))[channelId] ?? 0,
      );
      if (command == null) {
        return const GuildCommandNotACommand();
      }
      final String input = resolveEmoji(match.group(2) ?? '').trim();
      if (input.contains('\n') || input.contains('\r')) {
        return GuildCommandNeedsOneLine(name);
      }
      if (dispatchBusyAtEntry ||
          (_completedDispatches[attemptKey] ?? 0) !=
              completedDispatchesAtEntry ||
          !_inFlight.add(attemptKey)) {
        return const GuildCommandIgnored();
      }
      try {
        final DateTime now = _ref.read(guildCommandsClockProvider)();
        final _CommandSubmission submission =
            joinedSubmission ??
            _activeSubmission(nonceKey, wireText, now) ??
            _CommandSubmission(
              text: wireText,
              nonce: clientNonceGenerator.next(),
              at: now,
            );
        _attempts[nonceKey] = submission;
        try {
          await forkRunWithExpectedSession(
            userId: expectedUserId,
            sessionEpoch: expectedEpoch,
            action: () => _ref
                .read(guildCommandsRepositoryProvider)
                .run(
                  channelId: channelId,
                  commandId: command.id,
                  input: input,
                  personaId: initialPersonaId,
                  nonce: submission.nonce,
                ),
          );
          submission.succeeded = true;
          if (identical(_attempts[nonceKey], submission)) {
            _attempts.remove(nonceKey);
          }
          return const GuildCommandPosted();
        } on Exception catch (error) {
          if (submission.succeeded) {
            return const GuildCommandIgnored();
          }
          debugPrint('[GuildCommands] Failed to run /$name: $error');
          final ApiException api = ApiException.from(error);
          // The command is gone, or the user left its community.
          if (api.code == 'UNKNOWN_GUILD_COMMAND' &&
              _ref.mounted &&
              accountUserIdOrNull(_ref) == expectedUserId &&
              _ref.read(forkAuthSessionEpochProvider) == expectedEpoch) {
            commands.markStale(command.guildId);
          }
          return GuildCommandFailed(
            name,
            broken: api.code == 'GUILD_COMMAND_TEMPLATE_INVALID',
            detail: api.message,
          );
        }
      } finally {
        _completedDispatches[attemptKey] =
            (_completedDispatches[attemptKey] ?? 0) + 1;
        _inFlight.remove(attemptKey);
      }
    } finally {
      _inFlightDiscovery.remove(discoveryKey);
    }
  }
}

final Provider<GuildCommandRunner> guildCommandRunnerProvider =
    Provider<GuildCommandRunner>(GuildCommandRunner.new);
