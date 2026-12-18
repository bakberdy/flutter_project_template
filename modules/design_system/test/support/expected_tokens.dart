import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';

/// Expected values for the design tokens. The colours are read from the colour
/// export; the rest is typed by hand from the design token mapping. None is
/// read from the design-system token classes.

const _colorNames = <String>[
  'primary',
  'onPrimary',
  'primaryContainer',
  'onPrimaryContainer',
  'secondary',
  'onSecondary',
  'secondaryContainer',
  'onSecondaryContainer',
  'tertiary',
  'onTertiary',
  'tertiaryContainer',
  'onTertiaryContainer',
  'error',
  'onError',
  'errorContainer',
  'onErrorContainer',
  'background',
  'onBackground',
  'surface',
  'onSurface',
  'surfaceVariant',
  'onSurfaceVariant',
  'outline',
  'outlineVariant',
  'inverseSurface',
  'inverseOnSurface',
  'inversePrimary',
  'surfaceTint',
  'shadow',
  'scrim',
  'surfaceDim',
  'surfaceBright',
  'surfaceContainerLowest',
  'surfaceContainerLow',
  'surfaceContainer',
  'surfaceContainerHigh',
  'surfaceContainerHighest',
  'primaryFixed',
  'primaryFixedDim',
  'onPrimaryFixed',
  'onPrimaryFixedVariant',
  'secondaryFixed',
  'secondaryFixedDim',
  'onSecondaryFixed',
  'onSecondaryFixedVariant',
  'tertiaryFixed',
  'tertiaryFixedDim',
  'onTertiaryFixed',
  'onTertiaryFixedVariant',
  'brand',
  'onBrand',
];

/// The `Schemes` colours of one mode of the colour export in
/// `config/design/`, by palette field name.
///
/// The values come from the export, not from the design-system token classes,
/// so the tests hold for any palette an app puts there.
Map<String, int> _readColors(String mode) {
  var directory = Directory.current;
  while (!File(
    '${directory.path}/config/design/$mode.tokens.json',
  ).existsSync()) {
    final parent = directory.parent;
    if (parent.path == directory.path) {
      throw StateError('config/design/$mode.tokens.json was not found');
    }
    directory = parent;
  }
  final file = File('${directory.path}/config/design/$mode.tokens.json');
  final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  final schemes = json['Schemes'] as Map<String, dynamic>;
  int colorOf(String field) {
    final token = field.replaceAllMapped(
      RegExp('[A-Z]'),
      (match) => ' ${match[0]}',
    );
    final name = '${token[0].toUpperCase()}${token.substring(1)}';
    final variable = schemes[name] as Map<String, dynamic>;
    final value = variable[r'$value'] as Map<String, dynamic>;
    final hex = (value['hex'] as String).substring(1);
    return 0xFF000000 | int.parse(hex, radix: 16);
  }

  return {for (final field in _colorNames) field: colorOf(field)};
}

final expectedLightColors = _readColors('Light');

final expectedDarkColors = _readColors('Dark');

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
  'navigationItemMinWidth': 80,
  'dragHandleWidth': 32,
  'dragHandleHeight': 4,
  'progressLinear': 8,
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

/// The colour of the palette field [field] in the light export.
Color expectedLightColor(String field) =>
    Color(_expected(expectedLightColors, field));

/// The colour of the palette field [field] in the dark export.
Color expectedDarkColor(String field) =>
    Color(_expected(expectedDarkColors, field));

int _expected(Map<String, int> colors, String field) {
  final color = colors[field];
  if (color == null) {
    throw StateError('$field is not an expected colour');
  }
  return color;
}
