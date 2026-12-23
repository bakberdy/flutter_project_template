// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_profile_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class ClientProfileLocalizationsEn extends ClientProfileLocalizations {
  ClientProfileLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get dismiss => 'Dismiss';

  @override
  String get profileEditDiscardChanges => 'Discard changes';

  @override
  String get profileEditDiscardChangesMessage =>
      'Your profile changes have not been saved.';

  @override
  String get profileEditDiscardChangesTitle => 'Leave without saving?';

  @override
  String get profileEditTitle => 'Edit Profile';

  @override
  String get revokeSession => 'End session';

  @override
  String get revokeSessionDialogMessage =>
      'That device will need to sign in again.';

  @override
  String get revokeSessionDialogTitle => 'End this session?';

  @override
  String get sessionsRetry => 'Try again';

  @override
  String sessionsSessionLastActive(String formatted) {
    return 'Last active: $formatted';
  }

  @override
  String get sessionsTitle => 'Devices';

  @override
  String get accountRestrictedSuspendedTitle => 'Your account is suspended';

  @override
  String get accountRestrictedBannedTitle => 'Your account is blocked';

  @override
  String accountRestrictedUntil(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Suspended until $dateString';
  }

  @override
  String get accountRestrictedCheckAgain => 'Check again';

  @override
  String get accountRestrictedSignOut => 'Sign out';

  @override
  String get userDeletionRequestedTitle => 'Account deletion is pending';

  @override
  String get userDeletionRequestedMessage =>
      'This account is scheduled for deletion, so you cannot sign in.';

  @override
  String userDeletionRequestedDueOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'It will be deleted on $dateString.';
  }

  @override
  String get userDeletionBackToApp => 'Back to the app';

  @override
  String get userDeletionSignOut => 'Sign out';

  @override
  String get userDeletedTitle => 'Your account has been deleted';

  @override
  String get userDeletedMessage =>
      'This account has been permanently deleted. Sign in with another account to continue.';

  @override
  String get ownProfileLoadingTitle => 'Loading your profile';

  @override
  String get ownProfileLoadingDescription => 'Just a moment.';

  @override
  String get ownProfileErrorTitle => 'Could not load your profile';

  @override
  String get ownProfileOfflineTitle => 'No connection';

  @override
  String get ownProfileOfflineDescription =>
      'Connect to the internet and try again.';

  @override
  String get ownProfileRetry => 'Try again';

  @override
  String get profileEditorSaved => 'Saved';

  @override
  String get profileEditorNameLabel => 'Name';

  @override
  String profileEditorNameHelper(int min, int max) {
    return '$min–$max characters';
  }

  @override
  String profileEditorNameTooShort(int min) {
    return 'The name must be at least $min characters';
  }

  @override
  String profileEditorNameTooLong(int max) {
    return 'The name must be at most $max characters';
  }

  @override
  String profileEditorNameInvalid(int min, int max) {
    return 'The name must be $min–$max characters';
  }

  @override
  String get profileEditorNameNotAllowed =>
      'This name cannot be used. Choose another one.';

  @override
  String get photoSheetAvatarTitle => 'Profile photo';

  @override
  String get photoChange => 'Change photo';

  @override
  String get photoRemove => 'Remove photo';

  @override
  String get photoEditorTitle => 'Crop photo';

  @override
  String get photoUpdated => 'Photo updated';

  @override
  String get photoRemoved => 'Photo removed';

  @override
  String get photoErrorTooLarge =>
      'The photo is larger than 10 MB. Choose a smaller one.';

  @override
  String get photoErrorFormat => 'Use a JPEG, PNG or HEIC photo.';

  @override
  String get photoAccessTitle => 'Allow access';

  @override
  String get photoAccessDescription =>
      'The app needs access to your photos or camera to set a profile photo. Your profile has not changed.';

  @override
  String get photoAccessSettingsNotOpened =>
      'Couldn\'t open the settings. Open them on your device yourself.';

  @override
  String get photoAccessOpenSettings => 'Open settings';

  @override
  String get sessionsThisDevice => 'This device';

  @override
  String get sessionsPlatformIos => 'iOS';

  @override
  String get sessionsPlatformAndroid => 'Android';

  @override
  String get sessionsOthersEmptyTitle => 'No other devices';

  @override
  String get sessionsOthersEmptyDescription =>
      'You are signed in only on this device.';

  @override
  String get revokeOthers => 'Sign out all other devices';

  @override
  String get revokeOthersDialogTitle => 'Sign out all other devices?';

  @override
  String get revokeOthersDialogMessage =>
      'Every other device will need to sign in again. You stay signed in here.';

  @override
  String get revokeCurrentDialogTitle => 'Sign out of this device?';

  @override
  String get revokeCurrentDialogMessage =>
      'You will need to sign in again on this device.';

  @override
  String get sessionsOfflineTitle => 'No connection';

  @override
  String get sessionsErrorTitle => 'Could not load your devices';

  @override
  String get deleteAccountTitle => 'Delete account';

  @override
  String get deleteAccountHeadline => 'Delete your account?';

  @override
  String get deleteAccountIntro =>
      'Before you continue, here is what will happen:';

  @override
  String deleteAccountErasure(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Your personal data is erased within $_temp0 at the latest. You are signed out at once and cannot sign in again.';
  }

  @override
  String get deleteAccountDeletedUser =>
      'Your profile, photo and device list are deleted.';

  @override
  String get deleteAccountAction => 'Delete account';

  @override
  String get deleteAccountDialogTitle => 'Delete your account?';

  @override
  String get deleteAccountDialogMessage => 'This cannot be undone.';

  @override
  String get deleteAccountConfirm => 'Delete account';

  @override
  String get deleteAccountLoadingTitle => 'Checking your account';

  @override
  String get deleteAccountErrorTitle => 'Could not load the details';

  @override
  String get dataExportTitle => 'Download my data';

  @override
  String get dataExportIntro =>
      'You can get a copy of your data. It is prepared as a file, which can take a while.';

  @override
  String dataExportPreparing(String requested, String due) {
    return 'Preparing. Requested $requested; it will be ready by $due at the latest.';
  }

  @override
  String dataExportReady(String expires) {
    return 'Ready. You can download it until $expires.';
  }

  @override
  String get dataExportExpired =>
      'The link has expired. You can request a new copy.';

  @override
  String get dataExportLinkNotOpened =>
      'Couldn\'t open the download link. Try again.';

  @override
  String dataExportNextRequest(String when) {
    return 'You can request again after $when.';
  }

  @override
  String get dataExportRequest => 'Request a copy';

  @override
  String get dataExportRequestNew => 'Request a new copy';

  @override
  String get dataExportRefresh => 'Refresh status';

  @override
  String get dataExportDownload => 'Download';

  @override
  String get dataExportLoadingTitle => 'Checking your data copy';

  @override
  String get dataExportErrorTitle => 'Could not load the status';

  @override
  String get profileEditorCancel => 'Cancel';

  @override
  String get profileEditorDone => 'Done';

  @override
  String get dataExportContentsHeader => 'What will be in the file';

  @override
  String get dataExportContentProfile => 'Profile and account details';

  @override
  String get dataExportContentsFooter =>
      'The file will not contain other people\'s data.';

  @override
  String get profileWallTitle => 'Create your profile';

  @override
  String get profileWallDescription =>
      'With a profile you can personalize the app and manage your data.';

  @override
  String get profileWallBenefitProfile => 'A profile with your name and photo';

  @override
  String get profileWallBenefitSettings => 'Settings, consents and data';

  @override
  String appVersionWithBuild(String version, String buildNumber) {
    return 'Version $version ($buildNumber)';
  }

  @override
  String appNameValue(String appName) {
    return 'App: $appName';
  }

  @override
  String appPackageNameValue(String packageName) {
    return 'Package: $packageName';
  }

  @override
  String appBuildNumberValue(String buildNumber) {
    return 'Build number: $buildNumber';
  }

  @override
  String get profileSettings => 'Settings';

  @override
  String get accountEditProfile => 'Edit profile';

  @override
  String get accountChangePassword => 'Change password';

  @override
  String get accountSignOut => 'Sign out';

  @override
  String get accountSignOutDialogTitle => 'Sign out?';

  @override
  String get accountSignOutDialogMessage =>
      'You will need to sign in again to use your account.';

  @override
  String get photoFromLibrary => 'Choose from library';

  @override
  String get photoFromCamera => 'Take a photo';

  @override
  String photoUploading(int percent) {
    return 'Uploading photo, $percent%';
  }

  @override
  String get accountRestrictedMessage =>
      'Access to this account is limited for now.';

  @override
  String get accountRestrictedContactSupport => 'Contact support';

  @override
  String get accountRestrictedContactFailed =>
      'Could not open the contact. Try again later.';

  @override
  String get sessionsPlatformOther => 'Other device';

  @override
  String sessionsDeviceTitle(String label, String platform) {
    return '$label · $platform';
  }

  @override
  String get sessionsDetailsSeparator => ' · ';

  @override
  String get sessionExpiredTitle => 'Your session has expired';

  @override
  String get sessionExpiredDescription =>
      'Sign in again to continue where you left off.';

  @override
  String get sessionExpiredSignIn => 'Sign in';

  @override
  String get sessionExpiredNotNow => 'Not now';

  @override
  String get sessionRevokedTitle => 'You were signed out';

  @override
  String get sessionRevokedDescription => 'Sign in again to continue.';

  @override
  String get sessionRevokedOk => 'OK';
}
