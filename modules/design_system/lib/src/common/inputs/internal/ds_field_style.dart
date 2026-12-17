import 'package:design_system/src/common/inputs/ds_field_availability.dart';
import 'package:design_system/src/common/inputs/ds_text_field.dart';
import 'package:design_system/src/foundation/tokens/ds_shape.dart';
import 'package:design_system/src/foundation/tokens/ds_size.dart';
import 'package:design_system/src/foundation/tokens/ds_state.dart';
import 'package:material_ui/material_ui.dart';

/// What the supporting line under a field says.
enum DsSupportingKind { helper, error, success }

/// Resolved paint of a text-entry control and its labels, from the variable
/// bindings of the Figma variants of `Shared/TextField/*`, `PhoneField`,
/// `PasswordField` and `TextArea` (read 2026-11-19).
///
/// Filled: `Surface Container High`, no stroke at rest; `Surface` while
/// focused; a 2 dp `Error` stroke on error; `Surface Container Low` when
/// read-only; label `title/medium` in `On Surface` with an `Error` asterisk;
/// Corner/Full, like the buttons.
///
/// Outlined: `Surface` with a 1 dp `Outline` stroke, `Error` on error;
/// `Surface Container Low` when read-only; label `label/medium` in
/// `On Surface Variant`, `Error` on error; Corner/Full.
///
/// Both: a text area cannot be a stadium, so its corners have the radius of
/// the rounded ends of a single-line field, half of its 48 dp height
/// (founder's decision, 2026-12-05); the focus indicator is a 2 dp inner
/// stroke in `Primary`, `Error` with an error; the hover layer is `On Surface` at `state/hover`; disabled
/// content is at the disabled opacity with a 12 % `On Surface` outline.
@immutable
class DsFieldStyle {
  const DsFieldStyle._({
    required this.fill,
    required this.border,
    required this.radius,
    required this.focusRing,
    required this.hover,
    required this.label,
    required this.labelStyle,
    required this.requiredMark,
    required this.input,
    required this.placeholder,
    required this.icon,
  });

  factory DsFieldStyle.of(
    ColorScheme scheme,
    TextTheme text, {
    required DsTextFieldAppearance appearance,
    required DsFieldAvailability availability,
    required bool error,
    required bool focused,
    bool disabledOutline = true,
    bool multiline = false,
  }) {
    final filled = appearance == DsTextFieldAppearance.filled;
    final disabled = availability.isDisabled;
    final showError = error && !disabled;
    Color dim(Color color) =>
        disabled ? color.withValues(alpha: DsState.disabledContent) : color;

    final Color fill;
    if (availability.isReadOnly) {
      fill = scheme.surfaceContainerLow;
    } else if (filled) {
      fill = focused && !disabled
          ? scheme.surface
          : scheme.surfaceContainerHigh;
    } else {
      fill = scheme.surface;
    }

    final BorderSide border;
    if (disabled) {
      border = disabledOutline
          ? BorderSide(
              color: scheme.onSurface.withValues(
                alpha: DsState.disabledContainer,
              ),
              // The token decides the width, not Flutter's default.
              // ignore: avoid_redundant_argument_values
              width: DsSize.strokeDefault,
            )
          : BorderSide.none;
    } else if (filled) {
      border = showError
          ? BorderSide(color: scheme.error, width: DsSize.strokeEmphasized)
          : BorderSide.none;
    } else {
      border = BorderSide(
        color: showError ? scheme.error : scheme.outline,
        // The token decides the width, not Flutter's default.
        // ignore: avoid_redundant_argument_values
        width: DsSize.strokeDefault,
      );
    }

    final Color labelColor;
    if (filled) {
      labelColor = dim(scheme.onSurface);
    } else if (showError) {
      labelColor = scheme.error;
    } else {
      labelColor = dim(scheme.onSurfaceVariant);
    }

    return DsFieldStyle._(
      fill: fill,
      border: border,
      radius: multiline ? textAreaRadius : DsShape.radiusFull,
      focusRing: focused && !disabled
          ? (showError ? scheme.error : scheme.primary)
          : null,
      hover: availability.isEnabled
          ? scheme.onSurface.withValues(alpha: DsState.hover)
          : null,
      label: labelColor,
      labelStyle: filled ? text.titleMedium : text.labelMedium,
      requiredMark: filled ? scheme.error : dim(scheme.onSurface),
      input: dim(scheme.onSurface),
      placeholder: dim(scheme.onSurfaceVariant),
      icon: dim(scheme.onSurfaceVariant),
    );
  }

  /// Corners of a text area: the same visual corner as the rounded ends of
  /// a Medium single-line field, half of its height.
  static const BorderRadius textAreaRadius = BorderRadius.all(
    Radius.circular(DsSize.textFieldMedium / 2),
  );

  /// Fill of `Control`.
  final Color fill;

  /// Stroke of `Control`, drawn inside.
  final BorderSide border;

  final BorderRadius radius;

  /// Color of the 2 dp inner `Focus Indicator`; null hides it.
  final Color? focusRing;

  /// Color of `Hover Layer`; null when the field ignores hover.
  final Color? hover;

  final Color label;
  final TextStyle? labelStyle;
  final Color requiredMark;

  /// Color of the value text.
  final Color input;
  final Color placeholder;

  /// Color of leading, trailing, check and spinner glyphs.
  final Color icon;

  /// Color of the supporting line.
  static Color supporting(
    ColorScheme scheme, {
    required DsSupportingKind kind,
    required bool disabled,
  }) {
    if (disabled) {
      return scheme.onSurface.withValues(alpha: DsState.disabledContent);
    }
    return kind == DsSupportingKind.error
        ? scheme.error
        : scheme.onSurfaceVariant;
  }
}
