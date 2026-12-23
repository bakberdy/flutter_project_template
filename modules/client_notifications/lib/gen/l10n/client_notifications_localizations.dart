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
  /// **'Messages about the app and your account will show up here.'**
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

  /// No description provided for @notificationsRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get notificationsRetry;

  /// No description provided for @notificationsLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get notificationsLoadMore;

  /// No description provided for @notificationsMarkAllFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t mark the notifications as read. Try again.'**
  String get notificationsMarkAllFailed;

  /// No description provided for @pushExplainTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications'**
  String get pushExplainTitle;

  /// Explains push before the OS permission dialog; {appName} is the app name.
  ///
  /// In en, this message translates to:
  /// **'{appName} will let you know about important changes, even when the app is closed.'**
  String pushExplainMessage(String appName);

  /// No description provided for @pushExplainEnable.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get pushExplainEnable;

  /// No description provided for @pushExplainLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get pushExplainLater;

  /// No description provided for @pushDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off'**
  String get pushDeniedTitle;

  /// No description provided for @pushDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'You\'ll still find everything here. To get notifications on your phone, turn them on in the system settings.'**
  String get pushDeniedMessage;

  /// No description provided for @pushSettingsNotOpened.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the settings. Open them on your device yourself.'**
  String get pushSettingsNotOpened;

  /// No description provided for @pushDeniedOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get pushDeniedOpenSettings;

  /// No description provided for @notificationSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification settings'**
  String get notificationSettingsTitle;

  /// No description provided for @notificationSettingsOpen.
  ///
  /// In en, this message translates to:
  /// **'Notification settings'**
  String get notificationSettingsOpen;

  /// No description provided for @notificationSettingsSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the change. Try again.'**
  String get notificationSettingsSaveFailed;

  /// No description provided for @notificationSettingsOptionalHeader.
  ///
  /// In en, this message translates to:
  /// **'You choose'**
  String get notificationSettingsOptionalHeader;

  /// No description provided for @notificationSettingsOptionalFooter.
  ///
  /// In en, this message translates to:
  /// **'A kind that is off sends no push and adds nothing to Notifications.'**
  String get notificationSettingsOptionalFooter;

  /// No description provided for @notificationSettingsLockedHeader.
  ///
  /// In en, this message translates to:
  /// **'Always on'**
  String get notificationSettingsLockedHeader;

  /// No description provided for @notificationSettingsLockedFooter.
  ///
  /// In en, this message translates to:
  /// **'These are about the app and access to your account, so they stay on.'**
  String get notificationSettingsLockedFooter;

  /// No description provided for @notificationSettingsAlwaysOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get notificationSettingsAlwaysOn;

  /// No description provided for @notificationKindSystem.
  ///
  /// In en, this message translates to:
  /// **'App messages'**
  String get notificationKindSystem;

  /// No description provided for @notificationKindSecurity.
  ///
  /// In en, this message translates to:
  /// **'Account access'**
  String get notificationKindSecurity;

  /// No description provided for @notificationKindAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get notificationKindAccount;

  /// No description provided for @notificationKindGeneral.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get notificationKindGeneral;

  /// No description provided for @notificationsWallTitle.
  ///
  /// In en, this message translates to:
  /// **'Your notifications will be here'**
  String get notificationsWallTitle;

  /// No description provided for @notificationsWallDescription.
  ///
  /// In en, this message translates to:
  /// **'After you sign in, messages about the app and your account will arrive here.'**
  String get notificationsWallDescription;

  /// No description provided for @notificationsWallBenefitSystem.
  ///
  /// In en, this message translates to:
  /// **'News about the app'**
  String get notificationsWallBenefitSystem;

  /// No description provided for @notificationsWallBenefitSecurity.
  ///
  /// In en, this message translates to:
  /// **'Alerts about sign-ins'**
  String get notificationsWallBenefitSecurity;

  /// No description provided for @notificationsWallBenefitAccount.
  ///
  /// In en, this message translates to:
  /// **'Changes to your account'**
  String get notificationsWallBenefitAccount;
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
