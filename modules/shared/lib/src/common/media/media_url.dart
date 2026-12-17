/// The absolute URL of a media file (for example an avatar) the backend
/// returns as [url].
///
/// An absolute [url] passes through; a relative one resolves against the
/// origin of [baseUrl] (its path is ignored); a null or blank [url] gives
/// null. Without a usable [baseUrl] a relative [url] is returned trimmed.
String? resolveMediaUrl(String? url, {String? baseUrl}) {
  final value = url?.trim() ?? '';
  if (value.isEmpty) return null;
  if (Uri.tryParse(value)?.hasScheme ?? false) return value;
  final base = Uri.tryParse(baseUrl?.trim() ?? '');
  if (base == null || !base.hasScheme) return value;
  return base
      .replace(path: '/')
      .resolve(value.startsWith('/') ? value : '/$value')
      .toString();
}
