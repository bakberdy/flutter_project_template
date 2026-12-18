import 'package:design_system/src/foundation/tokens/ds_palette.dart';
import 'package:material_ui/material_ui.dart';

/// Layer 3. Builds the Material `ColorScheme` with every role named from a
/// [DsPalette]: one Figma variable, one role.
abstract final class DsColorScheme {
  static ColorScheme light() => fromPalette(DsPalette.light, Brightness.light);

  static ColorScheme dark() => fromPalette(DsPalette.dark, Brightness.dark);

  /// `background`, `onBackground` and `surfaceVariant` of the palette are
  /// left out: Material deprecated these roles.
  static ColorScheme fromPalette(DsPalette palette, Brightness brightness) =>
      ColorScheme(
        brightness: brightness,
        primary: palette.primary,
        onPrimary: palette.onPrimary,
        primaryContainer: palette.primaryContainer,
        onPrimaryContainer: palette.onPrimaryContainer,
        primaryFixed: palette.primaryFixed,
        primaryFixedDim: palette.primaryFixedDim,
        onPrimaryFixed: palette.onPrimaryFixed,
        onPrimaryFixedVariant: palette.onPrimaryFixedVariant,
        secondary: palette.secondary,
        onSecondary: palette.onSecondary,
        secondaryContainer: palette.secondaryContainer,
        onSecondaryContainer: palette.onSecondaryContainer,
        secondaryFixed: palette.secondaryFixed,
        secondaryFixedDim: palette.secondaryFixedDim,
        onSecondaryFixed: palette.onSecondaryFixed,
        onSecondaryFixedVariant: palette.onSecondaryFixedVariant,
        tertiary: palette.tertiary,
        onTertiary: palette.onTertiary,
        tertiaryContainer: palette.tertiaryContainer,
        onTertiaryContainer: palette.onTertiaryContainer,
        tertiaryFixed: palette.tertiaryFixed,
        tertiaryFixedDim: palette.tertiaryFixedDim,
        onTertiaryFixed: palette.onTertiaryFixed,
        onTertiaryFixedVariant: palette.onTertiaryFixedVariant,
        error: palette.error,
        onError: palette.onError,
        errorContainer: palette.errorContainer,
        onErrorContainer: palette.onErrorContainer,
        surface: palette.surface,
        onSurface: palette.onSurface,
        surfaceDim: palette.surfaceDim,
        surfaceBright: palette.surfaceBright,
        surfaceContainerLowest: palette.surfaceContainerLowest,
        surfaceContainerLow: palette.surfaceContainerLow,
        surfaceContainer: palette.surfaceContainer,
        surfaceContainerHigh: palette.surfaceContainerHigh,
        surfaceContainerHighest: palette.surfaceContainerHighest,
        onSurfaceVariant: palette.onSurfaceVariant,
        outline: palette.outline,
        outlineVariant: palette.outlineVariant,
        shadow: palette.shadow,
        scrim: palette.scrim,
        inverseSurface: palette.inverseSurface,
        onInverseSurface: palette.inverseOnSurface,
        inversePrimary: palette.inversePrimary,
        surfaceTint: palette.surfaceTint,
      );
}
