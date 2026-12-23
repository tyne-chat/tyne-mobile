// Fork: a phone that comes back with an old timed status leaves the account's newer one alone.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/api/fluxer_client_provider.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' as db;
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/core/router/fluxer_router.dart';
import 'package:fluxer_app/features/profile/providers/fork_status_expiry.dart';
import 'package:fluxer_app/features/profile/providers/status_expiry_scheduler.dart';
import 'package:fluxer_app/features/profile/providers/user_settings_status_provider.dart';
import 'package:fluxer_dart/export.dart' show UserSettingsResponse;

import '../../../fork_support/wait_until.dart';
import '../../../helpers/open_test_database.dart';

Map<String, Object?> _settings(String status, DateTime? resetsAt) =>
    <String, Object?>{
      'status': status,
      'status_resets_at': resetsAt?.toIso8601String(),
      'status_resets_to': resetsAt == null ? null : 'online',
      'theme': 'dark',
      'locale': 'en-US',
      'synced_preferences': '',
      'render_embeds': true,
      'profile_privacy': 0,
      'privacy_setup_version': 0,
      'restricted_guilds': <String>[],
      'bot_restricted_guilds': <String>[],
      'default_guilds_restricted': false,
      'bot_default_guilds_restricted': false,
      'inline_attachment_media': true,
      'inline_embed_media': true,
      'gif_auto_play': true,
      'render_reactions': true,
      'animate_emoji': true,
      'animate_stickers': 0,
      'render_spoilers': 0,
      'message_display_compact': false,
      'friend_source_flags': 0,
      'incoming_call_flags': 0,
      'group_dm_add_permission_flags': 0,
      'guild_folders': <Map<String, Object?>>[],
      'custom_status': null,
      'afk_timeout': 600,
      'default_share_voice_activity': false,
      'developer_mode': false,
      'trusted_domains': <String>[],
      'default_hide_muted_channels': false,
      'sensitive_content_friend_dm_filter': 0,
      'sensitive_content_non_friend_dm_filter': 0,
      'sensitive_content_guild_filter': 0,
      'suppress_unprivileged_self_mentions': false,
      'suppress_unprivileged_self_mentions_bypass_user_ids': <String>[],
      'staff_dm_access_user_ids': <String>[],
      'time_format': 0,
    };

/// The account's settings as the server holds them.
class _Server implements HttpClientAdapter {
  _Server(this.settings);

  final Map<String, Object?> settings;
  final List<String> requests = <String>[];

