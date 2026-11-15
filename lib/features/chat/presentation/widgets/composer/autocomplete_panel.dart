import 'dart:math' as math;

import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:fluxer_app/core/api/attachment_request_auth.dart';
import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/features/channels/domain/channel.dart';
import 'package:fluxer_app/features/channels/presentation/widgets/channel_icon.dart';
import 'package:fluxer_app/features/chat/presentation/widgets/composer/mobile_composer_bar.dart';
import 'package:fluxer_app/features/shell/presentation/responsive_layout.dart';
import 'package:fluxer_app/features/ui/avatar/fluxer_avatar.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:fluxer_app/shared/icons/phosphor.dart';
import 'package:fluxer_app/shared/widgets/unicode_emoji_widget.dart';

// Fork imports.
// ignore: directives_ordering
import 'package:fluxer_app/features/chat/presentation/widgets/composer/fork_autocomplete_media_preview_fit.dart';
import 'package:fluxer_app/features/ui/badge/fluxer_user_tag.dart';

const double kComposerAutocompletePanelMaxHeight = 490;
const double kComposerAutocompletePanelSafeGap = 8;
const double kComposerAutocompleteScrollRowStride = 48;
const double _kAutocompleteBorderRadius = 8;
const double _kAutocompleteScrollerVerticalPadding = 8;
const double _kAutocompleteRowGap = 4;
const double _kAutocompleteButtonHorizontalPadding = 6;
const double _kAutocompleteRowInnerPadding = 8;
const double _kAutocompleteNameFontSize = 16;
const double _kAutocompleteDescFontSize = 12;
const double _kAutocompleteDescMarginLeft = 16;
const double _kAutocompleteAvatarSize = 28;
const double _kAutocompleteAvatarGap = 8;
const double _kAutocompleteEmojiPreviewSize = 24;
const double _kAutocompleteMediaPreviewSize = 32;
const double _kAutocompleteGifTileWidth = 192;
const double _kAutocompleteGifTileHeight = 128;
const double _kAutocompleteGifContainerHeight = 192;
const Duration _kAutocompletePanelExpandDuration = Duration(milliseconds: 220);

double composerAutocompletePanelMaxHeight({required double availableHeight}) {
  return math.max(
    0,
    math.min(kComposerAutocompletePanelMaxHeight, availableHeight),
  );
}

({bool openAbove, double maxHeight}) composerAutocompleteOverlayPlacement({
  required Rect target,
  required Size overlaySize,
  required double topSafePadding,
  required double bottomSafePadding,
}) {
  final double above = composerAutocompletePanelMaxHeight(
    availableHeight:
        target.top - topSafePadding - kComposerAutocompletePanelSafeGap,
  );
  final double below = composerAutocompletePanelMaxHeight(
    availableHeight:
        overlaySize.height -
        target.bottom -
        bottomSafePadding -
        kComposerAutocompletePanelSafeGap,
  );
  final bool openAbove = above >= below;
  return (openAbove: openAbove, maxHeight: openAbove ? above : below);
}

typedef ComposerAutocompletePanelHost =
    ValueNotifier<ComposerAutocompletePanelSnapshot?>;

class ComposerAutocompleteGifTile {
  const ComposerAutocompleteGifTile({
    required this.title,
    required this.imageUrl,
    required this.onTap,
  });

  final String title;
  final String imageUrl;
  final VoidCallback onTap;
}

class ComposerAutocompletePanelRow {
  const ComposerAutocompletePanelRow({
    required this.title,
    required this.onTap,
    this.subtitle,
    this.titleColor,
    this.channelRowType,
    this.leadingIcon,
    this.userAvatarUserId,
    this.userAvatarImageUrl,
    this.userAvatarFallbackText,
    this.userAvatarColor,
    this.emojiSurrogates,
    this.emojiImageUrl,
    this.emojiCacheKey,
    this.mediaPreviewUrl,
    this.mediaPreviewCacheKey,
    this.personaTagText,
    this.personaTagIcon,
    this.personaOwnerUserId,
    this.personaOwnerAvatarUrl,
    this.personaOwnerAvatarColor,
    this.personaOwnerFallbackText,
    this.isDivider = false,
    this.isSectionHeading = false,
  });

