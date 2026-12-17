/// Builds a path from a route [pattern] such as `/event/:eventId`.
///
/// Every `:name` segment is replaced by the encoded value in [params]; every
/// non-null entry of [query] becomes a query parameter. Only primitive values
/// travel in a path.
String buildClientPath(
  String pattern, {
  Map<String, String> params = const {},
  Map<String, Object?> query = const {},
}) {
  final path = pattern.replaceAllMapped(RegExp(r':(\w+)'), (match) {
    final value = params[match.group(1)];
    if (value == null) {
      throw ArgumentError('Missing path parameter ${match.group(1)}');
    }
    return Uri.encodeComponent(value);
  });
  final parameters = <String, String>{
    for (final entry in query.entries)
      if (entry.value != null) entry.key: '${entry.value}',
  };
  if (parameters.isEmpty) return path;
  return Uri(path: path, queryParameters: parameters).toString();
}
