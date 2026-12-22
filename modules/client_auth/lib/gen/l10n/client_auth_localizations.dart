// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'client_auth_localizations_en.dart';
import 'client_auth_localizations_kk.dart';
import 'client_auth_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of ClientAuthLocalizations
/// returned by `ClientAuthLocalizations.of(context)`.
///
/// Applications need to include `ClientAuthLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/client_auth_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: ClientAuthLocalizations.localizationsDelegates,
///   supportedLocales: ClientAuthLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the ClientAuthLocalizations.supportedLocales
/// property.
abstract class ClientAuthLocalizations {
  ClientAuthLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static ClientAuthLocalizations of(BuildContext context) {
    return Localizations.of<ClientAuthLocalizations>(
      context,
      ClientAuthLocalizations,
    )!;
  }

  static const LocalizationsDelegate<ClientAuthLocalizations> delegate =
      _ClientAuthLocalizationsDelegate();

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

  /// App bar title of the sign-in screen.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authTitle;

  /// Title of the dismissible banner shown when a newer app version exists.
  ///
  /// In en, this message translates to:
  /// **'A new version is available'**
  String get appUpdateBannerTitle;

  /// Action that opens the app store page to update the app.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get appUpdateAction;

  /// Title of the blocking full-screen state shown when the installed version is below the minimum supported one.
  ///
  /// In en, this message translates to:
  /// **'Update the app'**
  String get appUpdateRequiredTitle;

  /// Explanation on the blocking update screen.
  ///
  /// In en, this message translates to:
  /// **'This version of the app is no longer supported. Update the app to keep using it.'**
  String get appUpdateRequiredDescription;

  /// Shown on the blocking update screen when the store page could not be opened; the action then reads Try again.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t open the store. Try again, or find the app in your app store.'**
  String get appUpdateStoreFailedDescription;

  /// Banner while a maintenance window is near or running, within one day. Times are in the time zone of the device.
  ///
  /// In en, this message translates to:
  /// **'Planned maintenance {date} {start}–{end}'**
  String maintenanceBannerTitle(String date, String start, String end);

  /// Banner for a window that crosses midnight; start and end each carry a date and time.
  ///
  /// In en, this message translates to:
  /// **'Planned maintenance {start} – {end}'**
  String maintenanceBannerTitleMultiDay(String start, String end);

  /// Title of the blocking state shown while the service is down inside the window; {end} is a date and time in the time zone of the device.
  ///
  /// In en, this message translates to:
  /// **'The app is under maintenance until {end}'**
  String maintenanceBlockingTitle(String end);

  /// Explanation on the maintenance screen; the action reads Try again.
  ///
  /// In en, this message translates to:
  /// **'Your unsaved changes are kept. Try again in a moment.'**
  String get maintenanceBlockingDescription;

  /// Action on the blocking update screen after the store failed to open, and on the maintenance screen; checks again.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get updateAndMaintenanceRetry;

  /// Link of the sign-in screen that opens the legal documents without sign-in.
  ///
  /// In en, this message translates to:
  /// **'Legal documents'**
  String get authDocuments;

  /// No description provided for @authBrowserHeadline.
  ///
  /// In en, this message translates to:
  /// **'Sign in or create an account'**
  String get authBrowserHeadline;

  /// No description provided for @authBrowserDescription.
  ///
  /// In en, this message translates to:
  /// **'The sign-in page opens in your browser. You come back to the app when you are done.'**
  String get authBrowserDescription;

  /// No description provided for @authBrowserSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authBrowserSignIn;

  /// No description provided for @authBrowserRegister.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authBrowserRegister;

  /// No description provided for @authBrowserNoBrowser.
  ///
  /// In en, this message translates to:
  /// **'This device has no browser. Install or turn on a browser and try again.'**
  String get authBrowserNoBrowser;

  /// No description provided for @authBrowserRefused.
  ///
  /// In en, this message translates to:
  /// **'The sign-in service did not let you in. Try again.'**
  String get authBrowserRefused;

  /// No description provided for @authChangePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get authChangePasswordTitle;

  /// No description provided for @authChangePasswordDescription.
  ///
  /// In en, this message translates to:
  /// **'The page for the new password opens in your browser. Sign in there with this account first, then enter the new password.'**
  String get authChangePasswordDescription;

  /// Header above the e-mail address of the signed-in account, on the page that opens the browser to change the password.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get authChangePasswordAccount;

  /// No description provided for @authChangePasswordDone.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get authChangePasswordDone;

  /// No description provided for @authChangeEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Change e-mail address'**
  String get authChangeEmailTitle;

  /// No description provided for @authChangeEmailDescription.
  ///
  /// In en, this message translates to:
  /// **'The page for the new address opens in your browser. Sign in there with this account first, then enter the new address.'**
  String get authChangeEmailDescription;

  /// Second paragraph of the page that opens the browser to change the e-mail address. The page in the browser ends with such a message and has no way back to the app.
  ///
  /// In en, this message translates to:
  /// **'We will send a link to the new address. Until you open it, the old address stays. When the page says that the e-mail was sent, you can close the browser.'**
  String get authChangeEmailConfirmation;

  /// No description provided for @authChangeEmailCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current address'**
  String get authChangeEmailCurrent;

  /// Button that opens the browser to change the password or the e-mail address.
  ///
  /// In en, this message translates to:
  /// **'Continue in browser'**
  String get authChangeContinue;

  /// Shown after the person signed in with another account in the browser and changed that one.
  ///
  /// In en, this message translates to:
  /// **'You signed in to another account in the browser, and the change was made there. This account stays as it was.'**
  String get authChangeAnotherAccount;

  /// Shown when the sign-in service did not make the change.
  ///
  /// In en, this message translates to:
  /// **'The change was not made. Try again later.'**
  String get authChangeUnavailable;
}

class _ClientAuthLocalizationsDelegate
    extends LocalizationsDelegate<ClientAuthLocalizations> {
  const _ClientAuthLocalizationsDelegate();

  @override
  Future<ClientAuthLocalizations> load(Locale locale) {
    return SynchronousFuture<ClientAuthLocalizations>(
      lookupClientAuthLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_ClientAuthLocalizationsDelegate old) => false;
}

ClientAuthLocalizations lookupClientAuthLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return ClientAuthLocalizationsEn();
    case 'kk':
      return ClientAuthLocalizationsKk();
    case 'ru':
      return ClientAuthLocalizationsRu();
  }

  throw FlutterError(
    'ClientAuthLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
