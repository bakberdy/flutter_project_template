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

  /// Row that opens the notification settings.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// Row and title of the theme screen.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

  /// Theme option that follows the device.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// Light theme option.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// Dark theme option.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// Row and title of the language screen.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// Name of Kazakh in the interface language.
  ///
  /// In en, this message translates to:
  /// **'Kazakh'**
  String get languageKazakh;

  /// Name of Russian in the interface language.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get languageRussian;

  /// Name of English in the interface language.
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

  /// Interface language option that follows the device language.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystemDefault;

  /// Title of the Settings screen.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Title of the consents section.
  ///
  /// In en, this message translates to:
  /// **'Your consents'**
  String get settingsConsentsTitle;

  /// Explanation under a consent that was reset because its text changed.
  ///
  /// In en, this message translates to:
  /// **'The text of this consent changed, so it was switched off. Tick it again if you agree with the new text.'**
  String get settingsConsentReset;

  /// Title while the settings load.
  ///
  /// In en, this message translates to:
  /// **'Loading settings'**
  String get settingsLoadingTitle;

  /// Description while the settings load.
  ///
  /// In en, this message translates to:
  /// **'Just a moment.'**
  String get settingsLoadingDescription;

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

  /// Retry action of the load states.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get settingsRetry;

  /// Settings row that opens the legal documents.
  ///
  /// In en, this message translates to:
  /// **'Documents and rules'**
  String get settingsDocuments;

  /// App bar title of the list of legal documents.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get legalDocumentsTitle;

  /// App bar title of one legal document.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get legalDocumentTitle;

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

  /// Overline of the short summary of a document.
  ///
  /// In en, this message translates to:
  /// **'In short'**
  String get legalSummaryOverline;

  /// Title of the short summary of a document.
  ///
  /// In en, this message translates to:
  /// **'What you need to know'**
  String get legalSummaryTitle;

  /// Banner title when saved documents are shown.
  ///
  /// In en, this message translates to:
  /// **'No network'**
  String get legalOfflineTitle;

  /// Banner message on the saved list of documents.
  ///
  /// In en, this message translates to:
  /// **'The saved list is shown.'**
  String get legalListSaved;

  /// Banner message on a saved document.
  ///
  /// In en, this message translates to:
  /// **'Saved version {version} is shown.'**
  String legalDocumentSaved(String version);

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

  /// Title when no document is published.
  ///
  /// In en, this message translates to:
  /// **'No documents yet'**
  String get legalEmptyTitle;

  /// Description when no document is published.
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
