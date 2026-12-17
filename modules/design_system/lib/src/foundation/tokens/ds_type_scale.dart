import 'package:design_system/gen/fonts.gen.dart';
import 'package:flutter/painting.dart';

/// Layer 2. Figma text styles `M3/<group>/<size>` and
/// `M3/<group>/<size>-emphasized`: 15 base and 15 emphasized styles, Roboto,
/// without color. `height` is the Figma line height divided by the font size.
abstract final class DsTypeScale {
  static const String fontFamily = FontFamily.roboto;

  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;

  static const TextStyle displayLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 57,
    height: 64 / 57,
    fontWeight: regular,
    letterSpacing: -0.25,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle displayMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 45,
    height: 52 / 45,
    fontWeight: regular,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle displaySmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 36,
    height: 44 / 36,
    fontWeight: regular,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle headlineLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    height: 40 / 32,
    fontWeight: regular,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    height: 36 / 28,
    fontWeight: regular,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle headlineSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    height: 32 / 24,
    fontWeight: regular,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle titleLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: regular,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle titleMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: medium,
    letterSpacing: 0.15,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle titleSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: medium,
    letterSpacing: 0.1,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: regular,
    letterSpacing: 0.5,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: regular,
    letterSpacing: 0.25,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: regular,
    letterSpacing: 0.4,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle labelLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: medium,
    letterSpacing: 0.1,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle labelMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: medium,
    letterSpacing: 0.5,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle labelSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    height: 16 / 11,
    fontWeight: medium,
    letterSpacing: 0.5,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle displayLargeEmphasized = TextStyle(
    fontFamily: fontFamily,
    fontSize: 57,
    height: 64 / 57,
    fontWeight: medium,
    letterSpacing: -0.25,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle displayMediumEmphasized = TextStyle(
    fontFamily: fontFamily,
    fontSize: 45,
    height: 52 / 45,
    fontWeight: medium,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle displaySmallEmphasized = TextStyle(
    fontFamily: fontFamily,
    fontSize: 36,
    height: 44 / 36,
    fontWeight: medium,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle headlineLargeEmphasized = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    height: 40 / 32,
    fontWeight: medium,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle headlineMediumEmphasized = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    height: 36 / 28,
    fontWeight: medium,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle headlineSmallEmphasized = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    height: 32 / 24,
    fontWeight: medium,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle titleLargeEmphasized = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: medium,
    letterSpacing: 0,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle titleMediumEmphasized = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: semiBold,
    letterSpacing: 0.15,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle titleSmallEmphasized = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: semiBold,
    letterSpacing: 0.1,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle bodyLargeEmphasized = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: medium,
    letterSpacing: 0.5,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle bodyMediumEmphasized = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: medium,
    letterSpacing: 0.25,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle bodySmallEmphasized = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: medium,
    letterSpacing: 0.4,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle labelLargeEmphasized = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: semiBold,
    letterSpacing: 0.1,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle labelMediumEmphasized = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: semiBold,
    letterSpacing: 0.5,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const TextStyle labelSmallEmphasized = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    height: 16 / 11,
    fontWeight: semiBold,
    letterSpacing: 0.5,
    leadingDistribution: TextLeadingDistribution.even,
  );
}
