import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluxer_app/core/database/fluxer_database.dart' as db;
import 'package:fluxer_app/core/providers/database_provider.dart';
import 'package:fluxer_app/features/channels/domain/channel.dart';
import 'package:fluxer_app/features/channels/providers/channel_list_view_model.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/composer/inline_mention.dart';
import 'package:fluxer_app/features/chat/providers/core/chat_view_model.dart';
import 'package:fluxer_app/features/dm/domain/dm_conversation.dart';
import 'package:fluxer_app/features/dm/providers/dm_view_model.dart';
import 'package:fluxer_app/features/guilds/domain/self_assignable_role_rules.dart';
import 'package:fluxer_app/features/guilds/providers/role_providers.dart';
import 'package:fluxer_app/features/ui/input/emoji_inline_token.dart';
import 'package:fluxer_app/features/ui/input/inline_token_text_editing_controller.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/providers/guild_user_display_provider.dart';
import 'package:fluxer_app/shared/utils/chat_context_utils.dart';
import 'package:fluxer_app/shared/utils/guild_user_display.dart';
import 'package:fluxer_app/shared/utils/mention_display_utils.dart';

// Fork imports.
// ignore: directives_ordering
import 'package:fluxer_app/features/chat/services/timestamp_inline_token.dart';
import 'package:fluxer_app/features/chat/utils/composer/fork_emoji_composer_spacing.dart';
import 'package:fluxer_app/features/chat/utils/timezone_picker_utils.dart';
import 'package:fluxer_app/features/profile/data/known_personas.dart';
import 'package:fluxer_app/features/profile/domain/persona.dart';
import 'package:fluxer_app/features/profile/domain/persona_color.dart';
import 'package:fluxer_app/features/profile/domain/public_persona.dart';
import 'package:fluxer_app/features/profile/providers/persona_providers.dart';
import 'package:fluxer_app/features/profile/providers/public_persona_provider.dart';
import 'package:fluxer_app/features/settings/providers/preferences/space_after_emoji_preference.dart';

String _composerMentionUserLabel(
  WidgetRef ref,
  String userId, {
  String? personaId,
}) {
  // Fork: skip ref read if widget unmounted (tyne-chat/tyne#955).
  if (!ref.context.mounted) {
    return shortMentionWireIdFallback(userId);
  }
  if (personaId != null && personaId.isNotEmpty) {
    final myPersonas = ref.read(myPersonasProvider).asData?.value;
    if (myPersonas != null) {
      for (final p in myPersonas) {
        if (p.id == personaId) {
          return p.name;
        }
      }
    }
    final String? knownName = ref
        .read(knownPersonaProvider(personaId))
        .value
        ?.name;
    if (knownName != null) {
      return knownName;
    }
    final publicPersona = ref
        .read(publicPersonaProvider((userId: userId, personaId: personaId)))
        .value;
    if (publicPersona != null) {
      return publicPersona.name;
    }
    final messages = ref.read(chatViewModelProvider).messages;
    for (final m in messages) {
      if (m.personaId == personaId && (m.personaName?.isNotEmpty ?? false)) {
        return m.personaName!;
      }
    }
  }
  final String channelId = ref.read(chatViewModelProvider).channelId;
  if (channelId.isEmpty) {
    return shortMentionWireIdFallback(userId);
  }
  final DmViewState dmState = ref.read(dmViewModelProvider);
  final DmConversation? dm = findDmById(dmState.conversations, channelId);
  if (dm != null && userId == dm.recipientId) {
    return dm.recipientName;
  }
  final ChannelListState listState = ref.read(channelListViewModelProvider);
  final Channel? ch = findChannelById(listState, channelId);
  final String? guildId = ch?.guildId;
  if (guildId != null && guildId.isNotEmpty) {
    final GuildUserDisplay? display = ref
        .read(guildUserDisplayFromDbProvider((userId, guildId)))
        .value;
    if (display != null) {
      return display.displayName;
    }
    ref.read(guildUserDisplayProvider((userId, guildId)));
  }
  return shortMentionWireIdFallback(userId);
}

