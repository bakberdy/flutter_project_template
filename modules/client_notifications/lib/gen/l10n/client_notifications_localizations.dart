// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'client_notifications_localizations_en.dart';
import 'client_notifications_localizations_kk.dart';
import 'client_notifications_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of ClientNotificationsLocalizations
/// returned by `ClientNotificationsLocalizations.of(context)`.
///
/// Applications need to include `ClientNotificationsLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/client_notifications_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: ClientNotificationsLocalizations.localizationsDelegates,
///   supportedLocales: ClientNotificationsLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the ClientNotificationsLocalizations.supportedLocales
/// property.
abstract class ClientNotificationsLocalizations {
  ClientNotificationsLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static ClientNotificationsLocalizations of(BuildContext context) {
    return Localizations.of<ClientNotificationsLocalizations>(
      context,
      ClientNotificationsLocalizations,
    )!;
  }

  static const LocalizationsDelegate<ClientNotificationsLocalizations>
  delegate = _ClientNotificationsLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('kk'),
    Locale('ru'),
  ];

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Read all'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get notificationsToday;

  /// No description provided for @notificationsEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get notificationsEarlier;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing new yet'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptyDescription.
  ///
  /// In en, this message translates to:
  /// **'Changes to your events and requests will show up here.'**
  String get notificationsEmptyDescription;

  /// No description provided for @notificationsOfflineBanner.
  ///
  /// In en, this message translates to:
  /// **'No connection. Showing the last saved list.'**
  String get notificationsOfflineBanner;

  /// No description provided for @notificationsLoadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load notifications'**
  String get notificationsLoadFailedTitle;

  /// No description provided for @notificationsLoadFailedDescription.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get notificationsLoadFailedDescription;

  /// No description provided for @notificationsRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get notificationsRetry;

  /// Snackbar when Mark all as read fails (BRQ-10 S3 step 2).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t mark the notifications as read. Try again.'**
  String get notificationsMarkAllFailed;

  /// Story 110.2 push explanation (BRQ-10 S1 step 3, A1).
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications'**
  String get pushExplainTitle;

  /// Story 110.2 push explanation (BRQ-10 S1 step 3, A1).
  ///
  /// In en, this message translates to:
  /// **'We\'ll let you know about your requests, changes to your events and remind you before they start.'**
  String get pushExplainMessage;

  /// Story 110.2 push explanation (BRQ-10 S1 step 3, A1).
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get pushExplainEnable;

  /// Story 110.2 push explanation (BRQ-10 S1 step 3, A1).
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get pushExplainLater;

  /// Story 110.2 push denied banner (BRQ-10 S1 step 3, A1).
  ///
  /// In en, this message translates to:
  /// **'Notifications are off'**
  String get pushDeniedTitle;

  /// Story 110.2 push denied banner (BRQ-10 S1 step 3, A1).
  ///
  /// In en, this message translates to:
  /// **'You\'ll still find everything here. To get notifications on your phone, turn them on in the system settings.'**
  String get pushDeniedMessage;

  /// Story 110.2 push denied banner (BRQ-10 S1 step 3, A1).
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get pushDeniedOpenSettings;

  /// Story 110.4 notification settings (BRQ-10 R1, S2).
  ///
  /// In en, this message translates to:
  /// **'Notification settings'**
  String get notificationSettingsTitle;

  /// Story 110.4 notification settings (BRQ-10 R1, S2).
  ///
  /// In en, this message translates to:
  /// **'Notification settings'**
  String get notificationSettingsOpen;

  /// Story 110.4 notification settings (BRQ-10 R1, S2).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the change. Try again.'**
  String get notificationSettingsSaveFailed;

  /// Story 110.4 notification settings (BRQ-10 R1, S2).
  ///
  /// In en, this message translates to:
  /// **'You choose'**
  String get notificationSettingsOptionalHeader;

  /// Story 110.4 notification settings (BRQ-10 R1, S2).
  ///
  /// In en, this message translates to:
  /// **'A type that is off sends no push and adds nothing to Notifications.'**
  String get notificationSettingsOptionalFooter;

  /// Story 110.4 notification settings (BRQ-10 R1, S2).
  ///
  /// In en, this message translates to:
  /// **'Always on'**
  String get notificationSettingsLockedHeader;

  /// Story 110.4 notification settings (BRQ-10 R1, S2).
  ///
  /// In en, this message translates to:
  /// **'These are about your account, your requests and changes to your events, so they stay on.'**
  String get notificationSettingsLockedFooter;

  /// Story 110.4 notification settings (BRQ-10 R1, S2).
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get notificationSettingsAlwaysOn;

  /// Story 110.4 notification settings (BRQ-10 R1, S2).
  ///
  /// In en, this message translates to:
  /// **'Recommendations and news'**
  String get notificationSettingsMarketingLabel;

  /// Consent C5 description; {count} is the 7-day limit (BRQ-10 R3).
  ///
  /// In en, this message translates to:
  /// **'Event picks and news from the app, at most {count} in 7 days.'**
  String notificationSettingsMarketingDescription(int count);

  /// Story 110.4 notification settings (BRQ-10 R1, S2).
  ///
  /// In en, this message translates to:
  /// **'We\'ve updated this consent'**
  String get notificationSettingsMarketingResetTitle;

  /// Story 110.4 notification settings (BRQ-10 R1, S2).
  ///
  /// In en, this message translates to:
  /// **'Its text changed, so it was turned off. Tick the box again if you still want recommendations and news.'**
  String get notificationSettingsMarketingResetMessage;

  /// Story 110.4 notification settings (BRQ-10 R1, S2).
  ///
  /// In en, this message translates to:
  /// **'Join requests to my events'**
  String get notificationTypeJoinRequests;

  /// Story 110.4 notification settings (BRQ-10 R1, S2).
  ///
  /// In en, this message translates to:
  /// **'Answers to my requests'**
  String get notificationTypeRequestAnswers;

  /// Story 110.4 notification settings (BRQ-10 R1, S2).
  ///
  /// In en, this message translates to:
  /// **'A place from the waitlist'**
  String get notificationTypeWaitlist;

  /// Story 110.4 notification settings (BRQ-10 R1, S2).
  ///
  /// In en, this message translates to:
  /// **'Changes to my events'**
  String get notificationTypeEventChanged;

  /// Story 110.4 notification settings (BRQ-10 R1, S2).
  ///
  /// In en, this message translates to:
  /// **'Cancelled events'**
  String get notificationTypeEventCancelled;

  /// Story 110.4 notification settings (BRQ-10 R1, S2).
  ///
  /// In en, this message translates to:
  /// **'Reminder a day before'**
  String get notificationTypeReminder24h;

  /// Story 110.4 notification settings (BRQ-10 R1, S2).
  ///
  /// In en, this message translates to:
  /// **'Reminder 2 hours before'**
  String get notificationTypeReminder2h;

  /// Story 110.4 notification settings (BRQ-10 R1, S2).
  ///
  /// In en, this message translates to:
  /// **'Publication of my events'**
  String get notificationTypeEventReview;

  /// Story 110.4 notification settings (BRQ-10 R1, S2).
  ///
  /// In en, this message translates to:
  /// **'Chat messages'**
  String get notificationTypeChat;

  /// Story 110.4 notification settings (BRQ-10 R1, S2).
  ///
  /// In en, this message translates to:
  /// **'My complaints'**
  String get notificationTypeCases;

  /// Story 110.4 notification settings (BRQ-10 R1, S2).
  ///
  /// In en, this message translates to:
  /// **'Moderation decisions'**
  String get notificationTypeDecisions;

  /// Story 110.4 notification settings (BRQ-10 R1, S2).
  ///
  /// In en, this message translates to:
  /// **'Invitations to events'**
  String get notificationTypeInvitations;

  /// Story 110.4 notification settings (BRQ-10 R1, S2).
  ///
  /// In en, this message translates to:
  /// **'Sign-ins and account'**
  String get notificationTypeAccount;

  /// Story 110.4 notification settings (BRQ-10 R1, S2).
  ///
  /// In en, this message translates to:
  /// **'Download of my data'**
  String get notificationTypeDataExport;

  /// Story 110.4 notification settings (BRQ-10 R1, S2).
  ///
  /// In en, this message translates to:
  /// **'Reminder to mark who came'**
  String get notificationTypeCheckOff;

  /// Story 110.4 notification settings (BRQ-10 R1, S2).
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get notificationTypeOther;

  /// Title of the guest wall of the notifications tab.
  ///
  /// In en, this message translates to:
  /// **'Your notifications will be here'**
  String get notificationsWallTitle;

  /// Description under the title of the guest wall of the notifications tab.
  ///
  /// In en, this message translates to:
  /// **'After you register, changes to your meetups and replies to your requests and appeals will arrive here.'**
  String get notificationsWallDescription;

  /// What an account unlocks: a benefit row of the guest wall of the notifications tab.
  ///
  /// In en, this message translates to:
  /// **'Rescheduled and cancelled meetups'**
  String get notificationsWallBenefitChanges;

  /// What an account unlocks: a benefit row of the guest wall of the notifications tab.
  ///
  /// In en, this message translates to:
  /// **'Replies to requests and appeals'**
  String get notificationsWallBenefitReplies;

  /// What an account unlocks: a benefit row of the guest wall of the notifications tab.
  ///
  /// In en, this message translates to:
  /// **'Meetup invitations'**
  String get notificationsWallBenefitInvitations;
}

class _ClientNotificationsLocalizationsDelegate
    extends LocalizationsDelegate<ClientNotificationsLocalizations> {
  const _ClientNotificationsLocalizationsDelegate();

  @override
  Future<ClientNotificationsLocalizations> load(Locale locale) {
    return SynchronousFuture<ClientNotificationsLocalizations>(
      lookupClientNotificationsLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_ClientNotificationsLocalizationsDelegate old) => false;
}

ClientNotificationsLocalizations lookupClientNotificationsLocalizations(
  Locale locale,
) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return ClientNotificationsLocalizationsEn();
    case 'kk':
      return ClientNotificationsLocalizationsKk();
    case 'ru':
      return ClientNotificationsLocalizationsRu();
  }

  throw FlutterError(
    'ClientNotificationsLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
