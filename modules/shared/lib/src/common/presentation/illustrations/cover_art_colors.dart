import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';

/// The colour role a paint of the default cover art (`Mountains` in
/// `Product/Shared/ProfileHeader`) is bound to in Figma.
enum CoverArtRole { outlineVariant, brand }

/// The colours of the unmodified Figma SVG export of the default cover
/// art (`Mountains`, read 2026-11-20): `Outline Variant` and `Brand` of
/// the `Light` mode. `DsCoverArt` paints each in the colour of the
/// current theme.
abstract final class CoverArtColors {
  /// Opaque ARGB of an exported `Light` colour → its theme role.
  static const Map<int, CoverArtRole> roles = {
    0xFFC8C8C8: CoverArtRole.outlineVariant,
    0xFF5726D2: CoverArtRole.brand,
  };

  /// The colour each exported colour is painted in under [context].
  static Map<int, Color> resolve(BuildContext context) {
    final scheme = context.dsColors;
    final brand = context.dsBrand.brand;
    Color paint(CoverArtRole role) => switch (role) {
      CoverArtRole.outlineVariant => scheme.outlineVariant,
      CoverArtRole.brand => brand,
    };
    return {
      for (final MapEntry(:key, :value) in roles.entries) key: paint(value),
    };
  }
}
