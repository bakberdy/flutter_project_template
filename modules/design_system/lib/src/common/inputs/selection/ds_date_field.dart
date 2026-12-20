import 'package:design_system/gen/l10n/design_system_localizations.dart';
import 'package:design_system/src/common/inputs/ds_field_availability.dart';
import 'package:design_system/src/common/inputs/internal/ds_digit_mask_formatter.dart';
import 'package:design_system/src/common/inputs/internal/ds_parsed_field.dart';
import 'package:design_system/src/common/pickers/ds_date_picker.dart';
import 'package:design_system/src/common/pickers/ds_picker_style.dart';
import 'package:design_system/src/common/pickers/internal/ds_calendar_text.dart';
import 'package:design_system/src/foundation/icons/ds_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The day and month typed into a [DsDateField] without a year.
typedef DsDayMonth = ({int day, int month});

/// `Shared/DateField`: one day, as a
/// date-only `DateTime`. The only date field of the apps.
///
/// `Shared/TextField/Filled/Compact` with the calendar icon at the end:
/// the date is typed as `ДД.ММ.ГГГГ` on the numeric keyboard, the mask
/// writes the points itself. A complete date is reported at once through
/// [onChanged] and [onCompleted] lets the owner move the focus on. A text
/// that is not a date, or a day outside [firstDate]…[lastDate] or rejected
/// by [selectableDayPredicate], shows an error and keeps the text; it, an
/// unfinished text and an emptied field report null. The calendar icon
/// opens `DsDatePicker` in a bottom sheet with
/// [confirmLabel].
///
/// With [withYear] false the date is typed as `ДД.ММ`. The field shows the
/// day and month of [value] and has no year of its own: the typed pair is
/// reported through [onDayMonthChanged] and the owner resolves the year
/// and passes the date back as [value]; the picker's day is reported
/// through [onChanged] as a full date.
class DsDateField extends StatefulWidget {
  DsDateField({
    required this.label,
    required this.firstDate,
    required this.lastDate,
    required this.confirmLabel,
    this.value,
    this.onChanged,
    this.withYear = true,
    this.onDayMonthChanged,
    this.onCompleted,
    this.pickerTitle,
    this.pickerInitialDisplayDate,
    this.currentDate,
    this.selectableDayPredicate,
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
  }) : assert(label != '', 'A date field needs a label'),
       assert(
         withYear == (onDayMonthChanged == null),
         'onDayMonthChanged is for a date without a year',
       ),
       assert(
         !DateUtils.dateOnly(lastDate).isBefore(DateUtils.dateOnly(firstDate)),
         'lastDate is before firstDate',
       );

  /// Figma `Label`.
  final String label;

  /// The day (its time is ignored); null is Figma `Value=Empty`.
  final DateTime? value;
  final ValueChanged<DateTime?>? onChanged;
  final DateTime firstDate;
  final DateTime lastDate;

  /// Label of the picker's Confirm button.
  final String confirmLabel;

  /// Title of the picker; null hides it.
  final String? pickerTitle;

  /// The month the picker opens on while the field holds no day (a date
  /// of birth opens years back); null opens on [currentDate]'s month.
  final DateTime? pickerInitialDisplayDate;
  final DateTime? currentDate;
  final SelectableDayPredicate? selectableDayPredicate;

  /// Whether the year is typed: `ДД.ММ.ГГГГ`, or `ДД.ММ` when false.
  final bool withYear;

  /// Without a year: the typed day and month, as soon as the text is
  /// complete; null when the text is not a day.
  final ValueChanged<DsDayMonth?>? onDayMonthChanged;

  /// A complete date was typed.
  final VoidCallback? onCompleted;

  /// Figma `Helper Text`, `Error Message`, `Success Message`.
  final String? helperText;
  final String? errorText;
  final String? successText;
  final bool required;

  /// Figma `Availability`.
  final DsFieldAvailability availability;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool useRootNavigator;

  /// The picker the field opens: the platform one by default (see
  /// [DsPickerStyle]).
  final DsPickerStyle pickerStyle;

  @override
  State<DsDateField> createState() => _DsDateFieldState();
}

class _DsDateFieldState extends State<DsDateField> {
  bool _inBounds(DateTime day) =>
      !day.isBefore(DateUtils.dateOnly(widget.firstDate)) &&
      !day.isAfter(DateUtils.dateOnly(widget.lastDate));

