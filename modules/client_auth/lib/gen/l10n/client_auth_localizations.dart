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

  /// App bar title of the phone sign-in screen.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authTitle;

  /// No description provided for @authPhoneHeadline.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number'**
  String get authPhoneHeadline;

  /// No description provided for @authPhoneDescription.
  ///
  /// In en, this message translates to:
  /// **'We will send you a 6-digit code by SMS.'**
  String get authPhoneDescription;

  /// No description provided for @authPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get authPhoneLabel;

  /// Placeholder of the national number in the phone field; digits only, the same in every language.
  ///
  /// In en, this message translates to:
  /// **'000 000 00 00'**
  String get authPhonePlaceholder;

  /// Inline error of an incomplete or invalid number.
  ///
  /// In en, this message translates to:
  /// **'Enter the full phone number'**
  String get authPhoneInvalid;

  /// Title of the sheet that picks the country of the phone number.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get authCountryTitle;

  /// No description provided for @authGetCode.
  ///
  /// In en, this message translates to:
  /// **'Get code'**
  String get authGetCode;

  /// No description provided for @authCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the code'**
  String get authCodeTitle;

  /// No description provided for @authCodeSentTo.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to {phone}'**
  String authCodeSentTo(String phone);

  /// Label and screen-reader name of the 6-digit code input.
  ///
  /// In en, this message translates to:
  /// **'Code from the SMS'**
  String get authCodeLabel;

  /// No description provided for @authCodeSubmit.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get authCodeSubmit;

  /// Inline error of a wrong code with the attempts left.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Wrong code. No attempts left.} =1{Wrong code. 1 attempt left.} other{Wrong code. {count} attempts left.}}'**
  String authCodeWrong(int count);

  /// No description provided for @authCodeWrongNoCount.
  ///
  /// In en, this message translates to:
  /// **'Wrong code.'**
  String get authCodeWrongNoCount;

  /// The code is no longer valid.
  ///
  /// In en, this message translates to:
  /// **'The code has expired. Request a new one.'**
  String get authCodeExpired;

  /// The third wrong code invalidated it.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong attempts. Request a new code.'**
  String get authCodeInvalidated;

  /// No description provided for @authResend.
  ///
  /// In en, this message translates to:
  /// **'Send the code again'**
  String get authResend;

  /// No description provided for @authResendIn.
  ///
  /// In en, this message translates to:
  /// **'Send again in {time}'**
  String authResendIn(String time);

  /// The SMS provider failed.
  ///
  /// In en, this message translates to:
  /// **'We could not send the code. Try again later.'**
  String get authDeliveryFailed;

  /// No description provided for @authLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts'**
  String get authLimitTitle;

  /// No description provided for @authLimitNumberMessage.
  ///
  /// In en, this message translates to:
  /// **'This number has reached the limit of codes. You can request a new code at {time}.'**
  String authLimitNumberMessage(String time);

  /// No description provided for @authLimitDeviceMessage.
  ///
  /// In en, this message translates to:
  /// **'This device has requested too many codes. You can request a new code at {time}.'**
  String authLimitDeviceMessage(String time);

  /// No description provided for @authLimitTooEarlyMessage.
  ///
  /// In en, this message translates to:
  /// **'A new code can be requested at {time}.'**
  String authLimitTooEarlyMessage(String time);

  /// No description provided for @authLimitTimer.
  ///
  /// In en, this message translates to:
  /// **'Retry in {time}'**
  String authLimitTimer(String time);

  /// No description provided for @authLimitReady.
  ///
  /// In en, this message translates to:
  /// **'You can request a new code'**
  String get authLimitReady;

  /// No description provided for @authLimitRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get authLimitRetry;

  /// No description provided for @authLimitBack.
  ///
  /// In en, this message translates to:
  /// **'Back to the phone number'**
  String get authLimitBack;

  /// App bar title of the registration steps.
  ///
  /// In en, this message translates to:
  /// **'Registration'**
  String get registrationTitle;

  /// No description provided for @registrationLoadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Preparing the registration'**
  String get registrationLoadingTitle;

  /// No description provided for @registrationLoadingDescription.
  ///
  /// In en, this message translates to:
  /// **'This takes a moment.'**
  String get registrationLoadingDescription;

  /// No description provided for @registrationLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not open the registration'**
  String get registrationLoadErrorTitle;

  /// No description provided for @registrationRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get registrationRetry;

  /// No description provided for @registrationConsentsHeadline.
  ///
  /// In en, this message translates to:
  /// **'Welcome to {appName}'**
  String registrationConsentsHeadline(String appName);

  /// Summary of the consents step.
  ///
  /// In en, this message translates to:
  /// **'To create an account, read the documents below and accept them.'**
  String get registrationConsentsSummary;

  /// Under a consent checkbox that must be ticked to create an account.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get registrationConsentRequired;

  /// Under a consent checkbox that may stay unticked.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get registrationConsentOptional;

  /// Opens the document of a consent in a sheet.
  ///
  /// In en, this message translates to:
  /// **'Read the document'**
  String get registrationReadDocument;

  /// No description provided for @registrationContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get registrationContinue;

  /// No description provided for @registrationProfileHeadline.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get registrationProfileHeadline;

  /// No description provided for @registrationProfileDescription.
  ///
  /// In en, this message translates to:
  /// **'Other people will see this name.'**
  String get registrationProfileDescription;

  /// No description provided for @registrationNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get registrationNameLabel;

  /// No description provided for @registrationNameHelper.
  ///
  /// In en, this message translates to:
  /// **'From {min} to {max} characters'**
  String registrationNameHelper(int min, int max);

  /// Inline error of a display name that is too short or blank.
  ///
  /// In en, this message translates to:
  /// **'Enter at least {count} characters'**
  String registrationNameTooShort(int count);

  /// Inline error of a display name that is too long.
  ///
  /// In en, this message translates to:
  /// **'Use at most {count} characters'**
  String registrationNameTooLong(int count);

  /// INVALID_DISPLAY_NAME from the backend.
  ///
  /// In en, this message translates to:
  /// **'This name cannot be used. Enter a name from {min} to {max} characters.'**
  String registrationNameInvalid(int min, int max);

  /// DISPLAY_NAME_NOT_ALLOWED from the backend.
  ///
  /// In en, this message translates to:
  /// **'This name cannot be used. Choose another one.'**
  String get registrationNameNotAllowed;

  /// No description provided for @registrationSubmit.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get registrationSubmit;

  /// CONSENT_REQUIRED.
  ///
  /// In en, this message translates to:
  /// **'Accept the required documents to continue.'**
  String get registrationErrorConsentRequired;

  /// REGISTRATION_TOKEN_INVALID; the flow returns to the phone step.
  ///
  /// In en, this message translates to:
  /// **'Your sign-in has expired. Enter your phone number again.'**
  String get registrationErrorTokenInvalid;

  /// DOCUMENT_VERSION_NOT_CURRENT.
  ///
  /// In en, this message translates to:
  /// **'The documents have been updated. Close the registration and start it again.'**
  String get registrationErrorDocumentsChanged;

  /// IDENTITY_ALREADY_REGISTERED.
  ///
  /// In en, this message translates to:
  /// **'This number already has an account. Sign in instead.'**
  String get registrationErrorAlreadyRegistered;

  /// RATE_LIMITED with the retry time.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again at {time}.'**
  String registrationErrorRateLimited(String time);

  /// RATE_LIMITED without the retry time.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again later.'**
  String get registrationErrorRateLimitedNoTime;

  /// RATE_LIMITED with a retry time on another day.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again on {date} at {time}.'**
  String registrationErrorRateLimitedOn(String date, String time);

  /// The account exists but its session could not be stored on the device.
  ///
  /// In en, this message translates to:
  /// **'Your account has been created. Sign in to continue.'**
  String get registrationErrorSessionNotSaved;

  /// Separates the phone sign-in from the Apple / Google buttons.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get authOr;

  /// The person closed the Apple / Google sheet.
  ///
  /// In en, this message translates to:
  /// **'Sign-in with {provider, select, apple{Apple} google{Google} other{this service}} was cancelled. You can sign in with your phone number.'**
  String authProviderCancelled(String provider);

  /// The Apple / Google SDK failed on the device.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in with {provider, select, apple{Apple} google{Google} other{this service}}. Try again or sign in with your phone number.'**
  String authProviderFailed(String provider);

  /// PROVIDER_UNAVAILABLE: the backend cannot use this provider now.
  ///
  /// In en, this message translates to:
  /// **'Sign-in with {provider, select, apple{Apple} google{Google} other{this service}} is unavailable right now. Sign in with your phone number.'**
  String authProviderUnavailable(String provider);

  /// PROVIDER_TOKEN_INVALID: the provider's token was refused.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm your {provider, select, apple{Apple account} google{Google account} other{account}}. Try again or sign in with your phone number.'**
  String authProviderTokenInvalid(String provider);

  /// App bar title of the phone verification before the first join or publication.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneVerificationTitle;

  /// No description provided for @phoneVerificationHeadline.
  ///
  /// In en, this message translates to:
  /// **'Add your phone number'**
  String get phoneVerificationHeadline;

  /// No description provided for @phoneVerificationDescription.
  ///
  /// In en, this message translates to:
  /// **'Confirm your phone number to continue. We will send you a code by SMS.'**
  String get phoneVerificationDescription;

  /// Snackbar after the phone was verified.
  ///
  /// In en, this message translates to:
  /// **'Your phone number is confirmed'**
  String get phoneVerificationDone;

  /// PHONE_ALREADY_VERIFIED shown where the number cannot be verified again.
  ///
  /// In en, this message translates to:
  /// **'This number is already verified'**
  String get phoneVerificationAlreadyVerified;

  /// No description provided for @phoneVerificationLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Link accounts'**
  String get phoneVerificationLinkTitle;

  /// No description provided for @phoneVerificationLinkHeadline.
  ///
  /// In en, this message translates to:
  /// **'This number already has an account'**
  String get phoneVerificationLinkHeadline;

  /// Link confirmation naming the existing account.
  ///
  /// In en, this message translates to:
  /// **'This number belongs to the account of {name}. If you confirm, you will be signed in to that account, and this sign-in will be joined to it.'**
  String phoneVerificationLinkDescription(String name);

  /// No description provided for @phoneVerificationLinkConfirm.
  ///
  /// In en, this message translates to:
  /// **'Link and continue'**
  String get phoneVerificationLinkConfirm;

  /// No description provided for @phoneVerificationLinkCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get phoneVerificationLinkCancel;

  /// Name of a deleted existing account.
  ///
  /// In en, this message translates to:
  /// **'Deleted user'**
  String get phoneVerificationLinkDeletedAccount;

  /// LINK_TOKEN_INVALID: the link token expired or was used; the verification starts again.
  ///
  /// In en, this message translates to:
  /// **'The confirmation has expired. Enter your phone number again.'**
  String get phoneVerificationLinkExpired;

  /// ACCOUNT_LINK_NOT_ALLOWED.
  ///
  /// In en, this message translates to:
  /// **'These accounts cannot be linked.'**
  String get phoneVerificationLinkNotAllowed;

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

  /// Title of the prompt that offers the action a signed-out person started before signing in; the action is a bare noun phrase from the action handler.
  ///
  /// In en, this message translates to:
  /// **'Continue with {action}?'**
  String pendingActionTitle(String action);

  /// Button that runs the offered action after sign-in.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get pendingActionConfirm;

  /// Button that drops the offered action after sign-in.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get pendingActionCancel;

  /// Snackbar shown when the confirmed action failed.
  ///
  /// In en, this message translates to:
  /// **'Could not complete the action. Try again.'**
  String get pendingActionFailed;

  /// Link of the sign-in screen that opens the legal documents without sign-in.
  ///
  /// In en, this message translates to:
  /// **'Legal documents'**
  String get authDocuments;

  /// Text button of the phone sign-in screen that opens the sign-in with a username and a password.
  ///
  /// In en, this message translates to:
  /// **'Sign in with password'**
  String get authPasswordLink;

  /// Title of the screen that signs in with a username and a password.
  ///
  /// In en, this message translates to:
  /// **'Sign in with password'**
  String get authPasswordTitle;

  /// Headline of the password sign-in screen.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get authPasswordHeadline;

  /// Description under the headline of the password sign-in screen.
  ///
  /// In en, this message translates to:
  /// **'Enter your username and password.'**
  String get authPasswordDescription;

  /// Label of the username field.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get authPasswordUsernameLabel;

  /// Label of the password field.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// Button that signs in with the username and the password.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authPasswordSubmit;

  /// Error under the password field when the username or the password is wrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong username or password'**
  String get authPasswordInvalid;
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
