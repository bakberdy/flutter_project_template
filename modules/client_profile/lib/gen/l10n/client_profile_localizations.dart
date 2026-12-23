// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'client_profile_localizations_en.dart';
import 'client_profile_localizations_kk.dart';
import 'client_profile_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of ClientProfileLocalizations
/// returned by `ClientProfileLocalizations.of(context)`.
///
/// Applications need to include `ClientProfileLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/client_profile_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: ClientProfileLocalizations.localizationsDelegates,
///   supportedLocales: ClientProfileLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the ClientProfileLocalizations.supportedLocales
/// property.
abstract class ClientProfileLocalizations {
  ClientProfileLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static ClientProfileLocalizations of(BuildContext context) {
    return Localizations.of<ClientProfileLocalizations>(
      context,
      ClientProfileLocalizations,
    )!;
  }

  static const LocalizationsDelegate<ClientProfileLocalizations> delegate =
      _ClientProfileLocalizationsDelegate();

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

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @profileEditDiscardChanges.
  ///
  /// In en, this message translates to:
  /// **'Discard changes'**
  String get profileEditDiscardChanges;

  /// No description provided for @profileEditDiscardChangesMessage.
  ///
  /// In en, this message translates to:
  /// **'Your profile changes have not been saved.'**
  String get profileEditDiscardChangesMessage;

  /// No description provided for @profileEditDiscardChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get profileEditDiscardChangesTitle;

  /// No description provided for @profileEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get profileEditTitle;

  /// No description provided for @revokeSession.
  ///
  /// In en, this message translates to:
  /// **'End session'**
  String get revokeSession;

  /// No description provided for @revokeSessionDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'That device will need to sign in again.'**
  String get revokeSessionDialogMessage;

  /// No description provided for @revokeSessionDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'End this session?'**
  String get revokeSessionDialogTitle;

  /// No description provided for @sessionsRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get sessionsRetry;

  /// No description provided for @sessionsSessionLastActive.
  ///
  /// In en, this message translates to:
  /// **'Last active: {formatted}'**
  String sessionsSessionLastActive(String formatted);

  /// No description provided for @sessionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get sessionsTitle;

  /// No description provided for @accountRestrictedSuspendedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your account is suspended'**
  String get accountRestrictedSuspendedTitle;

  /// No description provided for @accountRestrictedBannedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your account is blocked'**
  String get accountRestrictedBannedTitle;

  /// No description provided for @accountRestrictedUntil.
  ///
  /// In en, this message translates to:
  /// **'Suspended until {date}'**
  String accountRestrictedUntil(DateTime date);

  /// No description provided for @accountRestrictedCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get accountRestrictedCheckAgain;

  /// No description provided for @accountRestrictedSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get accountRestrictedSignOut;

  /// No description provided for @userDeletionRequestedTitle.
  ///
  /// In en, this message translates to:
  /// **'Account deletion is pending'**
  String get userDeletionRequestedTitle;

  /// No description provided for @userDeletionRequestedMessage.
  ///
  /// In en, this message translates to:
  /// **'This account is scheduled for deletion, so you cannot sign in.'**
  String get userDeletionRequestedMessage;

  /// No description provided for @userDeletionRequestedDueOn.
  ///
  /// In en, this message translates to:
  /// **'It will be deleted on {date}.'**
  String userDeletionRequestedDueOn(DateTime date);

  /// No description provided for @userDeletionBackToApp.
  ///
  /// In en, this message translates to:
  /// **'Back to the app'**
  String get userDeletionBackToApp;

  /// No description provided for @userDeletionSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get userDeletionSignOut;

  /// No description provided for @userDeletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted'**
  String get userDeletedTitle;

  /// No description provided for @userDeletedMessage.
  ///
  /// In en, this message translates to:
  /// **'This account has been permanently deleted. Sign in with another account to continue.'**
  String get userDeletedMessage;

  /// Title of the loading state of the own profile.
  ///
  /// In en, this message translates to:
  /// **'Loading your profile'**
  String get ownProfileLoadingTitle;

  /// Description of the loading state of the own profile.
  ///
  /// In en, this message translates to:
  /// **'Just a moment.'**
  String get ownProfileLoadingDescription;

  /// Title of the error state of the own profile.
  ///
  /// In en, this message translates to:
  /// **'Could not load your profile'**
  String get ownProfileErrorTitle;

  /// Title of the offline state of the own profile.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get ownProfileOfflineTitle;

  /// Description of the offline state of the own profile.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet and try again.'**
  String get ownProfileOfflineDescription;

