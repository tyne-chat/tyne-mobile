// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/api/fork_session_request_guard.dart';
import 'package:fluxer_app/features/chat/domain/cloud_composer_attachments.dart';
import 'package:fluxer_app/features/chat/domain/forward_as.dart';
import 'package:fluxer_app/features/chat/providers/upload/cloud_upload_controller.dart';
import 'package:fluxer_app/features/profile/domain/persona.dart';
import 'package:fluxer_app/features/profile/domain/persona_matcher.dart';
import 'package:fluxer_app/features/profile/providers/persona_providers.dart';
import 'package:fluxer_app/features/settings/providers/view_models/user_settings_view_model.dart';
import 'package:fluxer_app/features/signal_bar/providers/signal_persona_affirmation.dart';
import 'package:fluxer_app/features/ui/toast/fluxer_toast.dart';
import 'package:fluxer_app/features/ui/toast/toast_provider.dart';
import 'package:fluxer_app/l10n/app_locale_provider.dart';
import 'package:fluxer_app/l10n_fork/fork_localizations_x.dart';

class OutgoingMessageResolution {
  const OutgoingMessageResolution({
    required this.text,
    required this.personaData,
    this.persona,
    this.wasEscaped = false,
    this.clearedLatch = false,
    this.matched = false,
  });

  final String text;
  final Map<String, dynamic>? personaData;
  final Persona? persona;
  final bool wasEscaped;
  final bool clearedLatch;
  final bool matched;
}

/// Who a message about to be sent goes out as, and its text without the tag.
///
/// Null means the send is held: the message could go out as a persona (one is
/// selected, or the text carries one of the account's tags), but the list (or,
/// with personas chosen per channel, the per-channel selections) has not
/// loaded even after a wait, so sending now could put it under the account
/// (tyne-chat/tyne#30). Any other message goes out at once, as before. The caller then sends nothing and keeps what
/// was typed. A toast says why, with a "Send as @name" action when
/// [onSendAsAccount] is given: it should start the same send again, which then
/// goes out as the account once.
Future<OutgoingMessageResolution?> resolveOutgoingPersona({
  required WidgetRef ref,
  required String rawText,
  required String channelId,
  bool allowEmptyContent = false,
  bool? hasAttachments,
  String? personaChannelId,
  Future<void>? Function()? onSendAsAccount,
  bool Function()? canProceed,
  bool Function()? canRetryAsAccount,
}) {
  assert(
    onSendAsAccount == null || canRetryAsAccount != null,
    'onSendAsAccount requires canRetryAsAccount.',
  );
  if (!ref.context.mounted) {
    return Future<OutgoingMessageResolution?>.value();
  }
  final SignalProviderReader read = ref.read;
  final String? originUserId = signalReaderAccountUserId(read);
  final int originEpoch = read(forkAuthSessionEpochProvider);
  bool isOriginAlive() =>
      ref.context.mounted &&
      signalReaderAccountUserId(read) == originUserId &&
      read(forkAuthSessionEpochProvider) == originEpoch &&
      (canProceed == null || canProceed());
  return _resolveOutgoingPersona(
    read,
    rawText: rawText,
    channelId: channelId,
    allowEmptyContent: allowEmptyContent,
    hasAttachments: hasAttachments,
    personaChannelId: personaChannelId,
    onSendAsAccount: onSendAsAccount,
    isOriginAlive: isOriginAlive,
    canRetryAsAccount: canRetryAsAccount,
    originUserId: originUserId,
    originEpoch: originEpoch,
  );
}

