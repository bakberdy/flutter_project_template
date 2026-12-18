import 'package:design_system/src/foundation/tokens/ds_palette.dart';
import 'package:design_system/src/foundation/tokens/ds_type_scale.dart';
import 'package:material_ui/material_ui.dart';

/// Layer 4. The 15 Figma `M3/<group>/<size>-emphasized` styles; `TextTheme`
/// has no emphasized slots. Colored with `onSurface` of the mode, like the
/// base text theme.
@immutable
final class DsEmphasizedTextTheme
    extends ThemeExtension<DsEmphasizedTextTheme> {
  const DsEmphasizedTextTheme({
    required this.displayLarge,
    required this.displayMedium,
    required this.displaySmall,
    required this.headlineLarge,
    required this.headlineMedium,
    required this.headlineSmall,
    required this.titleLarge,
    required this.titleMedium,
    required this.titleSmall,
    required this.bodyLarge,
    required this.bodyMedium,
    required this.bodySmall,
    required this.labelLarge,
    required this.labelMedium,
    required this.labelSmall,
  });

  DsEmphasizedTextTheme.fromPalette(DsPalette palette)
    : this._colored(palette.onSurface);

  DsEmphasizedTextTheme._colored(Color color)
    : displayLarge = DsTypeScale.displayLargeEmphasized.copyWith(
        color: color,
      ),
      displayMedium = DsTypeScale.displayMediumEmphasized.copyWith(
        color: color,
      ),
      displaySmall = DsTypeScale.displaySmallEmphasized.copyWith(
        color: color,
      ),
      headlineLarge = DsTypeScale.headlineLargeEmphasized.copyWith(
        color: color,
      ),
      headlineMedium = DsTypeScale.headlineMediumEmphasized.copyWith(
        color: color,
      ),
      headlineSmall = DsTypeScale.headlineSmallEmphasized.copyWith(
        color: color,
      ),
      titleLarge = DsTypeScale.titleLargeEmphasized.copyWith(color: color),
      titleMedium = DsTypeScale.titleMediumEmphasized.copyWith(color: color),
      titleSmall = DsTypeScale.titleSmallEmphasized.copyWith(color: color),
      bodyLarge = DsTypeScale.bodyLargeEmphasized.copyWith(color: color),
      bodyMedium = DsTypeScale.bodyMediumEmphasized.copyWith(color: color),
      bodySmall = DsTypeScale.bodySmallEmphasized.copyWith(color: color),
      labelLarge = DsTypeScale.labelLargeEmphasized.copyWith(color: color),
      labelMedium = DsTypeScale.labelMediumEmphasized.copyWith(color: color),
      labelSmall = DsTypeScale.labelSmallEmphasized.copyWith(color: color);

  final TextStyle displayLarge;
  final TextStyle displayMedium;
  final TextStyle displaySmall;
  final TextStyle headlineLarge;
  final TextStyle headlineMedium;
  final TextStyle headlineSmall;
  final TextStyle titleLarge;
  final TextStyle titleMedium;
  final TextStyle titleSmall;
  final TextStyle bodyLarge;
  final TextStyle bodyMedium;
  final TextStyle bodySmall;
  final TextStyle labelLarge;
  final TextStyle labelMedium;
  final TextStyle labelSmall;

  static final DsEmphasizedTextTheme light = DsEmphasizedTextTheme.fromPalette(
    DsPalette.light,
  );
  static final DsEmphasizedTextTheme dark = DsEmphasizedTextTheme.fromPalette(
    DsPalette.dark,
  );

  /// All styles, from `displayLarge` to `labelSmall`.
  List<TextStyle> get values => [
    displayLarge,
    displayMedium,
    displaySmall,
    headlineLarge,
    headlineMedium,
    headlineSmall,
    titleLarge,
    titleMedium,
    titleSmall,
    bodyLarge,
    bodyMedium,
    bodySmall,
    labelLarge,
    labelMedium,
    labelSmall,
  ];

  @override
  DsEmphasizedTextTheme copyWith({
    TextStyle? displayLarge,
    TextStyle? displayMedium,
    TextStyle? displaySmall,
    TextStyle? headlineLarge,
    TextStyle? headlineMedium,
    TextStyle? headlineSmall,
    TextStyle? titleLarge,
    TextStyle? titleMedium,
    TextStyle? titleSmall,
    TextStyle? bodyLarge,
    TextStyle? bodyMedium,
    TextStyle? bodySmall,
    TextStyle? labelLarge,
    TextStyle? labelMedium,
    TextStyle? labelSmall,
  }) => DsEmphasizedTextTheme(
    displayLarge: displayLarge ?? this.displayLarge,
    displayMedium: displayMedium ?? this.displayMedium,
    displaySmall: displaySmall ?? this.displaySmall,
    headlineLarge: headlineLarge ?? this.headlineLarge,
    headlineMedium: headlineMedium ?? this.headlineMedium,
    headlineSmall: headlineSmall ?? this.headlineSmall,
    titleLarge: titleLarge ?? this.titleLarge,
    titleMedium: titleMedium ?? this.titleMedium,
    titleSmall: titleSmall ?? this.titleSmall,
    bodyLarge: bodyLarge ?? this.bodyLarge,
    bodyMedium: bodyMedium ?? this.bodyMedium,
    bodySmall: bodySmall ?? this.bodySmall,
    labelLarge: labelLarge ?? this.labelLarge,
    labelMedium: labelMedium ?? this.labelMedium,
    labelSmall: labelSmall ?? this.labelSmall,
  );

  @override
  DsEmphasizedTextTheme lerp(DsEmphasizedTextTheme? other, double t) {
    if (other == null) return this;
    return DsEmphasizedTextTheme(
      displayLarge:
          TextStyle.lerp(displayLarge, other.displayLarge, t) ?? displayLarge,
      displayMedium:
          TextStyle.lerp(displayMedium, other.displayMedium, t) ??
          displayMedium,
      displaySmall:
          TextStyle.lerp(displaySmall, other.displaySmall, t) ?? displaySmall,
      headlineLarge:
          TextStyle.lerp(headlineLarge, other.headlineLarge, t) ??
          headlineLarge,
      headlineMedium:
          TextStyle.lerp(headlineMedium, other.headlineMedium, t) ??
          headlineMedium,
      headlineSmall:
          TextStyle.lerp(headlineSmall, other.headlineSmall, t) ??
          headlineSmall,
      titleLarge: TextStyle.lerp(titleLarge, other.titleLarge, t) ?? titleLarge,
      titleMedium:
          TextStyle.lerp(titleMedium, other.titleMedium, t) ?? titleMedium,
      titleSmall: TextStyle.lerp(titleSmall, other.titleSmall, t) ?? titleSmall,
      bodyLarge: TextStyle.lerp(bodyLarge, other.bodyLarge, t) ?? bodyLarge,
      bodyMedium: TextStyle.lerp(bodyMedium, other.bodyMedium, t) ?? bodyMedium,
      bodySmall: TextStyle.lerp(bodySmall, other.bodySmall, t) ?? bodySmall,
      labelLarge: TextStyle.lerp(labelLarge, other.labelLarge, t) ?? labelLarge,
      labelMedium:
          TextStyle.lerp(labelMedium, other.labelMedium, t) ?? labelMedium,
      labelSmall: TextStyle.lerp(labelSmall, other.labelSmall, t) ?? labelSmall,
    );
  }
}
