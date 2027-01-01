// Fork: what to say when the server refuses a message or an edit because of one of its files. Every
// picture, video and song has its hidden details removed before it is stored, and a file they cannot
// be removed from is not sent. The server names the file.

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:fluxer_app/core/api/dio_error_message.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/l10n_fork/fork_localizations_x.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/utils/api_error_presentation.dart';

enum _Why { busy, picture, recording }

({String filename, _Why why})? _refusedFile(Object error) {
  if (error is! DioException) {
    return null;
  }
  final Object? body = error.response?.data;
  if (body is! Map) {
    return null;
  }
  final Object? filename = body['filename'];
  if (filename is! String || filename.isEmpty) {
    return null;
  }
  final _Why? why = switch (apiErrorCodeFromDioException(error)) {
    'MEDIA_PROCESSING_BUSY' => _Why.busy,
    'ATTACHMENT_CANNOT_BE_PROCESSED' => switch (body['media_type']) {
      'video' || 'audio' => _Why.recording,
      _ => _Why.picture,
    },
    _ => null,
  };
  return why == null ? null : (filename: filename, why: why);
}

/// The text for an error that names a file, or null for every other error.
String? forkFileNotSentText(FluxerLocalizations l10n, Object error) {
  return switch (_refusedFile(error)) {
    null => null,
    (:final String filename, why: _Why.busy) => l10n.fork.fileNotSentBusy(
      filename,
    ),
    (:final String filename, why: _Why.picture) => l10n.fork.fileNotSentPicture(
      filename,
    ),
    (:final String filename, why: _Why.recording) =>
      l10n.fork.fileNotSentRecording(filename),
  };
}

/// What `presentApiErrorFrom` shows for such an error: the action's own title, over the reason.
ApiErrorPresentation? forkPresentFileNotSent(
  FluxerLocalizations l10n,
  ApiErrorAction action,
  Object error,
) {
  final String? text = forkFileNotSentText(l10n, error);
  if (text == null) {
    return null;
  }
  return switch (presentApiError(l10n, action)) {
    ApiErrorDialog(:final String title, :final String buttonLabel) =>
      ApiErrorDialog(title: title, body: text, buttonLabel: buttonLabel),
    ApiErrorToast() => ApiErrorToast(body: text),
  };
}

/// Says why a message was not sent, wherever in the app its author is by now. With [sheet], the one
/// that it was sent from, not before that has closed, which would take the dialog along. False, and
/// nothing said, for an error that names no file.
bool forkTellFileNotSent(Object error, {BuildContext? sheet}) {
  if (_refusedFile(error) == null) {
    return false;
  }
  final Future<Object?>? closed = sheet != null && sheet.mounted
      ? ModalRoute.of(sheet)?.popped
      : null;
  Future<void> tell() =>
      showApiErrorFromRoot(ApiErrorAction.sendMessage, error);
  unawaited(closed == null ? tell() : closed.then((_) => tell()));
  return true;
}
