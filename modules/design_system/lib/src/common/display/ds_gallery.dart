import 'package:design_system/src/common/display/ds_gallery_image.dart';
import 'package:design_system/src/common/display/internal/ds_gallery_carousel.dart';
import 'package:design_system/src/common/display/internal/ds_gallery_grid.dart';
import 'package:design_system/src/common/display/internal/ds_gallery_placeholder.dart';
import 'package:design_system/src/common/display/internal/ds_gallery_tile.dart';
import 'package:design_system/src/foundation/extensions/design_system_localization_x.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:material_ui/material_ui.dart';

/// Figma property `Layout` of `Shared/Gallery`.
enum DsGalleryLayout { grid, carousel }

/// Figma property `Status` of `Shared/Gallery`.
enum DsGalleryStatus { loaded, loading, empty, error }

/// `Shared/Gallery`: photos in a grid of two columns or in a carousel,
/// filling the width it is given.
///
/// `Status=Loading` shows photo placeholders and is announced as
/// "Loading". `Status=Empty` (also a loaded gallery with no [images]) shows
/// [emptyState] and `Status=Error` shows [errorState]; the gallery adds no
/// texts of its own there. Photos open nothing by themselves: a tap is
/// reported to [onImageTap] with the photo index; a tappable photo
/// without `alt` is named by its position ("2 of 5").
class DsGallery extends StatelessWidget {
  const DsGallery({
    required this.images,
    this.layout = DsGalleryLayout.grid,
    this.status = DsGalleryStatus.loaded,
    this.emptyState,
    this.errorState,
    this.onImageTap,
    this.initialIndex = 0,
    this.onPageChanged,
    super.key,
  });

  final List<DsGalleryImage> images;
  final DsGalleryLayout layout;
  final DsGalleryStatus status;

  /// Shown for `Status=Empty`, for example a `StateView`.
  final Widget? emptyState;

  /// Shown for `Status=Error`, for example a `StateView` with a retry.
  final Widget? errorState;

  /// Called with the index of the tapped photo; null makes photos static.
  final ValueChanged<int>? onImageTap;

  /// First photo of the carousel, read once when the carousel is created;
  /// later changes are ignored.
  final int initialIndex;

  /// Called with the index of the photo the carousel moved to.
  final ValueChanged<int>? onPageChanged;

  @override
  Widget build(BuildContext context) {
    final effective = status == DsGalleryStatus.loaded && images.isEmpty
        ? DsGalleryStatus.empty
        : status;
    final onImageTap = this.onImageTap;
    return switch (effective) {
      DsGalleryStatus.empty => emptyState ?? const SizedBox.shrink(),
      DsGalleryStatus.error => errorState ?? const SizedBox.shrink(),
      DsGalleryStatus.loading => Semantics(
        container: true,
        label: context.designL10n.actionLoading,
        child: ExcludeSemantics(
          child: switch (layout) {
            DsGalleryLayout.grid => const DsGalleryGrid(
              children: [
                DsGalleryPlaceholder(height: DsSize.galleryGridTile),
                DsGalleryPlaceholder(height: DsSize.galleryGridTile),
              ],
            ),
            DsGalleryLayout.carousel => const DsGalleryPlaceholder(
              height: DsSize.galleryCarouselImage,
            ),
          },
        ),
      ),
      DsGalleryStatus.loaded => switch (layout) {
        DsGalleryLayout.grid => DsGalleryGrid(
          children: [
            for (final (index, photo) in images.indexed)
              DsGalleryTile(
                photo: photo,
                height: DsSize.galleryGridTile,
                fallbackLabel: context.designL10n.galleryCounter(
                  index + 1,
                  images.length,
                ),
                onTap: onImageTap == null ? null : () => onImageTap(index),
              ),
          ],
        ),
        DsGalleryLayout.carousel => DsGalleryCarousel(
          photos: images,
          initialIndex: initialIndex,
          onImageTap: onImageTap,
          onPageChanged: onPageChanged,
        ),
      },
    };
  }
}
