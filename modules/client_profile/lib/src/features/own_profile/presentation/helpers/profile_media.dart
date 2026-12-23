import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// A profile photo decoded for a [logicalWidth] wide slot; null without a
/// photo, or when [resolveMediaUrl] refuses its address.
ImageProvider? profileImageProvider(
  BuildContext context,
  String? url, {
  required double logicalWidth,
}) => resolveMediaImage(url, maxWidth: mediaDecodeSize(context, logicalWidth));
