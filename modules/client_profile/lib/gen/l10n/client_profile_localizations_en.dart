// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_profile_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class ClientProfileLocalizationsEn extends ClientProfileLocalizations {
  ClientProfileLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get logout => 'Log out';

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
  String get profileEditLogout => 'Log out';

  @override
  String get profileEditTitle => 'Edit Profile';

  @override
  String get revokeSession => 'Revoke';

  @override
  String get revokeSessionDialogMessage =>
      'This device will need to sign in again.';

  @override
  String get revokeSessionDialogTitle => 'Revoke this session?';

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
  String get accountRestrictedBannedTitle => 'Your account is banned';

  @override
  String get accountRestrictedGenericReason =>
      'A moderator restricted your account.';

  @override
  String accountRestrictedUntil(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Suspended until $dateString';
  }

  @override
  String get accountRestrictedCheckAgain => 'Check again';

  @override
  String get accountRestrictedAppeal => 'Appeal';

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
  String get ownProfileEventsCreated => 'Events created';

  @override
  String get ownProfileEventsAttended => 'Events attended';

  @override
  String get ownProfileRateLabel => 'Attendance at your events';

  @override
  String get ownProfileRateNote => 'Shown after 3 events with attendance';

  @override
  String get ownProfileCancellationsLabel => 'Cancellations in 90 days';

  @override
  String ownProfileForceMajeureNote(int count) {
    return 'Force majeure: $count';
  }

  @override
  String ownProfilePercent(int value) {
    return '$value %';
  }

  @override
  String ownProfileMeta(String city, String months) {
    return '$city · $months';
  }

  @override
  String ownProfileMonthsOnPlatform(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months in the app',
      one: '$count month in the app',
      zero: 'Less than a month in the app',
    );
    return '$_temp0';
  }

  @override
  String get ownProfileCommercial => 'Commercial';

  @override
  String get ownProfileInterestsTitle => 'Interests';

  @override
  String get ownProfileLanguagesTitle => 'Languages';

  @override
  String get ownProfileLanguageRu => 'Russian';

  @override
  String get ownProfileLanguageKk => 'Kazakh';

  @override
  String get ownProfileLanguageEn => 'English';

  @override
  String get ownProfileLanguageOther => 'Other';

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
  String get ownReliabilityTitle => 'Your reliability';

  @override
  String get ownReliabilityPending =>
      'Shown after 5 confirmations. Only you see this.';

  @override
  String ownReliabilityBasedOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Based on $count confirmed events',
      one: 'Based on $count confirmed event',
    );
    return '$_temp0. Only you see this.';
  }

  @override
  String ownReliabilityRestrictedSince(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Restriction since $dateString';
  }

  @override
  String get ownReliabilityAppeal => 'Appeal';

  @override
  String get ownReliabilityAppealUnderReview => 'Your appeal is under review';

  @override
  String get ownReliabilityAppealUpheld => 'Appeal upheld';

  @override
  String get ownReliabilityAppealRejected => 'Appeal rejected';

  @override
  String get ownProfileValueUnavailable => '—';

  @override
  String get ownProfileEdit => 'Edit';

  @override
  String get publicProfileRateLabel => 'Attendance at hosted events';

  @override
  String get publicProfileLoadingTitle => 'Loading the profile';

  @override
  String get publicProfileLoadingDescription => 'Just a moment.';

  @override
  String get publicProfileErrorTitle => 'Could not load the profile';

  @override
  String get publicProfileUnavailableTitle => 'Profile not available';

  @override
  String get publicProfileUnavailableDescription =>
      'You cannot view this profile.';

  @override
  String get publicProfileDeletedTitle => 'Deleted user';

  @override
  String get publicProfileDeletedDescription =>
      'This account has been deleted.';

  @override
  String get publicProfileBack => 'Back';

  @override
  String get profileEditorSave => 'Save';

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
      'This name is not allowed by the Community Rules. Choose another one.';

  @override
  String get profileEditorInterestsTitle => 'Interests';

  @override
  String get profileEditorLanguagesTitle => 'Languages you speak';

  @override
  String get profileEditorCityLabel => 'City';

  @override
  String get profileEditorCatalogInvalid =>
      'Some options have changed. Check your choices and save again.';

  @override
  String get photoSheetAvatarTitle => 'Profile photo';

  @override
  String get photoSheetCoverTitle => 'Cover';

  @override
  String get photoChange => 'Change photo';

  @override
  String get photoDescribe => 'Photo description';

  @override
  String get photoRemove => 'Remove photo';

  @override
  String get coverAdd => 'Add cover';

  @override
  String get coverChange => 'Change cover';

  @override
  String get coverDescribe => 'Cover description';

  @override
  String get coverRemove => 'Remove cover';

  @override
  String get photoEditorTitle => 'Crop photo';

  @override
  String get photoUpdated => 'Photo updated';

  @override
  String get photoRemoved => 'Photo removed';

  @override
  String get photoUndo => 'Undo';

  @override
  String get photoDescriptionLabel => 'Description';

  @override
  String photoDescriptionHelper(int max) {
    return 'Up to $max characters. Screen readers read it aloud.';
  }

  @override
  String get photoDescriptionSave => 'Save';

  @override
  String get photoDescriptionSaved => 'Description saved';

  @override
  String get photoErrorTooLarge =>
      'The photo is larger than 10 MB. Choose a smaller one.';

  @override
  String get photoErrorFormat => 'Use a JPEG, PNG or HEIC photo.';

  @override
  String get photoAccessTitle => 'Allow access to your photos';

  @override
  String get photoAccessDescription =>
      'The app needs access to your photo library to set a photo. Your profile has not changed.';

  @override
  String get photoAccessOpenSettings => 'Open settings';

  @override
  String get sessionsThisDevice => 'This device';

  @override
  String get sessionsPlatformIos => 'iOS';

  @override
  String get sessionsPlatformAndroid => 'Android';

  @override
  String get sessionsPlatformWeb => 'Web';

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
  String deleteAccountEvents(int events, int participants) {
    String _temp0 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other:
          'Your $events upcoming events will be cancelled and their participants ($participants) notified.',
      one:
          'Your $events upcoming event will be cancelled and its participants ($participants) notified.',
      zero: 'You have no upcoming events to cancel.',
    );
    return '$_temp0';
  }

  @override
  String deleteAccountJoins(int joins, int waitlist) {
    String _temp0 = intl.Intl.pluralLogic(
      joins,
      locale: localeName,
      other: '$joins events you joined will be removed from your plans.',
      one: '$joins event you joined will be removed from your plans.',
      zero: 'You have no joined events.',
    );
    String _temp1 = intl.Intl.pluralLogic(
      waitlist,
      locale: localeName,
      other: 'You will also leave $waitlist waitlists.',
      one: 'You will also leave $waitlist waitlist.',
      zero: '',
    );
    return '$_temp0 $_temp1';
  }

  @override
  String deleteAccountErasure(int days) {
    return 'Your personal data is erased within $days working days at the latest. You are signed out at once and cannot sign in again.';
  }

  @override
  String get deleteAccountDeletedUser =>
      'Other people will see your profile as \"Deleted user\".';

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
      'You can get a copy of your data: profile, consents, events you organized and joined, attendance, your messages and reports you filed. It is prepared as a file, usually within a day and at the latest in 15 working days.';

  @override
  String dataExportPreparing(String requested, String due) {
    return 'Preparing. Requested $requested; it will be ready by $due at the latest.';
  }

  @override
  String dataExportReady(String expires) {
    return 'Ready. The link in the app works until $expires.';
  }

  @override
  String get dataExportExpired =>
      'The link has expired. You can request a new copy.';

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
  String get commercialTitle => 'I organize commercially';

  @override
  String get commercialDescription =>
      'Turn this on if you charge participants for your events outside the app: trainers, clubs, venues and guides. It is mandatory then. Your profile and event cards show \"Commercial\"; the label is your own declaration.';

  @override
  String get commercialSetByModerator =>
      'A moderator set the Commercial label on your profile, so you cannot turn it off.';

  @override
  String get myRequestsTitle => 'My requests';

  @override
  String get requestsChipActive => 'Active';

  @override
  String get requestsChipCompleted => 'Completed';

  @override
  String get requestsEmptyActiveTitle => 'No active requests';

  @override
  String get requestsEmptyCompletedTitle => 'No completed requests';

  @override
  String get requestsEmptyDescription =>
      'Appeals, join requests, data exports and reports you file will appear here.';

  @override
  String get requestsOfflineNote =>
      'No connection. Showing the last loaded list.';

  @override
  String get requestsOfflineTitle => 'No connection';

  @override
  String get requestsErrorTitle => 'Could not load your requests';

  @override
  String get requestsLoadingTitle => 'Loading your requests';

  @override
  String requestRowSubtitle(String subject, String date) {
    return '$subject · $date';
  }

  @override
  String get requestTypeAppeal => 'Appeal';

  @override
  String get requestTypeJoinRequest => 'Join request';

  @override
  String get requestTypeExport => 'Data export';

  @override
  String get requestTypeReport => 'Report';

  @override
  String get requestTypeModerationDecision => 'Moderation decision';

  @override
  String get requestTypeOther => 'Request';

  @override
  String get requestStatusPending => 'Waiting for the organizer';

  @override
  String get requestStatusApproved => 'Approved';

  @override
  String get requestStatusApprovedWaitlisted => 'Approved, on the waitlist';

  @override
  String get requestStatusDeclined => 'Declined';

  @override
  String get requestStatusExpired => 'Expired';

  @override
  String get requestStatusCancelled => 'Cancelled';

  @override
  String get requestStatusUnderReview => 'Under review';

  @override
  String get requestStatusUpheld => 'Upheld';

  @override
  String get requestStatusRejected => 'Rejected';

  @override
  String get requestStatusResolved => 'Resolved';

  @override
  String get requestStatusReceived => 'Received';

  @override
  String get requestStatusInReview => 'In review';

  @override
  String get requestStatusAnswered => 'Answered';

  @override
  String get requestStatusClosed => 'Closed';

  @override
  String get requestStatusPreparing => 'Preparing';

  @override
  String get requestStatusReady => 'Ready';

  @override
  String get requestStatusApplied => 'Applied';

  @override
  String get requestStatusAppealed => 'Appealed';

  @override
  String get requestStatusLifted => 'Lifted';

  @override
  String get requestStatusOther => 'Updated';

  @override
  String get requestDetailTitle => 'Request';

  @override
  String get requestDetailTimeline => 'Status';

  @override
  String get requestDetailReason => 'Reason';

  @override
  String get requestDetailReplyActionTaken => 'Action was taken.';

  @override
  String get requestDetailReplyNoViolation => 'No violation was found.';

  @override
  String requestDetailDeadline(String date) {
    return 'Reply by $date';
  }

  @override
  String requestDetailActionUntil(String date) {
    return 'Available until $date';
  }

  @override
  String get requestDetailNotFound => 'This request no longer exists.';

  @override
  String get requestDetailActionFailed => 'The action did not work. Try again.';

  @override
  String get publicProfileReport => 'Report';

  @override
  String publicProfileBlock(String name) {
    return 'Block $name';
  }

  @override
  String get profileEditorCancel => 'Cancel';

  @override
  String get profileEditorDone => 'Done';

  @override
  String get profileEditorAdd => 'Add';

  @override
  String get myRequestsIntro =>
      'Everything waiting for an answer: appeals, join requests, data exports and complaints.';

  @override
  String get dataExportContentsHeader => 'What will be in the file';

  @override
  String get dataExportContentProfile => 'Profile and consents';

  @override
  String get dataExportContentEvents => 'Events';

  @override
  String get dataExportContentMessages => 'Your messages';

  @override
  String get dataExportContentReports => 'Your reports';

  @override
  String get dataExportContentsFooter =>
      'The file will not contain other people\'s data.';

  @override
  String get profileWallTitle => 'Create your profile';

  @override
  String get profileWallDescription =>
      'With a profile you can join meetups and host your own.';

  @override
  String get profileWallBenefitProfile =>
      'A profile with a cover and interests';

  @override
  String get profileWallBenefitEvents => 'Creating your own meetups';

  @override
  String get profileWallBenefitSettings => 'Settings, consents and data';

  @override
  String get otherProfileWallTitle => 'Register to open the profile';

  @override
  String get otherProfileWallDescription =>
      'Profiles are visible only to registered users. Registration takes a couple of minutes.';

  @override
  String get otherProfileWallBenefitProfiles => 'Organizer profiles and stats';

  @override
  String get otherProfileWallBenefitJoin => 'Joining meetups and the waitlist';

  @override
  String get otherProfileWallBenefitChats => 'Meetup chats and reminders';

  @override
  String get requestWallTitle => 'Register to open your request';

  @override
  String get requestWallDescription =>
      'Your requests are visible only to you after you sign in. Registration takes a couple of minutes.';

  @override
  String get requestActionDownload => 'Download';

  @override
  String get requestActionCancelRequest => 'Cancel request';

  @override
  String get requestActionOpenReply => 'Open reply';

  @override
  String get requestActionAppeal => 'Appeal';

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
  String get commercialScreenTitle => 'Commercial activity';

  @override
  String get requestTargetEvent => 'Event';

  @override
  String get requestTargetUser => 'User';

  @override
  String get requestTargetAvatar => 'Profile photo';

  @override
  String get requestTargetCoverPhoto => 'Event cover';

  @override
  String get requestTargetMessage => 'Message';

  @override
  String get requestTargetInvitation => 'Invitation';

  @override
  String get requestTargetPlatform => 'The app';

  @override
  String get requestTargetPhoto => 'Photo';
}
