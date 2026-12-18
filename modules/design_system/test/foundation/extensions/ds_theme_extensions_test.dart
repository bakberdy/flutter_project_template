import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/expected_tokens.dart';

Map<String, TextStyle> _emphasizedSlots(DsEmphasizedTextTheme theme) => {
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

List<BoxShadow> _level(
  double keyY,
  double keyBlur,
  double ambientY,
  double ambientBlur,
  double ambientSpread,
) => [
  BoxShadow(
    color: const Color(0xFF000000).withValues(alpha: 0.30),
    offset: Offset(0, keyY),
    blurRadius: keyBlur,
  ),
  BoxShadow(
    color: const Color(0xFF000000).withValues(alpha: 0.15),
    offset: Offset(0, ambientY),
    blurRadius: ambientBlur,
    spreadRadius: ambientSpread,
  ),
];

void main() {
  group('DsBrandColors', () {
    test('is #5726D2 on #FFFFFF in Light and #B69DF8 on #181818 in Dark', () {
      expect(DsBrandColors.light.brand, expectedLightColor('brand'));
      expect(DsBrandColors.light.onBrand, expectedLightColor('onBrand'));
      expect(DsBrandColors.dark.brand, expectedDarkColor('brand'));
      expect(DsBrandColors.dark.onBrand, expectedDarkColor('onBrand'));
    });

    test('brand text and its content reach 4.5:1 in both modes', () {
      double contrast(Color a, Color b) {
        final [low, high] = [a.computeLuminance(), b.computeLuminance()]
          ..sort();
        return (high + 0.05) / (low + 0.05);
      }

      for (final (scheme, colors) in [
        (DsTheme.light().colorScheme, DsBrandColors.light),
        (DsTheme.dark().colorScheme, DsBrandColors.dark),
      ]) {
        for (final surface in [
          scheme.surface,
          scheme.surfaceContainerLowest,
          scheme.surfaceContainerLow,
          scheme.surfaceContainer,
          scheme.surfaceContainerHigh,
          scheme.surfaceContainerHighest,
        ]) {
          expect(
            contrast(colors.brand, surface),
            greaterThanOrEqualTo(4.5),
            reason: '${scheme.brightness} on $surface',
          );
        }
        expect(
          contrast(colors.onBrand, colors.brand),
          greaterThanOrEqualTo(4.5),
        );
      }
    });

    test('copyWith replaces only the given color', () {
      final copy = DsBrandColors.light.copyWith(
        brand: const Color(0xFF000000),
      );

      expect(copy.brand, const Color(0xFF000000));
      expect(copy.onBrand, const Color(0xFFFFFFFF));
      expect(DsBrandColors.light.copyWith(), DsBrandColors.light);
    });

    test('lerp interpolates and returns this for null', () {
      const from = DsBrandColors(
        brand: Color(0xFF000000),
        onBrand: Color(0xFFFFFFFF),
      );
      const to = DsBrandColors(
        brand: Color(0xFFFFFFFF),
        onBrand: Color(0xFF000000),
      );

      final middle = from.lerp(to, 0.5);

      expect(middle.brand, Color.lerp(from.brand, to.brand, 0.5));
      expect(middle.onBrand, Color.lerp(from.onBrand, to.onBrand, 0.5));
      expect(middle.brand, isNot(from.brand));
      expect(from.lerp(null, 0.5), same(from));
    });
  });

  group('DsEmphasizedTextTheme', () {
    final modes = {
      'light': (DsEmphasizedTextTheme.light, expectedLightColor('onSurface')),
      'dark': (DsEmphasizedTextTheme.dark, expectedDarkColor('onSurface')),
    };

    for (final MapEntry(key: mode, value: (theme, onSurface))
        in modes.entries) {
      test('$mode holds the 15 emphasized Figma styles', () {
        final slots = _emphasizedSlots(theme);

        expect(theme.values, slots.values);
        expect(theme.values, hasLength(15));
        for (final MapEntry(key: name, value: expected)
            in expectedTextStyles.entries) {
          expect(
            describeTextStyle(slots[name]),
            describeExpectedTextStyle(expected, expected.emphasizedWeight),
            reason: name,
          );
          expect(slots[name]?.color, onSurface, reason: name);
        }
      });
    }

    test('copyWith replaces only the given style', () {
      const replacement = TextStyle(fontSize: 99);
      final copy = DsEmphasizedTextTheme.light.copyWith(
        titleMedium: replacement,
      );

      expect(copy.titleMedium, replacement);
      expect(copy.bodyLarge, DsEmphasizedTextTheme.light.bodyLarge);
      expect(
        DsEmphasizedTextTheme.light.copyWith().values,
        DsEmphasizedTextTheme.light.values,
      );
    });

    test('lerp interpolates and returns this for null', () {
      final light = DsEmphasizedTextTheme.light;
      final dark = DsEmphasizedTextTheme.dark;

      final middle = light.lerp(dark, 0.5);

      expect(
        middle.bodyLarge.color,
        Color.lerp(
          expectedLightColor('onSurface'),
          expectedDarkColor('onSurface'),
          0.5,
        ),
      );
      expect(middle.bodyLarge.fontSize, 16);
      expect(middle.values, hasLength(15));
      expect(light.lerp(null, 0.5), same(light));
    });
  });

  group('DsElevations', () {
    test('levels hold the Figma shadows in both modes', () {
      for (final elevations in [DsElevations.light, DsElevations.dark]) {
        expect(elevations.level0, isEmpty);
        expect(elevations.level1, _level(1, 2, 1, 3, 1));
        expect(elevations.level2, _level(1, 2, 2, 6, 2));
        expect(elevations.level3, _level(1, 3, 4, 8, 3));
        expect(elevations.level4, _level(2, 3, 6, 10, 4));
        expect(elevations.level5, _level(4, 4, 8, 12, 6));
      }
    });

    test('focus indicator is a 2 dp inner ring in the mode primary', () {
      expect(
        DsElevations.light.focusIndicator,
        BorderSide(color: expectedLightColor('primary'), width: 2),
      );
      expect(
        DsElevations.dark.focusIndicator,
        BorderSide(color: expectedDarkColor('primary'), width: 2),
      );
      expect(
        DsElevations.light.focusIndicator.strokeAlign,
        BorderSide.strokeAlignInside,
      );
    });

    test('copyWith replaces only the given value', () {
      const ring = BorderSide(color: Color(0xFF5726D2), width: 4);
      final copy = DsElevations.light.copyWith(
        level1: const [],
        focusIndicator: ring,
      );

      expect(copy.level1, isEmpty);
      expect(copy.focusIndicator, ring);
      expect(copy.level2, DsElevations.light.level2);
      expect(
        DsElevations.light.copyWith().level5,
        DsElevations.light.level5,
      );
    });

    test('lerp interpolates and returns this for null', () {
      final light = DsElevations.light;
      final flat = light.copyWith(
        level1: const [],
        level2: const [],
        level3: const [],
        level4: const [],
        level5: const [],
      );

      final middle = light.lerp(DsElevations.dark, 0.5);
      final fading = light.lerp(flat, 0.5);

      expect(
        middle.focusIndicator.color,
        Color.lerp(
          expectedLightColor('primary'),
          expectedDarkColor('primary'),
          0.5,
        ),
      );
      expect(middle.focusIndicator.width, 2);
      expect(middle.level3, light.level3);
      expect(fading.level3, BoxShadow.lerpList(light.level3, const [], 0.5));
      expect(fading.level3, isNot(light.level3));
      expect(light.lerp(null, 0.5), same(light));
    });
  });
}
