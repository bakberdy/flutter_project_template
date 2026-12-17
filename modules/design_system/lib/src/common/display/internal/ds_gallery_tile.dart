import 'package:design_system/src/common/actions/internal/ds_action_frame.dart';
import 'package:design_system/src/common/actions/internal/ds_action_style.dart';
import 'package:design_system/src/common/display/ds_gallery_image.dart';
import 'package:design_system/src/common/display/internal/ds_image_surface.dart';
import 'package:design_system/src/foundation/extensions/build_context_ds_x.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:material_ui/material_ui.dart';

/// One photo of `Shared/Gallery`: a `Shared/Image` body with Corner/Large
/// at [height], filling the width it is given. With [onTap] the photo is a
/// button (focus ring `Primary`) that only reports the tap; without `alt`
/// it is named by [fallbackLabel].
class DsGalleryTile extends StatelessWidget {
  const DsGalleryTile({
    required this.photo,
    required this.height,
    this.fallbackLabel,
    this.onTap,
    super.key,
  });

  final DsGalleryImage photo;
  final double height;

  /// Names a tappable photo that has no `alt`, for example "2 of 5".
  final String? fallbackLabel;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final surface = SizedBox(
      height: height,
      child: DsImageSurface(
        image: photo.image,
        shape: DsShape.shapeLarge,
        alt: photo.alt,
        errorMessage: photo.errorMessage,
      ),
    );
    final onTap = this.onTap;
    if (onTap == null) return surface;
    final scheme = context.dsColors;
    return DsActionFrame(
      style: DsActionStyle(
        content: scheme.onSurface,
        stateLayer: scheme.onSurface,
        focusRing: scheme.primary,
      ),
      shape: DsShape.shapeLarge,
      enabled: true,
      onTap: onTap,
      touchTarget: Size.zero,
      semanticLabel: (photo.alt?.isEmpty ?? true) ? fallbackLabel : null,
      child: surface,
    );
  }
}