  bool _allowed(DateTime day) =>
      _inBounds(day) && (widget.selectableDayPredicate?.call(day) ?? true);

  Future<DateTime?> _pick(BuildContext anchor, DateTime? current) {
    final initial = current == null ? null : DateUtils.dateOnly(current);
    return DsDatePicker.show(
      anchor,
      confirmLabel: widget.confirmLabel,
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
      title: widget.pickerTitle,
      initialDate: initial != null && _allowed(initial) ? initial : null,
      initialDisplayDate: widget.pickerInitialDisplayDate,
      currentDate: widget.currentDate,
      selectableDayPredicate: widget.selectableDayPredicate,
      useRootNavigator: widget.useRootNavigator,
      style: widget.pickerStyle,
    );
  }

  DsParseResult<DateTime> _parse(BuildContext context, String text) {
    final l10n = DesignSystemLocalizations.of(context);
    final day = DsCalendarText.parseNumericDate(text);
    if (day == null) {
      return (
        value: null,
        error: l10n.fieldDateInvalid(
          DsCalendarText.numericDate(DateUtils.dateOnly(widget.lastDate)),
        ),
      );
    }
    if (!_inBounds(day)) {
      return (
        value: null,
        error: l10n.fieldDateOutOfRange(
          DsCalendarText.numericDate(widget.firstDate),
          DsCalendarText.numericDate(widget.lastDate),
        ),
      );
    }
    if (!_allowed(day)) {
      return (value: null, error: l10n.fieldDateUnavailable);
    }
    return (value: day, error: null);
  }

  /// The text has no year: the picker's day goes out as a full
  /// date and the text follows [DsDateField.value].
  Future<DsDayMonth?> _pickDayMonth(
    BuildContext anchor,
    DsDayMonth? current,
  ) async {
    final picked = await _pick(anchor, widget.value);
    if (picked == null) return null;
    _pickedFull = true;
    final value = widget.value;
    if (value == null || picked != DateUtils.dateOnly(value)) {
      widget.onChanged?.call(picked);
    }
    return (day: picked.day, month: picked.month);
  }

  /// A day of the picker was already reported as a full date.
  bool _pickedFull = false;

  void _onDayMonthChanged(DsDayMonth? typed) {
    if (_pickedFull) {
      _pickedFull = false;
      return;
    }
    widget.onDayMonthChanged?.call(typed);
  }

  DsParseResult<DsDayMonth> _parseDayMonth(
    BuildContext context,
    String text,
  ) {
    final typed = DsCalendarText.parseDayMonth(text);
    if (typed != null) return (value: typed, error: null);
    final sample = DateUtils.dateOnly(widget.lastDate);
    return (
      value: null,
      error: DesignSystemLocalizations.of(context).fieldDateInvalid(
        DsCalendarText.dayMonth(sample.day, sample.month),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.value;
    final l10n = DesignSystemLocalizations.of(context);
    if (!widget.withYear) {
      return DsParsedField<DsDayMonth>(
        label: widget.label,
        value: value == null ? null : (day: value.day, month: value.month),
        format: (typed) => DsCalendarText.dayMonth(typed.day, typed.month),
        parse: _parseDayMonth,
        openPicker: _pickDayMonth,
        pickerLabel: l10n.fieldOpenCalendar,
        trailingIcon: DsIcons.plansOutline,
        mask: DsDigitMaskFormatter.dayMonth,
        placeholder: l10n.fieldDayMonthPlaceholder,
        onCompleted: widget.onCompleted,
        onChanged: _onDayMonthChanged,
        helperText: widget.helperText,
        errorText: widget.errorText,
        successText: widget.successText,
        required: widget.required,
        availability: widget.availability,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
      );
    }
    return DsParsedField<DateTime>(
      label: widget.label,
      value: value == null ? null : DateUtils.dateOnly(value),
      format: DsCalendarText.numericDate,
      parse: _parse,
      openPicker: _pick,
      pickerLabel: l10n.fieldOpenCalendar,
      trailingIcon: DsIcons.plansOutline,
      mask: DsDigitMaskFormatter.date,
      placeholder: l10n.fieldDatePlaceholder,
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
