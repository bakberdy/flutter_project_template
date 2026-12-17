import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/expected_tokens.dart';

Map<String, Color> _paletteColors(DsPalette palette) => {
  'primary': palette.primary,
  'onPrimary': palette.onPrimary,
  'primaryContainer': palette.primaryContainer,
  'onPrimaryContainer': palette.onPrimaryContainer,
  'secondary': palette.secondary,
  'onSecondary': palette.onSecondary,
  'secondaryContainer': palette.secondaryContainer,
  'onSecondaryContainer': palette.onSecondaryContainer,
  'tertiary': palette.tertiary,
  'onTertiary': palette.onTertiary,
  'tertiaryContainer': palette.tertiaryContainer,
  'onTertiaryContainer': palette.onTertiaryContainer,
  'error': palette.error,
  'onError': palette.onError,
  'errorContainer': palette.errorContainer,
  'onErrorContainer': palette.onErrorContainer,
  'background': palette.background,
  'onBackground': palette.onBackground,
  'surface': palette.surface,
  'onSurface': palette.onSurface,
  'surfaceVariant': palette.surfaceVariant,
  'onSurfaceVariant': palette.onSurfaceVariant,
  'outline': palette.outline,
  'outlineVariant': palette.outlineVariant,
  'inverseSurface': palette.inverseSurface,
  'inverseOnSurface': palette.inverseOnSurface,
  'inversePrimary': palette.inversePrimary,
  'surfaceTint': palette.surfaceTint,
  'shadow': palette.shadow,
  'scrim': palette.scrim,
  'surfaceDim': palette.surfaceDim,
  'surfaceBright': palette.surfaceBright,
  'surfaceContainerLowest': palette.surfaceContainerLowest,
  'surfaceContainerLow': palette.surfaceContainerLow,
  'surfaceContainer': palette.surfaceContainer,
  'surfaceContainerHigh': palette.surfaceContainerHigh,
  'surfaceContainerHighest': palette.surfaceContainerHighest,
  'primaryFixed': palette.primaryFixed,
  'primaryFixedDim': palette.primaryFixedDim,
  'onPrimaryFixed': palette.onPrimaryFixed,
  'onPrimaryFixedVariant': palette.onPrimaryFixedVariant,
  'secondaryFixed': palette.secondaryFixed,
  'secondaryFixedDim': palette.secondaryFixedDim,
  'onSecondaryFixed': palette.onSecondaryFixed,
  'onSecondaryFixedVariant': palette.onSecondaryFixedVariant,
  'tertiaryFixed': palette.tertiaryFixed,
  'tertiaryFixedDim': palette.tertiaryFixedDim,
  'onTertiaryFixed': palette.onTertiaryFixed,
  'onTertiaryFixedVariant': palette.onTertiaryFixedVariant,
  'brand': palette.brand,
  'onBrand': palette.onBrand,
};

const _baseStyles = <String, TextStyle>{
  'displayLarge': DsTypeScale.displayLarge,
  'displayMedium': DsTypeScale.displayMedium,
  'displaySmall': DsTypeScale.displaySmall,
  'headlineLarge': DsTypeScale.headlineLarge,
  'headlineMedium': DsTypeScale.headlineMedium,
  'headlineSmall': DsTypeScale.headlineSmall,
  'titleLarge': DsTypeScale.titleLarge,
  'titleMedium': DsTypeScale.titleMedium,
  'titleSmall': DsTypeScale.titleSmall,
  'bodyLarge': DsTypeScale.bodyLarge,
  'bodyMedium': DsTypeScale.bodyMedium,
  'bodySmall': DsTypeScale.bodySmall,
  'labelLarge': DsTypeScale.labelLarge,
  'labelMedium': DsTypeScale.labelMedium,
  'labelSmall': DsTypeScale.labelSmall,
};

const _emphasizedStyles = <String, TextStyle>{
  'displayLarge': DsTypeScale.displayLargeEmphasized,
  'displayMedium': DsTypeScale.displayMediumEmphasized,
  'displaySmall': DsTypeScale.displaySmallEmphasized,
  'headlineLarge': DsTypeScale.headlineLargeEmphasized,
  'headlineMedium': DsTypeScale.headlineMediumEmphasized,
  'headlineSmall': DsTypeScale.headlineSmallEmphasized,
  'titleLarge': DsTypeScale.titleLargeEmphasized,
  'titleMedium': DsTypeScale.titleMediumEmphasized,
  'titleSmall': DsTypeScale.titleSmallEmphasized,
  'bodyLarge': DsTypeScale.bodyLargeEmphasized,
  'bodyMedium': DsTypeScale.bodyMediumEmphasized,
  'bodySmall': DsTypeScale.bodySmallEmphasized,
  'labelLarge': DsTypeScale.labelLargeEmphasized,
  'labelMedium': DsTypeScale.labelMediumEmphasized,
  'labelSmall': DsTypeScale.labelSmallEmphasized,
};

