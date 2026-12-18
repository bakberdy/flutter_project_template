import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';

/// The colour role a paint of `Shared/Illustration/Status` is bound to in
/// Figma. `DsIllustration` paints each role in the colour of the current
/// theme.
enum IllustrationRole {
  onSurface,
  surface,
  tertiaryContainer,
  error,
  brand,
}

/// The colours of the unmodified Figma SVG exports of
/// `Shared/Illustration/Status` (read 2026-11-20).
///
/// Most scenes use the `Light` mode of the M3 collection; their colours
/// are bound to theme roles ([roles]) and follow the theme. Figma pins
/// `Success` to `Green LT`, `Warning` to `Yellow LT` and `Info` to
/// `Blue LT`, palettes the design does not have; their colours keep the Figma
/// values ([pinned]): the exported `LT` value in a light theme, the same
/// variable's `DT` value in a dark one.
abstract final class IllustrationColors {
  /// Opaque ARGB of an exported `Light` colour → its theme role.
  static const Map<int, IllustrationRole> roles = {
    0xFF1D1D1D: IllustrationRole.onSurface,
    0xFFFAFAFA: IllustrationRole.surface,
    0xFFFFB84D: IllustrationRole.tertiaryContainer,
    0xFFBA1A1A: IllustrationRole.error,
    0xFF5726D2: IllustrationRole.brand,
  };

  /// Opaque ARGB of an exported pinned-palette colour (`LT`) → the same
  /// variable in the palette's `DT` mode.
  static const Map<int, int> pinned = {
    // Green (Success): On Surface, Primary, Primary Container, Tertiary
    // Container.
    0xFF181D18: 0xFFE0E4DB,
    0xFF376A3E: 0xFF9CD49F,
    0xFFB7F1B9: 0xFF1D5128,
    0xFFBAE8F0: 0xFF1F4D54,
    // Yellow (Warning): On Surface, Surface, Primary, Primary Container.
    0xFF1F1B13: 0xFFEBE1D4,
    0xFFFFF8F2: 0xFF17130B,
    0xFF795A0C: 0xFFE9C16C,
    0xFFFFD57D: 0xFF6D5000,
    // Blue (Info): On Surface, Surface, Primary, Primary Container,
    // Tertiary Container.
    0xFF1A1B21: 0xFFE2E2E9,
    0xFFFAF8FF: 0xFF121318,
    0xFF485E92: 0xFFB0C6FF,
    0xFFADC3FE: 0xFF2E4578,
    0xFFFBD4F7: 0xFF593D5A,
  };

  /// The colour each exported colour is painted in under [context]: a role
  /// colour takes the colour of its theme role; a pinned-palette colour
  /// stays as exported in a light theme and takes its `DT` value in a dark
  /// one.
  static Map<int, Color> resolve(BuildContext context) {
    final scheme = context.dsColors;
    final brand = context.dsBrand.brand;
    final dark = scheme.brightness == Brightness.dark;
    Color paint(IllustrationRole role) => switch (role) {
      IllustrationRole.onSurface => scheme.onSurface,
      IllustrationRole.surface => scheme.surface,
      IllustrationRole.tertiaryContainer => scheme.tertiaryContainer,
      IllustrationRole.error => scheme.error,
      IllustrationRole.brand => brand,
    };
    return {
      if (dark)
        for (final MapEntry(:key, :value) in pinned.entries) key: Color(value),
      for (final MapEntry(:key, :value) in roles.entries) key: paint(value),
    };
  }
}