/// What a forward from the Forward sheet and its comment go out as
/// (tyne-chat/tyne#817): the sheet's pick, [picked], else what the sheet shows
/// before anyone picks ([defaultForwardAs]). They are one thing said by one
/// speaker, so a tag in [comment] decides for both, and a backslash sends them
/// as the account. Either way it is a choice made in the sheet, like a pick: it
/// changes no channel's selection, even in "last" mode, and records one use for
/// the whole forward, so call it once per forward, not per destination.
///
/// Null when held, as [resolveOutgoingPersona] says (tyne-chat/tyne#30): a
/// forward that could go out as a persona waits for the persona list rather
/// than go out as the account because the list has not loaded.
Future<OutgoingMessageResolution?> resolveSheetForward(
  SignalProviderReader read, {
  required String sourceChannelId,
  required String comment,
  required ForwardAs? picked,
  bool Function()? isOriginAlive,
}) async {
  if (isOriginAlive != null && !isOriginAlive()) {
    return null;
  }
  if (!_personasReady(read) &&
      _mayGoOutAsPersona(read, comment, sourceChannelId) &&
      !await _waitForPersonas(read, isOriginAlive: isOriginAlive)) {
    if (isOriginAlive != null && !isOriginAlive()) {
      return null;
    }
    _showSendHeld(read, sourceChannelId, null, isOriginAlive: isOriginAlive);
    return null;
  }
  if (isOriginAlive != null && !isOriginAlive()) {
    return null;
  }
  final List<Persona> personas =
      read(myPersonasProvider).asData?.value ?? const <Persona>[];
  final ForwardAs chosen =
      picked ?? defaultForwardAs(read, sourceChannelId: sourceChannelId);
  final MatchResult said = matchPersona(
    comment,
    personas,
    chosen.persona?.id,
    hasAttachments: false,
    allowEmptyContent: true,
  );
  final Persona? persona = said.isFromTag
      ? said.persona
      : said.wasEscaped
      ? null
      : chosen.persona;
  final String text = said.isFromTag || said.wasEscaped
      ? said.strippedContent
      : comment;
  if (persona == null) {
    return OutgoingMessageResolution(
      text: text,
      personaData: null,
      wasEscaped: said.wasEscaped,
    );
  }
  unawaited(read(activePersonaProvider.notifier).recordUsage(persona.id));
  final systemTag = read(systemDisplayTagProvider);
  return OutgoingMessageResolution(
    text: text,
    personaData: persona.toSubprofilePayload(
      displayTagText: systemTag.text,
      displayTagIcon: systemTag.iconUrl,
    ),
    persona: persona,
    matched: true,
  );
}

/// Who the Forward sheet shows a forward going out as before anyone picks: the
/// persona active in the channel it is forwarded from (the one on screen),
/// else the account (tyne-chat/tyne#817).
ForwardAs defaultForwardAs(
  SignalProviderReader read, {
  required String sourceChannelId,
}) {
  final Persona? source = latchedPersonaFor(
    read(activePersonaProvider),
    read(myPersonasProvider).asData?.value ?? const <Persona>[],
    sourceChannelId,
  );
  return source == null ? const ForwardAs.account() : ForwardAs.persona(source);
}

Future<OutgoingMessageResolution?> _resolveOutgoingPersona(
  SignalProviderReader read, {
  required String rawText,
  required String channelId,
  bool allowEmptyContent = false,
  bool? hasAttachments,
  String? personaChannelId,
  Future<void>? Function()? onSendAsAccount,
  bool Function()? isOriginAlive,
  bool Function()? canRetryAsAccount,
  String? originUserId,
  int? originEpoch,
}) async {
  // Whose selection applies. The composer of a thread or post that does not
  // exist yet has no channel of its own to send in ([channelId] is empty) and
  // names the channel it is opened from here.
  final String selectionChannelId = personaChannelId ?? channelId;
  final String? entryUserId = originUserId ?? signalReaderAccountUserId(read);
  final int entryEpoch = originEpoch ?? read(forkAuthSessionEpochProvider);
  if (read(
    personaSendAsAccountOnceProvider.notifier,
  ).take(selectionChannelId, userId: entryUserId, sessionEpoch: entryEpoch)) {
    return OutgoingMessageResolution(text: rawText, personaData: null);
  }
  if (!_personasReady(read)) {
    final OutgoingMessageResolution? escaped = _escapeWithoutPersonas(
      read,
      rawText,
      selectionChannelId,
    );
    if (escaped != null) {
      return escaped;
    }
    // Only a message that could go out as a persona waits and can be held.
    // Any other goes out as the account whatever the list says, at once.
    if (_mayGoOutAsPersona(read, rawText, selectionChannelId)) {
      final bool loaded = await _waitForPersonas(
        read,
        isOriginAlive: isOriginAlive,
      );
      if (isOriginAlive != null && !isOriginAlive()) {
        return null;
      }
      if (!loaded) {
        _showSendHeld(
          read,
          selectionChannelId,
          onSendAsAccount,
          isOriginAlive: isOriginAlive,
          canRetryAsAccount: canRetryAsAccount,
          originUserId: entryUserId,
          originEpoch: entryEpoch,
        );
        return null;
      }
    }
  }
  final personas = read(myPersonasProvider).asData?.value ?? const [];
  final activeState = read(activePersonaProvider);
  // A composer that keeps its own files (the forum post sheet) says so itself.
  final String? accountUserId = signalReaderAccountUserId(read);
  final bool hasPendingAttachments =
      hasAttachments ??
      channelId.isNotEmpty &&
          accountUserId != null &&
          read(
            cloudUploadControllerProvider(
              accountUserId,
              channelId,
            ).select((CloudComposerAttachments a) => a.items.isNotEmpty),
          );

  final String? latchedId = activeState.latchedIdFor(selectionChannelId);
  final MatchResult matchResult = matchPersona(
    rawText,
    personas,
    latchedId,
    hasAttachments: hasPendingAttachments,
    allowEmptyContent: allowEmptyContent,
  );

  // The message is being sent in this channel, so the signals lit in it name
  // whoever it goes out as. A thread or post that does not exist yet passes no
  // channel and changes nothing.
  affirmSignalPersona(
    read,
    channelId,
    matchResult.matched ? matchResult.persona : null,
  );

  // A selection the send moves changes on the device at once; its save goes
  // on in the background. The send must not wait for it: until the caller
  // clears the composer, a second tap on Send reads the same text and sends
  // it again (tyne-chat/tyne#882). The message names its persona itself.
  if (matchResult.clearedLatch ||
      (matchResult.wasEscaped && activeState.mode == PersonaMode.last)) {
    unawaited(
      read(
        activePersonaProvider.notifier,
      ).unlatch(channelId: selectionChannelId),
    );
  } else if (matchResult.matched && matchResult.persona != null) {
    unawaited(
      read(activePersonaProvider.notifier).recordUsage(matchResult.persona!.id),
    );
    if (activeState.mode == PersonaMode.last &&
        latchedId != matchResult.persona!.id) {
      unawaited(
        read(activePersonaProvider.notifier).setActivePersona(
          matchResult.persona!.id,
          mode: PersonaMode.last,
          channelId: selectionChannelId,
        ),
      );
    }
  }

  final String finalOutgoingText = matchResult.matched || matchResult.wasEscaped
      ? matchResult.strippedContent
      : rawText;

  Map<String, dynamic>? personaData;
  if (matchResult.matched && matchResult.persona != null) {
    final systemTag = read(systemDisplayTagProvider);
    personaData = matchResult.persona!.toSubprofilePayload(
      displayTagText: systemTag.text,
      displayTagIcon: systemTag.iconUrl,
    );
  }

  return OutgoingMessageResolution(
    text: finalOutgoingText,
    personaData: personaData,
    persona: matchResult.persona,
    wasEscaped: matchResult.wasEscaped,
    clearedLatch: matchResult.clearedLatch,
    matched: matchResult.matched,
  );
}

