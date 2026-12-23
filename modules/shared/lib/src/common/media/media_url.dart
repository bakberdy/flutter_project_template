import 'package:core/core.dart';

/// The absolute address of a media file (for example an avatar) the backend
/// returns as [url]; null without one, or when the app may not load it.
///
/// A relative [url] resolves against the origin of [baseUrl] (its path is
/// ignored). The address must be `https`; a development build
/// ([isDevelopment]) also takes `http` to a server on this machine or the
/// local network.
String? resolveMediaUrl(
  String? url, {
  String? baseUrl,
  bool isDevelopment = Env.isDevelopment,
}) {
  final value = url?.trim() ?? '';
  if (value.isEmpty) return null;
  try {
    var address = Uri.parse(value);
    if (!address.hasScheme) {
      final server = Uri.parse(baseUrl?.trim() ?? '').replace(path: '/');
      address = server.resolveUri(address);
    }
    return _mayLoad(address, isDevelopment: isDevelopment)
        ? address.toString()
        : null;
  } on FormatException {
    return null;
  }
}

bool _mayLoad(Uri address, {required bool isDevelopment}) =>
    switch (address.scheme) {
      'https' => address.host.isNotEmpty,
      'http' => isDevelopment && _isLocal(address.host),
      _ => false,
    };

/// Whether [host] is this machine, or a `.local` name or private address
/// (RFC 1918) of the local network.
bool _isLocal(String host) {
  if (host == 'localhost' || host == '::1' || host.endsWith('.local')) {
    return true;
  }
  // Any other name throws a FormatException here, so its address is refused.
  return switch (Uri.parseIPv4Address(host)) {
    [127 || 10, ...] || [192, 168, ...] => true,
    [172, final second, ...] => second >= 16 && second < 32,
    _ => false,
  };
}
