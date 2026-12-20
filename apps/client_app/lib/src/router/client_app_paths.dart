/// The paths of the app's own routes: the root stack and the main tabs. The
/// modules' pages take their paths from their own path classes.
abstract final class ClientAppPaths {
  /// The root stack.
  static const String root = '/';

  /// Below [root]: the splash while the session loads.
  static const String splash = 'splash';

  /// Below [root]: the main navigation with its tabs.
  static const String home = 'home';

  /// The first page of a tab, at the tab's own path.
  static const String tabStart = '';

  /// Below [home]: the Notifications tab.
  static const String notifications = 'notifications';

  /// Below [home]: the Profile tab.
  static const String profile = 'profile';
}
