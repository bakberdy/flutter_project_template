import 'package:design_system/src/foundation/theme/ds_page_transitions_builder.dart';
import 'package:design_system/src/foundation/tokens/ds_elevation.dart';
import 'package:design_system/src/foundation/tokens/ds_motion.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_spacing.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:material_ui/material_ui.dart';

/// Layer 3. Material component themes: shape, size and type from the base
/// Figma components, state layers from [DsState], colors from the scheme.
final class DsComponentThemes {
  const DsComponentThemes(this.scheme, this.text);

  final ColorScheme scheme;
  final TextTheme text;

  Color get _disabledContent =>
      scheme.onSurface.withValues(alpha: DsState.disabledContent);

  Color get _disabledContainer =>
      scheme.onSurface.withValues(alpha: DsState.disabledContainer);

  Color get _scrim => scheme.scrim.withValues(alpha: DsState.overlayScrim);

  /// State layer of [color] for hover, focus, press and drag.
  WidgetStateProperty<Color?> _stateLayer(Color color) =>
      WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.dragged)) {
          return color.withValues(alpha: DsState.dragged);
        }
        if (states.contains(WidgetState.pressed)) {
          return color.withValues(alpha: DsState.pressed);
        }
        if (states.contains(WidgetState.focused)) {
          return color.withValues(alpha: DsState.focus);
        }
        if (states.contains(WidgetState.hovered)) {
          return color.withValues(alpha: DsState.hover);
        }
        return null;
      });

  WidgetStateProperty<Color?> _foreground(Color color) =>
      WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.disabled) ? _disabledContent : color,
      );

  /// `Shared/Button/*`, size Medium: full corners, 48 high, 24 inline
  /// padding, `label/large`.
  ButtonStyle get _buttonBase => ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(
      Size(DsSize.buttonMedium, DsSize.buttonMedium),
    ),
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: DsSpacing.spacing24),
    ),
    shape: const WidgetStatePropertyAll(DsShape.shapeFull),
    textStyle: WidgetStatePropertyAll(text.labelLarge),
    iconSize: const WidgetStatePropertyAll(DsSize.icon),
    animationDuration: DsMotion.durationPressed,
  );

  /// `Mobile/AppBar/Compact`: 52 high on `Surface`, `Surface Container`
  /// without a shadow once content scrolls under it (Figma `Scroll=Scrolled`),
  /// the title centred across the bar and never closer than 16 to its
  /// neighbours, the navigation button in a 56 slot (padding 4 + 48) and
  /// the actions 4 from the end.
  AppBarThemeData get appBar => AppBarThemeData(
    backgroundColor: WidgetStateColor.resolveWith(
      (states) => states.contains(WidgetState.scrolledUnder)
          ? scheme.surfaceContainer
          : scheme.surface,
    ),
    foregroundColor: scheme.onSurface,
    surfaceTintColor: Colors.transparent,
    shadowColor: Colors.transparent,
    elevation: DsElevation.materialLevel0,
    scrolledUnderElevation: DsElevation.materialLevel0,
    toolbarHeight: DsSize.appBarCompact,
    centerTitle: true,
    titleSpacing: DsSpacing.spacing16,
    leadingWidth: DsSize.appBarLeadingWidth,
    actionsPadding: const EdgeInsetsDirectional.only(
      end: DsSpacing.spacing4,
    ),
    titleTextStyle: text.titleMedium,
    iconTheme: IconThemeData(
      color: scheme.onSurface,
      size: DsSize.icon,
    ),
    actionsIconTheme: IconThemeData(
      color: scheme.onSurface,
      size: DsSize.icon,
    ),
  );

  /// Page transitions from the motion tokens on every platform, without
  /// motion when the platform asks for reduced motion
  /// (`DsPageTransitionsBuilder`).
  PageTransitionsTheme get pageTransitions => PageTransitionsTheme(
    builders: {
      for (final platform in TargetPlatform.values)
        platform: DsPageTransitionsBuilder(platform: platform),
    },
  );

  /// `Shared/Button/Primary`; `FilledButton.tonal` is
  /// `Shared/Button/Secondary`. Colors and state layers stay Material's,
  /// which resolve to the same scheme roles for both variants.
  FilledButtonThemeData get filledButton =>
      FilledButtonThemeData(style: _buttonBase);

  ElevatedButtonThemeData get elevatedButton =>
      ElevatedButtonThemeData(style: _buttonBase);

  /// `Shared/Button/Outlined`.
  OutlinedButtonThemeData get outlinedButton => OutlinedButtonThemeData(
    style: _buttonBase.copyWith(
      foregroundColor: _foreground(scheme.primary),
      overlayColor: _stateLayer(scheme.primary),
      side: WidgetStateProperty.resolveWith(
        (states) => BorderSide(
          color: states.contains(WidgetState.disabled)
              ? scheme.outlineVariant
              : scheme.outline,
          // The token decides the width, not Material's default.
          // ignore: avoid_redundant_argument_values
          width: DsSize.strokeDefault,
        ),
      ),
    ),
  );

  /// `Shared/Button/Text`.
  TextButtonThemeData get textButton => TextButtonThemeData(
    style: _buttonBase.copyWith(
      foregroundColor: _foreground(scheme.primary),
      overlayColor: _stateLayer(scheme.primary),
    ),
  );

  /// `Shared/IconButton`: 48 target, 24 glyph. Colors stay Material's, so
  /// the filled, tonal and outlined variants keep their own roles.
  IconButtonThemeData get iconButton => const IconButtonThemeData(
    style: ButtonStyle(
      minimumSize: WidgetStatePropertyAll(
        Size.square(DsSize.touchTargetMobile),
      ),
      iconSize: WidgetStatePropertyAll(DsSize.icon),
      padding: WidgetStatePropertyAll(
        EdgeInsets.all(DsSpacing.spacing12),
      ),
      shape: WidgetStatePropertyAll(DsShape.shapeFull),
    ),
  );

  /// `Shared/TextField/Outlined/Medium`.
  InputDecorationThemeData get inputDecoration {
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: DsShape.radiusMedium,
      borderSide: BorderSide(color: color, width: width),
    );

    // Resting color of label, hint, helper and icons.
    Color content(Set<WidgetState> states) =>
        states.contains(WidgetState.disabled)
        ? _disabledContent
        : scheme.onSurfaceVariant;

    Color label(Set<WidgetState> states) {
      if (states.contains(WidgetState.disabled)) return _disabledContent;
      if (states.contains(WidgetState.error)) return scheme.error;
      return scheme.onSurfaceVariant;
    }

    final bodyLarge = text.bodyLarge ?? const TextStyle();
    final bodySmall = text.bodySmall ?? const TextStyle();

    return InputDecorationThemeData(
      filled: true,
      fillColor: scheme.surface,
      hoverColor: scheme.onSurface.withValues(alpha: DsState.hover),
      constraints: const BoxConstraints(minHeight: DsSize.textFieldMedium),
      contentPadding: const EdgeInsets.all(DsSpacing.spacing16),
      labelStyle: WidgetStateTextStyle.resolveWith(
        (states) => bodyLarge.copyWith(color: label(states)),
      ),
      // Material draws the floated label at 0.75 scale, so body/large here
      // renders at the size of Figma's label/medium.
      floatingLabelStyle: WidgetStateTextStyle.resolveWith((states) {
        final Color color;
        if (states.contains(WidgetState.error)) {
          color = scheme.error;
        } else if (states.contains(WidgetState.focused)) {
          color = scheme.primary;
        } else if (states.contains(WidgetState.disabled)) {
          color = _disabledContent;
        } else {
          color = scheme.onSurfaceVariant;
        }
        return bodyLarge.copyWith(color: color);
      }),
      hintStyle: WidgetStateTextStyle.resolveWith(
        (states) => bodyLarge.copyWith(color: content(states)),
      ),
      helperStyle: WidgetStateTextStyle.resolveWith(
        (states) => bodySmall.copyWith(color: content(states)),
      ),
      errorStyle: bodySmall.copyWith(color: scheme.error),
      prefixIconColor: WidgetStateColor.resolveWith(content),
      suffixIconColor: WidgetStateColor.resolveWith(content),
      border: border(scheme.outline, DsSize.strokeDefault),
      enabledBorder: border(scheme.outline, DsSize.strokeDefault),
      disabledBorder: border(_disabledContainer, DsSize.strokeDefault),
      focusedBorder: border(scheme.primary, DsSize.strokeEmphasized),
      errorBorder: border(scheme.error, DsSize.strokeDefault),
      focusedErrorBorder: border(scheme.error, DsSize.strokeEmphasized),
    );
  }

  /// `Shared/Card`, appearance Filled.
  CardThemeData get card => CardThemeData(
    color: scheme.surfaceContainerLow,
    surfaceTintColor: Colors.transparent,
    shadowColor: scheme.shadow,
    elevation: DsElevation.materialLevel0,
    margin: EdgeInsets.zero,
    shape: DsShape.shapeLarge,
    clipBehavior: Clip.antiAlias,
  );

  /// `Shared/Chip/Filter`.
  ChipThemeData get chip => ChipThemeData(
    color: WidgetStateProperty.resolveWith((states) {
      if (!states.contains(WidgetState.selected)) return Colors.transparent;
      return states.contains(WidgetState.disabled)
          ? _disabledContainer
          : scheme.onSurface;
    }),
    surfaceTintColor: Colors.transparent,
    checkmarkColor: scheme.surfaceContainerLowest,
    deleteIconColor: scheme.onSurfaceVariant,
    showCheckmark: false,
    side: WidgetStateBorderSide.resolveWith((states) {
      if (states.contains(WidgetState.selected)) return BorderSide.none;
      return BorderSide(
        color: states.contains(WidgetState.disabled)
            ? scheme.outlineVariant
            : scheme.outline,
        // The token decides the width, not Material's default.
        // ignore: avoid_redundant_argument_values
        width: DsSize.strokeDefault,
      );
    }),
    shape: DsShape.shapeFull,
    labelStyle: text.labelLarge?.copyWith(
      color: WidgetStateColor.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return _disabledContent;
        return states.contains(WidgetState.selected)
            ? scheme.surfaceContainerLowest
            : scheme.onSurfaceVariant;
      }),
    ),
    padding: const EdgeInsets.symmetric(horizontal: DsSpacing.spacing8),
    labelPadding: const EdgeInsets.symmetric(
      horizontal: DsSpacing.spacing4,
    ),
    elevation: DsElevation.materialLevel0,
    pressElevation: DsElevation.materialLevel0,
  );

  /// `Shared/Checkbox`.
  CheckboxThemeData get checkbox => CheckboxThemeData(
    shape: DsShape.shapeExtraSmall,
    fillColor: WidgetStateProperty.resolveWith((states) {
      if (!states.contains(WidgetState.selected)) return Colors.transparent;
      if (states.contains(WidgetState.disabled)) {
        return scheme.primary.withValues(alpha: DsState.disabledContent);
      }
      return states.contains(WidgetState.error) ? scheme.error : scheme.primary;
    }),
    checkColor: WidgetStateProperty.resolveWith(
      (states) =>
          states.contains(WidgetState.error) &&
              !states.contains(WidgetState.disabled)
          ? scheme.onError
          : scheme.onPrimary,
    ),
    overlayColor: _stateLayer(scheme.onSurface),
    side: WidgetStateBorderSide.resolveWith((states) {
      if (states.contains(WidgetState.selected)) return BorderSide.none;
      final Color color;
      if (states.contains(WidgetState.disabled)) {
        color = scheme.onSurfaceVariant.withValues(
          alpha: DsState.disabledContent,
        );
      } else if (states.contains(WidgetState.error)) {
        color = scheme.error;
      } else {
        color = scheme.onSurfaceVariant;
      }
      return BorderSide(color: color, width: DsSize.strokeEmphasized);
    }),
  );

  /// `Shared/Radio`.
  RadioThemeData get radio => RadioThemeData(
    fillColor: WidgetStateProperty.resolveWith((states) {
      final color = states.contains(WidgetState.selected)
          ? scheme.primary
          : scheme.onSurfaceVariant;
      return states.contains(WidgetState.disabled)
          ? color.withValues(alpha: DsState.disabledContent)
          : color;
    }),
    overlayColor: _stateLayer(scheme.onSurface),
  );

  /// `Shared/Switch`.
  SwitchThemeData get switchTheme {
    Color resolve(Set<WidgetState> states, Color on, Color off) {
      final color = states.contains(WidgetState.selected) ? on : off;
      return states.contains(WidgetState.disabled)
          ? color.withValues(alpha: DsState.disabledContent)
          : color;
    }

    return SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => resolve(states, scheme.onPrimary, scheme.outline),
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) =>
            resolve(states, scheme.primary, scheme.surfaceContainerHighest),
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (states) => resolve(states, scheme.primary, scheme.outline),
      ),
      trackOutlineWidth: const WidgetStatePropertyAll(
        DsSize.strokeEmphasized,
      ),
      overlayColor: _stateLayer(scheme.onSurface),
    );
  }

  /// `Desktop/Dialog`.
  DialogThemeData get dialog => DialogThemeData(
    backgroundColor: scheme.surface,
    surfaceTintColor: Colors.transparent,
    shadowColor: scheme.shadow,
    barrierColor: _scrim,
    elevation: DsElevation.materialLevel0,
    shape: DsShape.shapeExtraLarge,
    iconColor: scheme.onSurfaceVariant,
    titleTextStyle: text.headlineSmall,
    contentTextStyle: text.bodyMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    ),
    actionsPadding: const EdgeInsets.fromLTRB(
      DsSpacing.spacing24,
      DsSpacing.spacing0,
      DsSpacing.spacing24,
      DsSpacing.spacing24,
    ),
    clipBehavior: Clip.antiAlias,
  );

  /// `Mobile/BottomSheet`.
  BottomSheetThemeData get bottomSheet => BottomSheetThemeData(
    backgroundColor: scheme.surface,
    modalBackgroundColor: scheme.surface,
    surfaceTintColor: Colors.transparent,
    modalBarrierColor: _scrim,
    elevation: DsElevation.materialLevel0,
    modalElevation: DsElevation.materialLevel0,
    shape: DsShape.shapeExtraLargeTop,
    dragHandleColor: scheme.outlineVariant,
    dragHandleSize: const Size(
      DsSize.dragHandleWidth,
      DsSize.dragHandleHeight,
    ),
    clipBehavior: Clip.antiAlias,
  );

  /// `Mobile/Snackbar`, `Desktop/Snackbar`.
  SnackBarThemeData get snackBar => SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    backgroundColor: scheme.inverseSurface,
    contentTextStyle: text.bodyMedium?.copyWith(
      color: scheme.onInverseSurface,
    ),
    actionTextColor: scheme.tertiaryContainer,
    disabledActionTextColor: scheme.onInverseSurface.withValues(
      alpha: DsState.disabledContent,
    ),
    closeIconColor: scheme.onInverseSurface,
    elevation: DsElevation.materialLevel3,
    shape: DsShape.shapeMedium,
    insetPadding: const EdgeInsets.all(DsSpacing.spacing16),
  );

  /// `Shared/Divider`.
  DividerThemeData get divider => DividerThemeData(
    color: scheme.outlineVariant,
    space: DsSize.strokeDefault,
    thickness: DsSize.strokeDefault,
  );

  /// `Shared/ListItem`.
  ListTileThemeData get listTile => ListTileThemeData(
    shape: DsShape.shapeMedium,
    minTileHeight: DsSize.listItem56,
    horizontalTitleGap: DsSpacing.spacing12,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: DsSpacing.spacing12,
    ),
    iconColor: scheme.onSurfaceVariant,
    textColor: scheme.onSurfaceVariant,
    selectedColor: scheme.primary,
    titleTextStyle: text.labelLarge,
    subtitleTextStyle: text.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    ),
  );

  /// `Shared/NavigationItem`, layout Vertical. Figma draws no indicator
  /// fill for the selected vertical item.
  NavigationBarThemeData get navigationBar => NavigationBarThemeData(
    backgroundColor: scheme.surface,
    surfaceTintColor: Colors.transparent,
    elevation: DsElevation.materialLevel0,
    indicatorColor: Colors.transparent,
    indicatorShape: DsShape.shapeFull,
    overlayColor: _stateLayer(scheme.onSurface),
    iconTheme: WidgetStateProperty.resolveWith(
      (states) => IconThemeData(
        size: DsSize.icon,
        color: _navigationIconColor(states),
      ),
    ),
    labelTextStyle: WidgetStateProperty.resolveWith(
      (states) => text.labelMedium?.copyWith(
        color: _navigationLabelColor(states),
      ),
    ),
  );

  /// `Desktop/NavigationRail` with `Shared/NavigationItem`, layout Vertical.
  NavigationRailThemeData get navigationRail => NavigationRailThemeData(
    backgroundColor: scheme.surface,
    elevation: DsElevation.materialLevel0,
    minWidth: DsSize.navigationRail,
    useIndicator: true,
    indicatorColor: Colors.transparent,
    indicatorShape: DsShape.shapeFull,
    selectedIconTheme: IconThemeData(
      size: DsSize.icon,
      color: scheme.onSecondaryContainer,
    ),
    unselectedIconTheme: IconThemeData(
      size: DsSize.icon,
      color: scheme.onSurfaceVariant,
    ),
    selectedLabelTextStyle: text.labelMedium?.copyWith(
      color: scheme.onSurface,
    ),
    unselectedLabelTextStyle: text.labelMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    ),
  );

  Color _navigationIconColor(Set<WidgetState> states) {
    if (states.contains(WidgetState.disabled)) return _disabledContent;
    return states.contains(WidgetState.selected)
        ? scheme.onSecondaryContainer
        : scheme.onSurfaceVariant;
  }

  Color _navigationLabelColor(Set<WidgetState> states) {
    if (states.contains(WidgetState.disabled)) return _disabledContent;
    return states.contains(WidgetState.selected)
        ? scheme.onSurface
        : scheme.onSurfaceVariant;
  }

  /// `Shared/Menu`, types Actions and Selection.
  PopupMenuThemeData get popupMenu => PopupMenuThemeData(
    surfaceTintColor: Colors.transparent,
    shape: DsShape.shapeLarge,
    textStyle: text.labelLarge?.copyWith(color: scheme.onSurfaceVariant),
    labelTextStyle: WidgetStateProperty.resolveWith(
      (states) => text.labelLarge?.copyWith(
        color: states.contains(WidgetState.disabled)
            ? _disabledContent
            : scheme.onSurfaceVariant,
      ),
    ),
    menuPadding: const EdgeInsets.all(DsSpacing.spacing8),
  );

  MenuThemeData get menu => const MenuThemeData(
    style: MenuStyle(
      surfaceTintColor: WidgetStatePropertyAll(Colors.transparent),
      shape: WidgetStatePropertyAll(DsShape.shapeLarge),
      padding: WidgetStatePropertyAll(EdgeInsets.all(DsSpacing.spacing8)),
    ),
  );

  /// `Shared/Progress`.
  ProgressIndicatorThemeData get progressIndicator =>
      ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHighest,
        circularTrackColor: scheme.surfaceContainerHighest,
        linearMinHeight: DsSize.progressLinear,
        borderRadius: DsShape.radiusFull,
      );

  /// `Desktop/Tooltip`.
  TooltipThemeData get tooltip => TooltipThemeData(
    decoration: BoxDecoration(
      color: scheme.inverseSurface,
      borderRadius: DsShape.radiusSmall,
    ),
    textStyle: text.bodySmall?.copyWith(color: scheme.onInverseSurface),
    padding: const EdgeInsets.symmetric(
      horizontal: DsSpacing.spacing12,
      vertical: DsSpacing.spacing8,
    ),
    waitDuration: DsMotion.durationLong,
  );

  /// `Desktop/Table`.
  DataTableThemeData get dataTable => DataTableThemeData(
    headingRowColor: WidgetStatePropertyAll(scheme.surfaceContainerLow),
    dataRowColor: WidgetStateProperty.resolveWith((states) {
      // Null leaves the selected row to Material's default.
      if (states.contains(WidgetState.selected)) return null;
      return states.contains(WidgetState.hovered)
          ? scheme.surfaceContainerHigh
          : scheme.surface;
    }),
    headingTextStyle: text.labelLarge,
    dataTextStyle: text.bodyMedium,
    headingRowHeight: DsSize.tableHeaderRow,
    dataRowMinHeight: DsSize.tableRow,
    dataRowMaxHeight: DsSize.tableRow,
    horizontalMargin: DsSpacing.spacing16,
    columnSpacing: DsSpacing.spacing32,
    dividerThickness: DsSize.strokeDefault,
  );
}
