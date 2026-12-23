// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_notifications_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class ClientNotificationsLocalizationsEn
    extends ClientNotificationsLocalizations {
  ClientNotificationsLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsMarkAllRead => 'Read all';

  @override
  String get notificationsToday => 'Today';

  @override
  String get notificationsEarlier => 'Earlier';

  @override
  String get notificationsEmptyTitle => 'Nothing new yet';

  @override
  String get notificationsEmptyDescription =>
      'Messages about the app and your account will show up here.';

  @override
  String get notificationsOfflineBanner =>
      'No connection. Showing the last saved list.';

  @override
  String get notificationsLoadFailedTitle => 'Could not load notifications';

  @override
  String get notificationsRetry => 'Try again';

  @override
  String get notificationsLoadMore => 'Show more';

  @override
  String get notificationsMarkAllFailed =>
      'Couldn\'t mark the notifications as read. Try again.';

  @override
  String get pushExplainTitle => 'Turn on notifications';

  @override
  String pushExplainMessage(String appName) {
    return '$appName will let you know about important changes, even when the app is closed.';
  }

  @override
  String get pushExplainEnable => 'Turn on';

  @override
  String get pushExplainLater => 'Not now';

  @override
  String get pushDeniedTitle => 'Notifications are off';

  @override
  String get pushDeniedMessage =>
      'You\'ll still find everything here. To get notifications on your phone, turn them on in the system settings.';

  @override
  String get pushSettingsNotOpened =>
      'Couldn\'t open the settings. Open them on your device yourself.';

  @override
  String get pushDeniedOpenSettings => 'Open settings';

  @override
  String get notificationSettingsTitle => 'Notification settings';

  @override
  String get notificationSettingsOpen => 'Notification settings';

  @override
  String get notificationSettingsSaveFailed =>
      'Couldn\'t save the change. Try again.';

  @override
  String get notificationSettingsOptionalHeader => 'You choose';

  @override
  String get notificationSettingsOptionalFooter =>
      'A kind that is off sends no push and adds nothing to Notifications.';

  @override
  String get notificationSettingsLockedHeader => 'Always on';

  @override
  String get notificationSettingsLockedFooter =>
      'These are about the app and access to your account, so they stay on.';

  @override
  String get notificationSettingsAlwaysOn => 'On';

  @override
  String get notificationKindSystem => 'App messages';

  @override
  String get notificationKindSecurity => 'Account access';

  @override
  String get notificationKindAccount => 'Account';

  @override
  String get notificationKindGeneral => 'Other';

  @override
  String get notificationsWallTitle => 'Your notifications will be here';

  @override
  String get notificationsWallDescription =>
      'After you sign in, messages about the app and your account will arrive here.';

  @override
  String get notificationsWallBenefitSystem => 'News about the app';

  @override
  String get notificationsWallBenefitSecurity => 'Alerts about sign-ins';

  @override
  String get notificationsWallBenefitAccount => 'Changes to your account';
}
