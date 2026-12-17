/// Figma property `Availability` of the text-entry components and of
/// Checkbox, Radio and Switch on page `01 — Base · Shared`.
enum DsFieldAvailability {
  /// Editable; hover and focus show.
  enabled,

  /// Focusable, selectable and copyable, but not editable. Hides the clear
  /// button, the password toggle and the phone chevron; no hover. A
  /// selection control shows its value, stays focusable and ignores changes.
  readOnly,

  /// Not editable and not focusable; no hover, focus or clear.
  disabled;

  bool get isEnabled => this == enabled;
  bool get isReadOnly => this == readOnly;
  bool get isDisabled => this == disabled;
}
