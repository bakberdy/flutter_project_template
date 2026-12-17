/// Figma `Target` of `Product/Mobile/LocationPicker` and
/// `Product/Desktop/LocationPicker`: which of the two separate fields of the
/// event the picker fills (BRQ-04 R6).
enum LocationPickerTarget {
  /// The Event Location: a catalog place or an address with a map point
  /// (BRQ-04 S7).
  visit,

  /// The optional Meeting Point.
  meet,
}
