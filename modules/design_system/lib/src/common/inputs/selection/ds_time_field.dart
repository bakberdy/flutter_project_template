import 'package:design_system/gen/l10n/design_system_localizations.dart';
import 'package:design_system/src/common/inputs/ds_field_availability.dart';
import 'package:design_system/src/common/inputs/internal/ds_digit_mask_formatter.dart';
import 'package:design_system/src/common/inputs/internal/ds_parsed_field.dart';
import 'package:design_system/src/common/pickers/ds_picker_style.dart';
import 'package:design_system/src/common/pickers/ds_time_picker.dart';
import 'package:design_system/src/common/pickers/internal/ds_calendar_text.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:material_ui/material_ui.dart';

/// `Shared/TimeField`: a time of day as
/// `TimeOfDay`, in 24-hour `ЧЧ:ММ`. The only time field of the apps.
///
/// `Shared/TextField/Filled/Compact` with the clock icon at the end: the
/// time is typed on the numeric keyboard, the mask writes the colon
/// itself. A complete time is reported at once through [onChanged] and
/// [onCompleted] lets the owner move the focus on. A text that is not a
/// time, or whose minutes are not a multiple of [minuteStep], shows an
/// error and keeps the text; it, an unfinished text and an emptied field
/// report null. The clock icon opens `DsTimePicker` in a bottom sheet with
/// [confirmLabel], [minuteStep], [quickTimes] and [timezoneLabel].
class DsTimeField extends StatefulWidget {
  const DsTimeField({
    required this.label,
    required this.confirmLabel,
    this.value,
    this.onChanged,
    this.onCompleted,
    this.pickerTitle,
    this.minuteStep = 1,
    this.quickTimes = const [],
    this.timezoneLabel,
    this.helperText,
    this.errorText,
    this.successText,
    this.required = false,
    this.availability = DsFieldAvailability.enabled,
    this.focusNode,
    this.autofocus = false,
    this.useRootNavigator = false,
    this.pickerStyle = DsPickerStyle.native,
    super.key,
  }) : assert(label != '', 'A time field needs a label');

  /// Figma `Label`.
  final String label;

  /// Null is Figma `Value=Empty`.
  final TimeOfDay? value;
  final ValueChanged<TimeOfDay?>? onChanged;

  /// Label of the picker's Done button.
  final String confirmLabel;
  final String? pickerTitle;
  final int minuteStep;
  final List<TimeOfDay> quickTimes;
  final String? timezoneLabel;

  /// A complete time was typed.
  final VoidCallback? onCompleted;
  final String? helperText;
  final String? errorText;
  final String? successText;
  final bool required;
  final DsFieldAvailability availability;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool useRootNavigator;

  /// The picker the field opens: the platform one by default (see
  /// [DsPickerStyle]).
  final DsPickerStyle pickerStyle;

  @override
  State<DsTimeField> createState() => _DsTimeFieldState();
}

class _DsTimeFieldState extends State<DsTimeField> {
  /// Sample time of the parse error message.
  static const TimeOfDay _example = TimeOfDay(hour: 18, minute: 30);

  Future<TimeOfDay?> _pick(BuildContext anchor, TimeOfDay? current) =>
      DsTimePicker.show(
        anchor,
        confirmLabel: widget.confirmLabel,
        title: widget.pickerTitle,
        initialTime: current,
        minuteStep: widget.minuteStep,
        quickTimes: widget.quickTimes,
        timezoneLabel: widget.timezoneLabel,
        useRootNavigator: widget.useRootNavigator,
        style: widget.pickerStyle,
      );

  DsParseResult<TimeOfDay> _parse(BuildContext context, String text) {
    final time = DsCalendarText.parseTime(text);
    if (time == null) {
      return (
        value: null,
        error: DesignSystemLocalizations.of(
          context,
        ).fieldTimeInvalid(DsCalendarText.time(_example)),
      );
    }
    if (time.minute % widget.minuteStep != 0) {
      // The picker offers only these minutes.
      return (
        value: null,
        error: DesignSystemLocalizations.of(
          context,
        ).fieldTimeStep(widget.minuteStep),
      );
    }
    return (value: time, error: null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = DesignSystemLocalizations.of(context);
    return DsParsedField<TimeOfDay>(
      label: widget.label,
      value: widget.value,
      format: DsCalendarText.time,
      parse: _parse,
      openPicker: _pick,
      pickerLabel: l10n.fieldOpenTimePicker,
      trailingIcon: DsIcons.clock,
      mask: DsDigitMaskFormatter.time,
      placeholder: l10n.fieldTimePlaceholder,
      onCompleted: widget.onCompleted,
      onChanged: widget.onChanged,
      helperText: widget.helperText,
      errorText: widget.errorText,
      successText: widget.successText,
      required: widget.required,
      availability: widget.availability,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
    );
  }
}
