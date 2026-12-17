import 'package:design_system/design_system.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/expected_tokens.dart';

/// Every non-deprecated `ColorScheme` role under its Figma variable name.
Map<String, Color> _schemeRoles(ColorScheme scheme) => {
  'primary': scheme.primary,
  'onPrimary': scheme.onPrimary,
  'primaryContainer': scheme.primaryContainer,
  'onPrimaryContainer': scheme.onPrimaryContainer,
  'secondary': scheme.secondary,
  'onSecondary': scheme.onSecondary,
  'secondaryContainer': scheme.secondaryContainer,
  'onSecondaryContainer': scheme.onSecondaryContainer,
  'tertiary': scheme.tertiary,
  'onTertiary': scheme.onTertiary,
  'tertiaryContainer': scheme.tertiaryContainer,
  'onTertiaryContainer': scheme.onTertiaryContainer,
  'error': scheme.error,
  'onError': scheme.onError,
  'errorContainer': scheme.errorContainer,
  'onErrorContainer': scheme.onErrorContainer,
  'surface': scheme.surface,
  'onSurface': scheme.onSurface,
  'onSurfaceVariant': scheme.onSurfaceVariant,
  'outline': scheme.outline,
  'outlineVariant': scheme.outlineVariant,
  'inverseSurface': scheme.inverseSurface,
  'inverseOnSurface': scheme.onInverseSurface,
  'inversePrimary': scheme.inversePrimary,
  'surfaceTint': scheme.surfaceTint,
  'shadow': scheme.shadow,
  'scrim': scheme.scrim,
  'surfaceDim': scheme.surfaceDim,
  'surfaceBright': scheme.surfaceBright,
  'surfaceContainerLowest': scheme.surfaceContainerLowest,
  'surfaceContainerLow': scheme.surfaceContainerLow,
  'surfaceContainer': scheme.surfaceContainer,
  'surfaceContainerHigh': scheme.surfaceContainerHigh,
  'surfaceContainerHighest': scheme.surfaceContainerHighest,
  'primaryFixed': scheme.primaryFixed,
  'primaryFixedDim': scheme.primaryFixedDim,
  'onPrimaryFixed': scheme.onPrimaryFixed,
  'onPrimaryFixedVariant': scheme.onPrimaryFixedVariant,
  'secondaryFixed': scheme.secondaryFixed,
  'secondaryFixedDim': scheme.secondaryFixedDim,
  'onSecondaryFixed': scheme.onSecondaryFixed,
  'onSecondaryFixedVariant': scheme.onSecondaryFixedVariant,
  'tertiaryFixed': scheme.tertiaryFixed,
  'tertiaryFixedDim': scheme.tertiaryFixedDim,
  'onTertiaryFixed': scheme.onTertiaryFixed,
  'onTertiaryFixedVariant': scheme.onTertiaryFixedVariant,
};

Map<String, Color> _expectedRoles(Map<String, int> colors) => {
  for (final MapEntry(key: name, value: hex) in colors.entries)
    if (!paletteOnlyColors.contains(name)) name: Color(hex),
};

