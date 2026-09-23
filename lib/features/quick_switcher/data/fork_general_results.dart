import 'package:fluxer_app/features/quick_switcher/data/ranked_candidates.dart';
import 'package:fluxer_app/features/quick_switcher/domain/ranked_candidate.dart';

/// Tyne (tyne-chat/tyne#1248): each category is searched up to
/// [kQuickSwitcherModeLimit] (see [kQuickSwitcherCategoryLimit]), so the
/// merged list ranks every match together instead of the best five of each.
/// This sorts it as upstream does and keeps the best [kQuickSwitcherModeLimit].
List<QuickSwitcherRankedCandidate> forkSortAndTrimRanked(
  List<QuickSwitcherRankedCandidate> merged,
) {
  final List<QuickSwitcherRankedCandidate> sorted = sortRankedCandidates(
    merged,
  );
  return sorted.length <= kQuickSwitcherModeLimit
      ? sorted
      : sorted.sublist(0, kQuickSwitcherModeLimit);
}
