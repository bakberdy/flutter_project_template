import 'package:flutter/widgets.dart';

/// One photo of `Shared/Gallery` and of the image viewer: its [image]
/// provider and the [alt] that names it for screen readers.
@immutable
class DsGalleryImage {
  const DsGalleryImage({
    required this.image,
    this.alt,
    this.errorMessage,
    this.caption,
  });

  final ImageProvider image;

  /// Figma `Alt` of the nested `Shared/Image`; null makes it decorative.
  final String? alt;

  /// Figma `Error Message` of the nested `Shared/Image`.
  final String? errorMessage;

  /// A line under the photo in the image viewer; the gallery does not show
  /// it.
  final String? caption;
}
