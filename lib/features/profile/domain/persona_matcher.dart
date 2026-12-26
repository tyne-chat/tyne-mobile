// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:math';

import 'package:fluxer_app/features/profile/domain/persona.dart';
import 'package:fluxer_app/shared/utils/emoji/emoji_registry.dart';
import 'package:fluxer_app/shared/utils/emoji/emoji_utils.dart';

/// One character of a text. An emoji is one, however it is written.
///
/// The message boxes write emoji differently: this app's picker writes
/// `:dragon:`, a keyboard writes 🐉, and the web turns a typed `:dragon:` into
/// 🐉. Read as one character they all match the same tag. `plain` is what it
/// is compared by: 🐉 for `:dragon:`, and itself for anything but an emoji.
typedef _Character = ({String written, String plain});

final RegExp _emojiNamePattern = RegExp(
  r':([\p{L}\p{N}_+~.-]+)(::skin-tone-[1-5])?:',
  unicode: true,
);

/// An emoji without its variation selectors, which only ask for the coloured
/// picture.
String _bareEmoji(String emoji) => emoji.replaceAll('\uFE0F', '');

/// What an emoji can go on with: a joiner, a variation selector, a keycap, a
/// skin tone, half a flag, a flag's tag.
final RegExp _emojiGoesOnPattern = RegExp(
  r'^[\u200D\uFE0F\u20E3\u{1F3FB}-\u{1F3FF}\u{1F1E6}-\u{1F1FF}\u{E0020}-\u{E007F}]$',
  unicode: true,
);

/// In UTF-16 units, and more than any emoji has: 👩🏿‍❤️‍💋‍👨🏻 has 15.
const int _longestEmoji = 32;

/// The names of every emoji, by the emoji without its variation selectors.
///
/// Built once from the registry's table, which is loaded once.
final Expando<Map<String, List<String>>> _namesByTable =
    Expando<Map<String, List<String>>>();

Map<String, List<String>> _emojiNames() {
  final List<EmojiEntry> table = EmojiRegistry.allEmojis;
  if (table.isEmpty) {
    return const <String, List<String>>{};
  }
  return _namesByTable[table] ??= <String, List<String>>{
    for (final (int index, String tone) in kSkinToneSurrogates.indexed)
      tone: <String>['skin-tone-${index + 1}'],
    for (final EmojiEntry entry in table) ...<String, List<String>>{
      for (final (int index, String toned) in entry.skinSurrogates.indexed)
        _bareEmoji(toned): <String>[
          if (index < kSkinToneSurrogates.length)
            for (final String name in entry.names)
              '$name::skin-tone-${index + 1}',
        ],
      _bareEmoji(entry.surrogates): entry.names,
    },
  };
}

/// Where the longest emoji that stands at [start] ends, or [start] when none
/// does.
int _endOfEmoji(String text, int start) {
  final Map<String, List<String>> names = _emojiNames();
  final String ahead = text.substring(
    start,
    min(start + _longestEmoji, text.length),
  );
  int end = start;
  int at = start;
  String bare = '';
  for (final int rune in ahead.runes) {
    final String sign = String.fromCharCode(rune);
    final bool goesOn = bare.isEmpty
        ? sign != '\uFE0F'
        : bare.endsWith('\u200D') || _emojiGoesOnPattern.hasMatch(sign);
    if (!goesOn) {
      break;
    }
    at += sign.length;
    if (sign != '\uFE0F') {
      bare += sign;
    }
    if (names.containsKey(bare)) {
      end = at;
    }
  }
  return end;
}

/// The emoji whose name stands at [start], or null.
_Character? _namedEmojiAt(String text, int start) {
  final Match? match = _emojiNamePattern.matchAsPrefix(text, start);
  if (match == null) {
    return null;
  }
  final String name = match[1]!;
  for (final String named in <String>['$name${match[2] ?? ''}', name]) {
    final String? emoji = EmojiRegistry.resolveSync(named);
    if (emoji != null) {
      return (written: ':$named:', plain: _bareEmoji(emoji));
    }
  }
  return null;
}

