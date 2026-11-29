// SPDX-License-Identifier: AGPL-3.0-or-later

// Fork: sticker staging vs immediate send with personas (tyne-chat/tyne#969).
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/api/fluxer_client_provider.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/composer/channel_textarea.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/composer/composer_send_and_voice_button.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/providers/pickers/expression_panel_provider.dart';
import 'package:fluxer_app/features/chat/providers/pickers/pending_composer_sticker_provider.dart';
import 'package:fluxer_app/features/chat/providers/pickers/sticker_picker_provider.dart';
import 'package:fluxer_app/features/profile/domain/persona.dart';
import 'package:fluxer_app/features/profile/providers/persona_providers.dart';
import 'package:fluxer_dart/fluxer_client.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod/src/framework.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../../helpers/composer_channel_textarea_harness.dart';
import '../../../../../helpers/open_test_database.dart';

const String _channel = kComposerHarnessChannelA;

const StickerEntry _kSticker = StickerEntry(
  id: '1000000000000000900',
  guildId: '1000000000000000200',
  name: 'wave',
  description: '',
  tags: <String>[],
  animated: false,
);

class _Api implements HttpClientAdapter {
  final List<String> calls = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final String path = options.uri.path;
    final Object? data = options.data;
    calls.add(
      '${options.method} $path${data == null ? '' : ' ${data is String ? data : jsonEncode(data)}'}',
    );
    ResponseBody json(Object? body) => ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
    if (path.endsWith('/personas/channel-states')) {
      return json(<String, Object?>{'states': <Object?>[]});
    }
    return json(<String, Object?>{});
  }

  @override
  void close({bool force = false}) {}
}

class _Personas extends MyPersonasNotifier {
  @override
  AsyncValue<List<Persona>> build() => const AsyncValue.data(<Persona>[
    Persona(
      id: 'ash',
      name: 'Ash',
      personaTags: <PersonaTag>[PersonaTag(prefix: 'a:')],
    ),
    Persona(
      id: 'birch',
      name: 'Birch',
      personaTags: <PersonaTag>[PersonaTag(prefix: 'b:')],
    ),
  ]);
}

class _Active extends ActivePersonaNotifier {
  _Active(this._initial);
  final ActivePersonaState _initial;

  @override
  ActivePersonaState build() => _initial;

  @override
  bool get channelStatesLoaded => true;
}

class _RecordingChatViewModel extends MutableChatViewModel {
  final List<Map<String, dynamic>?> sentPersonaData = <Map<String, dynamic>?>[];
  final List<String> sendKinds = <String>[];

  @override
  Future<void> sendMessage({
    String? text,
    bool tts = false,
    Map<String, dynamic>? personaData,
    List<String> stickerIds = const <String>[],
  }) async {
    sendKinds.add('message');
    sentPersonaData.add(personaData);
    await super.sendMessage(
      text: text,
      tts: tts,
      personaData: personaData,
      stickerIds: stickerIds,
    );
  }

  @override
  Future<void> sendStickerMessage(
    StickerEntry sticker, {
    Map<String, dynamic>? personaData,
  }) async {
    sendKinds.add('sticker');
    sentPersonaData.add(personaData);
    sentTexts.add(state.messageText.trim());
    sentStickerIds.add(<String>[sticker.id]);
    state = state.copyWith(messageText: '');
  }
}