  final String title;
  final String? subtitle;
  final Color? titleColor;
  final VoidCallback onTap;
  final ChannelType? channelRowType;
  final IconData? leadingIcon;
  final String? userAvatarUserId;
  final String? userAvatarImageUrl;
  final String? userAvatarFallbackText;
  final int? userAvatarColor;
  final String? emojiSurrogates;
  final String? emojiImageUrl;
  final String? emojiCacheKey;
  final String? mediaPreviewUrl;
  final String? mediaPreviewCacheKey;
  final String? personaTagText;
  final String? personaTagIcon;
  final String? personaOwnerUserId;
  final String? personaOwnerAvatarUrl;
  final int? personaOwnerAvatarColor;
  final String? personaOwnerFallbackText;
  final bool isDivider;
  final bool isSectionHeading;
}

class ComposerAutocompletePanelSnapshot {
  const ComposerAutocompletePanelSnapshot({
    required this.rows,
    required this.selectedIndex,
    this.heading,
    this.gifs = const <ComposerAutocompleteGifTile>[],
    this.gifEmpty = false,
  });

  final List<ComposerAutocompletePanelRow> rows;
  final int selectedIndex;
  final String? heading;
  final List<ComposerAutocompleteGifTile> gifs;
  final bool gifEmpty;
}

class ComposerAutocompletePanelStrip extends StatelessWidget {
  const ComposerAutocompletePanelStrip({
    required this.host,
    required this.scrollController,
    this.radius = _kAutocompleteBorderRadius,
    super.key,
  });

  final ComposerAutocompletePanelHost host;
  final ScrollController scrollController;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ComposerAutocompletePanelSnapshot?>(
      valueListenable: host,
      builder:
          (
            BuildContext context,
            ComposerAutocompletePanelSnapshot? snap,
            Widget? _,
          ) {
            final bool isOpen =
                snap != null &&
                (snap.rows.isNotEmpty || snap.gifs.isNotEmpty || snap.gifEmpty);
            return RepaintBoundary(
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final double width = constraints.maxWidth.isFinite
                      ? constraints.maxWidth
                      : MediaQuery.sizeOf(context).width;
                  final double availableHeight = constraints.maxHeight.isFinite
                      ? constraints.maxHeight
                      : MediaQuery.sizeOf(context).height -
                            MediaQuery.paddingOf(context).top;
                  final double maxHeight = composerAutocompletePanelMaxHeight(
                    availableHeight: availableHeight,
                  );
                  return ClipRect(
                    child: AnimatedSize(
                      duration: _kAutocompletePanelExpandDuration,
                      curve: Curves.easeOutCubic,
                      alignment: Alignment.bottomCenter,
                      child: isOpen
                          ? SizedBox(
                              width: width,
                              child: ComposerAutocompletePanelBody(
                                snap: snap,
                                scrollController: scrollController,
                                maxHeight: maxHeight,
                                radius: radius,
                              ),
                            )
                          : SizedBox(width: width, height: 0),
                    ),
                  );
                },
              ),
            );
          },
    );
  }
}

class ComposerAutocompletePanelLayer extends StatelessWidget {
  const ComposerAutocompletePanelLayer({
    required this.host,
    required this.scrollController,
    super.key,
  });

  final ComposerAutocompletePanelHost host;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final bool mobile = isMobileLayout(context);
    return Positioned.fill(
      top: mobile ? kComposerAutocompletePanelSafeGap : 0,
      left: mobile ? MobileComposerLayout.sideInset : 0,
      right: mobile ? MobileComposerLayout.sideInset : 0,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: ComposerAutocompletePanelStrip(
          host: host,
          scrollController: scrollController,
          radius: mobile
              ? MobileComposerLayout.radius
              : _kAutocompleteBorderRadius,
        ),
      ),
    );
  }
}

