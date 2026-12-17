import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Paints one icon of the design-system set.
///
/// Size, color and opacity come from the parent [IconTheme], the way
/// Material's `Icon` reads them, so the glyph follows the label color of the
/// component around it. With no component in between that is the icon theme
/// of `DsTheme`: `onSurface` at `DsSize.icon`. The color of the SVG
/// file is never shown.
class DsIcon extends StatelessWidget {
  const DsIcon(
    this.icon, {
    this.size,
    this.color,
    this.semanticLabel,
    super.key,
  });

  final DsIcons icon;

  /// Width and height in dp, instead of the size of the parent [IconTheme].
  final double? size;

  /// Glyph color, instead of the color of the parent [IconTheme]. The
  /// opacity of the [IconTheme] is applied to it as well.
  final Color? color;

  /// Announced by screen readers. A decorative icon leaves it null or empty
  /// and is excluded from semantics.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final size = this.size ?? theme.size;
    final color = this.color ?? theme.color;
    final opacity = theme.opacity;
    final semanticLabel = this.semanticLabel;
    final labelled = semanticLabel != null && semanticLabel.isNotEmpty;

    return SvgPicture.asset(
      icon.assetPath,
      package: DsIcons.package,
      width: size,
      height: size,
      // `IconTheme.of` always resolves color and opacity; the guard only
      // satisfies their nullable types.
      colorFilter: color == null || opacity == null
          ? null
          : ColorFilter.mode(
              color.withValues(alpha: color.a * opacity),
              BlendMode.srcIn,
            ),
      semanticsLabel: labelled ? semanticLabel : null,
      excludeFromSemantics: !labelled,
    );
  }
}
