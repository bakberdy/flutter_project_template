/// The OS notification permission of this device, plus [notAsked] before the
/// first prompt.
enum PushPermission {
  notAsked,
  granted,
  provisional,
  denied;

  /// Pushes can be shown.
  bool get allowsPush => this == granted || this == provisional;

  /// The value sent with the token; a device not asked yet is reported as
  /// denied (nothing can be shown on it).
  String get key => switch (this) {
    granted => 'granted',
    provisional => 'provisional',
    notAsked || denied => 'denied',
  };
}
