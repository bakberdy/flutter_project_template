import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/src/common/media/media_url.dart';

/// A cached [ImageProvider] for a media file (for example an avatar) the
/// backend returns as [url], resolved with [resolveMediaUrl] against
/// [baseUrl]; null when there is no URL to load.
///
/// The same URL (and [version]) always gives an equal provider, so a second
/// display is served from the memory cache. On Android, iOS and desktop the
/// bytes are also kept in a disk cache that survives restarts; on web only
/// the memory cache (and the browser's HTTP cache) applies.
///
/// [version] (for example the profile's `updatedAt`) becomes part of the
/// cache key, so a new photo uploaded under the same URL is fetched again.
/// A caller without a version evicts the old photo after an upload with
/// `CachedNetworkImageProvider.evictFromCache(url)` (the resolved URL).
///
/// [maxWidth] and [maxHeight] (physical pixels, see [mediaDecodeSize])
/// shrink the cached image to fit that box, so a small avatar is not
/// decoded at full size; the aspect ratio is kept.
ImageProvider? resolveMediaImage(
  String? url, {
  String? baseUrl,
  Object? version,
  int? maxWidth,
  int? maxHeight,
}) => switch (resolveMediaUrl(url, baseUrl: baseUrl)) {
  final resolved? => CachedNetworkImageProvider(
    resolved,
    cacheKey: version == null ? null : '$resolved#$version',
    maxWidth: maxWidth,
    maxHeight: maxHeight,
  ),
  null => null,
};

/// The physical pixel size of a [logical] dp box on this screen, for the
/// `maxWidth` / `maxHeight` of [resolveMediaImage].
int mediaDecodeSize(BuildContext context, double logical) =>
    (logical * MediaQuery.devicePixelRatioOf(context)).ceil();
