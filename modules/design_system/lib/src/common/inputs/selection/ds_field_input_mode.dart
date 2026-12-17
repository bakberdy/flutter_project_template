/// Figma property `Input Mode` of the option fields (`Shared/SelectField`,
/// `Shared/Combobox`, `Shared/MultiSelect`): `Editable` is the base set,
/// `Picker` the `…/Picker` set. The date and time fields have no modes:
/// they are always typed under a mask.
enum DsFieldInputMode {
  /// Keyboard entry with suggestions: a text field whose list
  /// opens from the typed text or the trailing chevron.
  editable,

  /// Choice only, no keyboard entry: the picker row whose list
  /// opens as an overlay (popover from 840 dp, bottom sheet below).
  picker,
}
