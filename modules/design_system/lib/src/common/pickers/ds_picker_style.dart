/// How `DsDatePicker.show`, `DsTimePicker.show` and `DsDateRangePicker.show`
/// (and the date and time fields that open them) present the picker.
enum DsPickerStyle {
  /// The platform's own picker: on iOS the Cupertino wheels in a sheet with
  /// Cancel and Done, elsewhere the Material date, time and date range
  /// dialogs. iOS has no wheel for a period, so the range picker stays the
  /// design system one there. The default.
  native,

  /// The design system picker in a bottom sheet on every platform: the
  /// `Shared/DatePicker`, `Shared/TimePicker` and `Shared/DateRangePicker`
  /// of the Figma file, with their quick times and time zone label.
  designSystem,
}
