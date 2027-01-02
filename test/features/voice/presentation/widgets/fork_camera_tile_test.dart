import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/channel/channel_header.dart';
import 'package:fluxer_app/features/ui/voice/channel_control_expandable_sheet.dart';
import 'package:fluxer_app/features/ui/voice/participant_media_tile.dart';
import 'package:fluxer_app/features/voice/presentation/widgets/touch_grid/touch_tile.dart';
import 'package:fluxer_app/features/voice/presentation/widgets/touch_grid/touch_tile_controls.dart';
import 'package:fluxer_app/features/voice/presentation/widgets/touch_grid/touch_tile_nameplate.dart';
import 'package:fluxer_app/features/voice/providers/call_layout_provider.dart';
import 'package:fluxer_app/features/voice/providers/call_overlay_provider.dart';
import 'package:fluxer_app/features/voice/providers/screen_share_fullscreen_provider.dart';
import 'package:fluxer_app/material_ui.dart';

import '../../../../fork_support/call_page.dart';

// Fork: a camera tile on a phone. Its buttons are at its edges, and a tap on it
// shows or hides them.

const List<String> _friends = <String>['robin', 'ash'];

void main() {
  setUpCallPages();

  testWidgets('the name and the buttons are where they are without a camera', (
    WidgetTester tester,
  ) async {
    final CallPage call = await pumpCallPage(tester, friends: _friends);
    call.keepControls();
    await tester.pump();
    final Rect tile = tester.getRect(_in(callMe, VoiceTouchTile));
    expect(tile.width, tile.height);
    final Rect name = tester.getRect(_in(callMe, VoiceTouchTileNameplate));
    final Rect buttons = tester.getRect(_in(callMe, VoiceTouchTileControls));
    expect(buttons.bottomRight, tile.bottomRight - const Offset(4, 4));
    expect(name.bottomLeft, tile.bottomLeft + const Offset(8, -8));

    call.setVoice(callVoice(callMe, camera: false));
    await tester.pump();
    expect(
      tester.getRect(_in(callMe, VoiceTouchTileControls)).bottomRight,
      buttons.bottomRight,
    );
    expect(
      tester.getRect(_in(callMe, VoiceTouchTileNameplate)).bottomLeft,
      name.bottomLeft,
    );
    call.keepControls(value: false);
    await endCallPage(tester);
  });

  for (final Size size in const <Size>[
    callPhone,
    Size(844, 390),
    Size(1180, 820),
  ]) {
    testWidgets('in full screen they are between the header and the controls, '
        'on $size', (WidgetTester tester) async {
      final CallPage call = await pumpCallPage(
        tester,
        size: size,
        friends: _friends,
      );
      call.container
          .read(voiceScreenShareFullscreenProvider.notifier)
          .expandTile(_tileId(tester, callMe));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      call.keepControls();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.getSize(_in(callMe, VoiceTouchTile)), size);

      final Rect free = Rect.fromLTRB(
        0,
        tester.getRect(find.byType(ChannelHeader)).bottom,
        size.width,
        tester.getRect(find.byType(VoiceChannelControlExpandableSheet)).top,
      );
      for (final Type part in <Type>[
        VoiceTouchTileControls,
        VoiceTouchTileNameplate,
      ]) {
        final Rect place = tester.getRect(_in(callMe, part));
        expect(free.expandToInclude(place), free, reason: '$part');
        expect(free.bottom - place.bottom, lessThan(32), reason: '$part');
      }
      call.keepControls(value: false);
      await endCallPage(tester);
    });
  }

  for (final String whose in <String>[callMe, 'robin']) {
    testWidgets('a tap shows the buttons, the next one hides them, and the '
        'button opens full screen ($whose)', (WidgetTester tester) async {
      final CallPage call = await pumpCallPage(tester, friends: _friends);
      await _hideControls(tester, call);
      Future<void> tap() =>
          _tapAt(tester, tester.getCenter(_in(whose, VoiceTouchTile)));

      await tap();
      expect(call.controlsShown, isTrue);
      await tap();
      expect(call.controlsShown, isFalse);
      expect(call.isFullscreen, isFalse);

      await tap();
      await _tapAt(
        tester,
        tester.getCenter(
          find.descendant(
            of: _tile(whose),
            matching: find.byIcon(Icons.fullscreen_rounded),
          ),
        ),
      );
      expect(call.isFullscreen, isTrue);

      final bool shown = call.controlsShown;
      await tap();
      expect(call.controlsShown, !shown);
      await tap();
      expect(call.controlsShown, shown);
      expect(call.isFullscreen, isTrue);
      await endCallPage(tester);
    });
  }

  testWidgets('a small picture beside a large one has no buttons: the tap '
      'after the one that shows the controls opens full screen', (
    WidgetTester tester,
  ) async {
    final CallPage call = await pumpCallPage(tester, friends: _friends);
    call.container.read(voiceCallLayoutProvider.notifier)
      ..setMode(VoiceCallLayoutMode.focus)
      ..pin(_tileId(tester, 'robin'));
    await tester.pump();
    await _hideControls(tester, call);
    expect(
      tester.widget<VoiceTouchTile>(_tile('ash')).data.slot.isFilmstrip,
      isTrue,
    );

    await _tapAt(tester, tester.getCenter(_tile('ash')));
    expect(call.controlsShown, isTrue);
    expect(call.isFullscreen, isFalse);
    await _tapAt(tester, tester.getCenter(_tile('ash')));
    expect(call.isFullscreen, isTrue);
    await endCallPage(tester);
  });

  testWidgets('a screen reader opens full screen with one tap', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    final CallPage call = await pumpCallPage(tester, friends: _friends);
    await _hideControls(tester, call);
    final Finder card = find.ancestor(
      of: _tile('robin'),
      matching: find.byWidgetPredicate(
        (Widget widget) =>
            widget is Semantics &&
            widget.container &&
            widget.properties.onTap != null,
      ),
    );
    tester.semantics.tap(
      find.semantics.byPredicate(
        (SemanticsNode node) => node.id == tester.getSemantics(card.first).id,
      ),
    );
    await tester.pump();
    expect(call.isFullscreen, isTrue);
    handle.dispose();
    await endCallPage(tester);
  });

  testWidgets('a tap gets past the gestures LiveKit has on the own picture', (
    WidgetTester tester,
  ) async {
    final CallPage call = await pumpCallPage(tester, friends: _friends);
    final Offset middle = _putOver(tester, callMe, _LiveKitGestures());
    call.container.read(voiceCallOverlayProvider.notifier).hide();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tapAt(middle);
    await tester.pump();
    expect(call.controlsShown, isTrue);

    await tester.tapAt(middle);
    await tester.pump();
    expect(call.controlsShown, isFalse);
    expect(call.isFullscreen, isFalse);
    await endCallPage(tester);
  });

  testWidgets('a pinch on the own picture still zooms the camera, and a long '
      'press is no tap', (WidgetTester tester) async {
    final CallPage call = await pumpCallPage(tester, friends: _friends);
    final _LiveKitGestures gestures = _LiveKitGestures();
    final Offset middle = _putOver(tester, callMe, gestures);
    call.container.read(voiceCallOverlayProvider.notifier).hide();
    await tester.pump();

    final TestGesture one = await tester.startGesture(
      middle - const Offset(20, 0),
      pointer: 1,
    );
    final TestGesture two = await tester.startGesture(
      middle + const Offset(20, 0),
      pointer: 2,
    );
    for (int i = 0; i < 4; i++) {
      await one.moveBy(const Offset(-15, 0));
      await two.moveBy(const Offset(15, 0));
      await tester.pump();
    }
    await one.up();
    await two.up();
    await tester.pump();
    expect(gestures.zoomed, isTrue);
    expect(call.controlsShown, isFalse);
    expect(call.isFullscreen, isFalse);

    bool menuOpened = false;
    call.container.listen<VoiceCallOverlayState>(
      voiceCallOverlayProvider,
      (_, VoiceCallOverlayState next) => menuOpened |= next.isMenuPinned,
    );
    await tester.longPressAt(middle);
    await tester.pump();
    expect(menuOpened, isTrue);
    expect(call.isFullscreen, isFalse);
    await endCallPage(tester);
  });
}

