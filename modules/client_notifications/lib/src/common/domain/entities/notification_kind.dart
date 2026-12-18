import 'package:shared/shared.dart';

/// The kinds of notification the app sends.
///
/// To add a kind of the app's own:
/// 1. add a value here with its [key], the code the data source sends, and its
///    [glyph];
/// 2. add its label to `notificationKindLabel`, which the compiler asks for
///    because it switches over this enum, and its texts to the three `.arb`
///    files;
/// 3. return the kind from the notification data sources, and in the
///    notification settings data source when the user may switch it off.
///
/// A key this app does not know is read as [general], so an older app never
/// drops a notification it cannot name.
enum NotificationKind {
  /// News about the service itself: maintenance, new features.
  system('system', NotificationType.system),

  /// Sign-ins, changed passwords and other events that protect the account.
  security('security', NotificationType.security),

  /// Changes to the account and the profile.
  account('account', NotificationType.account),

  /// The app's own content, for example messages about its products.
  general('general', NotificationType.general);

  const NotificationKind(this.key, this.glyph);

  /// The code a data source uses for the kind.
  final String key;

  /// The leading glyph of the notification row.
  final NotificationType glyph;

  /// The kind with [key], or null when no kind has it.
  static NotificationKind? tryFromKey(String? key) {
    for (final kind in values) {
      if (kind.key == key) return kind;
    }
    return null;
  }

  /// The kind with [key]; an unknown key reads as [general].
  static NotificationKind fromKey(String? key) => tryFromKey(key) ?? general;
}