typedef ForkPersonaSendAsOverride = ({String? userId, int sessionEpoch});

/// Channels whose next send goes out as the account, once: what "Send as
/// @name" asks for after a send was held (tyne-chat/tyne#30).
class PersonaSendAsAccountOnce
    extends Notifier<Map<String, ForkPersonaSendAsOverride>> {
  @override
  Map<String, ForkPersonaSendAsOverride> build() =>
      <String, ForkPersonaSendAsOverride>{};

  void mark(String channelId, {String? userId, int sessionEpoch = 0}) {
    state = <String, ForkPersonaSendAsOverride>{
      ...state,
      channelId: (userId: userId, sessionEpoch: sessionEpoch),
    };
  }

  /// Whether [channelId] was marked for the active account/epoch, forgetting the mark.
  bool take(String channelId, {String? userId, int sessionEpoch = 0}) {
    final ForkPersonaSendAsOverride? entry = state[channelId];
    if (entry == null) {
      return false;
    }
    state = <String, ForkPersonaSendAsOverride>{...state}..remove(channelId);
    return entry.userId == userId && entry.sessionEpoch == sessionEpoch;
  }

  /// Removes a pending override for [channelId] when its initiating send aborts.
  void forkClear(String channelId) {
    if (!state.containsKey(channelId)) {
      return;
    }
    state = <String, ForkPersonaSendAsOverride>{...state}..remove(channelId);
  }
}

final personaSendAsAccountOnceProvider =
    NotifierProvider<
      PersonaSendAsAccountOnce,
      Map<String, ForkPersonaSendAsOverride>
    >(PersonaSendAsAccountOnce.new);

/// Whether the device knows who a message goes out as: the persona list has
/// loaded and, when personas are chosen per channel, so have the per-channel
/// selections. Before the settings arrive the device takes the selection to
/// be for every channel.
bool _personasReady(SignalProviderReader read) {
  final List<Persona>? personas = read(myPersonasProvider).asData?.value;
  if (personas == null) {
    return false;
  }
  return personas.isEmpty ||
      read(activePersonaProvider).scope != PersonaScope.channel ||
      read(activePersonaProvider.notifier).channelStatesLoaded;
}

