import 'package:design_system/src/foundation/illustrations/ds_illustration_art.dart';
import 'package:design_system/src/foundation/illustrations/internal/ds_svg_color_mapper.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The SVG file of [art] drawn in the colours of the current theme: each
/// colour of `art.colorsOf(context)` replaces the exported one while the
/// file is parsed.
///
/// The one recolouring mechanism of the design system; `DsIllustration`,
/// `DsAuthHeroArt` and `DsCoverArt` are built on it.
class DsRecoloredSvg extends StatelessWidget {
  const DsRecoloredSvg(
    this.art, {
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.semanticLabel,
    super.key,
  });

  final DsIllustrationArt art;
  final double? width;
  final double? height;
  final BoxFit fit;
  final AlignmentGeometry alignment;

  /// Announced by screen readers; null or empty leaves the picture
  /// decorative.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final semanticLabel = this.semanticLabel;
    final labelled = semanticLabel != null && semanticLabel.isNotEmpty;
    return SvgPicture(
      SvgAssetLoader(
        art.assetPath,
        colorMapper: DsSvgColorMapper(art.colorsOf(context)),
      ),
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      semanticsLabel: labelled ? semanticLabel : null,
      excludeFromSemantics: !labelled,
    );
  }
}