Future<(ProviderContainer, _RecordingChatViewModel)> _pump(
  WidgetTester tester, {
  String? latchedPersonaId,
  PersonaMode mode = PersonaMode.last,
}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final _Api api = _Api();
  final Dio dio = Dio(BaseOptions(baseUrl: 'https://test.fluxer.invalid'))
    ..httpClientAdapter = api;
  final ActivePersonaState initial = ActivePersonaState(
    mode: mode,
    scope: PersonaScope.channel,
    channelPersonaIds: latchedPersonaId == null
        ? const <String, String>{}
        : <String, String>{_channel: latchedPersonaId},
  );
  final _RecordingChatViewModel vm = _RecordingChatViewModel();
  final ProviderContainer container = await pumpComposerChannelTextareaHarness(
    tester,
    extraOverrides: <Override>[
      fluxerDioProvider.overrideWithValue(dio),
      fluxerClientProvider.overrideWithValue(
        FluxerClient(dio, baseUrl: 'https://test.fluxer.invalid'),
      ),
      myPersonasProvider.overrideWith(_Personas.new),
      activePersonaProvider.overrideWith(() => _Active(initial)),
    ],
    home: ProviderScope(
      overrides: <Override>[chatViewModelProvider.overrideWith(() => vm)],
      child: const Scaffold(body: ChannelTextarea()),
    ),
  );
  return (container, vm);
}

Future<void> _pickSticker(
  WidgetTester tester,
  ProviderContainer container,
) async {
  container
      .read(pendingStickerSelectionProvider.notifier)
      .setSelection(_kSticker);
  await tester.pump();
  for (int i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 20));
  }
}

Future<void> _tapSend(WidgetTester tester) async {
  tester
      .widget<ComposerSendAndVoiceButton>(
        find.byType(ComposerSendAndVoiceButton),
      )
      .onSend();
  await tester.pump();
  for (int i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 20));
  }
}

Future<void> _finish(WidgetTester tester) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pump(const Duration(milliseconds: 400));
  await releaseTestWidgetTree(tester);
}