  /// Methods that fail, as they do with no network or a broken server.
  final Set<String> failing = <String>{};
  DateTime? clock;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add('${options.method} ${options.path}');
    final bool fails = failing.contains(options.method);
    if (options.method == 'PATCH' && !fails) {
      final BytesBuilder body = BytesBuilder();
      await requestStream!.forEach(body.add);
      settings.addAll(
        jsonDecode(utf8.decode(body.takeBytes())) as Map<String, Object?>,
      );
    }
    return ResponseBody.fromString(
      fails ? '{}' : jsonEncode(settings),
      fails ? 500 : 200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        if (clock != null)
          HttpHeaders.dateHeader: <String>[HttpDate.format(clock!)],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _FakeCurrentUserId extends CurrentUserId {
  @override
  String? build() => 'user-1';
}

const String _get = 'GET /users/@me/settings';
const String _patch = 'PATCH /users/@me/settings';

/// Opens the app with [saved] as the settings the phone kept from last time.
Future<ProviderContainer> _openApp(
  _Server server,
  Map<String, Object?> saved,
) async {
  final db.FluxerDatabase database = openTestDatabase();
  await database.userSettingsDao.upsertSettings(
    db.UserSettingsTableCompanion.insert(
      userId: 'user-1',
      data: jsonEncode(saved),
    ),
  );
  await database.userDao.upsertUser(
    db.UsersCompanion.insert(id: 'user-1', username: 'user'),
  );
  final ProviderContainer container = ProviderContainer(
    overrides: [
      fluxerDatabaseProvider.overrideWithValue(database),
      fluxerDioProvider.overrideWithValue(Dio()..httpClientAdapter = server),
      currentUserIdProvider.overrideWith(_FakeCurrentUserId.new),
    ],
  );
  addTearDown(container.dispose);
  // As at start-up, before the gateway has connected: the app's root watches
  // the settings for the language (app_locale_provider.dart), and
  // authenticatedSessionBindings reads the binding.
  container
    ..listen(userSettingsStatusProvider, (_, _) {})
    ..read(statusExpiryBindingProvider);
  return container;
}

class _Held extends Notifier<UserSettingsResponse?> {
  @override
  UserSettingsResponse? build() => null;

  void hold(Map<String, Object?> settings) =>
      state = UserSettingsResponse.fromJson(settings);
}

final NotifierProvider<_Held, UserSettingsResponse?> _heldProvider =
    NotifierProvider<_Held, UserSettingsResponse?>(_Held.new);

final Provider<ForkStatusExpiryCheck> _checkProvider =
    Provider<ForkStatusExpiryCheck>(ForkStatusExpiryCheck.new);

/// The check alone, with [_heldProvider] as the settings this device holds.
ProviderContainer _checkContainer(_Server server) {
  final ProviderContainer container = ProviderContainer(
    overrides: [
      userSettingsStatusProvider.overrideWith(
        (Ref ref) => ref.watch(_heldProvider),
      ),
      fluxerDioProvider.overrideWithValue(Dio()..httpClientAdapter = server),
      currentUserIdProvider.overrideWith(_FakeCurrentUserId.new),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  final DateTime now = DateTime.now().toUtc();
  final DateTime passed = now.subtract(const Duration(hours: 3));

  group('opening the app with a timed status that has run out', () {
    test('keeps the status another device has set since', () async {
      final DateTime newReset = now.add(const Duration(hours: 8));
      final _Server server = _Server(_settings('invisible', newReset));
      await _openApp(server, _settings('invisible', passed));
      await waitUntil(() => server.requests.isNotEmpty, 'a request');
      await pumpEventQueue();
      expect(server.requests, <String>[_get]);
      expect(server.settings['status'], 'invisible');
      expect(server.settings['status_resets_at'], newReset.toIso8601String());
    });

    test('ends the status the server still holds', () async {
      final _Server server = _Server(_settings('invisible', passed));
      final ProviderContainer container = await _openApp(
        server,
        _settings('invisible', passed),
      );
      await waitUntil(
        () => container.read(userSettingsStatusProvider)?.status == 'online',
        'the status to end here',
      );
      await pumpEventQueue();
      expect(server.requests, <String>[_get, _patch]);
      expect(server.settings['status'], 'online');
      expect(server.settings['status_resets_at'], isNull);
    });

    test('does not repeat a reset that fails at once', () async {
      final _Server server = _Server(_settings('invisible', passed))
        ..failing.add('PATCH');
      await _openApp(server, _settings('invisible', passed));
      await waitUntil(() => server.requests.contains(_patch), 'the reset');
      await pumpEventQueue(times: 200);
      expect(server.requests, <String>[_get, _patch]);
      expect(server.settings['status'], 'invisible');
    });
  });

  group('ForkStatusExpiryCheck', () {
    test('asks an unreachable server again, with growing pauses', () {
      fakeAsync((FakeAsync async) {
        final _Server server = _Server(_settings('invisible', passed))
          ..failing.add('GET');
        final ProviderContainer container = _checkContainer(server);
        container
            .read(_heldProvider.notifier)
            .hold(_settings('invisible', passed));
        bool? answer;
        unawaited(
          container
              .read(_checkProvider)
              .mayEnd(passed)
              .then((bool value) => answer = value),
        );
        async.elapse(const Duration(minutes: 1));
        // At 0, 2, 6, 14 and 30 seconds.
        expect(server.requests, hasLength(5));
        async.elapse(const Duration(hours: 1));
        expect(server.requests.length, lessThan(22));
        expect(answer, isNull);
        server.failing.clear();
        async.elapse(const Duration(minutes: 5));
        expect(answer, isTrue);
      });
    });

    test('leaves a status chosen here meanwhile alone', () {
      fakeAsync((FakeAsync async) {
        final _Server server = _Server(_settings('invisible', passed))
          ..failing.add('GET');
        final ProviderContainer container = _checkContainer(server);
        final _Held held = container.read(_heldProvider.notifier)
          ..hold(_settings('invisible', passed));
        bool? answer;
        unawaited(
          container
              .read(_checkProvider)
              .mayEnd(passed)
              .then((bool value) => answer = value),
        );
        async.elapse(const Duration(seconds: 1));
        held.hold(_settings('dnd', null));
        server.failing.clear();
        async.elapse(const Duration(hours: 1));
        expect(answer, isFalse);
        expect(server.requests, hasLength(1));
      });
    });

    test('waits for the server when this clock is ahead', () {
      fakeAsync((FakeAsync async) {
        final _Server server = _Server(_settings('invisible', passed))
          ..clock = passed.subtract(const Duration(minutes: 3));
        final ProviderContainer container = _checkContainer(server);
        container
            .read(_heldProvider.notifier)
            .hold(_settings('invisible', passed));
        bool? answer;
        unawaited(
          container
              .read(_checkProvider)
              .mayEnd(passed)
              .then((bool value) => answer = value),
        );
        async.elapse(const Duration(seconds: 1));
        expect(answer, isNull);
        server.clock = passed;
        async.elapse(const Duration(seconds: 2));
        expect(answer, isTrue);
        expect(server.requests, hasLength(2));
      });
    });

    test('asks once about a status the server no longer holds', () async {
      final _Server server = _Server(_settings('online', null));
      final ProviderContainer container = _checkContainer(server);
      container
          .read(_heldProvider.notifier)
          .hold(_settings('invisible', passed));
      final ForkStatusExpiryCheck check = container.read(_checkProvider);
      expect(
        await Future.wait(<Future<bool>>[
          check.mayEnd(passed),
          check.mayEnd(passed),
        ]),
        <bool>[false, false],
      );
      expect(await check.mayEnd(passed), isFalse);
      expect(server.requests, <String>[_get]);
    });
  });
}
