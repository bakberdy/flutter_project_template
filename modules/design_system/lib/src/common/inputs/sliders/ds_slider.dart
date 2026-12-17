import 'package:design_system/src/common/inputs/ds_field_availability.dart';
import 'package:design_system/src/common/inputs/internal/ds_slider_frame.dart';
import 'package:design_system/src/common/inputs/internal/ds_slider_scale.dart';
import 'package:design_system/src/common/inputs/internal/ds_slider_track.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/Slider` of page `01 — Base · Shared`: one value on a scale.
///
/// From top to bottom, 8 apart: [label] in `label/medium`
/// `On Surface Variant`, the value as [formatValue] writes it in
/// `body/medium` `On Surface`, the 48 dp track and [helperText] in
/// `body/small` `On Surface Variant`. Fills the width of its parent up to
/// 840.
///
/// [value] lies within [min]…[max]; with [divisions] it snaps to equal
/// steps, otherwise it is continuous. A tap on the track or a drag moves
/// the thumb (28 while pressed); ← / → (mirrored in RTL) and ↑ / ↓ move one
/// step, Page Up / Page Down ten, Home / End to the limits. Screen readers
/// get one adjustable value named by [label] and valued by [formatValue].
/// Disabled draws the whole slider at 38 % and ignores input; read-only
/// keeps it focusable and readable without changing it.
class DsSlider extends StatelessWidget {
  const DsSlider({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.formatValue,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.onChangeStart,
    this.onChangeEnd,
    this.helperText,
    this.availability = DsFieldAvailability.enabled,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : assert(label != '', 'A slider needs a label'),
       assert(min < max, 'min must be below max'),
       assert(
         divisions == null || divisions > 0,
         'divisions must be positive',
       ),
       assert(
         value >= min && value <= max,
         'value must be within min…max',
       );

  /// Figma `Label`; also the accessible name.
  final String label;

  /// The value; Figma `Value` is its text from [formatValue].
  final double value;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeStart;
  final ValueChanged<double>? onChangeEnd;

  /// Writes a value for the `Value` text and screen readers, for example
  /// `(v) => '${v.round()} km'`.
  final String Function(double value) formatValue;
  final double min;
  final double max;

  /// Number of equal steps; null is continuous.
  final int? divisions;

  /// Figma `Helper Text`, for example the allowed range.
  final String? helperText;

  /// Figma `Availability`; read-only is a code addition.
  final DsFieldAvailability availability;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    final onChangeStart = this.onChangeStart;
    final onChangeEnd = this.onChangeEnd;
    final helper = helperText;

    return DsSliderFrame(
      label: label,
      valueText: formatValue(value),
      helperText: helper,
      disabled: availability.isDisabled,
      track: DsSliderTrack(
        values: [value],
        scale: DsSliderScale(min: min, max: max, divisions: divisions),
        availability: availability,
        onChanged: onChanged == null ? null : (values) => onChanged(values[0]),
        onChangeStart: onChangeStart == null
            ? null
            : (values) => onChangeStart(values[0]),
        onChangeEnd: onChangeEnd == null
            ? null
            : (values) => onChangeEnd(values[0]),
        thumbLabels: [label],
        formatValue: formatValue,
        hint: helper,
        focusNode: focusNode,
        autofocus: autofocus,
      ),
    );
  }
}
