import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/src/common/media/media_url.dart';

/// An [ImageProvider] for a media file (for example an avatar) the backend
/// returns as [url]; null when [resolveMediaUrl] gives no address for it.
/// [baseUrl] and [isDevelopment] are explained there.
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
  bool isDevelopment = Env.isDevelopment,
}) {
  final resolved = resolveMediaUrl(
    url,
    baseUrl: baseUrl,
    isDevelopment: isDevelopment,
  );
  if (resolved == null) return null;
  final image = _MediaImage(
    NetworkImage(version == null ? resolved : '$resolved#$version'),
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

/// Loads [_image] and keeps an `https` picture on `https`: a redirect to plain
/// `http` fails, except to this device itself.
@immutable
class _MediaImage extends ImageProvider<NetworkImage> {
  const _MediaImage(this._image);

  final NetworkImage _image;

  @override
  Future<NetworkImage> obtainKey(ImageConfiguration configuration) =>
      _image.obtainKey(configuration);

  @override
  ImageStreamCompleter loadImage(
    NetworkImage key,
    ImageDecoderCallback decode,
  ) => runZoned(
    () => key.loadImage(key, decode),
    // Flutter reads this value before every connection, a redirect included.
    zoneValues: {
      if (key.url.startsWith('https:')) #flutter.io.allow_http: false,
    },
  );

  @override
  bool operator ==(Object other) =>
      other is _MediaImage && other._image == _image;

  @override
  int get hashCode => _image.hashCode;
}
