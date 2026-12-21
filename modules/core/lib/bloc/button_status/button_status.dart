/// The state of one button on a screen, kept by the screen's Bloc.
///
/// A loading button cannot be pressed. When the button's action fails, the
/// Bloc sets it back to [ButtonStatus.enabled] and puts the failure into the
/// screen's `StateStatus.error`. The screen maps it onto the design system
/// button: `loading: status.isLoading`,
/// `onPressed: status.isEnabled ? ... : null`.
enum ButtonStatus {
  /// The button can be pressed.
  enabled,

  /// The button cannot be pressed.
  disabled,

  /// The button's action is running; it cannot be pressed.
  loading;

  /// Builds the status of a button that is enabled when [enabled] is true.
  static ButtonStatus fromEnabled({required bool enabled}) =>
      enabled ? ButtonStatus.enabled : ButtonStatus.disabled;

  /// Whether the button can be pressed.
  bool get isEnabled => this == ButtonStatus.enabled;

  /// Whether the button's action is running.
  bool get isLoading => this == ButtonStatus.loading;
}
