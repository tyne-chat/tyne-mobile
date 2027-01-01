import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/channel/channel_header.dart';
import 'package:fluxer_app/features/ui/voice/channel_control_bar.dart';
import 'package:fluxer_app/features/ui/voice/participant_media_tile.dart';
import 'package:fluxer_app/features/voice/presentation/widgets/fork_own_camera/fork_own_camera_corner.dart';
import 'package:fluxer_app/features/voice/presentation/widgets/fork_own_camera/fork_own_camera_minimize_button.dart';
import 'package:fluxer_app/features/voice/presentation/widgets/fork_own_camera/fork_own_camera_shade.dart';
import 'package:fluxer_app/features/voice/presentation/widgets/touch_grid/touch_tile.dart';
import 'package:fluxer_app/features/voice/presentation/widgets/touch_grid/touch_tile_button.dart';
import 'package:fluxer_app/features/voice/providers/call_layout_provider.dart';
import 'package:fluxer_app/features/voice/providers/call_overlay_provider.dart';
import 'package:fluxer_app/material_ui.dart';

import '../../../../../fork_support/call_page.dart';

// Fork: one's own picture in a call, minimized from the picture itself into a
// corner that brings it back (tyne-chat/tyne#1398).

const Size _phoneOnItsSide = Size(844, 390);

const List<(String, Size)> _screens = <(String, Size)>[
  ('a phone', callPhone),
  ('a phone on its side', _phoneOnItsSide),
  ('a tablet', Size(1180, 820)),
];

