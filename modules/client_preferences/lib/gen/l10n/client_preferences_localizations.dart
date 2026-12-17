// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'client_preferences_localizations_en.dart';
import 'client_preferences_localizations_kk.dart';
import 'client_preferences_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of ClientPreferencesLocalizations
/// returned by `ClientPreferencesLocalizations.of(context)`.
///
/// Applications need to include `ClientPreferencesLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/client_preferences_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: ClientPreferencesLocalizations.localizationsDelegates,
///   supportedLocales: ClientPreferencesLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the ClientPreferencesLocalizations.supportedLocales
/// property.
abstract class ClientPreferencesLocalizations {
  ClientPreferencesLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static ClientPreferencesLocalizations of(BuildContext context) {
    return Localizations.of<ClientPreferencesLocalizations>(
      context,
      ClientPreferencesLocalizations,
    )!;
  }

  static const LocalizationsDelegate<ClientPreferencesLocalizations> delegate =
      _ClientPreferencesLocalizationsDelegate();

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
  /// **'Notifications and sounds'**
  String get notificationsTitle;

  /// No description provided for @appearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languageKazakh.
  ///
  /// In en, this message translates to:
  /// **'Kazakh'**
  String get languageKazakh;

  /// No description provided for @languageRussian.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get languageRussian;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageEnglishNative.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglishNative;

  /// No description provided for @languageRussianNative.
  ///
  /// In en, this message translates to:
  /// **'Русский'**
  String get languageRussianNative;

  /// No description provided for @languageKazakhNative.
  ///
  /// In en, this message translates to:
  /// **'Қазақша'**
  String get languageKazakhNative;

  /// Interface language option that follows the device language; Russian when it is not supported (BRQ-02 R11).
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystemDefault;

  /// Title of the Settings screen.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Switch that turns feed personalization off (BRQ-02 S4 step 2).
  ///
  /// In en, this message translates to:
  /// **'Non-personalized feed'**
  String get settingsFeedTitle;

  /// Description of the non-personalized feed switch.
  ///
  /// In en, this message translates to:
  /// **'Show events without using your interests to order them.'**
  String get settingsFeedDescription;

  /// Title of the consents section.
  ///
  /// In en, this message translates to:
  /// **'Your consents'**
  String get settingsConsentsTitle;

  /// Consent C2 checkbox label.
  ///
  /// In en, this message translates to:
  /// **'Precise location'**
  String get settingsConsentLocationLabel;

  /// Consent C2 checkbox description.
  ///
  /// In en, this message translates to:
  /// **'Use my precise location to show events near me.'**
  String get settingsConsentLocationDescription;

  /// Consent C5 checkbox label.
  ///
  /// In en, this message translates to:
  /// **'Marketing messages'**
  String get settingsConsentMarketingLabel;

  /// Consent C5 checkbox description; {count} is the weekly limit (BRQ-10 R3).
  ///
  /// In en, this message translates to:
  /// **'Offers and news from the app, at most {count} a week.'**
  String settingsConsentMarketingDescription(int count);

  /// Title while the settings load.
  ///
  /// In en, this message translates to:
  /// **'Loading settings'**
  String get settingsLoadingTitle;

  /// Title of the offline state of Settings.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get settingsOfflineTitle;

  /// Title of the error state of Settings.
  ///
  /// In en, this message translates to:
  /// **'Could not load settings'**
  String get settingsErrorTitle;

  /// Retry action of the Settings load state.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get settingsRetry;

  /// Description while the settings load.
  ///
  /// In en, this message translates to:
  /// **'Just a moment.'**
  String get settingsLoadingDescription;

  /// Consent C1 checkbox label (given at registration).
  ///
  /// In en, this message translates to:
  /// **'Personal data processing'**
  String get settingsConsentPersonalDataLabel;

  /// Consent C1 checkbox description (BRQ-02 A7).
  ///
  /// In en, this message translates to:
  /// **'Needed to have an account. Withdrawing it deletes your account.'**
  String get settingsConsentPersonalDataDescription;

  /// Title of the Dialog shown when C1 is unticked.
  ///
  /// In en, this message translates to:
  /// **'Withdraw this consent?'**
  String get settingsWithdrawTitle;

  /// Message of the Dialog shown when C1 is unticked.
  ///
  /// In en, this message translates to:
  /// **'Without it the app cannot keep your account. Continuing starts the deletion of your account; you will see what happens and confirm before anything is deleted.'**
  String get settingsWithdrawMessage;

  /// Continues into the account deletion flow.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get settingsWithdrawContinue;

  /// Destructive row that opens the account deletion flow.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get settingsDeleteAccount;

  /// Closes a Dialog without doing anything.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get dismiss;

  /// Row that opens the data export (BRQ-02 S6).
  ///
  /// In en, this message translates to:
  /// **'Download my data'**
  String get settingsDownloadData;

  /// No description provided for @settingsReportProblem.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get settingsReportProblem;

  /// No description provided for @settingsBlockedUsers.
  ///
  /// In en, this message translates to:
  /// **'Blocked users'**
  String get settingsBlockedUsers;

