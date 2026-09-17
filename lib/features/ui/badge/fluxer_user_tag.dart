import 'dart:math' as math;

import 'package:fluxer_app/core/theme/fluxer_fonts.dart';
import 'package:fluxer_app/core/theme/fluxer_theme_extension.dart';
import 'package:fluxer_app/l10n/generated/fluxer_localizations.dart';
import 'package:fluxer_app/material_ui.dart';

// Fork imports.
// ignore: directives_ordering
import 'package:cached_network_image_ce/cached_network_image.dart';

const double _kTagFontSize = 10;
const double _kTagMinHeight = 15;
const double _kTagPaddingHorizontal = 5.6;
const double _kTagPaddingVertical = 2;
const double _kTagRadius = 4;

class FluxerUserTag extends StatelessWidget {
  const FluxerUserTag({
    this.iconUrl,
    this.forceIconOnly = false,
    this.isSystem = false,
    this.label,
    super.key,
  });

  /// Fork: a persona display tag's icon, shown before the label.
  final String? iconUrl;

  /// Fork: leaves the label out when there is an icon.
  final bool forceIconOnly;
  final bool isSystem;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final FluxerLocalizations l10n = FluxerLocalizations.of(context);
    final String label =
        this.label ?? (isSystem ? l10n.userTagSystem : l10n.userTagBot);
    final colors = context.colors;
    final double capHeight =
        MediaQuery.textScalerOf(context).scale(_kTagFontSize) *
        FluxerFonts.sansCapHeight;
    final double height = math.max(
      _kTagMinHeight,
      capHeight + 2 * _kTagPaddingVertical,
    );
    if (iconUrl?.trim() case final String icon when icon.isNotEmpty) {
      return _forkIconTag(context, icon, label, height, capHeight);
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.brandPrimary,
        borderRadius: BorderRadius.circular(_kTagRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: _kTagPaddingHorizontal),
        child: SizedBox(
          height: height,
          child: Baseline(
            baseline: (height + capHeight) / 2,
            baselineType: TextBaseline.alphabetic,
            child: Text(
              label.toUpperCase(),
              style: context.textStyles.smallText.copyWith(
                color: colors.brandPrimaryFill,
                fontSize: _kTagFontSize,
                fontWeight: FontWeight.w600,
              ),
              softWrap: false,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }

  /// Fork: the tag with an icon, in the size and type upstream gives a tag.
  Widget _forkIconTag(
    BuildContext context,
    String icon,
    String label,
    double height,
    double capHeight,
  ) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.brandPrimary,
        borderRadius: BorderRadius.circular(_kTagRadius),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: forceIconOnly ? 3.5 : 4.5),
        child: SizedBox(
          height: height,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: CachedNetworkImage(
                  imageUrl: icon,
                  width: 11,
                  height: 11,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
              if (!forceIconOnly) ...[
                const SizedBox(width: 3.5),
                Flexible(
                  child: SizedBox(
                    height: height,
                    child: Baseline(
                      baseline: (height + capHeight) / 2,
                      baselineType: TextBaseline.alphabetic,
                      child: Text(
                        label.toUpperCase(),
                        style: context.textStyles.smallText.copyWith(
                          color: colors.brandPrimaryFill,
                          fontSize: _kTagFontSize,
                          fontWeight: FontWeight.w600,
                        ),
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
