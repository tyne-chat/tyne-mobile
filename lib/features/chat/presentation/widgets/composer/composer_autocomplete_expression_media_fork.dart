part of 'package:fluxer_app/features/chat/presentation/widgets/composer/autocomplete_field.dart';

// Fork: stickers and saved media after the emojis in the `:` list, under the
// settings "Show stickers" and "Show saved media in expression autocomplete"
// (tyne-chat/tyne#777); the rules are in fork_expression_autocomplete_media.dart.
// One call from upstream's `_syncEmoji` hands over here. A pick goes out
// through the same handlers as `/sticker` and `/saved` (`onSelectSticker`,
// `onSelectFavoriteItem`), after the `:query` is taken out of the composer, so the
// persona tag left there, if any, chooses who sends it.
extension _ForkExpressionMedia on ComposerAutocompleteFieldState {
  /// Adds the matching stickers and saved media to [emojiRows] and shows the
  /// list. False when there are none to add: upstream then shows its emojis.
  Future<bool> _forkWithExpressionMedia(
    ComposerAutocompleteTrigger trigger,
    int generation,
    List<_ComposerRow> emojiRows,
  ) async {
    final ({List<StickerEntry> stickers, List<FavoriteItem> favorites}) media =
        await _forkExpressionMedia(trigger);
    if (generation != _syncGeneration || !mounted) {
      return true;
    }
    if (media.stickers.isEmpty && media.favorites.isEmpty) {
      return false;
    }
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final List<_ComposerRow> rows = <_ComposerRow>[...emojiRows];
    void addDivider() {
      if (rows.isNotEmpty) {
        rows.add(_ComposerRow(title: '', onApply: () {}, isDivider: true));
      }
    }

    if (media.stickers.isNotEmpty) {
      addDivider();
      for (final StickerEntry s in media.stickers) {
        rows.add(
          _ComposerRow(
            title: s.name,
            subtitle: l10n.composerAutocompleteStickersHeading,
            onApply: () => _forkApplyExpressionSticker(s),
            mediaPreviewUrl: s.urlForSize(64),
            mediaPreviewCacheKey: s.cacheKeyForSize(64),
          ),
        );
      }
    }
    if (media.favorites.isNotEmpty) {
      addDivider();
      final double ratio = MediaQuery.devicePixelRatioOf(context);
      for (final FavoriteItem item in media.favorites) {
        // The preview upstream's `/saved` list shows.
        final String? preview = favoriteThumbUrl(
          item,
          cssWidth: 32,
          devicePixelRatio: ratio,
        );
        rows.add(
          _ComposerRow(
            title: item.name,
            subtitle: l10n.favoriteItemsTab,
            onApply: () => _forkApplyExpressionFavorite(item),
            mediaPreviewUrl: preview,
            leadingIcon: preview == null ? favoriteKindIcon(item.kind) : null,
          ),
        );
      }
    }
    final String? heading = emojiRows.isNotEmpty
        ? l10n.composerAutocompleteEmojisHeading
        : media.favorites.isEmpty
        ? l10n.composerAutocompleteStickersHeading
        : media.stickers.isEmpty
        ? l10n.favoriteItemsTab
        : null;
    _setRows(rows, heading: heading);
    return true;
  }