  /// Title of Settings for a guest (BRQ-14: a guest does not open settings).
  ///
  /// In en, this message translates to:
  /// **'Sign in to open settings'**
  String get settingsGuestTitle;

  /// Description of Settings for a guest.
  ///
  /// In en, this message translates to:
  /// **'Settings belong to your account.'**
  String get settingsGuestDescription;

  /// Action of Settings for a guest: opens sign-in.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get settingsGuestAction;

  /// Explanation under the marketing checkbox when the consent was reset because its text changed (BRQ-10 A8).
  ///
  /// In en, this message translates to:
  /// **'The text of this consent changed, so it was switched off. Tick it again if you agree with the new text.'**
  String get settingsConsentMarketingReset;

  /// No description provided for @settingsSignOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get settingsSignOut;

  /// No description provided for @settingsSignOutDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get settingsSignOutDialogTitle;

  /// No description provided for @settingsSignOutDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'You will need to sign in again to access your account.'**
  String get settingsSignOutDialogMessage;

  /// No description provided for @settingsCommercial.
  ///
  /// In en, this message translates to:
  /// **'Commercial activity'**
  String get settingsCommercial;

  /// No description provided for @settingsCommercialDescription.
  ///
  /// In en, this message translates to:
  /// **'If you charge for your events'**
  String get settingsCommercialDescription;

  /// No description provided for @settingsDevices.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get settingsDevices;

  /// App bar title of the list of legal documents (BRQ-14 S2).
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get legalDocumentsTitle;

  /// App bar title of one legal document.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get legalDocumentTitle;

  /// Settings row that opens the legal documents (BRQ-14 S2.4).
  ///
  /// In en, this message translates to:
  /// **'Documents and rules'**
  String get settingsDocuments;

  /// Version and effective date under the title of a document in the list.
  ///
  /// In en, this message translates to:
  /// **'Version {version} · from {date}'**
  String legalRowVersion(String version, String date);

  /// Version and effective date on the document page.
  ///
  /// In en, this message translates to:
  /// **'Version {version} · effective from {date}'**
  String legalDocumentVersion(String version, String date);

  /// Overline of the short summary of a document (BRQ-14 S2.2).
  ///
  /// In en, this message translates to:
  /// **'In short'**
  String get legalSummaryOverline;

  /// Title of the short summary of a document.
  ///
  /// In en, this message translates to:
  /// **'What you need to know'**
  String get legalSummaryTitle;

  /// Note under the full text (BRQ-14 R4).
  ///
  /// In en, this message translates to:
  /// **'If the texts in different languages differ, the Kazakh text prevails.'**
  String get legalKazakhPrevails;

  /// Banner title when saved documents are shown (BRQ-14 A4).
  ///
  /// In en, this message translates to:
  /// **'No network'**
  String get legalOfflineTitle;

  /// Banner message on the saved list of documents.
  ///
  /// In en, this message translates to:
  /// **'The saved list is shown.'**
  String get legalListSaved;

  /// Banner message on a saved document (BRQ-14 A4).
  ///
  /// In en, this message translates to:
  /// **'Saved version {version} is shown.'**
  String legalDocumentSaved(String version);

  /// Title of the notice of an announced version (BRQ-14 A3).
  ///
  /// In en, this message translates to:
  /// **'New version: {title}'**
  String legalUpcomingTitle(String title);

  /// When the announced version takes effect (BRQ-14 A3).
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Effective from {date}, today.} =1{Effective from {date}, in 1 day.} other{Effective from {date}, in {days} days.}} See what changes.'**
  String legalUpcomingMessage(int days, String date);

  /// Opens the announced version.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get legalUpcomingOpen;

  /// Title while legal documents load.
  ///
  /// In en, this message translates to:
  /// **'Loading documents'**
  String get legalLoadingTitle;

  /// Title when legal documents cannot be loaded.
  ///
  /// In en, this message translates to:
  /// **'Could not load the documents'**
  String get legalErrorTitle;

  /// Title when the server has no published documents.
  ///
  /// In en, this message translates to:
  /// **'No documents yet'**
  String get legalEmptyTitle;

  /// Description when the server has no published documents.
  ///
  /// In en, this message translates to:
  /// **'Check back later.'**
  String get legalEmptyDescription;
}

class _ClientPreferencesLocalizationsDelegate
    extends LocalizationsDelegate<ClientPreferencesLocalizations> {
  const _ClientPreferencesLocalizationsDelegate();

  @override
  Future<ClientPreferencesLocalizations> load(Locale locale) {
    return SynchronousFuture<ClientPreferencesLocalizations>(
      lookupClientPreferencesLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_ClientPreferencesLocalizationsDelegate old) => false;
}

ClientPreferencesLocalizations lookupClientPreferencesLocalizations(
  Locale locale,
) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return ClientPreferencesLocalizationsEn();
    case 'kk':
      return ClientPreferencesLocalizationsKk();
    case 'ru':
      return ClientPreferencesLocalizationsRu();
  }

  throw FlutterError(
    'ClientPreferencesLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
