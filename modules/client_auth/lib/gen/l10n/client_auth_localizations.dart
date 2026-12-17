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

  /// App bar title of the phone sign-in screen (BRQ-01 S3).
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
  /// **'777 000 00 00'**
  String get authPhonePlaceholder;

  /// Inline error of an incomplete or invalid number (BRQ-01 A7).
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

  /// Inline error of a wrong code with the attempts left (BRQ-01 A8).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Wrong code. No attempts left.} =1{Wrong code. 1 attempt left.} other{Wrong code. {count} attempts left.}}'**
  String authCodeWrong(int count);

  /// No description provided for @authCodeWrongNoCount.
  ///
  /// In en, this message translates to:
  /// **'Wrong code.'**
  String get authCodeWrongNoCount;

  /// The code is no longer valid (BRQ-01 A9).
  ///
  /// In en, this message translates to:
  /// **'The code has expired. Request a new one.'**
  String get authCodeExpired;

  /// The third wrong code invalidated it (BRQ-01 A8).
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

  /// The SMS provider failed (BRQ-01 A10).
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

  /// App bar title of the registration steps (BRQ-01 S5).
  ///
  /// In en, this message translates to:
  /// **'Registration'**
  String get registrationTitle;

  /// No description provided for @registrationStep.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String registrationStep(int current, int total);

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

  /// The user agreement summary of the consents step (BRQ-01 S5.1).
  ///
  /// In en, this message translates to:
  /// **'This is a free app for offline meetups in Almaty. To create an account, read the Terms of Service and the Privacy Policy and accept them below.'**
  String get registrationConsentsSummary;

  /// Opens the Terms of Service (BRQ-01 S5.1).
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get registrationTermsLink;

  /// Opens the Privacy Policy (BRQ-01 S5.1).
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get registrationPrivacyLink;

  /// Summary of the Terms of Service shown in the document sheet until the full text is available (Story 101.3, D3).
  ///
  /// In en, this message translates to:
  /// **'The Terms of Service set out how the app works: who may use it (people aged 18 and over), how events are published and joined, what content is not allowed and what happens when the rules are broken. {appName} does not organize events; the organizer of each event is responsible for it.'**
  String registrationTermsSummary(String appName);

  /// Summary of the Privacy Policy shown in the document sheet until the full text is available (Story 101.3, D3).
  ///
  /// In en, this message translates to:
  /// **'The Privacy Policy explains which personal data {appName} processes (your phone number, name, date of birth, city and interests), why it is needed, how long it is kept and how you can download or delete it. Your date of birth and phone number are never shown to other people. Product analytics is anonymous.'**
  String registrationPrivacySummary(String appName);

  /// Mandatory consent C1; a checkbox, unticked by default (BRQ-01 S5.2, R9).
  ///
  /// In en, this message translates to:
  /// **'I accept the Terms of Service and the Privacy Policy and consent to the processing of my personal data'**
  String get registrationC1Label;

  /// No description provided for @registrationC1Description.
  ///
  /// In en, this message translates to:
  /// **'Required to create an account'**
  String get registrationC1Description;

  /// Optional marketing consent C5; a checkbox, unticked by default (BRQ-01 R9).
  ///
  /// In en, this message translates to:
  /// **'I agree to receive news and offers from {appName}'**
  String registrationC5Label(String appName);

  /// No description provided for @registrationC5Description.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get registrationC5Description;

  /// No description provided for @registrationContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get registrationContinue;

  /// No description provided for @registrationBirthDateHeadline.
  ///
  /// In en, this message translates to:
  /// **'Your date of birth'**
  String get registrationBirthDateHeadline;

  /// No description provided for @registrationBirthDateDescription.
  ///
  /// In en, this message translates to:
  /// **'The app is for people aged {age} and over. Your date of birth is never shown to other people.'**
  String registrationBirthDateDescription(int age);

  /// No description provided for @registrationBirthDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get registrationBirthDateLabel;

  /// Confirms the day in the date-of-birth picker.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get registrationBirthDateConfirm;

  /// Stop screen of a date of birth under 18 (BRQ-01 A14, AC10).
  ///
  /// In en, this message translates to:
  /// **'The app is for adults only'**
  String get registrationUnderAgeTitle;

  /// No description provided for @registrationUnderAgeDescription.
  ///
  /// In en, this message translates to:
  /// **'You must be {age} or older to create an account. No account has been created.'**
  String registrationUnderAgeDescription(int age);

  /// No description provided for @registrationUnderAgeBack.
  ///
  /// In en, this message translates to:
  /// **'Back to the app'**
  String get registrationUnderAgeBack;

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

  /// Inline error of a display name that is too short or blank (BRQ-01 A16, R11).
  ///
  /// In en, this message translates to:
  /// **'Enter at least {count} characters'**
  String registrationNameTooShort(int count);

  /// Inline error of a display name that is too long (BRQ-01 A16, R11).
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
  /// **'This name is not allowed by the Community Rules. Choose another one.'**
  String get registrationNameNotAllowed;

  /// No description provided for @registrationInterestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get registrationInterestsTitle;

  /// No description provided for @registrationInterestsDescription.
  ///
  /// In en, this message translates to:
  /// **'Optional. Choose what you would like to see in the feed.'**
  String get registrationInterestsDescription;

  /// No description provided for @registrationCityLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get registrationCityLabel;

  /// No description provided for @registrationSubmit.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get registrationSubmit;

  /// CONSENT_REQUIRED (BRQ-01 A13).
  ///
  /// In en, this message translates to:
  /// **'Accept the Terms of Service and the Privacy Policy to continue.'**
  String get registrationErrorConsentRequired;

  /// UNDER_MINIMUM_AGE from the backend (BRQ-01 A14).
  ///
  /// In en, this message translates to:
  /// **'You must be {age} or older to create an account.'**
  String registrationErrorUnderAge(int age);

  /// REGISTRATION_BLOCKED with the flag end (BRQ-01 A14).
  ///
  /// In en, this message translates to:
  /// **'Registration with this number is unavailable until {date}.'**
  String registrationErrorBlocked(String date);

  /// REGISTRATION_BLOCKED without the flag end.
  ///
  /// In en, this message translates to:
  /// **'Registration with this number is temporarily unavailable.'**
  String get registrationErrorBlockedNoDate;

  /// REGISTRATION_TOKEN_INVALID; the flow returns to the phone step (D6).
  ///
  /// In en, this message translates to:
  /// **'Your sign-in has expired. Enter your phone number again.'**
  String get registrationErrorTokenInvalid;

  /// DOCUMENT_VERSION_NOT_CURRENT.
  ///
  /// In en, this message translates to:
  /// **'The documents have been updated. Close the registration and start it again.'**
  String get registrationErrorDocumentsChanged;

  /// CATALOG_ITEM_INVALID.
  ///
  /// In en, this message translates to:
  /// **'The selected city or interests are no longer available. Choose again.'**
  String get registrationErrorCatalogInvalid;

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

  /// Opens the personal-data consent given with C1 (BRQ-01 S5.2, D4).
  ///
  /// In en, this message translates to:
  /// **'Consent to the processing of personal data'**
  String get registrationPersonalDataLink;

  /// Summary of the personal-data consent shown in the document sheet (Story 101.3, D3).
  ///
  /// In en, this message translates to:
  /// **'By giving this consent you allow {appName} to process your phone number, name, date of birth, city and interests to create and run your account. You can withdraw it by deleting your account.'**
  String registrationPersonalDataSummary(String appName);

  /// Opens the marketing consent given with C5 (BRQ-01 R9, D4).
  ///
  /// In en, this message translates to:
  /// **'Consent to receive news and offers'**
  String get registrationMarketingLink;

  /// Summary of the marketing consent shown in the document sheet (Story 101.3, D3).
  ///
  /// In en, this message translates to:
  /// **'With this consent {appName} may send you news about the app and offers. It is optional, does not affect your account and can be withdrawn at any time.'**
  String registrationMarketingSummary(String appName);

  /// Stop screen of REGISTRATION_BLOCKED (BRQ-01 A14, AC10).
  ///
  /// In en, this message translates to:
  /// **'Registration is unavailable'**
  String get registrationBlockedTitle;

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

  /// Separates the phone sign-in from the Apple / Google buttons (BRQ-01 S4).
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get authOr;

  /// The person closed the Apple / Google sheet (Story 101.4, D4).
  ///
  /// In en, this message translates to:
  /// **'Sign-in with {provider, select, apple{Apple} google{Google} other{this service}} was cancelled. You can sign in with your phone number.'**
  String authProviderCancelled(String provider);

  /// The Apple / Google SDK failed on the device (Story 101.4, D4).
  ///
  /// In en, this message translates to:
  /// **'Could not sign in with {provider, select, apple{Apple} google{Google} other{this service}}. Try again or sign in with your phone number.'**
  String authProviderFailed(String provider);

  /// PROVIDER_UNAVAILABLE: the backend cannot use this provider now (Story 101.4, D3).
  ///
  /// In en, this message translates to:
  /// **'Sign-in with {provider, select, apple{Apple} google{Google} other{this service}} is unavailable right now. Sign in with your phone number.'**
  String authProviderUnavailable(String provider);

  /// PROVIDER_TOKEN_INVALID: the provider's token was refused.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm your {provider, select, apple{Apple account} google{Google account} other{account}}. Try again or sign in with your phone number.'**
  String authProviderTokenInvalid(String provider);

  /// App bar title of the phone verification before the first join or publication (BRQ-01 R6).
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
  /// **'To join or publish events, confirm your phone number. We will send you a code by SMS.'**
  String get phoneVerificationDescription;

  /// Snackbar after the phone was verified (BRQ-01 R6).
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

  /// Link confirmation naming the existing account (BRQ-01 A12, AC8).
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

  /// LINK_TOKEN_INVALID: the link token expired or was used; the verification starts again (Story 101.4, D6).
  ///
  /// In en, this message translates to:
  /// **'The confirmation has expired. Enter your phone number again.'**
  String get phoneVerificationLinkExpired;

  /// ACCOUNT_LINK_NOT_ALLOWED (Story 101.4, D6).
  ///
  /// In en, this message translates to:
  /// **'These accounts cannot be linked.'**
  String get phoneVerificationLinkNotAllowed;

  /// App bar title of the risk acknowledgment (Story 104.1).
  ///
  /// In en, this message translates to:
  /// **'Before you join'**
  String get riskAckTitle;

  /// App bar title of the organizer acknowledgment (Story 104.1).
  ///
  /// In en, this message translates to:
  /// **'Before you publish'**
  String get riskAckOrganizerTitle;

  /// Headline of the risk acknowledgment (BRQ-01 S6.1).
  ///
  /// In en, this message translates to:
  /// **'You take part at your own risk'**
  String get riskAckHeadline;

  /// The risk acknowledgment text (BRQ-01 S6.1, R14). It must not use the words safe, verified or checked.
  ///
  /// In en, this message translates to:
  /// **'{appName} does not organize or vet events and gives no guarantee about what happens at them. You take part at your own risk. The Organizer is responsible for the event.'**
  String riskAckBody(String appName);

  /// The organizer acknowledgment text (BRQ-01 S6.2). It must match the real review process: BRQ-04 S4, S5 step 4, A12–A14, BR-014.
  ///
  /// In en, this message translates to:
  /// **'{appName} does not organize events. {appName} may review a public event before it appears in the feed, and always does for an event for two people or with a gender restriction; it may also hide or remove an event that breaks the rules. A review gives no guarantee about the event, the venue or the people who come. As the Organizer you are responsible for your event and you accept the Organizer Terms.'**
  String riskAckOrganizerBody(String appName);

  /// Opens the Community Rules (BRQ-01 S6.1).
  ///
  /// In en, this message translates to:
  /// **'Community Rules'**
  String get riskAckCommunityRulesLink;

  /// Opens the Organizer Terms (BRQ-01 S6.2).
  ///
  /// In en, this message translates to:
  /// **'Organizer Terms'**
  String get riskAckOrganizerTermsLink;

  /// Summary of the Community Rules shown in the document sheet until the full text is available (Story 104.1).
  ///
  /// In en, this message translates to:
  /// **'The Community Rules describe how people treat each other at and around events: respect, no harassment, no hate, no illegal content, and what happens when a report is made. Anyone who breaks them may lose access to the app.'**
  String get riskAckCommunityRulesSummary;

  /// Summary of the Organizer Terms (Story 104.1).
  ///
  /// In en, this message translates to:
  /// **'The Organizer Terms describe what an Organizer is responsible for: the accuracy of the event description, the place and the people who attend, and following the Community Rules. {appName} does not organize or guarantee events.'**
  String riskAckOrganizerTermsSummary(String appName);

  /// The required checkbox of the risk acknowledgment (BRQ-01 S6.2, A21).
  ///
  /// In en, this message translates to:
  /// **'I have read this and accept it'**
  String get riskAckCheckboxLabel;

  /// No description provided for @riskAckCheckboxDescription.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get riskAckCheckboxDescription;

  /// Accepts the acknowledgment.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get riskAckContinue;

  /// Declines the acknowledgment; the join is not completed (BRQ-01 A21).
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get riskAckDecline;

  /// Error state title of the acknowledgment.
  ///
  /// In en, this message translates to:
  /// **'Could not open this step'**
  String get riskAckLoadErrorTitle;

  /// Loading state title of the acknowledgment.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get riskAckLoadingTitle;

  /// Snackbar when the acknowledgment could not be stored.
  ///
  /// In en, this message translates to:
  /// **'Could not save your answer. Try again.'**
  String get riskAckSaveFailed;

  /// Title of the dismissible banner shown when a newer app version exists (BRQ-01 S9.2).
  ///
  /// In en, this message translates to:
  /// **'A new version is available'**
  String get appUpdateBannerTitle;

  /// Action that opens the app store page to update the app.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get appUpdateAction;

  /// Title of the blocking full-screen state shown when the installed version is below the minimum supported one (BRQ-01 S9.3).
  ///
  /// In en, this message translates to:
  /// **'Update the app'**
  String get appUpdateRequiredTitle;

  /// Explanation on the blocking update screen.
  ///
  /// In en, this message translates to:
  /// **'This version of the app is no longer supported. Update the app to keep using it.'**
  String get appUpdateRequiredDescription;

  /// Shown on the blocking update screen when the store page could not be opened (BRQ-01 A24); the action then reads Try again.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t open the store. Try again, or find the app in your app store.'**
  String get appUpdateStoreFailedDescription;

  /// Banner while a maintenance window is near or running, within one day (BRQ-01 S9 step 5, R19). Times are Asia/Almaty.
  ///
  /// In en, this message translates to:
  /// **'Planned maintenance {date} {start}–{end}'**
  String maintenanceBannerTitle(String date, String start, String end);

  /// Banner for a window that crosses midnight; start and end each carry a date and time.
  ///
  /// In en, this message translates to:
  /// **'Planned maintenance {start} – {end}'**
  String maintenanceBannerTitleMultiDay(String start, String end);

  /// Title of the blocking state shown while the service is down inside the window; {end} is a date and time in Asia/Almaty.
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

  /// Title of the prompt that offers the action a guest started before signing in; the action is a bare noun phrase from the action handler.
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

  /// Link of the sign-in screen that opens the legal documents without sign-in (BRQ-14 S2.4, AC5).
  ///
  /// In en, this message translates to:
  /// **'Documents and rules'**
  String get authDocuments;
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
