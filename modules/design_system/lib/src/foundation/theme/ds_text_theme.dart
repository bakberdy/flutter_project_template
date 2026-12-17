import 'package:design_system/src/foundation/tokens/ds_type_scale.dart';
import 'package:material_ui/material_ui.dart';

/// Layer 3. The 15 base styles of [DsTypeScale] as a Material
/// `TextTheme`, colored with `onSurface` of the scheme.
abstract final class DsTextTheme {
  static TextTheme fromScheme(ColorScheme scheme) => const TextTheme(
    displayLarge: DsTypeScale.displayLarge,
    displayMedium: DsTypeScale.displayMedium,
    displaySmall: DsTypeScale.displaySmall,
    headlineLarge: DsTypeScale.headlineLarge,
    headlineMedium: DsTypeScale.headlineMedium,
    headlineSmall: DsTypeScale.headlineSmall,
    titleLarge: DsTypeScale.titleLarge,
    titleMedium: DsTypeScale.titleMedium,
    titleSmall: DsTypeScale.titleSmall,
    bodyLarge: DsTypeScale.bodyLarge,
    bodyMedium: DsTypeScale.bodyMedium,
    bodySmall: DsTypeScale.bodySmall,
    labelLarge: DsTypeScale.labelLarge,
    labelMedium: DsTypeScale.labelMedium,
    labelSmall: DsTypeScale.labelSmall,
  ).apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);
}