  Future<({List<StickerEntry> stickers, List<FavoriteItem> favorites})>
  _forkExpressionMedia(ComposerAutocompleteTrigger trigger) async {
    const ({List<StickerEntry> stickers, List<FavoriteItem> favorites}) none = (
      stickers: <StickerEntry>[],
      favorites: <FavoriteItem>[],
    );
    final ChatPreferencesState prefs = ref.read(chatPreferencesProvider);
    final bool wantStickers =
        prefs.showStickersInExpressionAutocomplete &&
        widget.onSelectSticker != null;
    final bool wantFavorites =
        prefs.showMemesInExpressionAutocomplete &&
        widget.onSelectFavoriteItem != null;
    if ((!wantStickers && !wantFavorites) ||
        !_forkExpressionDraftIsFree(trigger)) {
      return none;
    }
    final String query = trigger.matchedText;
    List<StickerEntry> stickers = const <StickerEntry>[];
    if (wantStickers) {
      // Local data only: the stickers come from the database, the recently
      // used ones from the stored usage. A provider nobody listens to is
      // paused and would not deliver a first value to a bare read, so each is
      // listened to while it is read (upstream listens to the custom emojis
      // for the same reason, `_warmCustomEmoji`).
      final void Function() stopStickers = ref
          .listenManual(allGuildStickersForPickerProvider, (_, _) {})
          .close;
      final void Function() stopFrecent = ref
          .listenManual(frecentStickersProvider, (_, _) {})
          .close;
      final List<StickerEntry> all;
      final List<StickerEntry> frecent;
      try {
        all = await ref.read(allGuildStickersForPickerProvider.future);
        if (!mounted) {
          return none;
        }
        frecent = await ref.read(frecentStickersProvider.future);
      } finally {
        stopStickers();
        stopFrecent();
      }
      if (!mounted) {
        return none;
      }
      final bool hasChannel = _channelId.isNotEmpty;
      final String? activeGuildId = ref.read(contextualGuildIdProvider);
      // Which stickers can be sent here, as the sticker picker decides.
      final Map<Guild, List<StickerEntry>> usable =
          guildStickerEntriesForPicker(
            guilds: ref.read(guildListViewModelProvider).guilds,
            stickers: all,
            activeGuildId: activeGuildId,
            isPremium: ref.read(
              instanceFeatureEnabledProvider(
                LimitKeys.featureGlobalExpressions,
              ),
            ),
            canUseExternalStickers:
                !hasChannel ||
                readChannelMessagePermissionsForComposer(
                  ref,
                  _channelId,
                ).canUseExternalStickers,
          );
      stickers = forkExpressionStickerMatches(
        query: query,
        available: <StickerEntry>[
          for (final List<StickerEntry> list in usable.values) ...list,
        ],
        frecent: frecent,
        activeGuildId: activeGuildId,
      );
    }
    // Local data only: the favorites the app holds, without upstream's search
    // on the server.
    final List<FavoriteItem> favorites = wantFavorites
        ? forkExpressionFavoriteMatches(
            query: query,
            favorites: ref.read(favoriteItemsProvider).items,
            showMature:
                ref.read(sensitiveContentProvider).access ==
                MatureAccess.allowed,
          )
        : const <FavoriteItem>[];
    return (stickers: stickers, favorites: favorites);
  }

  bool _forkExpressionDraftIsFree(ComposerAutocompleteTrigger trigger) {
    final List<Persona> personas =
        ref.read(myPersonasProvider).asData?.value ?? const <Persona>[];
    return forkExpressionMediaDraftIsFree(
      text: widget.controller.text,
      matchStart: trigger.matchStart,
      matchEnd: trigger.matchEnd,
      personas: personas,
      latchedPersonaId: ref
          .read(activePersonaProvider)
          .latchedIdFor(_channelId),
    );
  }

  /// Takes the `:query` out of the composer before a pick is sent, so only
  /// what the send uses up is left there. False, and nothing changed, when the
  /// composer now holds other text: then nothing is sent.
  bool _forkTakeExpressionQuery() {
    final ComposerAutocompleteTrigger? trigger = _autocompleteTriggerForApply(
      ComposerAutocompleteTriggerKind.emoji,
    );
    if (trigger == null || !_forkExpressionDraftIsFree(trigger)) {
      return false;
    }
    final String text = widget.controller.text;
    final String before = text.substring(0, trigger.matchStart);
    widget.controller.value = TextEditingValue(
      text: before + text.substring(trigger.matchEnd),
      selection: TextSelection.collapsed(offset: before.length),
    );
    return true;
  }

  void _forkApplyExpressionSticker(StickerEntry sticker) {
    // The row is tapped after the field's await; do nothing if the field has
    // gone meanwhile (tyne-chat/tyne#1254).
    if (!mounted) {
      return;
    }
    if (!_forkTakeExpressionQuery()) {
      _closeMenu();
      return;
    }
    _applySticker(sticker);
  }

  void _forkApplyExpressionFavorite(FavoriteItem item) {
    // The row is tapped after the field's await; do nothing if the field has
    // gone meanwhile (tyne-chat/tyne#1254).
    if (!mounted) {
      return;
    }
    if (!_forkTakeExpressionQuery()) {
      _closeMenu();
      return;
    }
    _applyFavoriteItem(item);
  }
}