_Character _characterAt(String text, int start) {
  final _Character? named = text[start] == ':'
      ? _namedEmojiAt(text, start)
      : null;
  if (named != null) {
    return named;
  }
  final int end = _endOfEmoji(text, start);
  if (end > start) {
    final String written = text.substring(start, end);
    return (written: written, plain: _bareEmoji(written));
  }
  final String sign = String.fromCharCode(
    text.substring(start, min(start + 2, text.length)).runes.first,
  );
  return (written: sign, plain: sign);
}

List<_Character> _readCharacters(String text) {
  final List<_Character> characters = <_Character>[];
  int at = 0;
  while (at < text.length) {
    characters.add(_characterAt(text, at));
    at += characters.last.written.length;
  }
  return characters;
}

List<_Character> _trimCharacters(List<_Character> text) {
  int start = 0;
  int end = text.length;
  while (start < end && text[start].written.trim().isEmpty) {
    start++;
  }
  while (end > start && text[end - 1].written.trim().isEmpty) {
    end--;
  }
  return text.sublist(start, end);
}

bool _standsAt(List<_Character> text, List<_Character> side, int start) {
  if (start < 0 || start + side.length > text.length) {
    return false;
  }
  for (int i = 0; i < side.length; i++) {
    if (text[start + i].plain != side[i].plain) {
      return false;
    }
  }
  return true;
}

bool _isBetween(
  List<_Character> text,
  List<_Character> prefix,
  List<_Character> suffix,
) =>
    _standsAt(text, prefix, 0) &&
    _standsAt(text, suffix, text.length - suffix.length);

class MatchResult {
  const MatchResult({
    required this.matched,
    required this.strippedContent,
    this.persona,
    this.wasEscaped = false,
    this.clearedLatch = false,
    this.isFromTag = false,
  });

  final bool matched;
  final String strippedContent;
  final Persona? persona;
  final bool wasEscaped;
  final bool clearedLatch;
  final bool isFromTag;
}

class PreviewResult {
  const PreviewResult({this.persona, this.isFromTag = false});

  final Persona? persona;
  final bool isFromTag;
}

class _CandidateMatch {
  const _CandidateMatch({
    required this.persona,
    required this.prefixLen,
    required this.suffixLen,
    required this.named,
    required this.innerContent,
  });

  final Persona persona;
  final int prefixLen;
  final int suffixLen;

  /// The tag was saved with the name of an emoji in it, not the emoji itself.
  final bool named;
  final String innerContent;

  int get totalLen => prefixLen + suffixLen;
}

/// What a message without spaces around it says besides the tag, or null when
/// the tag is not at its ends. A tag with nothing else only counts if [bareOk].
String? _contentBesideTag(
  List<_Character> body,
  bool bareOk,
  List<_Character> prefix,
  List<_Character> suffix,
) {
  // One `-` is not both halves of `-…-` (tyne-chat/tyne#1388).
  if (!_isBetween(body, prefix, suffix) ||
      prefix.length + suffix.length > body.length) {
    return null;
  }
  final List<_Character> inner = _trimCharacters(
    body.sublist(prefix.length, body.length - suffix.length),
  );
  return inner.isEmpty && !bareOk
      ? null
      : inner.map((_Character character) => character.written).join();
}

_CandidateMatch? _tagCandidate(
  List<_Character> body,
  bool bareOk,
  Persona persona,
  PersonaTag tag,
) {
  // Spaces at a tag's ends do not count, as for the server (tyne-chat/tyne#1387).
  final List<_Character> prefix = _trimCharacters(
    _readCharacters(tag.prefix ?? ''),
  );
  final List<_Character> suffix = _trimCharacters(
    _readCharacters(tag.suffix ?? ''),
  );
  if (prefix.isEmpty && suffix.isEmpty) {
    return null;
  }
  final String? inner = _contentBesideTag(body, bareOk, prefix, suffix);
  if (inner == null) {
    return null;
  }
  return _CandidateMatch(
    persona: persona,
    prefixLen: prefix.length,
    suffixLen: suffix.length,
    named: prefix
        .followedBy(suffix)
        .any(
          (_Character character) =>
              character.written.length > 1 && character.written.startsWith(':'),
        ),
    innerContent: inner,
  );
}

/// Ids are numbers that grow with time: the shorter one is the older.
int _compareIds(String a, String b) =>
    a.length != b.length ? a.length.compareTo(b.length) : a.compareTo(b);