  /// Retry action of the error and offline states of the own profile.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get ownProfileRetry;

  /// Snackbar after the profile changes were saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get profileEditorSaved;

  /// Label of the display name field of the profile editor.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get profileEditorNameLabel;

  /// Helper under the display name field; {min} and {max} are the allowed lengths.
  ///
  /// In en, this message translates to:
  /// **'{min}–{max} characters'**
  String profileEditorNameHelper(int min, int max);

  /// Inline error under the name field.
  ///
  /// In en, this message translates to:
  /// **'The name must be at least {min} characters'**
  String profileEditorNameTooShort(int min);

  /// Inline error under the name field.
  ///
  /// In en, this message translates to:
  /// **'The name must be at most {max} characters'**
  String profileEditorNameTooLong(int max);

  /// Inline error when the server refuses the name's form.
  ///
  /// In en, this message translates to:
  /// **'The name must be {min}–{max} characters'**
  String profileEditorNameInvalid(int min, int max);

  /// Inline error when the name breaks the Community Rules.
  ///
  /// In en, this message translates to:
  /// **'This name cannot be used. Choose another one.'**
  String get profileEditorNameNotAllowed;

  /// Title of the action sheet of the avatar.
  ///
  /// In en, this message translates to:
  /// **'Profile photo'**
  String get photoSheetAvatarTitle;

  /// Avatar action: pick a new photo.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get photoChange;

  /// Avatar action: remove the photo.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get photoRemove;

  /// Title of the system crop editor.
  ///
  /// In en, this message translates to:
  /// **'Crop photo'**
  String get photoEditorTitle;

  /// Snackbar after a photo was uploaded.
  ///
  /// In en, this message translates to:
  /// **'Photo updated'**
  String get photoUpdated;

  /// Snackbar after a photo was removed.
  ///
  /// In en, this message translates to:
  /// **'Photo removed'**
  String get photoRemoved;

  /// Reason shown when the photo is over 10 MB.
  ///
  /// In en, this message translates to:
  /// **'The photo is larger than 10 MB. Choose a smaller one.'**
  String get photoErrorTooLarge;

  /// Reason shown for another format.
  ///
  /// In en, this message translates to:
  /// **'Use a JPEG, PNG or HEIC photo.'**
  String get photoErrorFormat;

  /// Title of the state shown when library access is denied.
  ///
  /// In en, this message translates to:
  /// **'Allow access'**
  String get photoAccessTitle;

  /// Explanation of the denied-access state.
  ///
  /// In en, this message translates to:
  /// **'The app needs access to your photos or camera to set a profile photo. Your profile has not changed.'**
  String get photoAccessDescription;

  /// Shown when the system settings did not open.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the settings. Open them on your device yourself.'**
  String get photoAccessSettingsNotOpened;

  /// Opens the system settings of the app.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get photoAccessOpenSettings;

  /// Marks the current device in the devices list.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get sessionsThisDevice;

  /// Platform name in the devices list.
  ///
  /// In en, this message translates to:
  /// **'iOS'**
  String get sessionsPlatformIos;

  /// Platform name in the devices list.
  ///
  /// In en, this message translates to:
  /// **'Android'**
  String get sessionsPlatformAndroid;

  /// Empty state when the user is signed in on this device only.
  ///
  /// In en, this message translates to:
  /// **'No other devices'**
  String get sessionsOthersEmptyTitle;

  /// Description of the empty state.
  ///
  /// In en, this message translates to:
  /// **'You are signed in only on this device.'**
  String get sessionsOthersEmptyDescription;

  /// Action that revokes every session but this one.
  ///
  /// In en, this message translates to:
  /// **'Sign out all other devices'**
  String get revokeOthers;

  /// Title of the confirmation Dialog.
  ///
  /// In en, this message translates to:
  /// **'Sign out all other devices?'**
  String get revokeOthersDialogTitle;

  /// Message of the confirmation Dialog.
  ///
  /// In en, this message translates to:
  /// **'Every other device will need to sign in again. You stay signed in here.'**
  String get revokeOthersDialogMessage;

  /// Title of the Dialog when the user revokes this device.
  ///
  /// In en, this message translates to:
  /// **'Sign out of this device?'**
  String get revokeCurrentDialogTitle;

  /// Message of the Dialog when the user revokes this device.
  ///
  /// In en, this message translates to:
  /// **'You will need to sign in again on this device.'**
  String get revokeCurrentDialogMessage;

