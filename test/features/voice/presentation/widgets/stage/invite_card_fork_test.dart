import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/voice/domain/stage_role.dart';
import 'package:fluxer_app/features/voice/domain/stage_session_role.dart';
import 'package:fluxer_app/features/voice/presentation/widgets/stage/invite_card.dart';
import 'package:fluxer_app/features/voice/providers/stage_invite_dismissal_provider.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../../helpers/stage_widget_test_harness.dart';

// Fork: under Reduced Motion the invite card's AnimatedSize ran with
// Duration.zero, which re-dirties RenderAnimatedSize inside its own
// performLayout when an invite appears or goes away (tyne-chat/tyne#1098,
// the bug class of tyne-chat/tyne#944).

class _Invite extends Notifier<StageSessionRole?> {
  @override
  StageSessionRole? build() => null;

  StageSessionRole? get invite => state;

  set invite(StageSessionRole? value) => state = value;
}

final NotifierProvider<_Invite, StageSessionRole?> _inviteProvider =
    NotifierProvider<_Invite, StageSessionRole?>(_Invite.new);

void main() {
  testWidgets(
    'an invite appearing and going away under Reduced Motion lays out without an error',
    (WidgetTester tester) async {
      useStageTestView(tester);
      await pumpStageTestWidget(
        tester,
        role: StageRole.audience,
        overrides: <Override>[
          stageSpeakerInviteProvider.overrideWith(
            (Ref ref) => ref.watch(_inviteProvider),
          ),
        ],
        child: const Align(
          alignment: Alignment.topCenter,
          child: VoiceStageInviteCard(),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byIcon(PhosphorIconsFill.microphone), findsNothing);

      final ProviderContainer container = ProviderScope.containerOf(
        tester.element(find.byType(VoiceStageInviteCard)),
      );
      container.read(_inviteProvider.notifier).invite = (
        guildId: 'g1',
        channelId: 'c1',
        role: StageRole.invited,
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(milliseconds: 16));
      expect(tester.takeException(), isNull);
      expect(find.byIcon(PhosphorIconsFill.microphone), findsOneWidget);

      container.read(_inviteProvider.notifier).invite = null;
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(milliseconds: 16));
      expect(tester.takeException(), isNull);
      expect(find.byIcon(PhosphorIconsFill.microphone), findsNothing);
    },
  );
}
