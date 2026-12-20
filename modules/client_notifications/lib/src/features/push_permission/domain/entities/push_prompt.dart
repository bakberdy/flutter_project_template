/// What the notification center shows about push .
enum PushPrompt {
  /// Nothing: push is on, or the user already answered.
  none,

  /// The in-app explanation shown before the OS permission dialog.
  explain,

  /// Push is off in the OS: one banner explains how to turn it on.
  denied,
}
