import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/features/chat/domain/message.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_providers.dart';
import 'package:fluxer_app/features/chat/providers/core/view_model_context.dart';
import 'package:fluxer_app/features/chat/providers/core/view_state.dart';
import 'package:fluxer_app/features/profile/domain/persona.dart';
import 'package:fluxer_app/features/profile/providers/persona_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

/// The `subprofile` a message is sent or edited as for [persona].
Map<String, dynamic> forkPersonaPayload(Ref ref, Persona persona) {
  final systemTag = ref.read(systemDisplayTagProvider);
  final String? tagText =
      (systemTag.text != null && systemTag.text!.trim().isNotEmpty)
      ? systemTag.text!.trim()
      : null;
  final String? tagIcon =
      (systemTag.iconUrl != null && systemTag.iconUrl!.trim().isNotEmpty)
      ? systemTag.iconUrl!.trim()
      : null;
  return <String, dynamic>{
    'id': persona.id,
    'name': persona.name,
    if (persona.avatarUrl != null) 'avatar': persona.avatarUrl,
    if (persona.bannerUrl != null) 'banner': persona.bannerUrl,
    if (persona.color != null) 'avatar_color': persona.color,
    'display_tag_text': ?tagText,
    'system_name': ?tagText,
    'display_tag_icon': ?tagIcon,
    if (persona.pronouns != null) 'pronouns': persona.pronouns,
    if (persona.color != null) 'color': persona.color,
    if (persona.bio != null) 'bio': persona.bio,
  };
}

/// Changes the persona [message] was sent as; a null [persona] makes it the
/// account's again.
Future<void> forkChangeMessagePersona(
  ViewModelContext ctx, {
  required Message message,
  required Persona? persona,
}) async {
  final Map<String, dynamic>? personaData = persona != null
      ? forkPersonaPayload(ctx.ref, persona)
      : null;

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

/// A retried message goes out as the persona it was first sent as.
Map<String, dynamic>? forkRetryPersonaData(Ref ref, Message message) {
  if (message.personaId == null || message.personaId!.isEmpty) {
    return null;
  }
  final String? pTag = message.personaTag;
  unawaited(
    ref.read(activePersonaProvider.notifier).recordUsage(message.personaId!),
  );
  return <String, dynamic>{
    'id': message.personaId,
    if (message.personaName != null) 'name': message.personaName,
    if (message.personaAvatar != null) 'avatar': message.personaAvatar,
    if (message.personaBanner != null) 'banner': message.personaBanner,
    'display_tag_text': ?pTag,
    'system_name': ?pTag,
    if (message.personaTagIcon != null)
      'display_tag_icon': message.personaTagIcon,
    if (message.authorAvatarColor != null)
      'avatar_color': message.authorAvatarColor,
    if (message.authorAvatarColor != null) 'color': message.authorAvatarColor,
  };
}

/// A persona the user edited: loaded messages and the cache show it as it is now.
void forkOnPersonaUpdated(
  ViewModelContext ctx, {
  required String personaId,
  required String? name,
  required String? avatar,
  required String? tag,
  required String? tagIcon,
}) {
  if (personaId.isEmpty) {
    return;
  }

  unawaited(
    ctx.ref
        .read(fluxerDatabaseProvider)
        .messageDao
        .updatePersonaAttributes(
          personaId: personaId,
          personaName: name,
          personaAvatar: avatar,
          personaTag: tag,
          personaTagIcon: tagIcon,
        ),
  );

  final currentMessages = ctx.state.messages;
  bool anyChanged = false;
  final updatedMessages = currentMessages.map((m) {
    if (m.personaId == personaId) {
      anyChanged = true;
      return m.copyWith(
        personaName: name,
        personaAvatar: avatar,
        personaTag: tag,
        personaTagIcon: tagIcon,
      );
    }
    return m;
  }).toList();

  Message? updatedReplyingTo = ctx.state.replyingTo;
  if (ctx.state.replyingTo != null &&
      ctx.state.replyingTo!.personaId == personaId) {
    anyChanged = true;
    updatedReplyingTo = ctx.state.replyingTo!.copyWith(
      personaName: name,
      personaAvatar: avatar,
      personaTag: tag,
      personaTagIcon: tagIcon,
    );
  }

  Message? updatedEditing = ctx.state.editingMessage;
  if (ctx.state.editingMessage != null &&
      ctx.state.editingMessage!.personaId == personaId) {
    anyChanged = true;
    updatedEditing = ctx.state.editingMessage!.copyWith(
      personaName: name,
      personaAvatar: avatar,
      personaTag: tag,
      personaTagIcon: tagIcon,
    );
  }

  if (anyChanged) {
    ctx.state = ctx.state.copyWith(
      write: (messages: updatedMessages, origin: MessagesOrigin.realtimeEvent),
      replyingTo: updatedReplyingTo,
      editingMessage: updatedEditing,
    );
  }
}

/// A display tag the author changed, on every persona message of theirs.
void forkOnAuthorDisplayTagUpdated(
  ViewModelContext ctx, {
  required String authorId,
  required String? tag,
  required String? tagIcon,
}) {
  if (authorId.isEmpty) {
    return;
  }

  unawaited(
    ctx.ref
        .read(fluxerDatabaseProvider)
        .messageDao
        .updateAuthorDisplayTag(
          authorId: authorId,
          personaTag: tag,
          personaTagIcon: tagIcon,
        ),
  );

  final currentMessages = ctx.state.messages;
  bool anyChanged = false;
  final updatedMessages = currentMessages.map((m) {
    if (m.authorId == authorId &&
        m.personaId != null &&
        m.personaId!.isNotEmpty) {
      anyChanged = true;
      return m.copyWith(personaTag: tag, personaTagIcon: tagIcon);
    }
    return m;
  }).toList();

  Message? updatedReplyingTo = ctx.state.replyingTo;
  if (ctx.state.replyingTo != null &&
      ctx.state.replyingTo!.authorId == authorId &&
      ctx.state.replyingTo!.personaId != null &&
      ctx.state.replyingTo!.personaId!.isNotEmpty) {
    anyChanged = true;
    updatedReplyingTo = ctx.state.replyingTo!.copyWith(
      personaTag: tag,
      personaTagIcon: tagIcon,
    );
  }

  Message? updatedEditing = ctx.state.editingMessage;
  if (ctx.state.editingMessage != null &&
      ctx.state.editingMessage!.authorId == authorId &&
      ctx.state.editingMessage!.personaId != null &&
      ctx.state.editingMessage!.personaId!.isNotEmpty) {
    anyChanged = true;
    updatedEditing = ctx.state.editingMessage!.copyWith(
      personaTag: tag,
      personaTagIcon: tagIcon,
    );
  }

  if (anyChanged) {
    ctx.state = ctx.state.copyWith(
      write: (messages: updatedMessages, origin: MessagesOrigin.realtimeEvent),
      replyingTo: updatedReplyingTo,
      editingMessage: updatedEditing,
    );
  }
}
