import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:fluxer_app/core/api/fluxer_client_provider.dart';
import 'package:fluxer_app/core/api/retry_interceptor.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/core/talker.dart';
import 'package:fluxer_app/features/profile/providers/user_settings_status_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

enum _Answer { over, notYet, changed, unknown }

/// Whether this device may end the account's timed status, whose time has run
/// out here.
///
/// Every device ends a timed status from its own copy of the settings. The copy
/// saved on a phone is read when the app opens, before the gateway has brought
/// the current settings, so it would end the status another device has set
/// since. The server is asked first, and only a status that it still holds, and
/// whose time is over by its clock, is ended.
///
/// One request per status that runs out. When the question or the reset fails,
/// the next question for that status waits, from 2 seconds doubling to 5
/// minutes, and is only asked while the settings still hold it.
///
/// The web app's counterpart is `ForkStatusExpiry.ts` in tyne-chat/tyne.
class ForkStatusExpiryCheck {
  ForkStatusExpiryCheck(this._ref);

  static const Duration _firstPause = Duration(seconds: 2);
  static const Duration _longestPause = Duration(minutes: 5);

  /// The server's `Date` header counts whole seconds.
  static const Duration _serverClockSlack = Duration(seconds: 2);

  final Ref _ref;
  String? _asking;
  String? _changed;
  String? _attempted;
  int _attempts = 0;

  /// Resolves true when the status that ends at [resetsAt] is to be ended now.
  /// False while another call asks about the same one: that call ends it.
  Future<bool> mayEnd(DateTime resetsAt) async {
    final String? key = _heldStatus();
    if (key == null ||
        key != _key(_ref.read(currentUserIdProvider), resetsAt) ||
        key == _asking ||
        key == _changed) {
      return false;
    }
    _asking = key;
    if (key != _attempted) {
      _attempted = key;
      _attempts = 0;
    }
    try {
      while (true) {
        if (_attempts > 0) {
          await Future<void>.delayed(_pauseAfter(_attempts));
          if (_heldStatus() != key) {
            return false;
          }
        }
        _attempts += 1;
        final _Answer answer = await _askServer(resetsAt);
        if (_heldStatus() != key) {
          return false;
        }
        switch (answer) {
          case _Answer.over:
            return true;
          case _Answer.changed:
            // Its own settings event, or the next READY, brings the status the
            // server has now.
            _changed = key;
            return false;
          case _Answer.notYet || _Answer.unknown:
            continue;
        }
      }
    } finally {
      if (_asking == key) {
        _asking = null;
      }
    }
  }

  static Duration _pauseAfter(int attempts) {
    final Duration pause = _firstPause * (1 << min(attempts - 1, 16));
    return pause > _longestPause ? _longestPause : pause;
  }

  /// The timed status this device holds, for the account signed in.
  String? _heldStatus() {
    if (!_ref.mounted) {
      return null;
    }
    final DateTime? resetsAt = _ref
        .read(userSettingsStatusProvider)
        ?.statusResetsAt;
    return resetsAt == null
        ? null
        : _key(_ref.read(currentUserIdProvider), resetsAt);
  }

  String _key(String? userId, DateTime resetsAt) =>
      '$userId:${resetsAt.millisecondsSinceEpoch}';

  Future<_Answer> _askServer(DateTime resetsAt) async {
    try {
      final Response<Map<String, dynamic>> response = await _ref
          .read(fluxerDioProvider)
          .get<Map<String, dynamic>>(
            '/users/@me/settings',
            options: Options(extra: <String, dynamic>{kNoRetryKey: true}),
          );
      final Object? held = response.data?['status_resets_at'];
      final DateTime? heldResetsAt = held is String
          ? DateTime.tryParse(held)
          : null;
      if (heldResetsAt?.millisecondsSinceEpoch !=
          resetsAt.millisecondsSinceEpoch) {
        return _Answer.changed;
      }
      final DateTime? serverNow = _serverNow(response.headers);
      return serverNow != null &&
              serverNow.add(_serverClockSlack).isBefore(resetsAt)
          ? _Answer.notYet
          : _Answer.over;
    } on Object catch (error) {
      talker.debug(
        '[ForkStatusExpiry] Could not ask whether the timed status is over: '
        '$error',
      );
      return _Answer.unknown;
    }
  }

  DateTime? _serverNow(Headers headers) {
    final String? date = headers.value(HttpHeaders.dateHeader);
    if (date == null) {
      return null;
    }
    try {
      return HttpDate.parse(date);
    } on Exception {
      return null;
    }
  }
}
