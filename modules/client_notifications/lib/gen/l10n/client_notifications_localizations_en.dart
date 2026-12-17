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
      'Changes to your events and requests will show up here.';

  @override
  String get notificationsOfflineBanner =>
      'No connection. Showing the last saved list.';

  @override
  String get notificationsLoadFailedTitle => 'Could not load notifications';

  @override
  String get notificationsLoadFailedDescription =>
      'Check your connection and try again.';

  @override
  String get notificationsRetry => 'Try again';

  @override
  String get notificationsMarkAllFailed =>
      'Couldn\'t mark the notifications as read. Try again.';

  @override
  String get pushExplainTitle => 'Turn on notifications';

  @override
  String get pushExplainMessage =>
      'We\'ll let you know about your requests, changes to your events and remind you before they start.';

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
      'A type that is off sends no push and adds nothing to Notifications.';

  @override
  String get notificationSettingsLockedHeader => 'Always on';

  @override
  String get notificationSettingsLockedFooter =>
      'These are about your account, your requests and changes to your events, so they stay on.';

  @override
  String get notificationSettingsAlwaysOn => 'On';

  @override
  String get notificationSettingsMarketingLabel => 'Recommendations and news';

  @override
  String notificationSettingsMarketingDescription(int count) {
    return 'Event picks and news from the app, at most $count in 7 days.';
  }

  @override
  String get notificationSettingsMarketingResetTitle =>
      'We\'ve updated this consent';

  @override
  String get notificationSettingsMarketingResetMessage =>
      'Its text changed, so it was turned off. Tick the box again if you still want recommendations and news.';

  @override
  String get notificationTypeJoinRequests => 'Join requests to my events';

  @override
  String get notificationTypeRequestAnswers => 'Answers to my requests';

  @override
  String get notificationTypeWaitlist => 'A place from the waitlist';

  @override
  String get notificationTypeEventChanged => 'Changes to my events';

  @override
  String get notificationTypeEventCancelled => 'Cancelled events';

  @override
  String get notificationTypeReminder24h => 'Reminder a day before';

  @override
  String get notificationTypeReminder2h => 'Reminder 2 hours before';

  @override
  String get notificationTypeEventReview => 'Publication of my events';

  @override
  String get notificationTypeChat => 'Chat messages';

  @override
  String get notificationTypeCases => 'My complaints';

  @override
  String get notificationTypeDecisions => 'Moderation decisions';

  @override
  String get notificationTypeInvitations => 'Invitations to events';

  @override
  String get notificationTypeAccount => 'Sign-ins and account';

  @override
  String get notificationTypeDataExport => 'Download of my data';

  @override
  String get notificationTypeCheckOff => 'Reminder to mark who came';

  @override
  String get notificationTypeOther => 'Other';

  @override
  String get notificationsWallTitle => 'Your notifications will be here';

  @override
  String get notificationsWallDescription =>
      'After you register, changes to your meetups and replies to your requests and appeals will arrive here.';

  @override
  String get notificationsWallBenefitChanges =>
      'Rescheduled and cancelled meetups';

  @override
  String get notificationsWallBenefitReplies =>
      'Replies to requests and appeals';

  @override
  String get notificationsWallBenefitInvitations => 'Meetup invitations';
}