class ComposerAutocompletePanelBody extends StatelessWidget {
  const ComposerAutocompletePanelBody({
    required this.snap,
    required this.scrollController,
    this.maxHeight = kComposerAutocompletePanelMaxHeight,
    this.radius = _kAutocompleteBorderRadius,
    super.key,
  });

  final ComposerAutocompletePanelSnapshot snap;
  final ScrollController scrollController;
  final double maxHeight;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final Color panelBg = context.colors.backgroundPrimary;
    final Color accent = context.colors.backgroundModifierAccent;
    return Semantics(
      container: true,
      label: FluxerLocalizations.of(context).composerAutocompleteSuggestions,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: panelBg,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: accent),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x3D000000),
                offset: Offset(0, 8),
                blurRadius: 16,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: Material(
              color: panelBg,
              shadowColor: Colors.transparent,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxHeight),
                child: snap.gifEmpty || snap.gifs.isNotEmpty
                    ? ComposerAutocompleteGifGrid(
                        gifs: snap.gifs,
                        selectedIndex: snap.selectedIndex,
                        empty: snap.gifEmpty,
                      )
                    : ListView.separated(
                        controller: scrollController,
                        padding: const EdgeInsets.symmetric(
                          vertical: _kAutocompleteScrollerVerticalPadding,
                        ),
                        shrinkWrap: true,
                        itemCount:
                            snap.rows.length + (snap.heading != null ? 1 : 0),
                        separatorBuilder: (BuildContext _, int index) {
                          if (snap.heading != null && index == 0) {
                            return const SizedBox.shrink();
                          }
                          return const SizedBox(height: _kAutocompleteRowGap);
                        },
                        itemBuilder: (BuildContext _, int index) {
                          if (snap.heading != null && index == 0) {
                            return Padding(
                              padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
                              child: Semantics(
                                header: true,
                                child: Text(
                                  snap.heading!,
                                  style: context.textStyles.timestamp.copyWith(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: context.colors.textPrimaryMuted,
                                    letterSpacing: 0,
                                  ),
                                ),
                              ),
                            );
                          }
                          final int i = snap.heading != null
                              ? index - 1
                              : index;
                          final ComposerAutocompletePanelRow row = snap.rows[i];
                          if (row.isDivider) {
                            return Divider(
                              height: 1,
                              thickness: 1,
                              color: context.colors.backgroundModifierHover,
                            );
                          }
                          if (row.isSectionHeading) {
                            return Padding(
                              padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
                              child: Semantics(
                                header: true,
                                child: Text(
                                  row.title,
                                  style: context.textStyles.timestamp.copyWith(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: context.colors.textPrimaryMuted,
                                  ),
                                ),
                              ),
                            );
                          }
                          final int selectedIndex = snap.selectedIndex;
                          return ComposerAutocompletePanelListTile(
                            radius: math.max(
                              _kAutocompleteBorderRadius,
                              radius - _kAutocompleteButtonHorizontalPadding,
                            ),
                            title: row.title,
                            isSelected: i == selectedIndex,
                            onTap: row.onTap,
                            subtitle: row.subtitle,
                            titleColor: row.titleColor,
                            channelRowType: row.channelRowType,
                            leadingIcon: row.leadingIcon,
                            userAvatarUserId: row.userAvatarUserId,
                            userAvatarImageUrl: row.userAvatarImageUrl,
                            userAvatarFallbackText: row.userAvatarFallbackText,
                            userAvatarColor: row.userAvatarColor,
                            emojiSurrogates: row.emojiSurrogates,
                            emojiImageUrl: row.emojiImageUrl,
                            emojiCacheKey: row.emojiCacheKey,
                            mediaPreviewUrl: row.mediaPreviewUrl,
                            mediaPreviewCacheKey: row.mediaPreviewCacheKey,
                            personaTagText: row.personaTagText,
                            personaTagIcon: row.personaTagIcon,
                            personaOwnerUserId: row.personaOwnerUserId,
                            personaOwnerAvatarUrl: row.personaOwnerAvatarUrl,
                            personaOwnerAvatarColor:
                                row.personaOwnerAvatarColor,
                            personaOwnerFallbackText:
                                row.personaOwnerFallbackText,
                          );
                        },
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String? _snowflakeUserIdForDefaultAvatar(String? userId) {
  if (userId == null || userId.isEmpty) {
    return null;
  }
  if (BigInt.tryParse(userId) != null) {
    return userId;
  }
  return null;
}

class ComposerAutocompletePanelListTile extends StatelessWidget {
  const ComposerAutocompletePanelListTile({
    required this.title,
    required this.isSelected,
    required this.onTap,
    this.subtitle,
    this.titleColor,
    this.channelRowType,
    this.leadingIcon,
    this.userAvatarUserId,
    this.userAvatarImageUrl,
    this.userAvatarFallbackText,
    this.userAvatarColor,
    this.emojiSurrogates,
    this.emojiImageUrl,
    this.emojiCacheKey,
    this.mediaPreviewUrl,
    this.mediaPreviewCacheKey,
    this.radius = _kAutocompleteBorderRadius,
    this.personaTagText,
    this.personaTagIcon,
    this.personaOwnerUserId,
    this.personaOwnerAvatarUrl,
    this.personaOwnerAvatarColor,
    this.personaOwnerFallbackText,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Color? titleColor;
  final bool isSelected;
  final double radius;
  final VoidCallback onTap;
  final ChannelType? channelRowType;
  final IconData? leadingIcon;
  final String? userAvatarUserId;
  final String? userAvatarImageUrl;
  final String? userAvatarFallbackText;
  final int? userAvatarColor;
  final String? emojiSurrogates;
  final String? emojiImageUrl;
  final String? emojiCacheKey;
  final String? mediaPreviewUrl;
  final String? mediaPreviewCacheKey;
  final String? personaTagText;
  final String? personaTagIcon;
  final String? personaOwnerUserId;
  final String? personaOwnerAvatarUrl;
  final int? personaOwnerAvatarColor;
  final String? personaOwnerFallbackText;

  bool get _showsUserAvatar {
    return userAvatarFallbackText != null &&
        userAvatarFallbackText!.trim().isNotEmpty;
  }

  bool get _showsChannelGlyph {
    return channelRowType != null;
  }

  bool get _showsEmojiPreview {
    return emojiSurrogates != null || emojiImageUrl != null;
  }

  bool get _showsMediaPreview {
    return mediaPreviewUrl != null;
  }

  @override
  Widget build(BuildContext context) {
    final Color hoverFill = context.colors.backgroundModifierHover;
    final TextStyle titleStyle = context.textStyles.bodyMedium.copyWith(
      fontSize: _kAutocompleteNameFontSize,
      height: 1.25,
      color: titleColor ?? context.colors.textPrimary,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: _kAutocompleteButtonHorizontalPadding,
      ),
      child: Semantics(
        container: true,
        button: true,
        selected: isSelected,
        onTap: onTap,
        child: Material(
          color: isSelected ? hoverFill : Colors.transparent,
          borderRadius: BorderRadius.circular(radius),
          child: InkWell(
            excludeFromSemantics: true,
            borderRadius: BorderRadius.circular(radius),
            onTap: onTap,
            hoverColor: hoverFill,
            child: Padding(
              padding: const EdgeInsets.all(_kAutocompleteRowInnerPadding),
              child: Row(
                children: <Widget>[
                  if (_showsUserAvatar) ...<Widget>[
                    FluxerAvatar.userPresence(
                      imageUrl: userAvatarImageUrl,
                      fallbackText: userAvatarFallbackText,
                      userId:
                          _snowflakeUserIdForDefaultAvatar(userAvatarUserId) ??
                          userAvatarUserId ??
                          '',
                      avatarColor: userAvatarColor,
                      size: _kAutocompleteAvatarSize,
                    ),
                    const SizedBox(width: _kAutocompleteAvatarGap),
                  ],
                  if (_showsChannelGlyph) ...<Widget>[
                    ChannelIcon(
                      type: channelRowType!,
                      size: 16,
                      color: context.colors.textTertiary,
                    ),
                    const SizedBox(width: _kAutocompleteAvatarGap),
                  ],
                  if (leadingIcon case final IconData icon) ...<Widget>[
                    PhosphorIcon(
                      icon,
                      size: 16,
                      color: context.colors.textTertiary,
                    ),
                    const SizedBox(width: _kAutocompleteAvatarGap),
                  ],
                  if (_showsMediaPreview) ...<Widget>[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: SizedBox(
                        width: _kAutocompleteMediaPreviewSize,
                        height: _kAutocompleteMediaPreviewSize,
                        child: CachedNetworkImage(
                          imageUrl: mediaPreviewUrl!,
                          httpHeaders: AttachmentRequestAuth.headersFor(
                            mediaPreviewUrl!,
                          ),
                          cacheKey: mediaPreviewCacheKey,
                          width: _kAutocompleteMediaPreviewSize,
                          height: _kAutocompleteMediaPreviewSize,
                          fit: forkAutocompleteMediaPreviewFit(
                            mediaPreviewCacheKey,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: _kAutocompleteAvatarGap),
                  ],
                  if (_showsEmojiPreview) ...<Widget>[
                    ExcludeSemantics(
                      child: SizedBox(
                        width: _kAutocompleteEmojiPreviewSize,
                        height: _kAutocompleteEmojiPreviewSize,
                        child: emojiSurrogates != null
                            ? UnicodeEmojiWidget(
                                emoji: emojiSurrogates!,
                                size: _kAutocompleteEmojiPreviewSize,
                              )
                            : CachedNetworkImage(
                                imageUrl: emojiImageUrl!,
                                cacheKey: emojiCacheKey,
                                width: _kAutocompleteEmojiPreviewSize,
                                height: _kAutocompleteEmojiPreviewSize,
                              ),
                      ),
                    ),
                    const SizedBox(width: _kAutocompleteAvatarGap),
                  ],
                  Expanded(
                    child: _AutocompleteNameAndDescription(
                      title: title,
                      titleStyle: titleStyle,
                      nameOverride: _forkPersonaName(context, titleStyle),
                      description: subtitle,
                      descriptionStyle: context.textStyles.timestamp.copyWith(
                        fontSize: _kAutocompleteDescFontSize,
                        height: 1.33,
                        color: context.colors.textPrimaryMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Fork: the persona tag badge and owner avatar next to the name. Returns null
  // for rows without them, which keep upstream's plain name.
  Widget? _forkPersonaName(BuildContext context, TextStyle titleStyle) {
    final bool hasDecoration =
        (personaTagText?.trim().isNotEmpty ?? false) ||
        (personaTagIcon?.trim().isNotEmpty ?? false) ||
        (personaOwnerUserId?.isNotEmpty ?? false);
    if (!hasDecoration) {
      return null;
    }
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double maxAvailable = constraints.maxWidth;
        if (!maxAvailable.isFinite || maxAvailable <= 0) {
          return Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: titleStyle,
          );
        }

        final String? tagText =
            (personaTagText != null && personaTagText!.trim().isNotEmpty)
            ? personaTagText!.trim()
            : null;
        final String? tagIcon =
            (personaTagIcon != null && personaTagIcon!.trim().isNotEmpty)
            ? personaTagIcon!.trim()
            : null;
        final bool hasOwnerAvatar =
            personaOwnerUserId != null && personaOwnerUserId!.isNotEmpty;

        if (tagText == null && tagIcon == null && !hasOwnerAvatar) {
          return Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: titleStyle,
          );
        }

        final TextPainter namePainter = TextPainter(
          text: TextSpan(text: title, style: titleStyle),
          maxLines: 1,
          textDirection: Directionality.of(context),
        )..layout();
        final double naturalNameWidth = namePainter.width;
        const double gap = 4;

        double fullBadgeWidth;
        if (tagText != null) {
          final TextPainter tagPainter = TextPainter(
            text: TextSpan(
              text: tagText.toUpperCase(),
              style: context.textStyles.smallText.copyWith(
                fontSize: 10,
                height: 1,
              ),
            ),
            maxLines: 1,
            textDirection: Directionality.of(context),
          )..layout();
          fullBadgeWidth = tagPainter.width + (tagIcon != null ? 23.5 : 11.0);
        } else if (tagIcon != null) {
          fullBadgeWidth = 16.0;
        } else {
          fullBadgeWidth = 16.0;
        }

        // Priority 1: Full name and full tag fit completely without shortening name
        if (naturalNameWidth + gap + fullBadgeWidth <= maxAvailable) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: titleStyle,
                ),
              ),
              const SizedBox(width: gap),
              if (tagText != null)
                FluxerUserTag(label: tagText, iconUrl: tagIcon)
              else if (tagIcon != null)
                ClipOval(
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: CachedNetworkImage(
                      imageUrl: tagIcon,
                      width: 16,
                      height: 16,
                      fit: BoxFit.cover,
                      errorBuilder:
                          (
                            BuildContext context,
                            Object error,
                            StackTrace? stackTrace,
                          ) => const SizedBox(width: 16, height: 16),
                    ),
                  ),
                )
              else if (hasOwnerAvatar)
                ClipOval(
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: FluxerAvatar.user(
                      key: ValueKey<String>(
                        'auto-persona-owner-$personaOwnerUserId-${personaOwnerAvatarUrl ?? ''}',
                      ),
                      userId: personaOwnerUserId,
                      imageUrl: personaOwnerAvatarUrl,
                      fallbackText: personaOwnerFallbackText ?? '',
                      avatarColor: personaOwnerAvatarColor,
                      size: 16,
                      showStatus: false,
                    ),
                  ),
                ),
            ],
          );
        }

        // Priority 2: Full name and tag icon (or owner avatar) fit completely without shortening name
        final bool hasIconBadge =
            tagIcon != null || (tagText == null && hasOwnerAvatar);
        final double iconBadgeWidth = (tagText != null && tagIcon != null)
            ? 18.0
            : 16.0;

        if (hasIconBadge &&
            (naturalNameWidth + gap + iconBadgeWidth <= maxAvailable)) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: titleStyle,
                ),
              ),
              const SizedBox(width: gap),
              if (tagText != null && tagIcon != null)
                FluxerUserTag(
                  label: tagText,
                  iconUrl: tagIcon,
                  forceIconOnly: true,
                )
              else if (tagIcon != null)
                ClipOval(
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: CachedNetworkImage(
                      imageUrl: tagIcon,
                      width: 16,
                      height: 16,
                      fit: BoxFit.cover,
                      errorBuilder:
                          (
                            BuildContext context,
                            Object error,
                            StackTrace? stackTrace,
                          ) => const SizedBox(width: 16, height: 16),
                    ),
                  ),
                )
              else if (hasOwnerAvatar)
                ClipOval(
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: FluxerAvatar.user(
                      key: ValueKey<String>(
                        'auto-persona-owner-$personaOwnerUserId-${personaOwnerAvatarUrl ?? ''}',
                      ),
                      userId: personaOwnerUserId,
                      imageUrl: personaOwnerAvatarUrl,
                      fallbackText: personaOwnerFallbackText ?? '',
                      avatarColor: personaOwnerAvatarColor,
                      size: 16,
                      showStatus: false,
                    ),
                  ),
                ),
            ],
          );
        }

        // Priority 3: Omit tag completely so name is not shortened at all
        return Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: titleStyle,
        );
      },
    );
  }
}

