// Fork: personal notes in the quick switcher's recents and search
// (tyne-chat/tyne#441).
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/features/channels/domain/channel.dart';
import 'package:fluxer_app/features/dm/domain/dm_conversation.dart';
import 'package:fluxer_app/features/guilds/domain/guild.dart';
import 'package:fluxer_app/features/quick_switcher/data/candidate_builder.dart';
import 'package:fluxer_app/features/quick_switcher/data/channel_resolver.dart';
import 'package:fluxer_app/features/quick_switcher/data/general_results.dart';
import 'package:fluxer_app/features/quick_switcher/domain/build_input.dart';
import 'package:fluxer_app/features/quick_switcher/domain/candidate_sets.dart';
import 'package:fluxer_app/features/quick_switcher/domain/result.dart';

import '../../../helpers/test_l10n.dart';
import '../quick_switcher_fixtures.dart';

QuickSwitcherCandidateSets _sets({bool directMessagesDisabled = false}) =>
    buildQuickSwitcherCandidateSets(
      QuickSwitcherBuildInput(
        l10n: testL10n,
        currentUserId: '1',
        conversations: const <DmConversation>[],
        friends: const [],
        guildChannels: const <Channel>[],
        guilds: const <Guild>[],
        guildMembers: const [],
        hasFavorites: false,
        directMessagesDisabled: directMessagesDisabled,
      ),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('QuickSwitcherChannelResolver', () {
    test('resolves a recent personal notes visit', () {
      final FluxerLocalizations l10n = testL10n;
      final QuickSwitcherResult? result = QuickSwitcherChannelResolver(
        l10n: l10n,
        guildChannelsById: const <String, Channel>{},
        conversationsById: <String, DmConversation>{
          '1': DmConversation(
            id: '1',
            type: ChannelType.dmPersonalNotes.wireValue,
            recipientId: '1',
            recipientName: '',
            lastMessage: '',
            lastMessageTime: DateTime(2026),
          ),
        },
        guildsById: const <String, Guild>{},
      ).resultForChannelId('1');

      expect(result, isA<QuickSwitcherUserResult>());
      final QuickSwitcherUserResult userResult =
          result! as QuickSwitcherUserResult;
      expect(userResult.isPersonalNotes, isTrue);
      expect(userResult.title, l10n.personalNotesTitle);
      expect(userResult.dmChannelId, '1');
    });
  });

  group('buildQuickSwitcherCandidateSets', () {
    test('includes personal notes without a local conversation row', () {
      final QuickSwitcherCandidateSets sets = _sets();

      expect(sets.users, hasLength(1));
      expect(sets.users.single.isPersonalNotes, isTrue);
      expect(sets.users.single.dmChannelId, '1');
    });

    test('omits personal notes when direct messages are disabled', () {
      expect(_sets(directMessagesDisabled: true).users, isEmpty);
    });
  });

  group('generateQuickSwitcherGeneralResults', () {
    test('finds personal notes once, though they are the current user', () {
      final List<QuickSwitcherResult> results =
          generateQuickSwitcherGeneralResults(
            search: 'notes',
            context: testSearchContext(_sets()),
            l10n: testL10n,
          );

      expect(results, hasLength(1));
      final QuickSwitcherUserResult result =
          results.single as QuickSwitcherUserResult;
      expect(result.title, testL10n.personalNotesTitle);
      expect(result.isPersonalNotes, isTrue);
    });
  });
}