  /// Title of the offline state of the devices list.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get sessionsOfflineTitle;

  /// Title of the error state of the devices list.
  ///
  /// In en, this message translates to:
  /// **'Could not load your devices'**
  String get sessionsErrorTitle;

  /// Title of the account deletion screen.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccountTitle;

  /// Headline of the account deletion screen.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountHeadline;

  /// Introduction to the consequences list.
  ///
  /// In en, this message translates to:
  /// **'Before you continue, here is what will happen:'**
  String get deleteAccountIntro;

  /// Consequence: the personal data is erased within {days} days at the latest.
  ///
  /// In en, this message translates to:
  /// **'Your personal data is erased within {days, plural, =1{1 day} other{{days} days}} at the latest. You are signed out at once and cannot sign in again.'**
  String deleteAccountErasure(int days);

  /// Consequence: the profile shows as Deleted user.
  ///
  /// In en, this message translates to:
  /// **'Your profile, photo and device list are deleted.'**
  String get deleteAccountDeletedUser;

  /// Destructive button that opens the confirmation.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccountAction;

  /// Title of the confirmation Dialog (irreversible).
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountDialogTitle;

  /// Message of the confirmation Dialog.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get deleteAccountDialogMessage;

  /// Confirm action of the Dialog.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccountConfirm;

  /// Title while the consequences load.
  ///
  /// In en, this message translates to:
  /// **'Checking your account'**
  String get deleteAccountLoadingTitle;

  /// Title of the error state.
  ///
  /// In en, this message translates to:
  /// **'Could not load the details'**
  String get deleteAccountErrorTitle;

  /// Title of the data export screen.
  ///
  /// In en, this message translates to:
  /// **'Download my data'**
  String get dataExportTitle;

  /// Introduction of the data export screen.
  ///
  /// In en, this message translates to:
  /// **'You can get a copy of your data. It is prepared as a file, which can take a while.'**
  String get dataExportIntro;

  /// Status Preparing; {requested} is a date and time, {due} a date.
  ///
  /// In en, this message translates to:
  /// **'Preparing. Requested {requested}; it will be ready by {due} at the latest.'**
  String dataExportPreparing(String requested, String due);

  /// Status Ready; {expires} is a date and time.
  ///
  /// In en, this message translates to:
  /// **'Ready. You can download it until {expires}.'**
  String dataExportReady(String expires);

  /// Status Expired.
  ///
  /// In en, this message translates to:
  /// **'The link has expired. You can request a new copy.'**
  String get dataExportExpired;

  /// Shown when no app opened the download link.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the download link. Try again.'**
  String get dataExportLinkNotOpened;

  /// Shown while a new request is not possible yet (24 h).
  ///
  /// In en, this message translates to:
  /// **'You can request again after {when}.'**
  String dataExportNextRequest(String when);

  /// Button that requests the export.
  ///
  /// In en, this message translates to:
  /// **'Request a copy'**
  String get dataExportRequest;

  /// Button that requests a new export after the old one expired.
  ///
  /// In en, this message translates to:
  /// **'Request a new copy'**
  String get dataExportRequestNew;

  /// Button that reads the status again.
  ///
  /// In en, this message translates to:
  /// **'Refresh status'**
  String get dataExportRefresh;

  /// Button that opens the download link.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get dataExportDownload;

  /// Title while the status loads.
  ///
  /// In en, this message translates to:
  /// **'Checking your data copy'**
  String get dataExportLoadingTitle;

  /// Title of the error state.
  ///
  /// In en, this message translates to:
  /// **'Could not load the status'**
  String get dataExportErrorTitle;

  /// Cancel button of the profile editor app bar.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get profileEditorCancel;

  /// Save button of the profile editor app bar and close button of the pickers.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get profileEditorDone;

  /// Header of the list of the export contents.
  ///
  /// In en, this message translates to:
  /// **'What will be in the file'**
  String get dataExportContentsHeader;

  /// Export contents row.
  ///
  /// In en, this message translates to:
  /// **'Profile and account details'**
  String get dataExportContentProfile;

  /// Footer of the export contents list.
  ///
  /// In en, this message translates to:
  /// **'The file will not contain other people\'s data.'**
  String get dataExportContentsFooter;

  /// Title of the guest wall of the profile tab.
  ///
  /// In en, this message translates to:
  /// **'Create your profile'**
  String get profileWallTitle;

  /// Description under the title of the guest wall of the profile tab.
  ///
  /// In en, this message translates to:
  /// **'With a profile you can personalize the app and manage your data.'**
  String get profileWallDescription;

