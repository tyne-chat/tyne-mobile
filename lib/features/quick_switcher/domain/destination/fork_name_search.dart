import 'dart:math' as math;

import 'package:fluxer_app/shared/utils/search_text_matching.dart';

// Tyne (tyne-chat/tyne#1248): channel and server names often start with an
// emoji or a symbol ("💬 lounge", "#general"). Upstream scores a name as it
// is, so "lounge" finds "💬 Lounge" only as a match somewhere inside it. These
// score the name both as it is and from its first letter or digit on, and keep
// the better score: "💬 Lounge" then ranks as a channel named "Lounge" would,
// frecency and visit weights included.

final RegExp _kFirstLetterOrDigit = RegExp(r'[\p{L}\p{N}]', unicode: true);

/// [loweredName] from its first letter or digit on, or null when it starts
/// with one or has none.
String? forkNameFromFirstLetter(String loweredName) {
  final Match? first = _kFirstLetterOrDigit.firstMatch(loweredName);
  if (first == null || first.start == 0) {
    return null;
  }
  return loweredName.substring(first.start);
}

/// [consumeBestSearchTerm] for a channel's name: takes away the term that the
/// better-scoring form of the name matched.
int forkConsumeBestNameTerm(
  String loweredName,
  List<SearchTerm> terms, {
  required bool fuzzy,
}) {
  final String? fromLetter = forkNameFromFirstLetter(loweredName);
  if (fromLetter == null) {
    return consumeBestSearchTerm(loweredName, terms, fuzzy: fuzzy);
  }
  final List<SearchTerm> asIsTerms = List<SearchTerm>.of(terms);
  final int asIs = consumeBestSearchTerm(loweredName, asIsTerms, fuzzy: fuzzy);
  final List<SearchTerm> fromLetterTerms = List<SearchTerm>.of(terms);
  final int fromLetterScore = consumeBestSearchTerm(
    fromLetter,
    fromLetterTerms,
    fuzzy: fuzzy,
  );
  terms
    ..clear()
    ..addAll(fromLetterScore > asIs ? fromLetterTerms : asIsTerms);
  return math.max(asIs, fromLetterScore);
}

/// [scoreSearchTerm] for a server's name.
int forkScoreNameTerm(String loweredName, SearchTerm term) {
  final int asIs = scoreSearchTerm(loweredName, term);
  final String? fromLetter = forkNameFromFirstLetter(loweredName);
  return fromLetter == null
      ? asIs
      : math.max(asIs, scoreSearchTerm(fromLetter, term));
}
