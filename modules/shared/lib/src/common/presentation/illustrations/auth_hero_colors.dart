import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';

/// The colour role a paint of `Product/Shared/AuthHero` is bound to in
/// Figma.
enum AuthHeroRole {
  brand,
  tertiaryContainer,
  onSurface,
  surface,
  onPrimary,
}

/// The colours of the Figma SVG export of `Product/Shared/AuthHero`
/// (`61509:1649`, read 2026-11-20; the frame background removed): the
/// `Light` mode values of its five bound roles. `DsAuthHeroArt` paints
/// each in the colour of the current theme.
abstract final class AuthHeroColors {
  /// Opaque ARGB of an exported `Light` colour → its theme role.
  static const Map<int, AuthHeroRole> roles = {
    0xFF5726D2: AuthHeroRole.brand,
    0xFFFFB84D: AuthHeroRole.tertiaryContainer,
    0xFF1D1D1D: AuthHeroRole.onSurface,
    0xFFFAFAFA: AuthHeroRole.surface,
    0xFFFFFFFF: AuthHeroRole.onPrimary,
  };

  /// The colour each exported colour is painted in under [context].
  static Map<int, Color> resolve(BuildContext context) {
    final scheme = context.dsColors;
    final brand = context.dsBrand.brand;
    Color paint(AuthHeroRole role) => switch (role) {
      AuthHeroRole.brand => brand,
      AuthHeroRole.tertiaryContainer => scheme.tertiaryContainer,
      AuthHeroRole.onSurface => scheme.onSurface,
      AuthHeroRole.surface => scheme.surface,
      AuthHeroRole.onPrimary => scheme.onPrimary,
    };
    return {
      for (final MapEntry(:key, :value) in roles.entries) key: paint(value),
    };
  }
}
