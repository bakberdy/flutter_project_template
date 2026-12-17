import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Replaces each exported colour found in [colors] while the SVG is parsed;
/// the alpha of the file is kept and any other colour stays as exported.
///
/// Equal mappers give equal picture cache keys, so a theme change parses
/// the file again and the same theme reuses the picture.
@immutable
class DsSvgColorMapper extends ColorMapper {
  const DsSvgColorMapper(this.colors);

  /// Opaque exported ARGB -> replacement.
  final Map<int, Color> colors;

  @override
  Color substitute(
    String? id,
    String elementName,
    String attributeName,
    Color color,
  ) {
    final replacement = colors[color.toARGB32() | 0xFF000000];
    if (replacement == null) return color;
    return replacement.withValues(alpha: replacement.a * color.a);
  }

  @override
  bool operator ==(Object other) =>
      other is DsSvgColorMapper && mapEquals(other.colors, colors);

  @override
  int get hashCode => Object.hashAllUnordered(
    colors.entries.map((entry) => Object.hash(entry.key, entry.value)),
  );
}
