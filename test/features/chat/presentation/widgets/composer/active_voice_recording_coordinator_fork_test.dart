import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/composer/voice_message_recording_controller.dart';
import 'package:fluxer_app/material_ui.dart';

// Fork: the attachment panel's voice button starts recording in the composer
// the coordinator names. A server switch builds composers for the new channel
// in the page fading in and in the page fading out; the outgoing one
// registered last and its dispose cleared a single slot, so the button did
// nothing (tyne-chat/tyne#1047).

class _FakeController implements VoiceMessageRecordingController {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

ActiveVoiceRecordingTarget _target({bool Function()? isOnScreen}) =>
    ActiveVoiceRecordingTarget(
      controller: _FakeController(),
      startLockedRecording: () async {},
      isOnScreen: isOnScreen,
    );

/// Registers a target whose on-screen check is the composer's own:
/// `ModalRoute.isCurrentOf`.
class _Composer extends StatefulWidget {
  const _Composer({
    required this.coordinator,
    required this.onTarget,
    super.key,
  });

  final ActiveVoiceRecordingCoordinator coordinator;
  final ValueChanged<ActiveVoiceRecordingTarget> onTarget;

  @override
  State<_Composer> createState() => _ComposerState();
}

class _ComposerState extends State<_Composer> {
  late final ActiveVoiceRecordingTarget _target = ActiveVoiceRecordingTarget(
    controller: _FakeController(),
    startLockedRecording: () async {},
    isOnScreen: () => mounted && (ModalRoute.isCurrentOf(context) ?? true),
  );

  @override
  void initState() {
    super.initState();
    widget.onTarget(_target);
  }

  /// Registers again, as a composer re-keyed for a new channel does.
  void registerAgain() => widget.coordinator.register(_target);

  @override
  void dispose() {
    widget.coordinator.unregister(_target);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

void main() {
  group('ActiveVoiceRecordingCoordinator (tyne-chat/tyne#1047)', () {
    test('a composer that goes away leaves the earlier one as the target', () {
      final ActiveVoiceRecordingCoordinator coordinator =
          ActiveVoiceRecordingCoordinator();
      final ActiveVoiceRecordingTarget onScreen = _target();
      final ActiveVoiceRecordingTarget outgoing = _target();

      coordinator
        ..register(onScreen)
        ..register(outgoing)
        ..unregister(outgoing);

      expect(coordinator.target, same(onScreen));
    });

    test('the newest composer on screen wins over a newer one off screen', () {
      final ActiveVoiceRecordingCoordinator coordinator =
          ActiveVoiceRecordingCoordinator();
      final ActiveVoiceRecordingTarget onScreen = _target(
        isOnScreen: () => true,
      );
      final ActiveVoiceRecordingTarget offScreen = _target(
        isOnScreen: () => false,
      );

      coordinator
        ..register(onScreen)
        ..register(offScreen);

      expect(coordinator.target, same(onScreen));
    });

    test('with nothing on screen the newest registered is the target', () {
      final ActiveVoiceRecordingCoordinator coordinator =
          ActiveVoiceRecordingCoordinator();
      final ActiveVoiceRecordingTarget older = _target(isOnScreen: () => false);
      final ActiveVoiceRecordingTarget newer = _target(isOnScreen: () => false);

      coordinator
        ..register(older)
        ..register(newer);

      expect(coordinator.target, same(newer));
      coordinator
        ..unregister(newer)
        ..unregister(older);
      expect(coordinator.target, isNull);
    });

    test('registering again moves a composer to the top, once', () {
      final ActiveVoiceRecordingCoordinator coordinator =
          ActiveVoiceRecordingCoordinator();
      final ActiveVoiceRecordingTarget first = _target();
      final ActiveVoiceRecordingTarget second = _target();

      coordinator
        ..register(first)
        ..register(second)
        ..register(first);
      expect(coordinator.target, same(first));

      coordinator.unregister(first);
      expect(coordinator.target, same(second));
    });

    testWidgets(
      'a page fading out that registered last neither wins nor clears the '
      'one on screen when it goes',
      (WidgetTester tester) async {
        final ActiveVoiceRecordingCoordinator coordinator =
            ActiveVoiceRecordingCoordinator();
        final GlobalKey<NavigatorState> navigator = GlobalKey<NavigatorState>();
        final GlobalKey<_ComposerState> outgoingKey =
            GlobalKey<_ComposerState>();
        ActiveVoiceRecordingTarget? incoming;

        await tester.pumpWidget(
          MaterialApp(
            navigatorKey: navigator,
            home: _Composer(
              key: outgoingKey,
              coordinator: coordinator,
              onTarget: coordinator.register,
            ),
          ),
        );

        // The new server's page is pushed over the old one.
        navigator.currentState!.push(
          MaterialPageRoute<void>(
            builder: (_) => _Composer(
              coordinator: coordinator,
              onTarget: (ActiveVoiceRecordingTarget target) {
                incoming = target;
                coordinator.register(target);
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        // The old page's composer is rebuilt for the new channel after the
        // new page's, so it registers last.
        outgoingKey.currentState!.registerAgain();
        expect(coordinator.target, same(incoming));

        // The old page goes away.
        navigator.currentState!.removeRoute(
          ModalRoute.of(outgoingKey.currentContext!)!,
        );
        await tester.pumpAndSettle();
        expect(outgoingKey.currentState, isNull);
        expect(coordinator.target, same(incoming));
      },
    );
  });
}