String _composerMentionChannelLabel(WidgetRef ref, String targetChannelId) {
  // Fork: skip ref read if widget unmounted (tyne-chat/tyne#955).
  if (!ref.context.mounted) {
    return shortMentionWireIdFallback(targetChannelId);
  }
  final ChannelListState listState = ref.read(channelListViewModelProvider);
  final Channel? ch = findChannelById(listState, targetChannelId);
  return ch?.name ?? shortMentionWireIdFallback(targetChannelId);
}

String _composerMentionRoleLabel(
  WidgetRef ref,
  String roleId, {
  required String fallback,
}) {
  // Fork: skip ref read if widget unmounted (tyne-chat/tyne#955).
  if (!ref.context.mounted) {
    return fallback;
  }
  final String? name = ref.read(roleByIdProvider(roleId)).value?.name;
  return name ?? fallback;
}

class MentionInlineToken extends InlineToken {
  MentionInlineToken({
    required this.wireText,
    required this.resolveVisibleText,
    this.colorArgb,
  });

  @override
  final String wireText;

  final String Function() resolveVisibleText;

  final int? colorArgb;

  @override
  Widget buildInline(BuildContext context, TextStyle? baseStyle) =>
      ComposerInlineMention(
        visibleText: resolveVisibleText(),
        baseStyle: baseStyle,
        foregroundArgb: colorArgb,
      );
}

class ComposerMentionController extends InlineTokenTextEditingController {
  ComposerMentionController({required this._ref, super.text});

  final WidgetRef _ref;

  @override
  bool get highlightsMarkdown => true;

  void Function(TimestampInlineToken token)? onTimestampTokenTap;

  static final RegExp _wireMentions = RegExp(
    '<@&([^>]+)>|<@!?([^>]+)>|<#([^>]+)>|(<id:roles>)',
  );

  String _rolesPageLabel = kRolesPageMentionPlainText;

  int _applyWireTextGeneration = 0;

  // Fork: guard async completions against controller disposal even before widget tree unmount settles (tyne-chat/tyne#955).
  bool _forkDisposed = false;

  static final RegExp _typedWireToken = RegExp(
    r'<@[&!]?\d+>|<#\d+>|<id:roles>|<a?:[a-zA-Z0-9_]+:\d+>',
  );

  // Longer than any wire token (a custom emoji with a 32 character name).
  static const int _kWireTokenSearchMargin = 64;

  @override
  void dispose() {
    _forkDisposed = true;
    _applyWireTextGeneration++;
    super.dispose();
  }

  @override
  set value(TextEditingValue newValue) {
    final String previousText = text;
    super.value = newValue;
    _chipEditedWireTokens(previousText);
  }

  /// Keyboards insert pasted text as a plain edit, which bypasses the app's
  /// paste handler, so wire tokens they bring in are chipped here.
  void _chipEditedWireTokens(String previousText) {
    final String current = text;
    if (current == previousText) {
      return;
    }
    final int shortest = previousText.length < current.length
        ? previousText.length
        : current.length;
    int prefix = 0;
    while (prefix < shortest &&
        previousText.codeUnitAt(prefix) == current.codeUnitAt(prefix)) {
      prefix++;
    }
    int suffix = 0;
    while (suffix < shortest - prefix &&
        previousText.codeUnitAt(previousText.length - 1 - suffix) ==
            current.codeUnitAt(current.length - 1 - suffix)) {
      suffix++;
    }
    final int editEnd = current.length - suffix;
    final int windowStart = (prefix - _kWireTokenSearchMargin).clamp(
      0,
      current.length,
    );
    final int windowEnd = (editEnd + _kWireTokenSearchMargin).clamp(
      0,
      current.length,
    );
    int? start;
    int? end;
    for (final RegExpMatch match in _typedWireToken.allMatches(
      current.substring(windowStart, windowEnd),
    )) {
      final int matchStart = windowStart + match.start;
      final int matchEnd = windowStart + match.end;
      if (matchStart < editEnd && matchEnd > prefix) {
        start ??= matchStart;
        end = matchEnd;
      }
    }
    if (start == null || end == null) {
      return;
    }
    final TextRange composing = value.composing;
    if (composing.isValid && composing.start < end && composing.end > start) {
      return;
    }
    unawaited(_replaceWithChips(current, start, end));
  }