void main() {
  group('DsPalette', () {
    test('light holds every Figma Schemes value', () {
      expect(
        _paletteColors(DsPalette.light),
        expectedLightColors.map((name, hex) => MapEntry(name, Color(hex))),
      );
    });

    test('dark holds every Figma Schemes value', () {
      expect(
        _paletteColors(DsPalette.dark),
        expectedDarkColors.map((name, hex) => MapEntry(name, Color(hex))),
      );
    });
  });

  test('DsSpacing matches the Figma spacing collection', () {
    expect(DsSpacing.values, [0, 2, 4, 8, 12, 16, 20, 24, 32, 40, 48, 64]);
    expect(
      [
        DsSpacing.spacing0,
        DsSpacing.spacing2,
        DsSpacing.spacing4,
        DsSpacing.spacing8,
        DsSpacing.spacing12,
        DsSpacing.spacing16,
        DsSpacing.spacing20,
        DsSpacing.spacing24,
        DsSpacing.spacing32,
        DsSpacing.spacing40,
        DsSpacing.spacing48,
        DsSpacing.spacing64,
      ],
      [0, 2, 4, 8, 12, 16, 20, 24, 32, 40, 48, 64],
    );
  });

  group('DsShape', () {
    test('corner sizes match Figma', () {
      expect(
        [
          DsShape.none,
          DsShape.extraSmall,
          DsShape.small,
          DsShape.medium,
          DsShape.large,
          DsShape.largeIncreased,
          DsShape.extraLarge,
          DsShape.extraLargeIncreased,
          DsShape.extraExtraLarge,
          DsShape.full,
        ],
        [0, 4, 8, 12, 16, 20, 28, 32, 48, 1000],
      );
    });

    test('radii and borders carry the same corner sizes', () {
      expect(DsShape.radiusNone, BorderRadius.zero);
      expect(DsShape.radiusExtraSmall, BorderRadius.circular(4));
      expect(DsShape.radiusSmall, BorderRadius.circular(8));
      expect(DsShape.radiusMedium, BorderRadius.circular(12));
      expect(DsShape.radiusLarge, BorderRadius.circular(16));
      expect(DsShape.radiusLargeIncreased, BorderRadius.circular(20));
      expect(DsShape.radiusExtraLarge, BorderRadius.circular(28));
      expect(DsShape.radiusExtraLargeIncreased, BorderRadius.circular(32));
      expect(DsShape.radiusExtraExtraLarge, BorderRadius.circular(48));
      expect(DsShape.radiusFull, BorderRadius.circular(1000));
      expect(
        DsShape.radiusExtraLargeTop,
        const BorderRadius.vertical(top: Radius.circular(28)),
      );

      expect(DsShape.shapeNone.borderRadius, BorderRadius.zero);
      expect(
        DsShape.shapeExtraSmall.borderRadius,
        BorderRadius.circular(4),
      );
      expect(DsShape.shapeSmall.borderRadius, BorderRadius.circular(8));
      expect(DsShape.shapeMedium.borderRadius, BorderRadius.circular(12));
      expect(DsShape.shapeLarge.borderRadius, BorderRadius.circular(16));
      expect(
        DsShape.shapeLargeIncreased.borderRadius,
        BorderRadius.circular(20),
      );
      expect(
        DsShape.shapeExtraLarge.borderRadius,
        BorderRadius.circular(28),
      );
      expect(
        DsShape.shapeExtraLargeIncreased.borderRadius,
        BorderRadius.circular(32),
      );
      expect(
        DsShape.shapeExtraExtraLarge.borderRadius,
        BorderRadius.circular(48),
      );
      expect(
        DsShape.shapeExtraLargeTop.borderRadius,
        const BorderRadius.vertical(top: Radius.circular(28)),
      );
      expect(DsShape.shapeFull, const StadiumBorder());
    });
  });

  test('DsSize matches the base Figma component sizes', () {
    expect(<String, double>{
      'textFieldMedium': DsSize.textFieldMedium,
      'chip': DsSize.chip,
      'appBarCompact': DsSize.appBarCompact,
      'snackbar': DsSize.snackbar,
      'navigationIndicatorWidth': DsSize.navigationIndicatorWidth,
      'navigationIndicatorHeight': DsSize.navigationIndicatorHeight,
      'navigationRail': DsSize.navigationRail,
      'dragHandleWidth': DsSize.dragHandleWidth,
      'dragHandleHeight': DsSize.dragHandleHeight,
      'progressLinear': DsSize.progressLinear,
      'tableHeaderRow': DsSize.tableHeaderRow,
      'tableRow': DsSize.tableRow,
      'strokeDefault': DsSize.strokeDefault,
      'strokeEmphasized': DsSize.strokeEmphasized,
      'buttonMinWidth': DsSize.buttonMinWidth,
      'fab': DsSize.fab,
      'brandButtonMinWidth': DsSize.brandButtonMinWidth,
      'googleLogo': DsSize.googleLogo,
      'iconSmall': DsSize.iconSmall,
      'progressCircular': DsSize.progressCircular,
      'progressCircularStroke': DsSize.progressCircularStroke,
      'textFieldCompact': DsSize.textFieldCompact,
      'textAreaMin': DsSize.textAreaMin,
      'fieldMinWidth': DsSize.fieldMinWidth,
      'fieldMaxWidth': DsSize.fieldMaxWidth,
      'fieldDefaultWidth': DsSize.fieldDefaultWidth,
      'numberFieldTextMinWidth': DsSize.numberFieldTextMinWidth,
      'numberFieldValueMinWidth': DsSize.numberFieldValueMinWidth,
      'otpCell': DsSize.otpCell,
    }, expectedComponentSizes);
  });

  test('DsElevation Material levels match their expected values', () {
    expect(<String, double>{
      'materialLevel0': DsElevation.materialLevel0,
      'materialLevel1': DsElevation.materialLevel1,
      'materialLevel3': DsElevation.materialLevel3,
    }, expectedMaterialLevels);
  });

  test('DsSize matches the Figma size rules', () {
    expect(DsSize.touchTargetMobile, 48);
    expect(DsSize.touchTargetWeb, 24);
    expect(
      [DsSize.buttonSmall, DsSize.buttonMedium, DsSize.buttonLarge],
      [40, 48, 64],
    );
    expect(
      [DsSize.listItem56, DsSize.listItem72, DsSize.listItem88],
      [56, 72, 88],
    );
    expect(
      [
        DsSize.avatar32,
        DsSize.avatar40,
        DsSize.avatar56,
        DsSize.avatar80,
      ],
      [32, 40, 56, 80],
    );
    expect(DsSize.icon, 24);
    expect(DsSize.referenceWidthMobile, 440);
    expect(DsSize.referenceWidthDesktop, 1440);
  });

  group('DsTypeScale', () {
    test('has 15 base and 15 emphasized styles', () {
      expect(_baseStyles.keys, expectedTextStyles.keys);
      expect(_emphasizedStyles.keys, expectedTextStyles.keys);
    });

    for (final MapEntry(key: name, value: expected)
        in expectedTextStyles.entries) {
      test('$name matches Figma, base and emphasized', () {
        expect(
          describeTextStyle(_baseStyles[name]),
          describeExpectedTextStyle(expected, expected.weight),
        );
        expect(
          describeTextStyle(_emphasizedStyles[name]),
          describeExpectedTextStyle(expected, expected.emphasizedWeight),
        );
        expect(_baseStyles[name]?.color, isNull);
        expect(_emphasizedStyles[name]?.color, isNull);
      });
    }
  });

  test('DsState matches the Figma state opacities', () {
    expect(DsState.hover, 0.08);
    expect(DsState.focus, 0.10);
    expect(DsState.pressed, 0.10);
    expect(DsState.dragged, 0.16);
    expect(DsState.disabledContent, 0.38);
    expect(DsState.disabledContainer, 0.12);
    expect(DsState.overlayScrim, 0.32);
  });

  test('DsMotion matches the Figma durations and easings', () {
    expect(DsMotion.durationShort, const Duration(milliseconds: 100));
    expect(DsMotion.durationMedium, const Duration(milliseconds: 300));
    expect(DsMotion.durationLong, const Duration(milliseconds: 500));
    expect(DsMotion.durationEnter, const Duration(milliseconds: 300));
    expect(DsMotion.durationExit, const Duration(milliseconds: 200));
    expect(DsMotion.durationHover, const Duration(milliseconds: 100));
    expect(DsMotion.durationPressed, const Duration(milliseconds: 100));
    expect(DsMotion.durationReduced, Duration.zero);

    List<double> points(Cubic curve) => [curve.a, curve.b, curve.c, curve.d];
    expect(points(DsMotion.easingStandard), [0.2, 0, 0, 1]);
    expect(points(DsMotion.easingEmphasized), [0.05, 0.7, 0.1, 1]);
    expect(points(DsMotion.easingEnter), [0, 0, 0, 1]);
    expect(points(DsMotion.easingExit), [0.3, 0, 1, 1]);
  });

  test('DsFocus matches the Figma focus tokens', () {
    expect(DsFocus.width, 2);
    expect(DsFocus.offset, 0);
  });

  test('DsElevation matches the Figma effect styles', () {
    List<List<double>> rows(List<DsElevationShadow> level) => [
      for (final shadow in level)
        [shadow.opacity, shadow.y, shadow.blur, shadow.spread],
    ];

    expect(DsElevation.level0, isEmpty);
    expect(rows(DsElevation.level1), [
      [0.30, 1, 2, 0],
      [0.15, 1, 3, 1],
    ]);
    expect(rows(DsElevation.level2), [
      [0.30, 1, 2, 0],
      [0.15, 2, 6, 2],
    ]);
    expect(rows(DsElevation.level3), [
      [0.30, 1, 3, 0],
      [0.15, 4, 8, 3],
    ]);
    expect(rows(DsElevation.level4), [
      [0.30, 2, 3, 0],
      [0.15, 6, 10, 4],
    ]);
    expect(rows(DsElevation.level5), [
      [0.30, 4, 4, 0],
      [0.15, 8, 12, 6],
    ]);
  });
}