/// Whether a message could go out as a persona, as far as the device can tell
/// before the list loads: the account had personas when the list last loaded
/// here, and a persona is selected in the channel (or, when personas are
/// chosen per channel, the per-channel selections have not loaded), or the
/// text carries one of the account's tags as they were then.
bool _mayGoOutAsPersona(
  SignalProviderReader read,
  String rawText,
  String selectionChannelId,
) {
  final MyPersonasNotifier personas = read(myPersonasProvider.notifier);
  if (!personas.hadPersonas) {
    return false;
  }
  final ActivePersonaState activeState = read(activePersonaProvider);
  if (activeState.latchedIdFor(selectionChannelId) != null ||
      (activeState.scope == PersonaScope.channel &&
          !read(activePersonaProvider.notifier).channelStatesLoaded)) {
    return true;
  }
  return matchPersona(
    rawText,
    <Persona>[Persona(id: '', name: '', personaTags: personas.knownTags)],
    null,
    hasAttachments: true,
    allowEmptyContent: true,
  ).matched;
}

/// Waits for what [_personasReady] needs, sharing loads in flight.
Future<bool> _waitForPersonas(
  SignalProviderReader read, {
  bool Function()? isOriginAlive,
}) async {
  final List<Persona>? personas = await read(
    myPersonasProvider.notifier,
  ).whenLoaded();
  if (isOriginAlive != null && !isOriginAlive()) {
    return false;
  }
  if (personas == null) {
    return false;
  }
  if (personas.isEmpty ||
      read(activePersonaProvider).scope != PersonaScope.channel) {
    return true;
  }
  final bool loaded = await read(
    activePersonaProvider.notifier,
  ).whenChannelStatesLoaded();
  if (isOriginAlive != null && !isOriginAlive()) {
    return false;
  }
  return loaded;
}

/// A leading backslash with a persona selected means "as the account", which
/// needs no persona list, so it neither waits nor is held. As in the matcher,
/// `\\` also deselects the persona, and so does `\` in "last" mode, without
/// waiting for the save (tyne-chat/tyne#882).
OutgoingMessageResolution? _escapeWithoutPersonas(
  SignalProviderReader read,
  String rawText,
  String selectionChannelId,
) {
  final ActivePersonaState activeState = read(activePersonaProvider);
  if (!rawText.startsWith(r'\') ||
      activeState.latchedIdFor(selectionChannelId) == null) {
    return null;
  }
  final bool clearsLatch = rawText.startsWith(r'\\');
  final String rest = rawText.substring(clearsLatch ? 2 : 1);
  if (clearsLatch || activeState.mode == PersonaMode.last) {
    unawaited(
      read(
        activePersonaProvider.notifier,
      ).unlatch(channelId: selectionChannelId),
    );
  }
  return OutgoingMessageResolution(
    text: rest.startsWith(' ') ? rest.substring(1) : rest,
    personaData: null,
    wasEscaped: true,
    clearedLatch: clearsLatch,
  );
}

void _showSendHeld(
  SignalProviderReader read,
  String selectionChannelId,
  Future<void>? Function()? onSendAsAccount, {
  bool Function()? isOriginAlive,
  bool Function()? canRetryAsAccount,
  String? originUserId,
  int originEpoch = 0,
}) {
  final ForkLocalizations l10n = read(appLocalizationsProvider).fork;
  final String username = read(userSettingsViewModelProvider).username;
  read(toastProvider.notifier).show(
    FluxerToast(
      // With the action, the message names the account, so the action itself
      // stays short and leaves the message room, whatever the username.
      message: onSendAsAccount == null
          ? l10n.personaSendHeldNotLoaded
          : l10n.personaSendHeldAskAccount(username),
      variant: FluxerToastVariant.warning,
      duration: const Duration(seconds: 8),
      action: onSendAsAccount == null
          ? null
          : FluxerToastAction(
              label: l10n.personaSendAsAccountAction,
              onPressed: () {
                if ((isOriginAlive != null && !isOriginAlive()) ||
                    canRetryAsAccount == null ||
                    !canRetryAsAccount()) {
                  return;
                }
                final PersonaSendAsAccountOnce sendAsOnce;
                try {
                  sendAsOnce = read(personaSendAsAccountOnceProvider.notifier)
                    ..mark(
                      selectionChannelId,
                      userId: originUserId,
                      sessionEpoch: originEpoch,
                    );
                } on Object catch (_) {
                  // The composer that held it is gone; there is nothing to
                  // send again.
                  return;
                }
                try {
                  final Future<void>? retryResult = onSendAsAccount();
                  if (retryResult != null) {
                    unawaited(
                      retryResult.whenComplete(() {
                        try {
                          sendAsOnce.forkClear(selectionChannelId);
                        } on Object catch (_) {}
                      }),
                    );
                  }
                } on Object catch (_) {
                  try {
                    sendAsOnce.forkClear(selectionChannelId);
                  } on Object catch (_) {}
                  rethrow;
                }
              },
            ),
    ),
  );
}
