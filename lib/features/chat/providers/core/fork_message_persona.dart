import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_providers.dart';
import 'package:fluxer_app/features/chat/providers/core/view_model_context.dart';
import 'package:fluxer_app/features/chat/providers/core/view_state.dart';
import 'package:fluxer_app/features/profile/domain/persona.dart';
import 'package:fluxer_app/features/profile/providers/persona_providers.dart';

/// Changes the persona [message] was sent as; a null [persona] makes it the
/// account's again.
Future<void> forkChangeMessagePersona(
  ViewModelContext ctx, {
  required Message message,
  required Persona? persona,
}) async {
  Map<String, dynamic>? personaData;
  if (persona != null) {
    final systemTag = ctx.ref.read(systemDisplayTagProvider);
    final String? tagText =
        (systemTag.text != null && systemTag.text!.trim().isNotEmpty)
        ? systemTag.text!.trim()
        : null;
    final String? tagIcon =
        (systemTag.iconUrl != null && systemTag.iconUrl!.trim().isNotEmpty)
        ? systemTag.iconUrl!.trim()
        : null;

    personaData = <String, dynamic>{
      'id': persona.id,
      'name': persona.name,
      'avatar': ?persona.avatarUrl,
      'avatar_color': ?persona.color,
      'display_tag_text': ?tagText,
      'system_name': ?tagText,
      'display_tag_icon': ?tagIcon,
      'pronouns': ?persona.pronouns,
      'color': ?persona.color,
      'bio': ?persona.bio,
    };
  }

  try {
    final Message updatedMessage = await ctx.ref
        .read(messageRepositoryProvider)
        .editMessagePersona(
          channelId: message.channelId,
          messageId: message.id,
          personaData: personaData,
        );
    final List<Message>? nextMessages = ctx.replaceById(
      ctx.state.messages,
      updatedMessage,
    );
    ctx.state = ctx.state.copyWith(
      write: (
        messages: nextMessages ?? ctx.state.messages,
        origin: MessagesOrigin.localMutation,
      ),
      errorMessage: null,
    );
    if (persona != null) {
      unawaited(
        ctx.ref.read(activePersonaProvider.notifier).recordUsage(persona.id),
      );
    }
  } on Exception catch (e) {
    debugPrint('[ChatViewModel] Failed to change message persona: $e');
    ctx.state = ctx.state.copyWith(
      errorMessage: 'Failed to change message persona',
    );
  }
}
