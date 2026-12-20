/// How `DsDatePicker.show`, `DsTimePicker.show` and `DsDateRangePicker.show`
/// (and the date and time fields that open them) present the picker.
enum DsPickerStyle {
  /// On iOS the date and time pickers the operating system draws: the
  /// `UIDatePicker` wheels in a sheet with Cancel and Done. On Android and
  /// every other platform, and for the date range everywhere, the design
  /// system picker (as [designSystem]). Where the iOS system picker is not
  /// there (the catalogue's iPhone frames on the web, tests) or a day
  /// predicate is set, the Cupertino wheels in a Flutter sheet stand in.
  /// The default.
  native,

  /// The design system picker in a bottom sheet on every platform: the
  /// `Shared/DatePicker`, `Shared/TimePicker` and `Shared/DateRangePicker`
  /// of the Figma file, with their quick times and time zone label.
  designSystem,
}
