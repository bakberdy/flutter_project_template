import 'package:material_ui/material_ui.dart';

/// Expected values typed by hand from
/// `_bmad-output/specs/spec-design-system-migration/token-mapping.md`.
/// They are deliberately not read from the design-system token classes.

const expectedLightColors = <String, int>{
  'primary': 0xFF181818,
  'onPrimary': 0xFFFFFFFF,
  'primaryContainer': 0xFFE6E6E6,
  'onPrimaryContainer': 0xFF181818,
  'secondary': 0xFF525252,
  'onSecondary': 0xFFFFFFFF,
  'secondaryContainer': 0xFFEEEEEE,
  'onSecondaryContainer': 0xFF232323,
  'tertiary': 0xFF825500,
  'onTertiary': 0xFFFFFFFF,
  'tertiaryContainer': 0xFFFFB84D,
  'onTertiaryContainer': 0xFF525252,
  'error': 0xFFBA1A1A,
  'onError': 0xFFFFFFFF,
  'errorContainer': 0xFFFFDAD6,
  'onErrorContainer': 0xFF93000A,
  'background': 0xFFFAFAFA,
  'onBackground': 0xFF1D1D1D,
  'surface': 0xFFFAFAFA,
  'onSurface': 0xFF1D1D1D,
  'surfaceVariant': 0xFFE6E6E6,
  'onSurfaceVariant': 0xFF4A4A4A,
  'outline': 0xFF7B7B7B,
  'outlineVariant': 0xFFC8C8C8,
  'inverseSurface': 0xFF303030,
  'inverseOnSurface': 0xFFF4F4F4,
  'inversePrimary': 0xFFE5E5E5,
  'surfaceTint': 0xFF181818,
  'shadow': 0xFF000000,
  'scrim': 0xFF000000,
  'surfaceDim': 0xFFDADADA,
  'surfaceBright': 0xFFFAFAFA,
  'surfaceContainerLowest': 0xFFFFFFFF,
  'surfaceContainerLow': 0xFFF7F7F7,
  'surfaceContainer': 0xFFF2F2F2,
  'surfaceContainerHigh': 0xFFECECEC,
  'surfaceContainerHighest': 0xFFE6E6E6,
  'primaryFixed': 0xFFE6E6E6,
  'primaryFixedDim': 0xFFC8C8C8,
  'onPrimaryFixed': 0xFF1C1C1C,
  'onPrimaryFixedVariant': 0xFF474747,
  'secondaryFixed': 0xFFE6E6E6,
  'secondaryFixedDim': 0xFFC8C8C8,
  'onSecondaryFixed': 0xFF1C1C1C,
  'onSecondaryFixedVariant': 0xFF474747,
  'tertiaryFixed': 0xFFFFDDB3,
  'tertiaryFixedDim': 0xFFFFB951,
  'onTertiaryFixed': 0xFF1B1B1B,
  'onTertiaryFixedVariant': 0xFF464646,
  'brand': 0xFF5726D2,
  'onBrand': 0xFFFFFFFF,
};