void main() {
  testWidgets(
    'tag-only pick sends sticker immediately as that persona and clears tag',
    (WidgetTester tester) async {
      final (container, vm) = await _pump(tester);
      await tester.enterText(channelComposerField(), 'a:');
      await tester.pump();

      await _pickSticker(tester, container);

      expect(vm.sendKinds, <String>['sticker']);
      expect(vm.sentTexts, <String?>['']);
      expect(vm.sentStickerIds, <List<String>>[
        <String>[_kSticker.id],
      ]);
      expect(vm.sentPersonaData.map((m) => m?['id']), <String?>['ash']);
      expect(vm.state.messageText, isEmpty);
      expect(container.read(pendingComposerStickerProvider), isEmpty);
      expect(
        container.read(activePersonaProvider).latchedIdFor(_channel),
        'ash',
      );
      await _finish(tester);
    },
  );

  testWidgets(
    'double-backslash escape while latched unlatches and sends sticker as root',
    (WidgetTester tester) async {
      final (container, vm) = await _pump(tester, latchedPersonaId: 'ash');
      await tester.enterText(channelComposerField(), r'\\');
      await tester.pump();

      await _pickSticker(tester, container);

      expect(vm.sendKinds, <String>['sticker']);
      expect(vm.sentTexts, <String?>['']);
      expect(vm.sentPersonaData, <Map<String, dynamic>?>[null]);
      expect(vm.state.messageText, isEmpty);
      expect(
        container.read(activePersonaProvider).latchedIdFor(_channel),
        isNull,
      );
      await _finish(tester);
    },
  );

  testWidgets(
    'single backslash while latched sends sticker as root, clears composer, and keeps latch',
    (WidgetTester tester) async {
      final (container, vm) = await _pump(
        tester,
        latchedPersonaId: 'ash',
        mode: PersonaMode.manual,
      );
      await tester.enterText(channelComposerField(), r'\');
      await tester.pump();

      await _pickSticker(tester, container);

      expect(vm.sendKinds, <String>['sticker']);
      expect(vm.sentTexts, <String?>['']);
      expect(vm.sentPersonaData, <Map<String, dynamic>?>[null]);
      expect(vm.state.messageText, isEmpty);
      expect(
        container.read(activePersonaProvider).latchedIdFor(_channel),
        'ash',
      );
      await _finish(tester);
    },
  );

  testWidgets('single backslash while unlatched stages sticker with text', (
    WidgetTester tester,
  ) async {
    final (container, vm) = await _pump(tester);
    await tester.enterText(channelComposerField(), r'\');
    await tester.pump();

    await _pickSticker(tester, container);

    expect(vm.sendKinds, isEmpty);
    expect(
      container.read(pendingComposerStickerProvider)[_channel],
      same(_kSticker),
    );
    await _finish(tester);
  });

  testWidgets(
    'tag plus text stages sticker and sends message + sticker as persona',
    (WidgetTester tester) async {
      final (container, vm) = await _pump(tester);
      await tester.enterText(channelComposerField(), 'a:hello');
      await tester.pump();

      await _pickSticker(tester, container);

      expect(vm.sendKinds, isEmpty);
      expect(
        container.read(pendingComposerStickerProvider)[_channel],
        same(_kSticker),
      );

      await _tapSend(tester);

      expect(vm.sendKinds, <String>['message']);
      expect(vm.sentTexts, <String?>['hello']);
      expect(vm.sentStickerIds, <List<String>>[
        <String>[_kSticker.id],
      ]);
      expect(vm.sentPersonaData.map((m) => m?['id']), <String?>['ash']);
      expect(container.read(pendingComposerStickerProvider), isEmpty);
      await _finish(tester);
    },
  );

  testWidgets(
    'staged sticker still sends as latched persona after draft is cleared to empty',
    (WidgetTester tester) async {
      final (container, vm) = await _pump(tester, latchedPersonaId: 'ash');
      await tester.enterText(channelComposerField(), 'hello');
      await tester.pump();
      await _pickSticker(tester, container);
      expect(
        container.read(pendingComposerStickerProvider)[_channel],
        same(_kSticker),
      );

      await tester.enterText(channelComposerField(), '');
      await tester.pump();
      await _tapSend(tester);

      expect(vm.sendKinds, <String>['message']);
      expect(vm.sentTexts, <String?>['']);
      expect(vm.sentStickerIds, <List<String>>[
        <String>[_kSticker.id],
      ]);
      expect(vm.sentPersonaData.map((m) => m?['id']), <String?>['ash']);
      expect(container.read(pendingComposerStickerProvider), isEmpty);
      await _finish(tester);
    },
  );

  testWidgets(
    'staged sticker + tag-only draft switches persona and sends held sticker',
    (WidgetTester tester) async {
      final (container, vm) = await _pump(tester, latchedPersonaId: 'ash');
      await tester.enterText(channelComposerField(), 'hello');
      await tester.pump();
      await _pickSticker(tester, container);

      await tester.enterText(channelComposerField(), 'b:');
      await tester.pump();
      await _tapSend(tester);

      expect(vm.sendKinds, <String>['message']);
      expect(vm.sentTexts, <String?>['']);
      expect(vm.sentStickerIds, <List<String>>[
        <String>[_kSticker.id],
      ]);
      expect(vm.sentPersonaData.map((m) => m?['id']), <String?>['birch']);
      expect(
        container.read(activePersonaProvider).latchedIdFor(_channel),
        'birch',
      );
      expect(container.read(pendingComposerStickerProvider), isEmpty);
      await _finish(tester);
    },
  );

  testWidgets(
    'staged sticker + double-backslash unlatches and sends held sticker as root',
    (WidgetTester tester) async {
      final (container, vm) = await _pump(tester, latchedPersonaId: 'ash');
      await tester.enterText(channelComposerField(), 'hello');
      await tester.pump();
      await _pickSticker(tester, container);

      await tester.enterText(channelComposerField(), r'\\');
      await tester.pump();
      await _tapSend(tester);

      expect(vm.sendKinds, <String>['message']);
      expect(vm.sentTexts, <String?>['']);
      expect(vm.sentStickerIds, <List<String>>[
        <String>[_kSticker.id],
      ]);
      expect(vm.sentPersonaData, <Map<String, dynamic>?>[null]);
      expect(
        container.read(activePersonaProvider).latchedIdFor(_channel),
        isNull,
      );
      expect(container.read(pendingComposerStickerProvider), isEmpty);
      await _finish(tester);
    },
  );
}