  Future<void> _replaceWithChips(
    String expectedText,
    int start,
    int end,
  ) async {
    // The field sets the selection right after the edit, and every value
    // update prunes tokens missing from the text, so allocate only after it.
    await Future<void>.value();
    if (_forkDisposed || !_ref.context.mounted || text != expectedText) {
      return;
    }
    final String fragment = await mentionWireToDisplayFragment(
      expectedText.substring(start, end),
      includePlainShortcodes: false,
    );
    if (_forkDisposed || !_ref.context.mounted || text != expectedText) {
      return;
    }
    final int delta = fragment.length - (end - start);
    int shift(int offset) {
      if (offset <= start) {
        return offset;
      }
      return offset >= end ? offset + delta : start + fragment.length;
    }

    final TextSelection selection = value.selection;
    final TextRange composing = value.composing;
    value = TextEditingValue(
      text: expectedText.replaceRange(start, end, fragment),
      selection: selection.isValid
          ? selection.copyWith(
              baseOffset: shift(selection.baseOffset),
              extentOffset: shift(selection.extentOffset),
            )
          : selection,
      composing: composing.isValid
          ? TextRange(start: shift(composing.start), end: shift(composing.end))
          : TextRange.empty,
    );
  }

  void _endComposingForForcedApply(bool force) {
    if (force && value.composing.isValid) {
      super.value = acceptedValue.copyWith(composing: TextRange.empty);
    }
  }

  Future<void> applyWireText(String wire, {bool force = false}) async {
    if (toWireText() == wire) {
      return;
    }
    if (!force && value.composing.isValid) {
      return;
    }
    if (wire.isEmpty) {
      _applyWireTextGeneration++;
      _endComposingForForcedApply(force);
      replaceWireDisplay(
        displayText: '',
        tokens: const <String, InlineToken>{},
        nextSentinelIndex: 0,
      );
      return;
    }
    final int generation = ++_applyWireTextGeneration;
    final String wireBeforeAsync = toWireText();
    final bundle = await buildWireDisplayBundle(
      wire,
      includePlainShortcodes: false,
    );
    if (_forkDisposed || !_ref.context.mounted) {
      return;
    }
    if (generation != _applyWireTextGeneration) {
      return;
    }
    if (toWireText() != wireBeforeAsync) {
      return;
    }
    if (toWireText() == wire) {
      return;
    }
    if (!force && value.composing.isValid) {
      return;
    }
    _endComposingForForcedApply(force);
    replaceWireDisplay(
      displayText: bundle.display,
      tokens: bundle.tokens,
      nextSentinelIndex: bundle.nextSentinelIndex,
    );
  }

  Future<
    ({String display, Map<String, InlineToken> tokens, int nextSentinelIndex})
  >
  buildWireDisplayBundle(
    String wire, {
    bool includePlainShortcodes = true,
  }) async {
    final Map<String, InlineToken> tokens = <String, InlineToken>{};
    var nextSentinelIndex = 0;
    String allocate(InlineToken token) {
      final int codePoint = 0xE000 + nextSentinelIndex++;
      assert(codePoint <= 0xF8FF, 'Inline token sentinel pool exhausted.');
      final String sentinel = String.fromCharCode(codePoint);
      tokens[sentinel] = token;
      return sentinel;
    }

    final String display = await _mentionWireToDisplayFragment(
      wire,
      allocate,
      includePlainShortcodes: includePlainShortcodes,
    );
    return (
      display: display,
      tokens: tokens,
      nextSentinelIndex: nextSentinelIndex,
    );
  }