const expectedDarkColors = <String, int>{
  'primary': 0xFFF5F5F5,
  'onPrimary': 0xFF181818,
  'primaryContainer': 0xFF333333,
  'onPrimaryContainer': 0xFFF5F5F5,
  'secondary': 0xFFC2C2C2,
  'onSecondary': 0xFF181818,
  'secondaryContainer': 0xFF2F2F2F,
  'onSecondaryContainer': 0xFFEEEEEE,
  'tertiary': 0xFFC5C5C5,
  'onTertiary': 0xFF303030,
  'tertiaryContainer': 0xFF444444,
  'onTertiaryContainer': 0xFFE2E2E2,
  'error': 0xFFF2B8B5,
  'onError': 0xFF601410,
  'errorContainer': 0xFF8C1D18,
  'onErrorContainer': 0xFFF9DEDC,
  'background': 0xFF121212,
  'onBackground': 0xFFE6E6E6,
  'surface': 0xFF121212,
  'onSurface': 0xFFE6E6E6,
  'surfaceVariant': 0xFF494949,
  'onSurfaceVariant': 0xFFC7C7C7,
  'outline': 0xFF929292,
  'outlineVariant': 0xFF494949,
  'inverseSurface': 0xFFE6E6E6,
  'inverseOnSurface': 0xFF303030,
  'inversePrimary': 0xFF232323,
  'surfaceTint': 0xFFF5F5F5,
  'shadow': 0xFF000000,
  'scrim': 0xFF000000,
  'surfaceDim': 0xFF121212,
  'surfaceBright': 0xFF3A3A3A,
  'surfaceContainerLowest': 0xFF0D0D0D,
  'surfaceContainerLow': 0xFF1A1A1A,
  'surfaceContainer': 0xFF202020,
  'surfaceContainerHigh': 0xFF2A2A2A,
  'surfaceContainerHighest': 0xFF353535,
  'primaryFixed': 0xFFE6E6E6,
  'primaryFixedDim': 0xFFC8C8C8,
  'onPrimaryFixed': 0xFF1B1B1B,
  'onPrimaryFixedVariant': 0xFF474747,
  'secondaryFixed': 0xFFE6E6E6,
  'secondaryFixedDim': 0xFFC8C8C8,
  'onSecondaryFixed': 0xFF1C1C1C,
  'onSecondaryFixedVariant': 0xFF474747,
  'tertiaryFixed': 0xFFE1E1E1,
  'tertiaryFixedDim': 0xFFC5C5C5,
  'onTertiaryFixed': 0xFF1C1C1C,
  'onTertiaryFixedVariant': 0xFF474747,
  'brand': 0xFFB69DF8,
  'onBrand': 0xFF181818,
};

/// Palette fields that have no `ColorScheme` role.
const paletteOnlyColors = {
  'background',
  'onBackground',
  'surfaceVariant',
  'brand',
  'onBrand',
};

typedef ExpectedTextStyle = ({
  double size,
  double lineHeight,
  FontWeight weight,
  FontWeight emphasizedWeight,
  double letterSpacing,
});

const expectedTextStyles = <String, ExpectedTextStyle>{
  'displayLarge': (
    size: 57,
    lineHeight: 64,
    weight: FontWeight.w400,
    emphasizedWeight: FontWeight.w500,
    letterSpacing: -0.25,
  ),
  'displayMedium': (
    size: 45,
    lineHeight: 52,
    weight: FontWeight.w400,
    emphasizedWeight: FontWeight.w500,
    letterSpacing: 0,
  ),
  'displaySmall': (
    size: 36,
    lineHeight: 44,
    weight: FontWeight.w400,
    emphasizedWeight: FontWeight.w500,
    letterSpacing: 0,
  ),
  'headlineLarge': (
    size: 32,
    lineHeight: 40,
    weight: FontWeight.w400,
    emphasizedWeight: FontWeight.w500,
    letterSpacing: 0,
  ),
  'headlineMedium': (
    size: 28,
    lineHeight: 36,
    weight: FontWeight.w400,
    emphasizedWeight: FontWeight.w500,
    letterSpacing: 0,
  ),
  'headlineSmall': (
    size: 24,
    lineHeight: 32,
    weight: FontWeight.w400,
    emphasizedWeight: FontWeight.w500,
    letterSpacing: 0,
  ),
  'titleLarge': (
    size: 22,
    lineHeight: 28,
    weight: FontWeight.w400,
    emphasizedWeight: FontWeight.w500,
    letterSpacing: 0,
  ),
  'titleMedium': (
    size: 16,
    lineHeight: 24,
    weight: FontWeight.w500,
    emphasizedWeight: FontWeight.w600,
    letterSpacing: 0.15,
  ),
  'titleSmall': (
    size: 14,
    lineHeight: 20,
    weight: FontWeight.w500,
    emphasizedWeight: FontWeight.w600,
    letterSpacing: 0.1,
  ),
  'bodyLarge': (
    size: 16,
    lineHeight: 24,
    weight: FontWeight.w400,
    emphasizedWeight: FontWeight.w500,
    letterSpacing: 0.5,
  ),
  'bodyMedium': (
    size: 14,
    lineHeight: 20,
    weight: FontWeight.w400,
    emphasizedWeight: FontWeight.w500,
    letterSpacing: 0.25,
  ),
  'bodySmall': (
    size: 12,
    lineHeight: 16,
    weight: FontWeight.w400,
    emphasizedWeight: FontWeight.w500,
    letterSpacing: 0.4,
  ),
  'labelLarge': (
    size: 14,
    lineHeight: 20,
    weight: FontWeight.w500,
    emphasizedWeight: FontWeight.w600,
    letterSpacing: 0.1,
  ),
  'labelMedium': (
    size: 12,
    lineHeight: 16,
    weight: FontWeight.w500,
    emphasizedWeight: FontWeight.w600,
    letterSpacing: 0.5,
  ),
  'labelSmall': (
    size: 11,
    lineHeight: 16,
    weight: FontWeight.w500,
    emphasizedWeight: FontWeight.w600,
    letterSpacing: 0.5,
  ),
};