class _AutocompleteNameAndDescription extends StatelessWidget {
  const _AutocompleteNameAndDescription({
    required this.title,
    required this.titleStyle,
    required this.description,
    required this.descriptionStyle,
    this.nameOverride,
  });

  // Fork: shown instead of the plain name (see _forkPersonaName).
  final Widget? nameOverride;
  final String title;
  final TextStyle titleStyle;
  final String? description;
  final TextStyle descriptionStyle;

  @override
  Widget build(BuildContext context) {
    final Widget name =
        nameOverride ??
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: titleStyle,
        );
    final String? text = description?.trim();
    if (text == null || text.isEmpty) {
      return name;
    }
    final TextPainter descriptionMinPainter = TextPainter(
      text: TextSpan(text: '0' * 10, style: descriptionStyle),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final double descriptionMin = descriptionMinPainter.width.ceilToDouble();
    descriptionMinPainter.dispose();
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return Row(
          children: <Widget>[
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: math.max(
                  0,
                  constraints.maxWidth -
                      _kAutocompleteDescMarginLeft -
                      descriptionMin,
                ),
              ),
              child: name,
            ),
            const SizedBox(width: _kAutocompleteDescMarginLeft),
            Expanded(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: descriptionStyle,
              ),
            ),
          ],
        );
      },
    );
  }
}