/// The better claim first: the longer tag, then the longer prefix, then a tag
/// saved with the emoji itself rather than its name, then the older persona.
/// Nothing is left to the order of the list (tyne-chat/tyne#1386).
int _compareCandidates(_CandidateMatch a, _CandidateMatch b) {
  final int total = b.totalLen.compareTo(a.totalLen);
  if (total != 0) {
    return total;
  }
  final int prefix = b.prefixLen.compareTo(a.prefixLen);
  if (prefix != 0) {
    return prefix;
  }
  if (a.named != b.named) {
    return a.named ? 1 : -1;
  }
  return _compareIds(a.persona.id, b.persona.id);
}

/// Who a message goes out as, and its text without the tag.
///
/// The same function as `matchPersona` in the server repository's
/// `PersonaMatcher.ts`. Both must match the table of cases that their model in
/// Lean writes (`fluxer_common/js/fluxer-schema/formal/README.md` there):
/// change the three together.
MatchResult matchPersona(
  String text,
  List<Persona> personas,
  String? activeLatchedPersonaId, {
  required bool hasAttachments,
  bool allowEmptyContent = false,
}) {
  // The apps send a message without the spaces around it, but show who it goes
  // out as while it is typed: here the spaces do not count, so both get one
  // answer (tyne-chat/tyne#1395). Text without a tag is given back as it came.
  final String body = text.trim();
  Persona? latchedPersona;
  if (activeLatchedPersonaId != null && activeLatchedPersonaId.isNotEmpty) {
    for (final p in personas) {
      if (p.id == activeLatchedPersonaId) {
        latchedPersona = p;
        break;
      }
    }
  }

  // Escape slashes and the unlatch command only mean something while a persona
  // is latched, as in the web's matcher (PersonaMatcher.ts). Without one, a
  // leading backslash is the message's own text and is sent as typed
  // (tyne-chat/tyne#158, audit F2-1).
  if (latchedPersona != null) {
    // Check double backslash: "\\ [message]" sends as root account and CLEARS latch, "\\" alone only clears it
    if (body.startsWith(r'\\')) {
      final rawRest = body.substring(2);
      final stripped = rawRest.startsWith(' ') ? rawRest.substring(1) : rawRest;
      return MatchResult(
        matched: false,
        strippedContent: stripped,
        clearedLatch: true,
        wasEscaped: true,
      );
    }

    // Check single backslash: "\ [message]" escapes persona tag matching and suppresses latch
    if (body.startsWith(r'\')) {
      final rawRest = body.substring(1);
      final stripped = rawRest.startsWith(' ') ? rawRest.substring(1) : rawRest;
      return MatchResult(
        matched: false,
        strippedContent: stripped,
        wasEscaped: true,
      );
    }
  }

  final bool bareOk = hasAttachments || allowEmptyContent;
  final List<_Character> characters = _readCharacters(body);
  final List<_CandidateMatch> candidates = <_CandidateMatch>[
    for (final Persona persona in personas)
      if (!persona.autoTagDisabled)
        for (final PersonaTag tag in persona.personaTags)
          ?_tagCandidate(characters, bareOk, persona, tag),
  ];

  if (candidates.isNotEmpty) {
    candidates.sort(_compareCandidates);
    final _CandidateMatch best = candidates.first;
    return MatchResult(
      matched: true,
      persona: best.persona,
      strippedContent: best.innerContent,
      isFromTag: true,
    );
  }

  if (latchedPersona != null) {
    return MatchResult(
      matched: true,
      persona: latchedPersona,
      strippedContent: text,
    );
  }

  return MatchResult(matched: false, strippedContent: text);
}

/// Whether [typed] can be finished to the whole of a tag, whose emoji may be
/// typed as any of their names.
bool _canBecomeTag(String typed, List<_Character> tag) {
  if (typed.isEmpty) {
    return tag.isNotEmpty;
  }
  if (tag.isEmpty) {
    return false;
  }
  final (:String written, :String plain) = tag.first;
  final List<_Character> rest = tag.sublist(1);
  return <String>{
    written,
    plain,
    for (final String name in _emojiNames()[plain] ?? const <String>[])
      ':$name:',
  }.any(
    (String form) => typed.startsWith(form)
        ? _canBecomeTag(typed.substring(form.length), rest)
        : form.startsWith(typed),
  );
}

/// Whether what has been typed so far could still become another persona's
/// tag: it is the start of a tag that goes in front of a message, and not yet
/// the whole of it.
///
/// Until that is settled, nobody else should be told who is typing. The text
/// resolves to [currentPersonaId] for now (the latched persona, or nobody),
/// and naming that persona would show them for a keystroke or two in front of
/// a message that turns out to be someone else's.
///
/// Only a tag that is a prefix alone can be seen coming. A tag with a suffix
/// is not known until its last character is typed, so those are not held
/// back. Keep this in step with `isUnfinishedPersonaTag` in the monorepo's
/// `PersonaMatcher.ts`; the two are tested against the same table of cases.
bool isUnfinishedPersonaTag(
  String text,
  List<Persona> personas,
  String? currentPersonaId,
) {
  final String typed = text.trim();
  if (typed.isEmpty) {
    return false;
  }
  for (final Persona persona in personas) {
    if (persona.autoTagDisabled || persona.id == currentPersonaId) {
      continue;
    }
    for (final PersonaTag tag in persona.personaTags) {
      if ((tag.suffix ?? '').trim().isNotEmpty) {
        continue;
      }
      if (_canBecomeTag(
        typed,
        _trimCharacters(_readCharacters(tag.prefix ?? '')),
      )) {
        return true;
      }
    }
  }
  return false;
}

PreviewResult previewPersona(
  String text,
  List<Persona> personas,
  String? activeLatchedPersonaId, {
  required bool hasAttachments,
}) {
  final result = matchPersona(
    text,
    personas,
    activeLatchedPersonaId,
    hasAttachments: hasAttachments,
    allowEmptyContent: true,
  );

  if (result.wasEscaped || result.clearedLatch) {
    return const PreviewResult();
  }

  if (result.matched && result.persona != null) {
    return PreviewResult(persona: result.persona, isFromTag: result.isFromTag);
  }

  return const PreviewResult();
}

class EditMatchResult {
  const EditMatchResult({
    required this.finalContent,
    required this.shouldUpdatePersona,
    this.persona,
    this.isRootAccount = false,
  });

  final String finalContent;
  final bool shouldUpdatePersona;
  final Persona? persona;
  final bool isRootAccount;
}

/// What an edit leaves of the text, and the persona it asks for, if any.
///
/// The same rule as `matchEditMessage` in the web app's `PersonaStore.ts`.
/// Neither is in the Lean model of [matchPersona]: change the two together.
EditMatchResult matchEditMessage({
  required String content,
  required List<Persona> personas,
  required String? currentPersonaId,
  bool hasAttachments = false,
  String? originalContent,
}) {
  final bool hasCurrentPersona =
      currentPersonaId != null && currentPersonaId.isNotEmpty;
  // A message whose text already starts with a backslash (sent as `a: \o/`)
  // keeps it through every edit: only a backslash the edit adds removes the
  // persona (tyne-chat/tyne#158, audit M3-1).
  final bool originalStartsWithBackslash =
      originalContent?.startsWith(r'\') ?? false;

  // If user typed \ or \\ to explicitly clear active persona / escape. Spaces
  // in front of it do not count, as in [matchPersona]: the edit is trimmed
  // before it is saved (tyne-chat/tyne#1395).
  final String body = content.trim();
  if (body.startsWith(r'\') &&
      hasCurrentPersona &&
      !originalStartsWithBackslash) {
    String strippedContent;
    if (body.startsWith(r'\\')) {
      final rawRest = body.substring(2);
      strippedContent = rawRest.startsWith(' ')
          ? rawRest.substring(1)
          : rawRest;
    } else {
      final rawRest = body.substring(1);
      strippedContent = rawRest.startsWith(' ')
          ? rawRest.substring(1)
          : rawRest;
    }
    return EditMatchResult(
      finalContent: strippedContent,
      shouldUpdatePersona: true,
      isRootAccount: true,
    );
  }

  // In edit mode, check explicit persona tags without latched fallback
  final result = matchPersona(
    content,
    personas,
    null,
    hasAttachments: hasAttachments,
    allowEmptyContent: true,
  );

  if (result.matched && result.persona != null) {
    return EditMatchResult(
      finalContent: result.strippedContent,
      shouldUpdatePersona: true,
      persona: result.persona,
    );
  }

  return EditMatchResult(finalContent: content, shouldUpdatePersona: false);
}
