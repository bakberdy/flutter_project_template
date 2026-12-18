import 'package:design_system/src/common/display/internal/ds_image_surface.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Ratio` of `Shared/Image`: width ÷ height.
enum DsImageRatio {
  square(1),
  fourThree(4 / 3),
  sixteenNine(16 / 9),
  threeTwo(3 / 2);

  const DsImageRatio(this.value);

  final double value;
}

/// `Shared/Image`: an image box that fills its parent's width, takes its
/// height from [ratio] and clips to Corner/Medium on `Surface Container
/// High`.
///
/// Figma `Status` follows the caller's [image] provider: a spinner while it
/// loads, the source covering the box once loaded, the `Error` icon with
/// [errorMessage] (or the design-system "Couldn't load image") when the
/// provider fails (only the icon when the box is too short), and the
/// `Image` icon when [image] is null (`Status=Empty`). Where the bytes
/// come from is the caller's choice; apps pass a cached provider for
/// network media.
///
/// With [alt] the box is an image announced by that name, with its status
/// as the value; without [alt] the image is decorative and left out of
/// semantics, while the Error and Empty texts are still read.
/// `Interaction` belongs to the parent (a card), which wraps the image.
class DsImage extends StatelessWidget {
  const DsImage({
    this.image,
    this.ratio = DsImageRatio.square,
    this.alt,
    this.errorMessage,
    super.key,
  });

  /// Figma `Source`; null is `Status=Empty`.
  final ImageProvider? image;

  final DsImageRatio ratio;

  /// Figma `Alt`.
  final String? alt;

  /// Figma `Error Message`: one or two lines under the error icon; null
  /// uses the design-system default.
  final String? errorMessage;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: ratio.value,
    child: DsImageSurface(
      image: image,
      shape: DsShape.shapeMedium,
      alt: alt,
      errorMessage: errorMessage,
    ),
  );
}
