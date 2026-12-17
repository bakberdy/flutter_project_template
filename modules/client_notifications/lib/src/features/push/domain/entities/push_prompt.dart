/// What the notification center shows about push (BRQ-10 S1 step 3, A1).
enum PushPrompt {
  /// Nothing: push is on, or the user already answered.
  none,

  /// The in-app explanation shown before the OS permission dialog.
  explain,

  /// Push is off in the OS: one banner explains how to turn it on.
  denied,
}