Future<void> _hideControls(WidgetTester tester, CallPage call) async {
  call.container.read(voiceCallOverlayProvider.notifier).hide();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  expect(call.controlsShown, isFalse);
}

Future<void> _tapAt(WidgetTester tester, Offset place) async {
  await tester.tapAt(place);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

/// What `VideoTrackRenderer` of livekit_client 2.15.0 puts around one's own
/// video on a phone, to focus with a tap and to zoom with a pinch. It asks the
/// real operating system, so in a test it does not do it itself.
class _LiveKitGestures extends StatelessWidget {
  _LiveKitGestures();

  final List<double> _scales = <double>[];

  bool get zoomed => _scales.any((double scale) => scale != 1);

  @override
  Widget build(BuildContext context) => GestureDetector(
    onScaleStart: (_) {},
    onScaleUpdate: (ScaleUpdateDetails details) => _scales.add(details.scale),
    onTapDown: (_) {},
    child: const ColoredBox(color: Color(0xFF008800)),
  );
}

/// Draws the tile of [userId] once more over itself, with [media] as its
/// picture. Returns a place on it without buttons.
Offset _putOver(WidgetTester tester, String userId, Widget media) {
  final Rect place = tester.getRect(_tile(userId));
  final VoiceTouchTile tile = tester.widget<VoiceTouchTile>(_tile(userId));
  final OverlayEntry entry = OverlayEntry(
    builder: (BuildContext _) => Positioned.fromRect(
      rect: place,
      child: VoiceTouchTile(
        data: tile.data,
        actions: tile.actions,
        media: media,
        surfaceColor: tile.surfaceColor,
      ),
    ),
  );
  addTearDown(() {
    entry
      ..remove()
      ..dispose();
  });
  tester.state<NavigatorState>(find.byType(Navigator)).overlay!.insert(entry);
  return place.center;
}

Finder _tile(String userId) => find.ancestor(
  of: find.byWidgetPredicate(
    (Widget widget) =>
        widget is VoiceParticipantMediaTile && widget.userId == userId,
  ),
  matching: find.byType(VoiceTouchTile),
);

Finder _in(String userId, Type part) => part == VoiceTouchTile
    ? _tile(userId)
    : find.descendant(of: _tile(userId), matching: find.byType(part));

String _tileId(WidgetTester tester, String userId) =>
    tester.widget<VoiceTouchTile>(_tile(userId)).data.tile.tileId;