  Future<String> mentionWireToDisplayFragment(
    String wire, {
    bool includePlainShortcodes = true,
  }) {
    return _mentionWireToDisplayFragment(
      wire,
      allocateToken,
      includePlainShortcodes: includePlainShortcodes,
    );
  }

  Future<String> _mentionWireToDisplayFragment(
    String wire,
    String Function(InlineToken token) allocate, {
    bool includePlainShortcodes = true,
  }) async {
    final List<RegExpMatch> matches = _wireMentions.allMatches(wire).toList();
    final Map<String, db.Role?> rolesById = <String, db.Role?>{};
    if (matches.any((RegExpMatch m) => m.group(1) != null)) {
      // Fork: controller or widget may dispose before reading or while awaiting roleDao (tyne-chat/tyne#955).
      if (_forkDisposed || !_ref.context.mounted) {
        return wire;
      }
      final db.FluxerDatabase database = _ref.read(fluxerDatabaseProvider);
      for (final RegExpMatch m in matches) {
        final String? roleId = m.group(1);
        if (roleId != null && !rolesById.containsKey(roleId)) {
          rolesById[roleId] = await database.roleDao.getRoleById(roleId);
          if (_forkDisposed || !_ref.context.mounted) {
            return wire;
          }
        }
      }
    }
    final StringBuffer display = StringBuffer();
    int start = 0;
    for (final RegExpMatch m in matches) {
      display.write(wire.substring(start, m.start));
      final String? roleId = m.group(1);
      final String? userId = m.group(2);
      final String? channelId = m.group(3);
      if (roleId != null) {
        final db.Role? row = rolesById[roleId];
        final String label = row?.name ?? shortMentionWireIdFallback(roleId);
        final int? colorArgb = row?.color;
        display.write(
          allocate(
            MentionInlineToken(
              wireText: '<@&$roleId>',
              resolveVisibleText: () => _forkDisposed || !_ref.context.mounted
                  ? '@$label'
                  : '@${_composerMentionRoleLabel(_ref, roleId, fallback: label)}',
              colorArgb: colorArgb,
            ),
          ),
        );
      } else if (userId != null) {
        final int colonIdx = userId.indexOf(':');
        final String cleanUserId;
        final String? personaId;
        if (colonIdx != -1) {
          cleanUserId = userId.substring(0, colonIdx);
          personaId = userId.substring(colonIdx + 1);
        } else {
          cleanUserId = userId;
          personaId = null;
        }
        final String wire = personaId != null
            ? '<@$cleanUserId:$personaId>'
            : '<@$cleanUserId>';
        display.write(
          allocate(
            _forkUserMentionToken(
              _ref,
              wireText: wire,
              resolveVisibleText: () => _forkDisposed || !_ref.context.mounted
                  ? '@${shortMentionWireIdFallback(cleanUserId)}'
                  : '@${_composerMentionUserLabel(_ref, cleanUserId, personaId: personaId)}',
              userId: cleanUserId,
              personaId: personaId,
            ),
          ),
        );
      } else if (channelId != null) {
        display.write(
          allocate(
            MentionInlineToken(
              wireText: '<#$channelId>',
              resolveVisibleText: () => _forkDisposed || !_ref.context.mounted
                  ? '#${shortMentionWireIdFallback(channelId)}'
                  : '#${_composerMentionChannelLabel(_ref, channelId)}',
            ),
          ),
        );
      } else if (m.group(4) != null) {
        display.write(allocate(_rolesPageToken()));
      }
      start = m.end;
    }
    display.write(wire.substring(start));
    final String withTimestamps = _substituteTimestampTokens(
      display.toString(),
      allocate,
    );
    return substituteEmojiTokens(
      withTimestamps,
      (EmojiInlineToken token) => allocate(token),
      includePlainShortcodes: includePlainShortcodes,
    );
  }

