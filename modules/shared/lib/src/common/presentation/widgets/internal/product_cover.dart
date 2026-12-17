import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/src/common/presentation/illustrations/cover_art_illustration.dart';

/// The cover photo of an event or place card: [image] covering the box on
/// `Surface Container High`, or the default mountain art (`DsCoverArt`)
/// when there is no photo or it fails to load. [alt] (BRQ-02 R12, BRQ-04)
/// names the picture for screen readers, also on the fallback art; without
/// it the picture is decorative.
class ProductCover extends StatelessWidget {
  const ProductCover({required this.image, required this.alt, super.key});

  final ImageProvider? image;
  final String? alt;

  @override
  Widget build(BuildContext context) {
    final image = this.image;
    final alt = this.alt;
    final hasAlt = alt != null && alt.isNotEmpty;
    final art = Semantics(
      image: hasAlt,
      label: hasAlt ? alt : null,
      excludeSemantics: true,
      child: const DsCoverArt(CoverArtIllustration()),
    );
    if (image == null) return art;
    return ColoredBox(
      color: context.dsColors.surfaceContainerHigh,
      child: Image(
        image: image,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        semanticLabel: hasAlt ? alt : null,
        excludeFromSemantics: !hasAlt,
        errorBuilder: (context, error, stackTrace) => art,
      ),
    );
  }
}