void main() {
  final modes = <String, (ThemeData, Map<String, int>, Brightness)>{
    'light': (DsTheme.light(), expectedLightColors, Brightness.light),
    'dark': (DsTheme.dark(), expectedDarkColors, Brightness.dark),
  };

  for (final MapEntry(key: mode, value: (theme, colors, brightness))
      in modes.entries) {
    group('DsTheme.$mode()', () {
      test('names every ColorScheme role from the Figma value', () {
        expect(theme.brightness, brightness);
        expect(theme.colorScheme.brightness, brightness);
        expect(_schemeRoles(theme.colorScheme), _expectedRoles(colors));
      });

      test('fills every TextTheme slot from the Figma text style', () {
        final slots = textThemeSlots(theme.textTheme);
        final onSurface = Color(colors['onSurface'] ?? 0);

        for (final MapEntry(key: name, value: expected)
            in expectedTextStyles.entries) {
          expect(
            describeTextStyle(slots[name]),
            describeExpectedTextStyle(expected, expected.weight),
            reason: name,
          );
          expect(slots[name]?.color, onSurface, reason: name);
        }
      });

      test('registers the three theme extensions', () {
        expect(theme.extension<DsBrandColors>(), isNotNull);
        expect(theme.extension<DsEmphasizedTextTheme>(), isNotNull);
        expect(theme.extension<DsElevations>(), isNotNull);
        expect(theme.extensions, hasLength(3));
      });

      test('uses Material 3 and the surface as scaffold background', () {
        expect(theme.useMaterial3, isTrue);
        expect(
          theme.scaffoldBackgroundColor,
          Color(colors['surface'] ?? 0),
        );
      });
    });
  }

  test('icons default to on-surface at 24 dp', () {
    expect(
      DsTheme.light().iconTheme,
      const IconThemeData(color: Color(0xFF1D1D1D), size: 24),
    );
    expect(
      DsTheme.dark().iconTheme,
      const IconThemeData(color: Color(0xFFE6E6E6), size: 24),
    );
  });

  test('scheme, focus ring, emphasized text and input border follow the '
      'palette passed in', () {
    // The dark palette under light brightness: every derived value must
    // come from the palette argument, with no second source of color.
    final theme = DsTheme.fromPalette(DsPalette.dark, Brightness.light);

    expect(theme.colorScheme.primary, DsPalette.dark.primary);
    expect(
      theme.extension<DsElevations>()?.focusIndicator.color,
      DsPalette.dark.primary,
    );
    expect(
      theme.extension<DsEmphasizedTextTheme>()?.bodyLarge.color,
      DsPalette.dark.onSurface,
    );
    expect(
      theme.inputDecorationTheme.focusedBorder?.borderSide.color,
      DsPalette.dark.primary,
    );
  });

  group('component themes', () {
    final theme = DsTheme.light();
    final scheme = theme.colorScheme;

    test('buttons are 48 high with full corners and label/large', () {
      for (final style in [
        theme.filledButtonTheme.style,
        theme.outlinedButtonTheme.style,
        theme.textButtonTheme.style,
        theme.elevatedButtonTheme.style,
      ]) {
        expect(style?.minimumSize?.resolve({}), const Size(48, 48));
        expect(style?.shape?.resolve({}), const StadiumBorder());
        expect(
          style?.padding?.resolve({}),
          const EdgeInsets.symmetric(horizontal: 24),
        );
        expect(style?.textStyle?.resolve({})?.fontSize, 14);
        expect(style?.textStyle?.resolve({})?.fontWeight, FontWeight.w500);
      }
    });

    test('outlined and text buttons use primary with state layers', () {
      final outlined = theme.outlinedButtonTheme.style;
      final text = theme.textButtonTheme.style;

      expect(
        outlined?.side?.resolve({}),
        const BorderSide(color: Color(0xFF7B7B7B)),
      );
      expect(
        outlined?.side?.resolve({WidgetState.disabled})?.color,
        const Color(0xFFC8C8C8),
      );
      for (final style in [outlined, text]) {
        expect(style?.foregroundColor?.resolve({}), const Color(0xFF181818));
        expect(
          style?.foregroundColor?.resolve({WidgetState.disabled}),
          const Color(0xFF1D1D1D).withValues(alpha: 0.38),
        );
        expect(
          style?.overlayColor?.resolve({WidgetState.hovered}),
          const Color(0xFF181818).withValues(alpha: 0.08),
        );
        expect(
          style?.overlayColor?.resolve({WidgetState.pressed}),
          const Color(0xFF181818).withValues(alpha: 0.10),
        );
        expect(style?.overlayColor?.resolve({}), isNull);
      }
    });

    test('text field is outlined, 56 high, medium corners', () {
      final input = theme.inputDecorationTheme;
      final enabled = input.enabledBorder as OutlineInputBorder?;
      final focused = input.focusedBorder as OutlineInputBorder?;
      final error = input.errorBorder as OutlineInputBorder?;

      expect(input.constraints?.minHeight, 48);
      expect(input.fillColor, scheme.surface);
      expect(enabled?.borderRadius, BorderRadius.circular(12));
      expect(enabled?.borderSide, const BorderSide(color: Color(0xFF7B7B7B)));
      expect(
        focused?.borderSide,
        const BorderSide(color: Color(0xFF181818), width: 2),
      );
      expect(error?.borderSide, const BorderSide(color: Color(0xFFBA1A1A)));

      final focusedError = input.focusedErrorBorder as OutlineInputBorder?;
      final disabled = input.disabledBorder as OutlineInputBorder?;
      expect(
        focusedError?.borderSide,
        const BorderSide(color: Color(0xFFBA1A1A), width: 2),
      );
      expect(focusedError?.borderRadius, BorderRadius.circular(12));
      expect(
        disabled?.borderSide,
        BorderSide(color: const Color(0xFF1D1D1D).withValues(alpha: 0.12)),
      );
      expect(disabled?.borderRadius, BorderRadius.circular(12));
    });

    test('text field content dims when disabled, label shows error', () {
      const off = {WidgetState.disabled};
      const error = {WidgetState.error};
      const resting = Color(0xFF4A4A4A);
      final dimmed = const Color(0xFF1D1D1D).withValues(alpha: 0.38);
      final input = theme.inputDecorationTheme;
      final label = input.labelStyle as WidgetStateTextStyle?;
      final hint = input.hintStyle as WidgetStateTextStyle?;
      final helper = input.helperStyle as WidgetStateTextStyle?;
      final prefix = input.prefixIconColor as WidgetStateColor?;
      final suffix = input.suffixIconColor as WidgetStateColor?;

      expect(label?.resolve({}).color, resting);
      expect(label?.resolve({}).fontSize, 16);
      expect(label?.resolve(error).color, const Color(0xFFBA1A1A));
      expect(label?.resolve(off).color, dimmed);
      expect(label?.resolve({...off, ...error}).color, dimmed);
      expect(hint?.resolve({}).color, resting);
      expect(hint?.resolve({}).fontSize, 16);
      expect(hint?.resolve(off).color, dimmed);
      expect(hint?.resolve(error).color, resting);
      expect(helper?.resolve({}).color, resting);
      expect(helper?.resolve({}).fontSize, 12);
      expect(helper?.resolve(off).color, dimmed);
      expect(prefix?.resolve({}), resting);
      expect(prefix?.resolve(off), dimmed);
      expect(suffix?.resolve({}), resting);
      expect(suffix?.resolve(off), dimmed);
      expect(input.errorStyle?.color, const Color(0xFFBA1A1A));
      expect(input.errorStyle?.fontSize, 12);
    });

    testWidgets('a floated label renders at 12 px', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const Scaffold(
            body: TextField(
              autofocus: true,
              decoration: InputDecoration(labelText: 'Label'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final label = find.text('Label');
      final paragraph = tester.renderObject<RenderParagraph>(label);
      // getRect includes Material's 0.75 float transform; getSize does not.
      final scale = tester.getRect(label).height / tester.getSize(label).height;
      final fontSize = paragraph.text.style?.fontSize ?? 0;

      expect(scale, closeTo(0.75, 0.001));
      expect(fontSize * scale, closeTo(12, 0.01));
      expect(paragraph.text.style?.color, const Color(0xFF181818));
    });

    test('surfaces take their Figma shape and color', () {
      expect(theme.cardTheme.shape, DsShape.shapeLarge);
      expect(theme.cardTheme.color, const Color(0xFFF7F7F7));
      expect(
        theme.dialogTheme.shape,
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      );
      expect(theme.dialogTheme.backgroundColor, const Color(0xFFFAFAFA));
      expect(
        theme.dialogTheme.barrierColor,
        const Color(0xFF000000).withValues(alpha: 0.32),
      );
      expect(
        theme.bottomSheetTheme.shape,
        const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      );
      expect(theme.bottomSheetTheme.dragHandleSize, const Size(32, 4));
      expect(theme.snackBarTheme.backgroundColor, const Color(0xFF303030));
      expect(theme.snackBarTheme.actionTextColor, const Color(0xFFFFB84D));
      expect(
        theme.snackBarTheme.shape,
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      );
      expect(theme.appBarTheme.toolbarHeight, 52);
      expect(
        WidgetStateProperty.resolveAs(theme.appBarTheme.backgroundColor, {}),
        const Color(0xFFFAFAFA),
      );
      expect(theme.dividerTheme.color, const Color(0xFFC8C8C8));
      expect(theme.dividerTheme.thickness, 1);
      expect(theme.listTileTheme.minTileHeight, 56);
      expect(theme.progressIndicatorTheme.linearMinHeight, 8);
      expect(theme.dataTableTheme.headingRowHeight, 56);
      expect(theme.dataTableTheme.dataRowMinHeight, 64);
    });

    test('selection controls follow the Figma states', () {
      const selected = {WidgetState.selected};
      const disabled = {WidgetState.selected, WidgetState.disabled};

      expect(
        theme.checkboxTheme.fillColor?.resolve(selected),
        const Color(0xFF181818),
      );
      expect(
        theme.checkboxTheme.fillColor?.resolve(disabled),
        const Color(0xFF181818).withValues(alpha: 0.38),
      );
      expect(
        theme.checkboxTheme.shape,
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      );
      expect(
        theme.radioTheme.fillColor?.resolve({}),
        const Color(0xFF4A4A4A),
      );
      expect(
        theme.radioTheme.fillColor?.resolve(selected),
        const Color(0xFF181818),
      );
      expect(
        theme.switchTheme.trackColor?.resolve(selected),
        const Color(0xFF181818),
      );
      expect(
        theme.switchTheme.trackColor?.resolve({}),
        const Color(0xFFE6E6E6),
      );
      expect(
        theme.switchTheme.thumbColor?.resolve(selected),
        const Color(0xFFFFFFFF),
      );
      expect(theme.switchTheme.trackOutlineWidth?.resolve({}), 2);
      expect(
        theme.chipTheme.color?.resolve(selected),
        const Color(0xFF1D1D1D),
      );
      expect(theme.chipTheme.shape, const StadiumBorder());
    });

    test('chip label, outline and fill follow the Figma states', () {
      const selected = {WidgetState.selected};
      const off = {WidgetState.disabled};
      final chip = theme.chipTheme;
      final labelColor = chip.labelStyle?.color as WidgetStateColor?;
      final side = chip.side as WidgetStateBorderSide?;

      expect(chip.labelStyle?.fontSize, 14);
      expect(labelColor?.resolve({}), const Color(0xFF4A4A4A));
      expect(labelColor?.resolve(selected), const Color(0xFFFFFFFF));
      expect(
        labelColor?.resolve(off),
        const Color(0xFF1D1D1D).withValues(alpha: 0.38),
      );
      expect(side?.resolve({}), const BorderSide(color: Color(0xFF7B7B7B)));
      expect(side?.resolve(selected), BorderSide.none);
      expect(side?.resolve(off), const BorderSide(color: Color(0xFFC8C8C8)));
      expect(chip.color?.resolve({}), const Color(0x00000000));
      expect(chip.color?.resolve(off), const Color(0x00000000));
      expect(
        chip.color?.resolve({...selected, ...off}),
        const Color(0xFF1D1D1D).withValues(alpha: 0.12),
      );
      expect(chip.showCheckmark, isFalse);
    });

    test('disabled switch and radio dim to 38 %', () {
      const off = {WidgetState.disabled};
      const onOff = {WidgetState.selected, WidgetState.disabled};
      Color dim(int hex) => Color(hex).withValues(alpha: 0.38);
      final switchTheme = theme.switchTheme;

      expect(switchTheme.thumbColor?.resolve(off), dim(0xFF7B7B7B));
      expect(switchTheme.thumbColor?.resolve(onOff), dim(0xFFFFFFFF));
      expect(switchTheme.trackColor?.resolve(off), dim(0xFFE6E6E6));
      expect(switchTheme.trackColor?.resolve(onOff), dim(0xFF181818));
      expect(
        switchTheme.trackOutlineColor?.resolve({}),
        const Color(0xFF7B7B7B),
      );
      expect(switchTheme.trackOutlineColor?.resolve(off), dim(0xFF7B7B7B));
      expect(switchTheme.trackOutlineColor?.resolve(onOff), dim(0xFF181818));
      expect(theme.radioTheme.fillColor?.resolve(off), dim(0xFF4A4A4A));
      expect(theme.radioTheme.fillColor?.resolve(onOff), dim(0xFF181818));
    });

    test('light() and dark() return the same instance on every call', () {
      expect(DsTheme.light(), same(DsTheme.light()));
      expect(DsTheme.dark(), same(DsTheme.dark()));
    });

    test('checkbox shows the error state unless disabled', () {
      const error = {WidgetState.error};
      const selectedError = {WidgetState.selected, WidgetState.error};
      const disabledError = {WidgetState.error, WidgetState.disabled};
      const disabledSelectedError = {
        WidgetState.selected,
        WidgetState.error,
        WidgetState.disabled,
      };
      final checkbox = theme.checkboxTheme;
      final side = checkbox.side as WidgetStateBorderSide?;

      expect(
        side?.resolve(error),
        const BorderSide(color: Color(0xFFBA1A1A), width: 2),
      );
      expect(
        side?.resolve({}),
        const BorderSide(color: Color(0xFF4A4A4A), width: 2),
      );
      expect(
        side?.resolve(disabledError)?.color,
        const Color(0xFF4A4A4A).withValues(alpha: 0.38),
      );
      expect(
        checkbox.fillColor?.resolve(selectedError),
        const Color(0xFFBA1A1A),
      );
      expect(
        checkbox.checkColor?.resolve(selectedError),
        const Color(0xFFFFFFFF),
      );
      expect(
        checkbox.fillColor?.resolve(disabledSelectedError),
        const Color(0xFF181818).withValues(alpha: 0.38),
      );
      expect(checkbox.fillColor?.resolve(error), const Color(0x00000000));
    });

    test('floating label follows error, focus and disabled states', () {
      final style =
          theme.inputDecorationTheme.floatingLabelStyle
              as WidgetStateTextStyle?;

      expect(style?.resolve({}).color, const Color(0xFF4A4A4A));
      expect(style?.resolve({}).fontSize, 16);
      expect(
        style?.resolve({WidgetState.focused}).color,
        const Color(0xFF181818),
      );
      expect(
        style?.resolve({WidgetState.error}).color,
        const Color(0xFFBA1A1A),
      );
      expect(
        style?.resolve({WidgetState.error, WidgetState.focused}).color,
        const Color(0xFFBA1A1A),
      );
      expect(
        style?.resolve({WidgetState.disabled}).color,
        const Color(0xFF1D1D1D).withValues(alpha: 0.38),
      );
    });

    test('data rows leave the selected color to Material', () {
      final rowColor = theme.dataTableTheme.dataRowColor;

      expect(rowColor?.resolve({WidgetState.selected}), isNull);
      expect(
        rowColor?.resolve({WidgetState.selected, WidgetState.hovered}),
        isNull,
      );
      expect(rowColor?.resolve({}), const Color(0xFFFAFAFA));
      expect(
        rowColor?.resolve({WidgetState.hovered}),
        const Color(0xFFECECEC),
      );
    });

    test('icon button, menus, navigation and tooltip take Figma values', () {
      const selected = {WidgetState.selected};
      final icon = theme.iconButtonTheme.style;

      expect(icon?.minimumSize?.resolve({}), const Size.square(48));
      expect(icon?.iconSize?.resolve({}), 24);
      expect(icon?.padding?.resolve({}), const EdgeInsets.all(12));
      expect(icon?.shape?.resolve({}), const StadiumBorder());
      expect(icon?.foregroundColor, isNull);
      expect(icon?.backgroundColor, isNull);
      expect(icon?.overlayColor, isNull);

      final menu = theme.menuTheme.style;
      expect(
        menu?.shape?.resolve({}),
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      );
      expect(menu?.padding?.resolve({}), const EdgeInsets.all(8));
      expect(menu?.surfaceTintColor?.resolve({}), const Color(0x00000000));

      final popup = theme.popupMenuTheme;
      expect(
        popup.shape,
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      );
      expect(popup.menuPadding, const EdgeInsets.all(8));
      expect(popup.textStyle?.fontSize, 14);
      expect(popup.textStyle?.color, const Color(0xFF4A4A4A));
      expect(
        popup.labelTextStyle?.resolve({})?.color,
        const Color(0xFF4A4A4A),
      );
      expect(
        popup.labelTextStyle?.resolve({WidgetState.disabled})?.color,
        const Color(0xFF1D1D1D).withValues(alpha: 0.38),
      );

      final bar = theme.navigationBarTheme;
      expect(bar.backgroundColor, const Color(0xFFFAFAFA));
      expect(bar.elevation, 0);
      expect(bar.indicatorColor, const Color(0x00000000));
      expect(bar.indicatorShape, const StadiumBorder());
      expect(bar.iconTheme?.resolve({})?.size, 24);
      expect(bar.iconTheme?.resolve({})?.color, const Color(0xFF4A4A4A));
      expect(bar.iconTheme?.resolve(selected)?.color, const Color(0xFF232323));
      expect(bar.labelTextStyle?.resolve({})?.fontSize, 12);
      expect(
        bar.labelTextStyle?.resolve({})?.color,
        const Color(0xFF4A4A4A),
      );
      expect(
        bar.labelTextStyle?.resolve(selected)?.color,
        const Color(0xFF1D1D1D),
      );

      final rail = theme.navigationRailTheme;
      expect(rail.backgroundColor, const Color(0xFFFAFAFA));
      expect(rail.minWidth, 80);
      expect(rail.elevation, 0);
      expect(rail.indicatorColor, const Color(0x00000000));
      expect(rail.selectedIconTheme?.color, const Color(0xFF232323));
      expect(rail.unselectedIconTheme?.color, const Color(0xFF4A4A4A));
      expect(rail.selectedLabelTextStyle?.color, const Color(0xFF1D1D1D));
      expect(rail.unselectedLabelTextStyle?.color, const Color(0xFF4A4A4A));
      expect(rail.selectedLabelTextStyle?.fontSize, 12);

      final tooltip = theme.tooltipTheme;
      expect(
        tooltip.decoration,
        BoxDecoration(
          color: const Color(0xFF303030),
          borderRadius: BorderRadius.circular(8),
        ),
      );
      expect(tooltip.textStyle?.fontSize, 12);
      expect(tooltip.textStyle?.color, const Color(0xFFF4F4F4));
      expect(
        tooltip.padding,
        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      );
      expect(tooltip.waitDuration, const Duration(milliseconds: 500));
    });
  });
}
