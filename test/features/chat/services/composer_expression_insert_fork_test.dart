// Fork: a favorite picked to send goes out as the draft's persona, and only for
// the draft it was picked from, as a favorite meme does (tyne-chat/tyne#1239).
// Upstream's favorites sent it as the account.
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/core/platform/fluxer_platform.dart';
import 'package:fluxer_app/core/router/route_state_providers.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/composer/channel_textarea.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/chat/utils/composer/composer_persona_resolution.dart';
import 'package:fluxer_app/features/favorites/domain/favorite_item.dart';
import 'package:fluxer_app/features/favorites/domain/selection.dart';
import 'package:fluxer_app/features/profile/domain/persona.dart';
import 'package:fluxer_app/features/profile/providers/persona_first_load.dart';
import 'package:fluxer_app/features/profile/providers/persona_providers.dart';
import 'package:fluxer_app/features/settings/providers/view_models/user_settings_view_model.dart';
import 'package:fluxer_app/features/ui/emoji_picker/fluxer_emoji_picker_popout.dart';
import 'package:fluxer_app/features/ui/toast/toast_provider.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../fork_support/wait_until.dart';
import '../../../helpers/composer_channel_textarea_harness.dart';
import '../../../helpers/input_modality_override.dart';
import '../../favorites/support/favorite_fixtures.dart';

const Persona _alpha = Persona(
  id: 'p_alpha',
  name: 'Alpha',
  personaTags: [PersonaTag(prefix: 'a:', suffix: '')],
);

const String _linkUrl = 'https://cdn.example.com/fav-link.gif';

// The composer's voice message button, which an empty composer shows.
const MethodChannel _recorder = MethodChannel('com.llfbandit.record/messages');

FavoriteItem _fileFavorite() => FavoriteItem(favoriteWireFixture(id: 'f_file'));

FavoriteItem _linkFavorite() {
  final Map<String, Object?> json = favoriteWireJsonFixture(
    id: 'f_link',
    kind: 'gif',
    url: _linkUrl,
  );
  json['send_as'] = 'link';
  return FavoriteItem(favoriteWireFromJson(json));
}

/// Personas that load only when the test says so.
class _GatedPersonas extends MyPersonasNotifier {
  _GatedPersonas({this.loaded});

  final List<Persona>? loaded;
  final Completer<List<Persona>?> _load = Completer<List<Persona>?>();
  final Completer<void> waitReached = Completer<void>();

  @override
  AsyncValue<List<Persona>> build() => loaded != null
      ? AsyncValue<List<Persona>>.data(loaded!)
      : const AsyncValue<List<Persona>>.loading();

  @override
  bool get hadPersonas => true;

  @override
  Future<List<Persona>?> whenLoaded({
    Duration timeout = const Duration(seconds: 5),
  }) {
    if (!waitReached.isCompleted) {
      waitReached.complete();
    }
    if (loaded != null) {
      return Future<List<Persona>?>.value(loaded);
    }
    return _load.future;
  }

  @override
  Future<void> reloadSilently() async {}

  void finishWith(List<Persona>? result) {
    if (result != null) {
      state = AsyncValue<List<Persona>>.data(result);
    }
    _load.complete(result);
  }
}

class _NoSelection extends ActivePersonaNotifier {
  @override
  ActivePersonaState build() => const ActivePersonaState();
}

/// The channel's persona is Alpha.
class _ChannelPersona extends ActivePersonaNotifier {
  @override
  ActivePersonaState build() => const ActivePersonaState(
    mode: PersonaMode.last,
    scope: PersonaScope.channel,
    channelPersonaIds: <String, String>{kComposerHarnessChannelA: 'p_alpha'},
  );

  @override
  bool get channelStatesLoaded => true;

  @override
  Future<bool> whenChannelStatesLoaded({
    Duration timeout = kPersonaSendWait,
  }) async => true;
}

class _FakeUserSettings extends UserSettingsViewModel {
  @override
  UserSettingsViewState build() => const UserSettingsViewState(
    userId: kComposerHarnessUserId,
    username: 'tester',
    displayName: 'Tester',
    discriminator: '0001',
    avatar: null,
    avatarColor: null,
    memberSince: null,
    status: 'online',
    messageDisplayCompact: false,
    developerMode: false,
    trustedDomains: <String>[],
  );
}

/// The composer's chat, recording the favorite sends with their persona.
class _RecordingChat extends MutableChatViewModel {
  final List<({String id, Map<String, dynamic>? persona})> favorites = [];
  final List<({String text, Map<String, dynamic>? persona})> links = [];

  int get sends => favorites.length + links.length;

  @override
  Future<void> sendFavoriteItemMessage(
    FavoriteItem item, {
    Map<String, dynamic>? personaData,
  }) async {
    favorites.add((id: item.id, persona: personaData));
  }

  @override
  Future<void> sendStandaloneMessage(
    String content, {
    Map<String, dynamic>? personaData,
  }) async {
    links.add((text: content, persona: personaData));
  }
}

