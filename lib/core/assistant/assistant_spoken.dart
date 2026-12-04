import 'package:fluxer_app/core/assistant/assistant_command.dart';
import 'package:fluxer_app/features/profile/domain/presence_status_labels.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';

// Fork imports.
import 'package:fluxer_app/l10n_fork/fork_localizations_x.dart';

String spokenForAssistantGate({
  required AssistantCommandGateSpoken gate,
  required FluxerLocalizations l10n,
}) {
  return switch (gate) {
    AssistantCommandGateSpoken.needsLogin => l10n.fork.assistantNeedsLoginTyne,
    AssistantCommandGateSpoken.notInVoice => l10n.assistantNotInVoice,
    AssistantCommandGateSpoken.notFound => l10n.fork.assistantNotFoundTyne,
    AssistantCommandGateSpoken.dmsDisabled => l10n.assistantDmsDisabled,
    AssistantCommandGateSpoken.failed => l10n.fork.assistantFailedTyne,
  };
}

enum AssistantCommandGateSpoken {
  needsLogin,
  notInVoice,
  notFound,
  dmsDisabled,
  failed,
}

String spokenForAssistantSuccess({
  required AssistantCommand command,
  required FluxerLocalizations l10n,
  Map<String, Object?> extras = const <String, Object?>{},
}) {
  return switch (command) {
    VoiceSetMuteCommand() =>
      extras['muted'] == true ? l10n.assistantOkMuted : l10n.assistantOkUnmuted,
    VoiceLeaveCommand() => l10n.assistantOkLeftVoice,
    VoiceJoinCommand() => l10n.assistantOkJoinedVoice,
    VoiceStartDmCallCommand() => l10n.assistantOkStartedCall,
    PresenceSetStatusCommand(:final String status) => l10n.assistantOkStatusSet(
      presenceStatusLabel(status, l10n),
    ),
    PresenceSetCustomStatusCommand(:final String text) =>
      text.trim().isEmpty
          ? l10n.assistantOkCustomStatusCleared
          : l10n.assistantOkCustomStatusSet,
    OpenDmsCommand() => l10n.fork.assistantOkOpenedTyne,
    SendDmCommand() => l10n.assistantOkMessageSent,
  };
}
