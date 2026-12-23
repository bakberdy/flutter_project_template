import 'package:flutter/widgets.dart';
import 'package:shared/src/common/media/media_url.dart';

/// An [ImageProvider] for a media file (for example an avatar) the backend
/// returns as [url], resolved with [resolveMediaUrl] against [baseUrl]; null
/// when there is no URL to load.
///
/// The picture is kept in the memory cache of Flutter only, never in a file:
/// it may show a person. The same URL (and [version]) always gives an equal
/// provider, so a second display is served from that cache; after a restart of
/// the app it is downloaded again.
///
/// [version] (for example the profile's `updatedAt`) becomes part of the
/// cache key, so a new photo uploaded under the same URL is fetched again. It
/// is the fragment of the address, which is never sent to the server.
///
/// [maxWidth] and [maxHeight] (physical pixels, see [mediaDecodeSize])
/// shrink the decoded image to fit that box, so a small avatar is not
/// decoded at full size; the aspect ratio is kept.
ImageProvider? resolveMediaImage(
  String? url, {
  String? baseUrl,
  Object? version,
  int? maxWidth,
  int? maxHeight,
}) {
  final resolved = resolveMediaUrl(url, baseUrl: baseUrl);
  if (resolved == null) return null;
  final image = NetworkImage(
    version == null ? resolved : '$resolved#$version',
  );
  if (maxWidth == null && maxHeight == null) return image;
  return ResizeImage(
    image,
    width: maxWidth,
    height: maxHeight,
    policy: ResizeImagePolicy.fit,
  );
}

/// The physical pixel size of a [logical] dp box on this screen, for the
/// `maxWidth` / `maxHeight` of [resolveMediaImage].
int mediaDecodeSize(BuildContext context, double logical) =>
    (logical * MediaQuery.devicePixelRatioOf(context)).ceil();