void main() {
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_recorder, (_) async => null);
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_recorder, null),
    );
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  late _RecordingChat chat;

  /// The channel composer on a computer, where the expression popout that
  /// hands favorites to the composer is always built.
  Future<ProviderContainer> pumpComposer(
    WidgetTester tester, {
    required MyPersonasNotifier Function() personas,
    ActivePersonaNotifier Function() selection = _NoSelection.new,
  }) async {
    chat = _RecordingChat();
    final ProviderContainer container =
        await pumpComposerChannelTextareaHarness(
          tester,
          extraOverrides: <Override>[
            myPersonasProvider.overrideWith(personas),
            activePersonaProvider.overrideWith(selection),
            userSettingsViewModelProvider.overrideWith(_FakeUserSettings.new),
            contextualGuildIdProvider.overrideWithValue('guild_1'),
            // A computer: the expression popout stays in the composer.
            inputModalityOverride(touch: false),
          ],
          home: ProviderScope(
            overrides: <Override>[
              chatViewModelProvider.overrideWith(() => chat),
            ],
            child: const Scaffold(body: ChannelTextarea()),
          ),
        );
    debugSetFluxerRuntimeMobileFormFactor(value: false);
    addTearDown(() => debugSetFluxerRuntimeMobileFormFactor(value: null));
    tester.view.physicalSize = const Size(1200, 900);
    await tester.pump();
    return container;
  }

  void pick(WidgetTester tester, FavoriteItem item, {bool autoSend = true}) {
    tester
        .widget<FluxerEmojiPickerPopout>(find.byType(FluxerEmojiPickerPopout))
        .onFavoriteItemSelected!(
      FavoriteItemSelection(item: item, autoSend: autoSend),
    );
  }

  String composerText(WidgetTester tester) => tester
      .widget<EditableText>(find.byType(EditableText).first)
      .controller
      .text;

  testWidgets('a favorite picked after a persona tag goes out as that persona, '
      'as a file, and empties the composer', (tester) async {
    await pumpComposer(
      tester,
      personas: () => _GatedPersonas(loaded: const <Persona>[_alpha]),
    );
    await tester.enterText(channelComposerField(), 'a: ');
    await tester.pump();

    pick(tester, _fileFavorite());
    await pumpUntil(tester, () => chat.sends > 0, 'the favorite to be sent');

    expect(chat.links, isEmpty);
    expect(chat.favorites.map((f) => f.id), <String>['f_file']);
    expect(chat.favorites.single.persona?['id'], _alpha.id);
    expect(composerText(tester), isEmpty);
  });

  testWidgets("a favorite sent as a link goes out as the channel's persona", (
    tester,
  ) async {
    await pumpComposer(
      tester,
      personas: () => _GatedPersonas(loaded: const <Persona>[_alpha]),
      selection: _ChannelPersona.new,
    );

    pick(tester, _linkFavorite());
    await pumpUntil(tester, () => chat.sends > 0, 'the favorite to be sent');

    expect(chat.favorites, isEmpty);
    expect(chat.links.single.text, _linkUrl);
    expect(chat.links.single.persona?['id'], _alpha.id);
  });

  testWidgets('a favorite held while the personas load goes out as the '
      "channel's persona once they have loaded", (tester) async {
    final _GatedPersonas personas = _GatedPersonas();
    await pumpComposer(
      tester,
      personas: () => personas,
      selection: _ChannelPersona.new,
    );
    await tester.enterText(channelComposerField(), 'draft');
    await tester.pump();

    pick(tester, _fileFavorite());
    await pumpUntil(
      tester,
      () => personas.waitReached.isCompleted,
      'the send to wait for the personas',
    );
    expect(chat.sends, 0);
    expect(composerText(tester), 'draft');

    personas.finishWith(<Persona>[_alpha]);
    await pumpUntil(tester, () => chat.sends > 0, 'the favorite to be sent');

    expect(chat.favorites.single.persona?['id'], _alpha.id);
  });

  testWidgets('a favorite held while the personas load does not go out once '
      'the draft has changed', (tester) async {
    final _GatedPersonas personas = _GatedPersonas();
    await pumpComposer(
      tester,
      personas: () => personas,
      selection: _ChannelPersona.new,
    );
    await tester.enterText(channelComposerField(), 'draft');
    await tester.pump();

    pick(tester, _fileFavorite());
    await pumpUntil(
      tester,
      () => personas.waitReached.isCompleted,
      'the send to wait for the personas',
    );
    await tester.enterText(channelComposerField(), 'another draft');
    await tester.pump();

    personas.finishWith(<Persona>[_alpha]);
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(chat.sends, 0);
    expect(composerText(tester), 'another draft');
  });

  testWidgets('Send as account on the toast sends the favorite once, as the '
      'account', (tester) async {
    final _GatedPersonas personas = _GatedPersonas();
    final ProviderContainer container = await pumpComposer(
      tester,
      personas: () => personas,
      selection: _ChannelPersona.new,
    );

    pick(tester, _fileFavorite());
    await pumpUntil(
      tester,
      () => personas.waitReached.isCompleted,
      'the send to wait for the personas',
    );
    personas.finishWith(null);
    await pumpUntil(
      tester,
      () => container.read(toastProvider).isNotEmpty,
      'the toast that offers to send as the account',
    );
    expect(chat.sends, 0);

    final VoidCallback? sendAsAccount = container
        .read(toastProvider)
        .single
        .toast
        .action
        ?.onPressed;
    expect(sendAsAccount, isNotNull);
    sendAsAccount!();
    await pumpUntil(tester, () => chat.sends > 0, 'the favorite to be sent');

    expect(chat.favorites.map((f) => f.id), <String>['f_file']);
    expect(chat.favorites.single.persona, isNull);
    await pumpUntil(
      tester,
      () => container.read(personaSendAsAccountOnceProvider).isEmpty,
      'Send as account to apply to this send only',
    );
  });

  testWidgets('a favorite picked without sending is put in the composer and '
      'does not wait for the personas', (tester) async {
    final _GatedPersonas personas = _GatedPersonas();
    await pumpComposer(tester, personas: () => personas);

    pick(tester, _linkFavorite(), autoSend: false);
    await tester.pump();

    expect(composerText(tester), contains(_linkUrl));
    expect(personas.waitReached.isCompleted, isFalse);
    expect(chat.sends, 0);
  });
}
