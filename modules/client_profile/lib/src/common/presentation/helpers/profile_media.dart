import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:shared/shared.dart';

/// A profile photo decoded for a [logicalWidth] wide slot; null without a
/// photo. A `file:` address is a picture on this device, anything else is an
/// absolute web address.
ImageProvider? profileImageProvider(
  BuildContext context,
  String? url, {
  required double logicalWidth,
}) {
  if (url == null) return null;
  final width = mediaDecodeSize(context, logicalWidth);
  final uri = Uri.tryParse(url);
  if (uri != null && uri.scheme == 'file') {
    return ResizeImage(FileImage(File.fromUri(uri)), width: width);
  }
  return resolveMediaImage(url, version: url, maxWidth: width);
}
