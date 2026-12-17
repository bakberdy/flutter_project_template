// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_auth_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class ClientAuthLocalizationsEn extends ClientAuthLocalizations {
  ClientAuthLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get authTitle => 'Sign in';

  @override
  String get authPhoneHeadline => 'Enter your phone number';

  @override
  String get authPhoneDescription => 'We will send you a 6-digit code by SMS.';

  @override
  String get authPhoneLabel => 'Phone number';

  @override
  String get authPhonePlaceholder => '777 000 00 00';

  @override
  String get authPhoneInvalid => 'Enter the full phone number';

  @override
  String get authCountryTitle => 'Country';

  @override
  String get authGetCode => 'Get code';

  @override
  String get authCodeTitle => 'Enter the code';

  @override
  String authCodeSentTo(String phone) {
    return 'We sent a 6-digit code to $phone';
  }

  @override
  String get authCodeLabel => 'Code from the SMS';

  @override
  String get authCodeSubmit => 'Continue';

  @override
  String authCodeWrong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wrong code. $count attempts left.',
      one: 'Wrong code. 1 attempt left.',
      zero: 'Wrong code. No attempts left.',
    );
    return '$_temp0';
  }

  @override
  String get authCodeWrongNoCount => 'Wrong code.';

  @override
  String get authCodeExpired => 'The code has expired. Request a new one.';

  @override
  String get authCodeInvalidated =>
      'Too many wrong attempts. Request a new code.';

  @override
  String get authResend => 'Send the code again';

  @override
  String authResendIn(String time) {
    return 'Send again in $time';
  }

  @override
  String get authDeliveryFailed =>
      'We could not send the code. Try again later.';

  @override
  String get authLimitTitle => 'Too many attempts';

  @override
  String authLimitNumberMessage(String time) {
    return 'This number has reached the limit of codes. You can request a new code at $time.';
  }

  @override
  String authLimitDeviceMessage(String time) {
    return 'This device has requested too many codes. You can request a new code at $time.';
  }

  @override
  String authLimitTooEarlyMessage(String time) {
    return 'A new code can be requested at $time.';
  }

  @override
  String authLimitTimer(String time) {
    return 'Retry in $time';
  }

  @override
  String get authLimitReady => 'You can request a new code';

  @override
  String get authLimitRetry => 'Retry';

  @override
  String get authLimitBack => 'Back to the phone number';

  @override
  String get registrationTitle => 'Registration';

  @override
  String registrationStep(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get registrationLoadingTitle => 'Preparing the registration';

  @override
  String get registrationLoadingDescription => 'This takes a moment.';

  @override
  String get registrationLoadErrorTitle => 'Could not open the registration';

  @override
  String get registrationRetry => 'Retry';

  @override
  String registrationConsentsHeadline(String appName) {
    return 'Welcome to $appName';
  }

  @override
  String get registrationConsentsSummary =>
      'This is a free app for offline meetups in Almaty. To create an account, read the Terms of Service and the Privacy Policy and accept them below.';

  @override
  String get registrationTermsLink => 'Terms of Service';

  @override
  String get registrationPrivacyLink => 'Privacy Policy';

  @override
  String registrationTermsSummary(String appName) {
    return 'The Terms of Service set out how the app works: who may use it (people aged 18 and over), how events are published and joined, what content is not allowed and what happens when the rules are broken. $appName does not organize events; the organizer of each event is responsible for it.';
  }

  @override
  String registrationPrivacySummary(String appName) {
    return 'The Privacy Policy explains which personal data $appName processes (your phone number, name, date of birth, city and interests), why it is needed, how long it is kept and how you can download or delete it. Your date of birth and phone number are never shown to other people. Product analytics is anonymous.';
  }

  @override
  String get registrationC1Label =>
      'I accept the Terms of Service and the Privacy Policy and consent to the processing of my personal data';

  @override
  String get registrationC1Description => 'Required to create an account';

  @override
  String registrationC5Label(String appName) {
    return 'I agree to receive news and offers from $appName';
  }

  @override
  String get registrationC5Description => 'Optional';

  @override
  String get registrationContinue => 'Continue';

  @override
  String get registrationBirthDateHeadline => 'Your date of birth';

  @override
  String registrationBirthDateDescription(int age) {
    return 'The app is for people aged $age and over. Your date of birth is never shown to other people.';
  }

  @override
  String get registrationBirthDateLabel => 'Date of birth';

  @override
  String get registrationBirthDateConfirm => 'Select';

  @override
  String get registrationUnderAgeTitle => 'The app is for adults only';

  @override
  String registrationUnderAgeDescription(int age) {
    return 'You must be $age or older to create an account. No account has been created.';
  }

  @override
  String get registrationUnderAgeBack => 'Back to the app';

  @override
  String get registrationProfileHeadline => 'About you';

  @override
  String get registrationProfileDescription =>
      'Other people will see this name.';

  @override
  String get registrationNameLabel => 'Name';

  @override
  String registrationNameHelper(int min, int max) {
    return 'From $min to $max characters';
  }

  @override
  String registrationNameTooShort(int count) {
    return 'Enter at least $count characters';
  }

  @override
  String registrationNameTooLong(int count) {
    return 'Use at most $count characters';
  }

  @override
  String registrationNameInvalid(int min, int max) {
    return 'This name cannot be used. Enter a name from $min to $max characters.';
  }

  @override
  String get registrationNameNotAllowed =>
      'This name is not allowed by the Community Rules. Choose another one.';

  @override
  String get registrationInterestsTitle => 'Interests';

  @override
  String get registrationInterestsDescription =>
      'Optional. Choose what you would like to see in the feed.';

  @override
  String get registrationCityLabel => 'City';

  @override
  String get registrationSubmit => 'Create account';

  @override
  String get registrationErrorConsentRequired =>
      'Accept the Terms of Service and the Privacy Policy to continue.';

  @override
  String registrationErrorUnderAge(int age) {
    return 'You must be $age or older to create an account.';
  }

  @override
  String registrationErrorBlocked(String date) {
    return 'Registration with this number is unavailable until $date.';
  }

  @override
  String get registrationErrorBlockedNoDate =>
      'Registration with this number is temporarily unavailable.';

  @override
  String get registrationErrorTokenInvalid =>
      'Your sign-in has expired. Enter your phone number again.';

  @override
  String get registrationErrorDocumentsChanged =>
      'The documents have been updated. Close the registration and start it again.';

  @override
  String get registrationErrorCatalogInvalid =>
      'The selected city or interests are no longer available. Choose again.';

  @override
  String get registrationErrorAlreadyRegistered =>
      'This number already has an account. Sign in instead.';

  @override
  String registrationErrorRateLimited(String time) {
    return 'Too many attempts. Try again at $time.';
  }

  @override
  String get registrationErrorRateLimitedNoTime =>
      'Too many attempts. Try again later.';

  @override
  String get registrationPersonalDataLink =>
      'Consent to the processing of personal data';

  @override
  String registrationPersonalDataSummary(String appName) {
    return 'By giving this consent you allow $appName to process your phone number, name, date of birth, city and interests to create and run your account. You can withdraw it by deleting your account.';
  }

  @override
  String get registrationMarketingLink => 'Consent to receive news and offers';

  @override
  String registrationMarketingSummary(String appName) {
    return 'With this consent $appName may send you news about the app and offers. It is optional, does not affect your account and can be withdrawn at any time.';
  }

  @override
  String get registrationBlockedTitle => 'Registration is unavailable';

  @override
  String registrationErrorRateLimitedOn(String date, String time) {
    return 'Too many attempts. Try again on $date at $time.';
  }

  @override
  String get registrationErrorSessionNotSaved =>
      'Your account has been created. Sign in to continue.';

  @override
  String get authOr => 'or';

  @override
  String authProviderCancelled(String provider) {
    String _temp0 = intl.Intl.selectLogic(
      provider,
      {
        'apple': 'Apple',
        'google': 'Google',
        'other': 'this service',
      },
    );
    return 'Sign-in with $_temp0 was cancelled. You can sign in with your phone number.';
  }

  @override
  String authProviderFailed(String provider) {
    String _temp0 = intl.Intl.selectLogic(
      provider,
      {
        'apple': 'Apple',
        'google': 'Google',
        'other': 'this service',
      },
    );
    return 'Could not sign in with $_temp0. Try again or sign in with your phone number.';
  }

  @override
  String authProviderUnavailable(String provider) {
    String _temp0 = intl.Intl.selectLogic(
      provider,
      {
        'apple': 'Apple',
        'google': 'Google',
        'other': 'this service',
      },
    );
    return 'Sign-in with $_temp0 is unavailable right now. Sign in with your phone number.';
  }

  @override
  String authProviderTokenInvalid(String provider) {
    String _temp0 = intl.Intl.selectLogic(
      provider,
      {
        'apple': 'Apple account',
        'google': 'Google account',
        'other': 'account',
      },
    );
    return 'Could not confirm your $_temp0. Try again or sign in with your phone number.';
  }

  @override
  String get phoneVerificationTitle => 'Phone number';

  @override
  String get phoneVerificationHeadline => 'Add your phone number';

  @override
  String get phoneVerificationDescription =>
      'To join or publish events, confirm your phone number. We will send you a code by SMS.';

  @override
  String get phoneVerificationDone => 'Your phone number is confirmed';

  @override
  String get phoneVerificationAlreadyVerified =>
      'This number is already verified';

  @override
  String get phoneVerificationLinkTitle => 'Link accounts';

  @override
  String get phoneVerificationLinkHeadline =>
      'This number already has an account';

  @override
  String phoneVerificationLinkDescription(String name) {
    return 'This number belongs to the account of $name. If you confirm, you will be signed in to that account, and this sign-in will be joined to it.';
  }

  @override
  String get phoneVerificationLinkConfirm => 'Link and continue';

  @override
  String get phoneVerificationLinkCancel => 'Cancel';

  @override
  String get phoneVerificationLinkDeletedAccount => 'Deleted user';

  @override
  String get phoneVerificationLinkExpired =>
      'The confirmation has expired. Enter your phone number again.';

  @override
  String get phoneVerificationLinkNotAllowed =>
      'These accounts cannot be linked.';

  @override
  String get riskAckTitle => 'Before you join';

  @override
  String get riskAckOrganizerTitle => 'Before you publish';

  @override
  String get riskAckHeadline => 'You take part at your own risk';

  @override
  String riskAckBody(String appName) {
    return '$appName does not organize or vet events and gives no guarantee about what happens at them. You take part at your own risk. The Organizer is responsible for the event.';
  }

  @override
  String riskAckOrganizerBody(String appName) {
    return '$appName does not organize events. $appName may review a public event before it appears in the feed, and always does for an event for two people or with a gender restriction; it may also hide or remove an event that breaks the rules. A review gives no guarantee about the event, the venue or the people who come. As the Organizer you are responsible for your event and you accept the Organizer Terms.';
  }

  @override
  String get riskAckCommunityRulesLink => 'Community Rules';

  @override
  String get riskAckOrganizerTermsLink => 'Organizer Terms';

  @override
  String get riskAckCommunityRulesSummary =>
      'The Community Rules describe how people treat each other at and around events: respect, no harassment, no hate, no illegal content, and what happens when a report is made. Anyone who breaks them may lose access to the app.';

  @override
  String riskAckOrganizerTermsSummary(String appName) {
    return 'The Organizer Terms describe what an Organizer is responsible for: the accuracy of the event description, the place and the people who attend, and following the Community Rules. $appName does not organize or guarantee events.';
  }

  @override
  String get riskAckCheckboxLabel => 'I have read this and accept it';

  @override
  String get riskAckCheckboxDescription => 'Required';

  @override
  String get riskAckContinue => 'Continue';

  @override
  String get riskAckDecline => 'Not now';

  @override
  String get riskAckLoadErrorTitle => 'Could not open this step';

  @override
  String get riskAckLoadingTitle => 'Loading';

  @override
  String get riskAckSaveFailed => 'Could not save your answer. Try again.';

  @override
  String get appUpdateBannerTitle => 'A new version is available';

  @override
  String get appUpdateAction => 'Update';

  @override
  String get appUpdateRequiredTitle => 'Update the app';

  @override
  String get appUpdateRequiredDescription =>
      'This version of the app is no longer supported. Update the app to keep using it.';

  @override
  String get appUpdateStoreFailedDescription =>
      'We couldn\'t open the store. Try again, or find the app in your app store.';

  @override
  String maintenanceBannerTitle(String date, String start, String end) {
    return 'Planned maintenance $date $start–$end';
  }

  @override
  String maintenanceBannerTitleMultiDay(String start, String end) {
    return 'Planned maintenance $start – $end';
  }

  @override
  String maintenanceBlockingTitle(String end) {
    return 'The app is under maintenance until $end';
  }

  @override
  String get maintenanceBlockingDescription =>
      'Your unsaved changes are kept. Try again in a moment.';

  @override
  String get updateAndMaintenanceRetry => 'Try again';

  @override
  String pendingActionTitle(String action) {
    return 'Continue with $action?';
  }

  @override
  String get pendingActionConfirm => 'Continue';

  @override
  String get pendingActionCancel => 'Cancel';

  @override
  String get pendingActionFailed => 'Could not complete the action. Try again.';

  @override
  String get authDocuments => 'Documents and rules';
}