  String _substituteTimestampTokens(
    String text,
    String Function(InlineToken token) allocate,
  ) {
    // 1. Combo timestamps: <t:12345:f> (<t:12345:R>)
    final RegExp comboRegex = RegExp(r'<t:(\d+):f>\s*\(\s*<t:\1:R>\s*\)');
    final String afterCombo = text.replaceAllMapped(comboRegex, (Match m) {
      final int? epoch = int.tryParse(m.group(1)!);
      if (epoch != null && isComposableTimestampEpoch(epoch)) {
        return allocate(
          TimestampInlineToken(
            epoch: epoch,
            style: 'combo',
            onTap: onTimestampTokenTap,
          ),
        );
      }
      return m.group(0)!;
    });

    // 2. Individual timestamps: <t:12345:style> or <t:12345>
    final RegExp singleRegex = RegExp(r'<t:(\d+)(?::([tTdDfFRsS]))?>');
    return afterCombo.replaceAllMapped(singleRegex, (Match m) {
      final int? epoch = int.tryParse(m.group(1)!);
      final String style = m.group(2) ?? 'f';
      if (epoch != null && isComposableTimestampEpoch(epoch)) {
        return allocate(
          TimestampInlineToken(
            epoch: epoch,
            style: style,
            onTap: onTimestampTokenTap,
          ),
        );
      }
      return m.group(0)!;
    });
  }

  void insertTimestamp(int epoch, String style) {
    final token = TimestampInlineToken(
      epoch: epoch,
      style: style,
      onTap: onTimestampTokenTap,
    );
    final TextSelection sel = selection;
    final int start = sel.isValid ? sel.start : text.length;
    final int end = sel.isValid ? sel.end : text.length;
    replaceRangeWithToken(start, end, token, ensureTrailingSpace: true);
  }

  void insertUserMentionPlaceholder({
    required int matchStart,
    required int matchEnd,
    required String userId,
    String? personaId,
    String? displayName,
    int? personaColor,
  }) {
    final String wireText = (personaId != null && personaId.isNotEmpty)
        ? '<@$userId:$personaId>'
        : '<@$userId>';
    replaceRangeWithToken(
      matchStart,
      matchEnd,
      _forkUserMentionToken(
        _ref,
        wireText: wireText,
        resolveVisibleText: () =>
            '@${displayName ?? _composerMentionUserLabel(_ref, userId, personaId: personaId)}',
        userId: userId,
        personaId: personaId,
        personaColor: personaColor,
      ),
      ensureTrailingSpace: true,
    );
  }

  void insertChannelMentionPlaceholder({
    required int matchStart,
    required int matchEnd,
    required String channelId,
    String? displayName,
  }) {
    replaceRangeWithToken(
      matchStart,
      matchEnd,
      MentionInlineToken(
        wireText: '<#$channelId>',
        resolveVisibleText: () =>
            '#${displayName ?? _composerMentionChannelLabel(_ref, channelId)}',
      ),
      ensureTrailingSpace: true,
    );
  }

  MentionInlineToken _rolesPageToken() => MentionInlineToken(
    wireText: kRolesPageMentionToken,
    resolveVisibleText: () => _rolesPageLabel,
  );

  void insertRolesPageMentionPlaceholder({
    required int matchStart,
    required int matchEnd,
    required String displayName,
  }) {
    _rolesPageLabel = '#$displayName';
    replaceRangeWithToken(
      matchStart,
      matchEnd,
      _rolesPageToken(),
      ensureTrailingSpace: true,
    );
  }

  void insertRoleMentionPlaceholder({
    required int matchStart,
    required int matchEnd,
    required String roleId,
    required String displayName,
    int? colorArgb,
  }) {
    replaceRangeWithToken(
      matchStart,
      matchEnd,
      MentionInlineToken(
        wireText: '<@&$roleId>',
        resolveVisibleText: () =>
            '@${_composerMentionRoleLabel(_ref, roleId, fallback: displayName)}',
        colorArgb: colorArgb,
      ),
      ensureTrailingSpace: true,
    );
  }

