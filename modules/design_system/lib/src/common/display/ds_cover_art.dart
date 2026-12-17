import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/illustrations/ds_illustration_art.dart';
import 'package:design_system/src/foundation/illustrations/ds_recolored_svg.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:material_ui/material_ui.dart';

/// The default cover (BRQ-02 S1, "the default mountain cover"): the
/// `Mountains` art of `Product/Shared/ProfileHeader` on `Surface
/// Container`, its lines in `Outline Variant` and `Brand` of the current
/// theme.
///
/// Fills the box it is given and covers it, keeping the mountains at the
/// bottom; an unbounded side takes the Figma frame size
/// ([DsSize.coverArt], 440 × 200). Decorative: excluded from semantics.
class DsCoverArt extends StatelessWidget {
  const DsCoverArt(this.art, {super.key});

  final DsIllustrationArt art;

  @override
  Widget build(BuildContext context) {
    final scheme = context.dsColors;
    return LayoutBuilder(
      builder: (context, constraints) => ColoredBox(
        color: scheme.surfaceContainer,
        child: SizedBox(
          width: constraints.hasBoundedWidth
              ? constraints.maxWidth
              : DsSize.coverArt.width,
          height: constraints.hasBoundedHeight
              ? constraints.maxHeight
              : DsSize.coverArt.height,
          child: DsRecoloredSvg(
            art,
            fit: BoxFit.cover,
            alignment: Alignment.bottomCenter,
          ),
        ),
      ),
    );
  }
}