const expectedFontFamily = 'packages/design_system/Roboto';

/// Family, size, line height, weight and letter spacing of [style] as one
/// comparable line.
String describeTextStyle(TextStyle? style) {
  final size = style?.fontSize ?? 0;
  final lineHeight = size * (style?.height ?? 0);
  return '${style?.fontFamily} $size/${lineHeight.toStringAsFixed(3)} '
      '${style?.fontWeight} ls ${style?.letterSpacing}';
}

String describeExpectedTextStyle(
  ExpectedTextStyle expected,
  FontWeight weight,
) =>
    '$expectedFontFamily ${expected.size}/'
    '${expected.lineHeight.toStringAsFixed(3)} $weight '
    'ls ${expected.letterSpacing}';

Map<String, TextStyle?> textThemeSlots(TextTheme theme) => {
  'displayLarge': theme.displayLarge,
  'displayMedium': theme.displayMedium,
  'displaySmall': theme.displaySmall,
  'headlineLarge': theme.headlineLarge,
  'headlineMedium': theme.headlineMedium,
  'headlineSmall': theme.headlineSmall,
  'titleLarge': theme.titleLarge,
  'titleMedium': theme.titleMedium,
  'titleSmall': theme.titleSmall,
  'bodyLarge': theme.bodyLarge,
  'bodyMedium': theme.bodyMedium,
  'bodySmall': theme.bodySmall,
  'labelLarge': theme.labelLarge,
  'labelMedium': theme.labelMedium,
  'labelSmall': theme.labelSmall,
};

/// `DsSize` values read from the base Figma components.
const expectedComponentSizes = <String, double>{
  'textFieldMedium': 48,
  'chip': 32,
  'appBarCompact': 52,
  'snackbar': 48,
  'navigationIndicatorWidth': 56,
  'navigationIndicatorHeight': 32,
  'navigationRail': 80,
  'dragHandleWidth': 32,
  'dragHandleHeight': 4,
  'progressLinear': 8,
  'tableHeaderRow': 56,
  'tableRow': 64,
  'strokeDefault': 1,
  'strokeEmphasized': 2,
  'buttonMinWidth': 64,
  'fab': 56,
  'brandButtonMinWidth': 140,
  'googleLogo': 20,
  'iconSmall': 16,
  'progressCircular': 20,
  'progressCircularStroke': 2.5,
  'textFieldCompact': 40,
  'textAreaMin': 128,
  'fieldMinWidth': 280,
  'fieldMaxWidth': 840,
  'fieldDefaultWidth': 320,
  'numberFieldTextMinWidth': 120,
  'numberFieldValueMinWidth': 32,
  'otpCell': 64,
};

/// `DsElevation.materialLevel*` arguments for Material `elevation`.
const expectedMaterialLevels = <String, double>{
  'materialLevel0': 0,
  'materialLevel1': 1,
  'materialLevel3': 6,
};