  @override
  void insertEmoji(
    String name,
    String surrogates, {
    int? maxActualLength,
    bool ensureTrailingSpace = true,
  }) {
    // Fork: honour "Add a space after emoji" (tyne-chat/tyne#650).
    if (!_ref.read(spaceAfterEmojiPreferenceProvider)) {
      forkInsertEmojiWithoutSpacing(
        this,
        name,
        surrogates,
        maxActualLength: maxActualLength,
      );
      return;
    }
    super.insertEmoji(
      name,
      surrogates,
      maxActualLength: maxActualLength,
      ensureTrailingSpace: ensureTrailingSpace,
    );
  }

  /// Notifies listeners when inline token properties change in-place.
  void refreshTokens() {
    notifyListeners();
  }
}

// Fork: a persona mention in the composer takes the persona's colour, as in
// messages (UserMention) and in the web composer (tyne-chat/tyne#241). The
// colour is resolved when the token is drawn, as its name is, so a persona the
// device learns about later is coloured too. Only what the device already has
// is read; nothing is fetched.

MentionInlineToken _forkUserMentionToken(
  WidgetRef ref, {
  required String wireText,
  required String Function() resolveVisibleText,
  required String userId,
  String? personaId,
  int? personaColor,
}) => personaId == null || personaId.isEmpty
    ? MentionInlineToken(
        wireText: wireText,
        resolveVisibleText: resolveVisibleText,
      )
    : _PersonaMentionInlineToken(
        wireText: wireText,
        resolveVisibleText: resolveVisibleText,
        resolveColorArgb: () =>
            personaColor ??
            _composerMentionPersonaColor(ref, userId, personaId),
      );

class _PersonaMentionInlineToken extends MentionInlineToken {
  _PersonaMentionInlineToken({
    required super.wireText,
    required super.resolveVisibleText,
    required this.resolveColorArgb,
  });

  final int? Function() resolveColorArgb;

  @override
  int? get colorArgb => resolveColorArgb();
}

/// The colour of a mentioned persona, from what the device has: the user's own
/// personas, the personas it knows, a profile it has fetched. Each provider is
/// read only when it already exists, so drawing a mention never sends a
/// request or opens a query. Null when none has a colour, so the mention keeps
/// the usual colour.
int? _composerMentionPersonaColor(
  WidgetRef ref,
  String userId,
  String personaId,
) {
  // Fork: skip persona lookup if widget unmounted before call (tyne-chat/tyne#955).
  if (!ref.context.mounted) {
    return null;
  }
  if (ref.read(myPersonasProvider.exists)) {
    for (final Persona p
        in ref.read(myPersonasProvider).asData?.value ?? const <Persona>[]) {
      if (p.id == personaId) {
        return resolvePersonaColor(
          color: p.color,
          avatarColor: p.avatarColor,
          avatarHash: p.avatarHash,
        );
      }
    }
  }
  // A known persona comes from a database query, so it has a value only
  // while something on screen watches it, such as a message mentioning it.
  final db.KnownPersona? known =
      ref.read(knownPersonaProvider(personaId).exists)
      ? ref.read(knownPersonaProvider(personaId)).value
      : null;
  final int? knownColor = known == null
      ? null
      : resolvePersonaColor(
          color: known.color,
          avatarColor: known.avatarColor,
          avatarHash: known.avatar,
        );
  if (knownColor != null) {
    return knownColor;
  }
  final PersonaProfileKey key = (userId: userId, personaId: personaId);
  final PublicPersona? profile = ref.read(publicPersonaProvider(key).exists)
      ? ref.read(publicPersonaProvider(key)).value
      : null;
  return profile == null
      ? null
      : resolvePersonaColor(
          color: profile.color,
          avatarColor: profile.avatarColor,
          avatarHash: profile.avatarHash,
        );
}