class ComposerAutocompleteGifGrid extends StatelessWidget {
  const ComposerAutocompleteGifGrid({
    required this.gifs,
    required this.selectedIndex,
    required this.empty,
    super.key,
  });

  final List<ComposerAutocompleteGifTile> gifs;
  final int selectedIndex;
  final bool empty;

  @override
  Widget build(BuildContext context) {
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final bool light = Theme.of(context).brightness == Brightness.light;
    final Color selectedBorder = light
        ? context.colors.brandPrimary
        : context.colors.brandPrimaryLight;
    return SizedBox(
      height: _kAutocompleteGifContainerHeight,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Semantics(
              header: true,
              child: Text(
                l10n.composerAutocompleteGifsHeading,
                style: context.textStyles.bodyMedium.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: context.colors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 8),
            if (empty || gifs.isEmpty)
              Expanded(child: _ComposerAutocompleteGifEmpty(l10n: l10n))
            else
              Expanded(
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: gifs.length,
                  separatorBuilder: (BuildContext _, int _) =>
                      const SizedBox(width: 4),
                  itemBuilder: (BuildContext _, int i) {
                    final ComposerAutocompleteGifTile gif = gifs[i];
                    final bool selected = i == selectedIndex;
                    return Semantics(
                      container: true,
                      button: true,
                      selected: selected,
                      label: gif.title,
                      onTap: gif.onTap,
                      excludeSemantics: true,
                      child: GestureDetector(
                        onTap: gif.onTap,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: context.colors.backgroundSecondary,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: selected
                                  ? selectedBorder
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: SizedBox(
                              width: _kAutocompleteGifTileWidth,
                              height: _kAutocompleteGifTileHeight,
                              child: CachedNetworkImage(
                                imageUrl: gif.imageUrl,
                                httpHeaders: AttachmentRequestAuth.headersFor(
                                  gif.imageUrl,
                                ),
                                fit: BoxFit.cover,
                                width: _kAutocompleteGifTileWidth,
                                height: _kAutocompleteGifTileHeight,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ComposerAutocompleteGifEmpty extends StatelessWidget {
  const _ComposerAutocompleteGifEmpty({required this.l10n});

  final FluxerLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PhosphorIcon(
              PhosphorIconsBold.smileySad,
              size: 32,
              color: colors.textTertiary,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.composerAutocompleteNoGifs,
              textAlign: TextAlign.center,
              style: context.textStyles.bodyMedium.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.gifPickerNoResultsDescription,
              textAlign: TextAlign.center,
              style: context.textStyles.bodySmall.copyWith(
                color: colors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
