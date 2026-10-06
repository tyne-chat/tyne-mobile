import 'package:fluxer_app/features/quick_switcher/data/ranked_candidates.dart';
import 'package:fluxer_app/features/quick_switcher/domain/build_input.dart';
import 'package:fluxer_app/features/quick_switcher/domain/candidate.dart';
import 'package:fluxer_app/features/quick_switcher/domain/candidate_sets.dart';
import 'package:fluxer_app/features/quick_switcher/domain/ranked_candidate.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';

// Tyne (tyne-chat/tyne#441): personal notes in the quick switcher, as a person
// at the current user's id (the notes channel has that id). Upstream leaves
// them out of its people, its recents and its search.

/// Personal notes as a person; `isPersonalNotes` gives them the notes icon and
/// opens them through the notes channel.
QuickSwitcherUserCandidate forkPersonalNotesCandidate({
  required String userId,
  required FluxerLocalizations l10n,
}) => QuickSwitcherUserCandidate(
  isPersonalNotes: true,
  id: userId,
  title: l10n.personalNotesTitle,
  userId: userId,
  dmChannelId: userId,
);

/// [users] with personal notes first while the instance allows direct
/// messages. The notes may have no conversation row until first opened, so
/// they come from the signed-in user, not from the conversations.
List<QuickSwitcherUserCandidate> forkWithPersonalNotes(
  List<QuickSwitcherUserCandidate> users,
  QuickSwitcherBuildInput input,
) {
  final String? currentUserId = input.currentUserId;
  if (input.directMessagesDisabled ||
      currentUserId == null ||
      currentUserId.isEmpty) {
    return users;
  }
  return <QuickSwitcherUserCandidate>[
    forkPersonalNotesCandidate(userId: currentUserId, l10n: input.l10n),
    ...users,
  ];
}

/// Personal notes matching [search] by their title. Upstream's people search
/// leaves the current user out, so they are ranked here as upstream ranks its
/// navigation entries (Home, Favorites).
List<QuickSwitcherRankedCandidate> forkPersonalNotesMatches(
  String search,
  QuickSwitcherCandidateSets sets,
  int limit,
) => scoreNavigationCandidates(search, <QuickSwitcherCandidate>[
  for (final QuickSwitcherUserCandidate user in sets.users)
    if (user.isPersonalNotes) user,
], limit);
