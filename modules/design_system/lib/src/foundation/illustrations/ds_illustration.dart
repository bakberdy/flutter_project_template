import 'package:design_system/src/foundation/illustrations/ds_illustration_art.dart';
import 'package:design_system/src/foundation/illustrations/ds_recolored_svg.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/Illustration/Status`: one status scene, without a background,
/// in the colours of the current theme.
///
/// The scene is the [art] the caller passes: the design system holds no
/// illustration file. The size is [width] × 3/4 of it (Figma 240 × 180;
/// resized proportionally).
///
/// Decorative by default: with no [semanticLabel] (or an empty one) it is
/// excluded from semantics.
class DsIllustration extends StatelessWidget {
  const DsIllustration(
    this.art, {
    this.width = DsSize.illustrationWidth,
    this.semanticLabel,
    super.key,
  }) : assert(
         width > 0 && width < double.infinity,
         'An illustration needs a finite positive width',
       );

  final DsIllustrationArt art;

  /// Width in dp; the height keeps the Figma 4 : 3 ratio.
  final double width;

  /// Announced by screen readers; null or empty leaves the scene
  /// decorative.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => DsRecoloredSvg(
    art,
    width: width,
    height: width * DsSize.illustrationAspect,
    semanticLabel: semanticLabel,
  );
}