  /// What an account unlocks: a benefit row of the guest wall of the profile tab.
  ///
  /// In en, this message translates to:
  /// **'A profile with your name and photo'**
  String get profileWallBenefitProfile;

  /// What an account unlocks: a benefit row of the guest wall of the profile tab.
  ///
  /// In en, this message translates to:
  /// **'Settings, consents and data'**
  String get profileWallBenefitSettings;

  /// No description provided for @appVersionWithBuild.
  ///
  /// In en, this message translates to:
  /// **'Version {version} ({buildNumber})'**
  String appVersionWithBuild(String version, String buildNumber);

  /// No description provided for @appNameValue.
  ///
  /// In en, this message translates to:
  /// **'App: {appName}'**
  String appNameValue(String appName);

  /// No description provided for @appPackageNameValue.
  ///
  /// In en, this message translates to:
  /// **'Package: {packageName}'**
  String appPackageNameValue(String packageName);

  /// No description provided for @appBuildNumberValue.
  ///
  /// In en, this message translates to:
  /// **'Build number: {buildNumber}'**
  String appBuildNumberValue(String buildNumber);

  /// No description provided for @profileSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get profileSettings;

  /// No description provided for @accountEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get accountEditProfile;

  /// No description provided for @accountChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get accountChangePassword;

  /// No description provided for @accountSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get accountSignOut;

  /// No description provided for @accountSignOutDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get accountSignOutDialogTitle;

  /// No description provided for @accountSignOutDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'You will need to sign in again to use your account.'**
  String get accountSignOutDialogMessage;

  /// No description provided for @photoFromLibrary.
  ///
  /// In en, this message translates to:
  /// **'Choose from library'**
  String get photoFromLibrary;

  /// No description provided for @photoFromCamera.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get photoFromCamera;

  /// Read aloud by screen readers while a photo uploads.
  ///
  /// In en, this message translates to:
  /// **'Uploading photo, {percent}%'**
  String photoUploading(int percent);

  /// The neutral message of a blocked or restricted account.
  ///
  /// In en, this message translates to:
  /// **'Access to this account is limited for now.'**
  String get accountRestrictedMessage;

  /// Shown only when the app has a support contact.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get accountRestrictedContactSupport;

  /// No description provided for @accountRestrictedContactFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the contact. Try again later.'**
  String get accountRestrictedContactFailed;

  /// No description provided for @sessionsPlatformOther.
  ///
  /// In en, this message translates to:
  /// **'Other device'**
  String get sessionsPlatformOther;

  /// A session row title: the device label, then the platform.
  ///
  /// In en, this message translates to:
  /// **'{label} · {platform}'**
  String sessionsDeviceTitle(String label, String platform);

  /// Between the details of a session row: this device, the app version, the last activity.
  ///
  /// In en, this message translates to:
  /// **' · '**
  String get sessionsDetailsSeparator;

  /// No description provided for @sessionExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired'**
  String get sessionExpiredTitle;

  /// No description provided for @sessionExpiredDescription.
  ///
  /// In en, this message translates to:
  /// **'Sign in again to continue where you left off.'**
  String get sessionExpiredDescription;

  /// No description provided for @sessionExpiredSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get sessionExpiredSignIn;

  /// No description provided for @sessionExpiredNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get sessionExpiredNotNow;

  /// No description provided for @sessionRevokedTitle.
  ///
  /// In en, this message translates to:
  /// **'You were signed out'**
  String get sessionRevokedTitle;

  /// No description provided for @sessionRevokedDescription.
  ///
  /// In en, this message translates to:
  /// **'Sign in again to continue.'**
  String get sessionRevokedDescription;

  /// No description provided for @sessionRevokedOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get sessionRevokedOk;
}

class _ClientProfileLocalizationsDelegate
    extends LocalizationsDelegate<ClientProfileLocalizations> {
  const _ClientProfileLocalizationsDelegate();

  @override
  Future<ClientProfileLocalizations> load(Locale locale) {
    return SynchronousFuture<ClientProfileLocalizations>(
      lookupClientProfileLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'kk', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_ClientProfileLocalizationsDelegate old) => false;
}

ClientProfileLocalizations lookupClientProfileLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return ClientProfileLocalizationsEn();
    case 'kk':
      return ClientProfileLocalizationsKk();
    case 'ru':
      return ClientProfileLocalizationsRu();
  }

  throw FlutterError(
    'ClientProfileLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
