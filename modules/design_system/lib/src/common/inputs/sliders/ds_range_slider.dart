import 'package:design_system/gen/l10n/design_system_localizations.dart';
import 'package:design_system/src/common/inputs/ds_field_availability.dart';
import 'package:design_system/src/common/inputs/internal/ds_slider_frame.dart';
import 'package:design_system/src/common/inputs/internal/ds_slider_scale.dart';
import 'package:design_system/src/common/inputs/internal/ds_slider_track.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/RangeSlider` of page `01 — Base · Shared`: a lower and an upper
/// value on one scale, with the `Shared/Slider` layout; the `Values` text
/// is both values as [formatValue] writes them ("20–80").
///
/// [values] lie within [min]…[max] with `start ≤ end`; with [divisions]
/// they snap to equal steps. A tap or drag moves the nearest thumb; the
/// thumbs never cross (a dragged thumb stops at the other; on equal thumbs
/// the drag direction picks one). Each thumb is a focus stop with the
/// slider keys (Home / End stop at the limit or the other thumb) and an
/// adjustable semantics node, named "[label], minimum" and
/// "[label], maximum".
class DsRangeSlider extends StatelessWidget {
  const DsRangeSlider({
    required this.label,
    required this.values,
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
  }) : assert(label != '', 'A range slider needs a label'),
       assert(min < max, 'min must be below max'),
       assert(
         divisions == null || divisions > 0,
         'divisions must be positive',
       );

  /// Figma `Label`; also part of each thumb's accessible name.
  final String label;

  /// Lower ([RangeValues.start]) and upper value.
  final RangeValues values;
  final ValueChanged<RangeValues>? onChanged;
  final ValueChanged<RangeValues>? onChangeStart;
  final ValueChanged<RangeValues>? onChangeEnd;

  /// Writes one value for the `Value` text and screen readers.
  final String Function(double value) formatValue;
  final double min;
  final double max;

  /// Number of equal steps; null is continuous.
  final int? divisions;

  /// Figma `Helper Text`.
  final String? helperText;

  /// Figma `Availability`; read-only is a code addition.
  final DsFieldAvailability availability;

  /// Focus node of the lower thumb.
  final FocusNode? focusNode;
  final bool autofocus;

  static RangeValues _range(List<double> values) =>
      RangeValues(values[0], values[1]);

  @override
  Widget build(BuildContext context) {
    assert(
      values.start >= min && values.end <= max && values.start <= values.end,
      'values must be within min…max with start ≤ end',
    );
    final l10n = DesignSystemLocalizations.of(context);
    final onChanged = this.onChanged;
    final onChangeStart = this.onChangeStart;
    final onChangeEnd = this.onChangeEnd;
    final helper = helperText;

    return DsSliderFrame(
      label: label,
      valueText: l10n.rangeValue(
        formatValue(values.start),
        formatValue(values.end),
      ),
      helperText: helper,
      disabled: availability.isDisabled,
      track: DsSliderTrack(
        values: [values.start, values.end],
        scale: DsSliderScale(min: min, max: max, divisions: divisions),
        availability: availability,
        onChanged: onChanged == null
            ? null
            : (values) => onChanged(_range(values)),
        onChangeStart: onChangeStart == null
            ? null
            : (values) => onChangeStart(_range(values)),
        onChangeEnd: onChangeEnd == null
            ? null
            : (values) => onChangeEnd(_range(values)),
        thumbLabels: [
          l10n.rangeSliderStart(label),
          l10n.rangeSliderEnd(label),
        ],
        formatValue: formatValue,
        hint: helper,
        focusNode: focusNode,
        autofocus: autofocus,
      ),
    );
  }
}
