/// Figma `Status` of `Product/Mobile/LocationPicker` and
/// `Product/Desktop/LocationPicker`.
enum LocationPickerStatus {
  /// Searching: the field and the caller's results.
  search,

  /// A place is chosen: its name and address, and an enabled Choose.
  selected,

  /// The catalog failed: the error with Retry instead of the results; the
  /// field stays usable (BRQ-04 A21).
  error,
}
