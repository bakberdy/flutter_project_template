import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// A profile photo decoded for a [logicalWidth] wide slot; null without a
/// photo.
ImageProvider? profileImageProvider(
  BuildContext context,
  String? url, {
  required double logicalWidth,
}) => url == null
    ? null
    : resolveMediaImage(
        url,
        baseUrl: Env.api.url,
        version: url,
        maxWidth: mediaDecodeSize(context, logicalWidth),
      );

/// Opens the avatar full screen (BRQ-02 S9.6, AC19): no action sheet. Does
/// nothing when the URL cannot be resolved.
Future<void> viewProfileAvatar(
  BuildContext context, {
  required String title,
  required String url,
  String? alt,
}) {
  // Full size: the header's avatar is decoded small.
  final full = resolveMediaImage(url, baseUrl: Env.api.url);
  if (full == null) return Future<void>.value();
  return DsImageViewer.show(
    context,
    // The title names the viewer; the photo needs no second name.
    title: title,
    images: [DsGalleryImage(image: full, alt: alt)],
    errorIllustration: StatusIllustration.serverError,
  );
}