void main() {
  setUpCallPages();

  for (final (String name, Size size) in _screens) {
    for (final VoiceCallLayoutMode mode in VoiceCallLayoutMode.values) {
      testWidgets('leaves for the corner and comes back, drawn once at every '
          'moment, on $name (${mode.name})', (WidgetTester tester) async {
        final CallPage call = await pumpCallPage(
          tester,
          size: size,
          mode: mode,
        );
        final Rect tile = _ownPicture(tester);
        expect(_cornerPicture, findsNothing);

        await tester.tap(_minimize);
        await tester.pump();
        expect(_near(_ownPicture(tester), tile), isTrue);
        await _eachFrame(tester, () {
          expect(picturesOf(tester, callMe), hasLength(1));
        });
        final Rect corner = _ownPicture(tester);
        expect(corner, tester.getRect(_cornerPicture));
        expect(corner.size, const Size.square(ForkOwnCameraCorner.extent));
        expect(corner.right, closeTo(size.width, 9));
        expect(call.shown, isFalse);
        expect(_minimize, findsNothing);

        await tester.tap(_restore);
        await tester.pump();
        expect(_near(_ownPicture(tester), corner), isTrue);
        await _eachFrame(tester, () {
          expect(picturesOf(tester, callMe), hasLength(1));
        });
        expect(_cornerPicture, findsNothing);
        expect(_ownPicture(tester), tile);
        expect(call.shown, isTrue);
        expect(_minimize, findsOneWidget);

        await endCallPage(tester);
      });
    }
  }

  testWidgets('is on its way between the two places', (
    WidgetTester tester,
  ) async {
    await pumpCallPage(tester);
    final Rect tile = _ownPicture(tester);
    await tester.tap(_minimize);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final Rect half = _ownPicture(tester);
    await tester.pump(const Duration(milliseconds: 400));
    final Rect corner = _ownPicture(tester);
    expect(half.width, inExclusiveRange(corner.width, tile.width));
    expect(half.center.dy, inExclusiveRange(tile.center.dy, corner.center.dy));
    await endCallPage(tester);
  });

  testWidgets('ends where the last press sends it', (
    WidgetTester tester,
  ) async {
    final CallPage call = await pumpCallPage(tester);
    final Rect tile = _ownPicture(tester);
    const Duration underway = Duration(milliseconds: 60);

    for (final bool shown in <bool>[false, true, false]) {
      call.show(value: shown);
      await tester.pump();
      await tester.pump(underway);
      expect(picturesOf(tester, callMe), hasLength(1));
    }
    await tester.pump(const Duration(milliseconds: 400));
    expect(_cornerPicture, findsOneWidget);
    expect(_ownPicture(tester), tester.getRect(_cornerPicture));
    expect(_ownPicture(tester).width, ForkOwnCameraCorner.extent);

    for (final bool shown in <bool>[true, false, true]) {
      call.show(value: shown);
      await tester.pump();
      await tester.pump(underway);
      expect(picturesOf(tester, callMe), hasLength(1));
    }
    await tester.pump(const Duration(milliseconds: 400));
    expect(_cornerPicture, findsNothing);
    expect(_ownPicture(tester), tile);
    await endCallPage(tester);
  });

  testWidgets('with reduced motion it is there at once, both ways', (
    WidgetTester tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpCallPage(tester);
    final Rect tile = _ownPicture(tester);

    await tester.tap(_minimize);
    await tester.pump();
    expect(_ownPicture(tester).width, ForkOwnCameraCorner.extent);

    await tester.tap(_restore);
    await tester.pump();
    expect(_cornerPicture, findsNothing);
    expect(_ownPicture(tester), tile);
    await endCallPage(tester);
  });

  testWidgets('stays above the controls, and when they fade', (
    WidgetTester tester,
  ) async {
    final CallPage call = await pumpCallPage(tester);
    await tester.tap(_minimize);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    final double controlsTop =
        callPhone.height -
        voiceChannelControlMorphingHeaderHeight() -
        kVoiceControlBarVerticalPadding * 2;
    expect(_ownPicture(tester).bottom, lessThanOrEqualTo(controlsTop));

    call.container.read(voiceCallOverlayProvider.notifier).hide();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(_ownPicture(tester).bottom, closeTo(callPhone.height, 9));
    await tester.tap(_restore);
    await _settle(tester);
    expect(call.shown, isTrue);
    await endCallPage(tester);
  });

  testWidgets('on a phone on its side the small tiles are below the header, '
      'and at the top once it fades', (WidgetTester tester) async {
    final CallPage call = await pumpCallPage(
      tester,
      size: _phoneOnItsSide,
      friends: const <String>['robin', 'ash', 'sage'],
    );
    final double header = tester.getRect(find.byType(ChannelHeader)).bottom;
    final Rect big = picturesOf(tester, 'robin').single;
    expect(_ownPicture(tester).width, lessThan(big.width));
    expect(_ownPicture(tester).top, greaterThanOrEqualTo(header));

    call.container.read(voiceCallOverlayProvider.notifier).hide();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(_ownPicture(tester).top, lessThan(header));
    await endCallPage(tester);
  });

  for (final (String name, Size size, int most) in <(String, Size, int)>[
    ('a phone', callPhone, 5),
    ('a small phone', const Size(360, 640), 5),
    ('a phone on its side', _phoneOnItsSide, 5),
    ('an unfolded phone', const Size(700, 800), 9),
    ('a tablet', const Size(1180, 820), 9),
  ]) {
    // With the camera off the buttons are at the very bottom of the tile.
    for (final bool camera in <bool>[true, false]) {
      testWidgets('covers no button of the others on $name, with their '
          '${camera ? 'cameras on' : 'cameras off'}', (
        WidgetTester tester,
      ) async {
        final List<String> friends = <String>[
          for (int i = 0; i < most; i++) 'friend-$i',
        ];
        final CallPage call =
            await pumpCallPage(tester, size: size, friends: friends)
              ..keepControls();
        for (final String friend in friends) {
          call.setVoice(callVoice(friend, camera: camera));
        }
        await tester.pump();
        await tester.tap(_minimize);
        for (final VoiceCallLayoutMode mode in VoiceCallLayoutMode.values) {
          call.container.read(voiceCallLayoutProvider.notifier).setMode(mode);
          for (int count = most; count > 0; count--) {
            call.setFriends(friends.sublist(0, count));
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 400));
            await tester.pump(const Duration(milliseconds: 400));
            final Rect picture = tester.getRect(_cornerPicture);
            final List<Rect> buttons = rectsOf(
              tester,
              find.byType(VoiceTouchTileButton),
            );
            expect(buttons, isNotEmpty);
            expect(
              buttons.where(picture.overlaps),
              isEmpty,
              reason: '$count friends, ${mode.name}',
            );
          }
        }
        call.keepControls(value: false);
        await endCallPage(tester);
      });
    }
  }

  testWidgets('can be minimized on a tile lower than its buttons', (
    WidgetTester tester,
  ) async {
    final CallPage call = await pumpCallPage(
      tester,
      size: const Size(1180, 820),
      friends: const <String>['robin', 'ash', 'sage', 'wren'],
    );
    final Rect tile = tester.getRect(
      find.ancestor(of: _minimize, matching: find.byType(VoiceTouchTile)),
    );
    expect(tile.height, lessThan(VoiceTouchTileButton.extent * 2 + 16));
    expect(tester.getRect(_minimize).top, greaterThanOrEqualTo(tile.top));
    await tester.tap(_minimize);
    await tester.pump();
    expect(call.shown, isFalse);
    await endCallPage(tester);
  });

  testWidgets('is as bright beside the controls as without them', (
    WidgetTester tester,
  ) async {
    await pumpCallPage(tester, size: _phoneOnItsSide);
    bool shaded(Offset at) {
      final RenderClipPath shade = tester.renderObject(
        find
            .descendant(
              of: find.byType(ForkOwnCameraShade),
              matching: find.byType(ClipPath),
            )
            .first,
      );
      final CustomClipper<Path>? clip = shade.clipper;
      return clip == null ||
          clip.getClip(shade.size).contains(shade.globalToLocal(at));
    }

    final Offset corner = _phoneOnItsSide.bottomRight(const Offset(-32, -32));
    expect(shaded(corner), isTrue);
    await tester.tap(_minimize);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final Rect picture = _ownPicture(tester);
    expect(picture.center, corner);
    expect(shaded(corner), isFalse);
    expect(shaded(picture.centerLeft - const Offset(1, 0)), isTrue);
    await endCallPage(tester);
  });

  testWidgets('stays in the corner while the camera is off', (
    WidgetTester tester,
  ) async {
    final CallPage call = await pumpCallPage(tester);
    await tester.tap(_minimize);
    await tester.pump(const Duration(milliseconds: 400));
    call.setVoice(callVoice(callMe, camera: false));
    await tester.pump(const Duration(milliseconds: 400));
    expect(picturesOf(tester, callMe), hasLength(1));

    await tester.tap(_restore);
    await _settle(tester);
    expect(_cornerPicture, findsNothing);
    expect(picturesOf(tester, callMe), hasLength(1));
    expect(_minimize, findsOneWidget);
    await endCallPage(tester);
  });

  testWidgets('comes back while everybody else is gone', (
    WidgetTester tester,
  ) async {
    final CallPage call = await pumpCallPage(tester);
    await tester.tap(_minimize);
    await tester.pump(const Duration(milliseconds: 400));

    call.setFriends(const <String>[]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(_cornerPicture, findsNothing);
    expect(_ownPicture(tester).width, greaterThan(300));
    expect(_minimize, findsNothing);

    call.setFriends(const <String>['friend']);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(_cornerPicture, findsOneWidget);
    expect(_ownPicture(tester).width, ForkOwnCameraCorner.extent);
    await endCallPage(tester);
  });

  testWidgets('has one button, on the own picture, and none alone', (
    WidgetTester tester,
  ) async {
    final CallPage call = await pumpCallPage(tester);
    expect(_minimize, findsOneWidget);
    expect(tester.getRect(_minimize).overlaps(_ownPicture(tester)), isTrue);

    call.setFriends(const <String>[]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(_minimize, findsNothing);
    await endCallPage(tester);
  });

  for (final (String name, Size size) in _screens) {
    for (final VoiceCallLayoutMode mode in VoiceCallLayoutMode.values) {
      testWidgets('can be minimized while the camera is off, on $name '
          '(${mode.name})', (WidgetTester tester) async {
        final CallPage call = await pumpCallPage(
          tester,
          size: size,
          mode: mode,
          friends: const <String>['robin', 'ash'],
        );
        final Rect withCamera = tester.getRect(_minimize);
        call.setVoice(callVoice(callMe, camera: false));
        await tester.pump();
        expect(tester.getRect(_minimize), withCamera);

        final Rect tile = _ownPicture(tester);
        await tester.tap(_minimize);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(_ownPicture(tester), tester.getRect(_cornerPicture));
        expect(_ownPicture(tester).width, ForkOwnCameraCorner.extent);

        await tester.tap(_restore);
        await _settle(tester);
        expect(_cornerPicture, findsNothing);
        expect(_ownPicture(tester), tile);
        await endCallPage(tester);
      });
    }
  }

  testWidgets('goes to the left corner in a right-to-left language', (
    WidgetTester tester,
  ) async {
    await pumpCallPage(tester, direction: TextDirection.rtl);
    await tester.tap(_minimize);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(_ownPicture(tester).left, closeTo(0, 9));
    await endCallPage(tester);
  });

  testWidgets('a screen reader hears what both buttons do', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    final CallPage call = await pumpCallPage(tester);
    await tester.tap(find.bySemanticsLabel('Minimize my own picture'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(call.shown, isFalse);
    await tester.tap(find.bySemanticsLabel('Show my own picture'));
    await _settle(tester);
    expect(call.shown, isTrue);
    await endCallPage(tester);
    semantics.dispose();
  });
}

bool _near(Rect a, Rect b) =>
    (a.center - b.center).distance < 1 && (a.width - b.width).abs() < 1;

Future<void> _eachFrame(WidgetTester tester, VoidCallback check) async {
  check();
  for (int frame = 0; frame < 30; frame++) {
    await tester.pump(const Duration(milliseconds: 16));
    check();
  }
}

Finder get _minimize => find.descendant(
  of: find.byType(ForkOwnCameraMinimizeButton),
  matching: find.byType(VoiceTouchTileButton),
);

Finder get _cornerPicture => find.descendant(
  of: find.byType(ForkOwnCameraCorner),
  matching: find.byType(VoiceParticipantMediaTile),
);

Finder get _restore => find.descendant(
  of: find.byType(ForkOwnCameraCorner),
  matching: find.byType(InkWell),
);

Rect _ownPicture(WidgetTester tester) => picturesOf(tester, callMe).single;

/// The way back starts one frame after the press, once the tile has its place.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}
