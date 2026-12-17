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

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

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

  /// No description provided for @profileEditLogout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get profileEditLogout;

  /// No description provided for @profileEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get profileEditTitle;

  /// No description provided for @revokeSession.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get revokeSession;

  /// No description provided for @revokeSessionDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'This device will need to sign in again.'**
  String get revokeSessionDialogMessage;

  /// No description provided for @revokeSessionDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Revoke this session?'**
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
  /// **'Your account is banned'**
  String get accountRestrictedBannedTitle;

  /// No description provided for @accountRestrictedGenericReason.
  ///
  /// In en, this message translates to:
  /// **'A moderator restricted your account.'**
  String get accountRestrictedGenericReason;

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

  /// No description provided for @accountRestrictedAppeal.
  ///
  /// In en, this message translates to:
  /// **'Appeal'**
  String get accountRestrictedAppeal;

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

  /// Stat tile label of the own profile: events the person created (BRQ-02 S1.1). Gender-neutral.
  ///
  /// In en, this message translates to:
  /// **'Events created'**
  String get ownProfileEventsCreated;

  /// Stat tile label of the own profile: events the person attended (BRQ-02 R15).
  ///
  /// In en, this message translates to:
  /// **'Events attended'**
  String get ownProfileEventsAttended;

  /// Label of the attendance-rate tile of the organizer reputation (BRQ-02 S2.1).
  ///
  /// In en, this message translates to:
  /// **'Attendance at your events'**
  String get ownProfileRateLabel;

  /// Note under the dash of the attendance-rate tile before 3 recorded events (BRQ-02 R3, AC3).
  ///
  /// In en, this message translates to:
  /// **'Shown after 3 events with attendance'**
  String get ownProfileRateNote;

  /// Label of the cancellations tile: cancellations in the last 90 days (BRQ-02 S2.1).
  ///
  /// In en, this message translates to:
  /// **'Cancellations in 90 days'**
  String get ownProfileCancellationsLabel;

  /// Note of the cancellations tile: force majeure cancellations, shown separately (BRQ-02 S2.1).
  ///
  /// In en, this message translates to:
  /// **'Force majeure: {count}'**
  String ownProfileForceMajeureNote(int count);

  /// A whole percent, with a space before the sign.
  ///
  /// In en, this message translates to:
  /// **'{value} %'**
  String ownProfilePercent(int value);

  /// City and time on the platform under the name in the own profile header.
  ///
  /// In en, this message translates to:
  /// **'{city} · {months}'**
  String ownProfileMeta(String city, String months);

  /// Time on the platform in months (BRQ-02 S1.1).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Less than a month in the app} one{{count} month in the app} other{{count} months in the app}}'**
  String ownProfileMonthsOnPlatform(int count);

  /// Status label next to the name of a Commercial profile (BRQ-02 R9).
  ///
  /// In en, this message translates to:
  /// **'Commercial'**
  String get ownProfileCommercial;

  /// Section title of the interests of the own profile.
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get ownProfileInterestsTitle;

  /// Section title of the spoken languages of the own profile.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get ownProfileLanguagesTitle;

  /// Name of the Russian language.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get ownProfileLanguageRu;

  /// Name of the Kazakh language.
  ///
  /// In en, this message translates to:
  /// **'Kazakh'**
  String get ownProfileLanguageKk;

  /// Name of the English language.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get ownProfileLanguageEn;

  /// Name of a spoken language that is none of Russian, Kazakh, English.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get ownProfileLanguageOther;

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

  /// Title of the private reliability card, shown only on the own profile (BRQ-02 S3).
  ///
  /// In en, this message translates to:
  /// **'Your reliability'**
  String get ownReliabilityTitle;

  /// Note of the reliability card while there is no value yet (BRQ-02 R4): it appears after 5 confirmations.
  ///
  /// In en, this message translates to:
  /// **'Shown after 5 confirmations. Only you see this.'**
  String get ownReliabilityPending;

  /// Description of the reliability card: how many confirmed events it is based on, and that only the owner sees it.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Based on {count} confirmed event} other{Based on {count} confirmed events}}. Only you see this.'**
  String ownReliabilityBasedOn(int count);

  /// Line of the restricted reliability card: when the restriction started (BRQ-02 S3.3).
  ///
  /// In en, this message translates to:
  /// **'Restriction since {date}'**
  String ownReliabilityRestrictedSince(DateTime date);

  /// Action of the restricted reliability card: appeal the restriction (BRQ-02 S3.4).
  ///
  /// In en, this message translates to:
  /// **'Appeal'**
  String get ownReliabilityAppeal;

  /// Status line of the restricted reliability card: the appeal is being reviewed.
  ///
  /// In en, this message translates to:
  /// **'Your appeal is under review'**
  String get ownReliabilityAppealUnderReview;

  /// Status line of the restricted reliability card: the appeal was upheld.
  ///
  /// In en, this message translates to:
  /// **'Appeal upheld'**
  String get ownReliabilityAppealUpheld;

  /// Status line of the restricted reliability card: the appeal was rejected.
  ///
  /// In en, this message translates to:
  /// **'Appeal rejected'**
  String get ownReliabilityAppealRejected;

  /// Value shown instead of a number that does not exist yet: a dash, the same in every language.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get ownProfileValueUnavailable;

  /// Edit action of the own profile header; opens the profile editor.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get ownProfileEdit;

  /// Label of the attendance-rate tile on someone else's profile (BRQ-02 S2.1). Gender-neutral.
  ///
  /// In en, this message translates to:
  /// **'Attendance at hosted events'**
  String get publicProfileRateLabel;

  /// Title of the loading state of someone else's profile.
  ///
  /// In en, this message translates to:
  /// **'Loading the profile'**
  String get publicProfileLoadingTitle;

  /// Description of the loading state of someone else's profile.
  ///
  /// In en, this message translates to:
  /// **'Just a moment.'**
  String get publicProfileLoadingDescription;

  /// Title of the error state of someone else's profile.
  ///
  /// In en, this message translates to:
  /// **'Could not load the profile'**
  String get publicProfileErrorTitle;

  /// Title when the owner blocked the viewer (BRQ-02 A1, AC2).
  ///
  /// In en, this message translates to:
  /// **'Profile not available'**
  String get publicProfileUnavailableTitle;

  /// Description when the owner blocked the viewer (BRQ-02 A1, AC2).
  ///
  /// In en, this message translates to:
  /// **'You cannot view this profile.'**
  String get publicProfileUnavailableDescription;

  /// Title for a deleted or deletion-pending account (BRQ-02 A2).
  ///
  /// In en, this message translates to:
  /// **'Deleted user'**
  String get publicProfileDeletedTitle;

  /// Description for a deleted or deletion-pending account (BRQ-02 A2).
  ///
  /// In en, this message translates to:
  /// **'This account has been deleted.'**
  String get publicProfileDeletedDescription;

  /// Action of the unavailable and deleted states of someone else's profile: leave the screen.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get publicProfileBack;

  /// Profile editor button label.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get profileEditorSave;

  /// Snackbar after the profile changes were saved (BRQ-02 S4.1).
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
  /// **'This name is not allowed by the Community Rules. Choose another one.'**
  String get profileEditorNameNotAllowed;

  /// Section title of the interest chips in the editor.
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get profileEditorInterestsTitle;

  /// Section title of the language chips in the editor.
  ///
  /// In en, this message translates to:
  /// **'Languages you speak'**
  String get profileEditorLanguagesTitle;

  /// Label of the city field in the editor.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get profileEditorCityLabel;

  /// Error when an interest or city is no longer in the catalog.
  ///
  /// In en, this message translates to:
  /// **'Some options have changed. Check your choices and save again.'**
  String get profileEditorCatalogInvalid;

  /// Title of the action sheet of the avatar (BRQ-02 S9 step 1).
  ///
  /// In en, this message translates to:
  /// **'Profile photo'**
  String get photoSheetAvatarTitle;

  /// Title of the action sheet of the cover.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get photoSheetCoverTitle;

  /// Avatar action: pick a new photo.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get photoChange;

  /// Avatar action: edit the description read by screen readers.
  ///
  /// In en, this message translates to:
  /// **'Photo description'**
  String get photoDescribe;

  /// Avatar action: remove the photo.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get photoRemove;

  /// Cover action label on the profile when there is no cover.
  ///
  /// In en, this message translates to:
  /// **'Add cover'**
  String get coverAdd;

  /// Cover action: pick a new cover.
  ///
  /// In en, this message translates to:
  /// **'Change cover'**
  String get coverChange;

  /// Cover action: edit the description.
  ///
  /// In en, this message translates to:
  /// **'Cover description'**
  String get coverDescribe;

  /// Cover action: remove the cover.
  ///
  /// In en, this message translates to:
  /// **'Remove cover'**
  String get coverRemove;

  /// Title of the system crop editor.
  ///
  /// In en, this message translates to:
  /// **'Crop photo'**
  String get photoEditorTitle;

  /// Snackbar after a photo was uploaded (S9 step 3).
  ///
  /// In en, this message translates to:
  /// **'Photo updated'**
  String get photoUpdated;

  /// Snackbar after a photo was removed (S9 step 5).
  ///
  /// In en, this message translates to:
  /// **'Photo removed'**
  String get photoRemoved;

  /// Action of the removal Snackbar (A21).
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get photoUndo;

  /// Label of the description field.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get photoDescriptionLabel;

  /// Helper of the description field; {max} is the limit.
  ///
  /// In en, this message translates to:
  /// **'Up to {max} characters. Screen readers read it aloud.'**
  String photoDescriptionHelper(int max);

  /// Saves the description.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get photoDescriptionSave;

  /// Snackbar after the description was saved.
  ///
  /// In en, this message translates to:
  /// **'Description saved'**
  String get photoDescriptionSaved;

  /// Reason shown when the photo is over 10 MB (A14, A19).
  ///
  /// In en, this message translates to:
  /// **'The photo is larger than 10 MB. Choose a smaller one.'**
  String get photoErrorTooLarge;

  /// Reason shown for another format (A14, A19).
  ///
  /// In en, this message translates to:
  /// **'Use a JPEG, PNG or HEIC photo.'**
  String get photoErrorFormat;

  /// Title of the state shown when library access is denied (A20).
  ///
  /// In en, this message translates to:
  /// **'Allow access to your photos'**
  String get photoAccessTitle;

  /// Explanation of the denied-access state.
  ///
  /// In en, this message translates to:
  /// **'The app needs access to your photo library to set a photo. Your profile has not changed.'**
  String get photoAccessDescription;

  /// Opens the system settings of the app.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get photoAccessOpenSettings;

  /// Marks the current device in the devices list (BRQ-01 A19).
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

  /// Platform name in the devices list.
  ///
  /// In en, this message translates to:
  /// **'Web'**
  String get sessionsPlatformWeb;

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

  /// Consequence: future organized events (BRQ-02 S5 step 1).
  ///
  /// In en, this message translates to:
  /// **'{events, plural, =0{You have no upcoming events to cancel.} one{Your {events} upcoming event will be cancelled and its participants ({participants}) notified.} other{Your {events} upcoming events will be cancelled and their participants ({participants}) notified.}}'**
  String deleteAccountEvents(int events, int participants);

  /// Consequence: joins and waitlist entries.
  ///
  /// In en, this message translates to:
  /// **'{joins, plural, =0{You have no joined events.} one{{joins} event you joined will be removed from your plans.} other{{joins} events you joined will be removed from your plans.}} {waitlist, plural, =0{} one{You will also leave {waitlist} waitlist.} other{You will also leave {waitlist} waitlists.}}'**
  String deleteAccountJoins(int joins, int waitlist);

  /// Consequence: erasure within 15 working days (R7); {days} is the number of working days.
  ///
  /// In en, this message translates to:
  /// **'Your personal data is erased within {days} working days at the latest. You are signed out at once and cannot sign in again.'**
  String deleteAccountErasure(int days);

  /// Consequence: the profile shows as Deleted user.
  ///
  /// In en, this message translates to:
  /// **'Other people will see your profile as \"Deleted user\".'**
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

  /// Title of the data export screen (BRQ-02 S6).
  ///
  /// In en, this message translates to:
  /// **'Download my data'**
  String get dataExportTitle;

  /// Introduction of the data export screen (S6 steps 1–2).
  ///
  /// In en, this message translates to:
  /// **'You can get a copy of your data: profile, consents, events you organized and joined, attendance, your messages and reports you filed. It is prepared as a file, usually within a day and at the latest in 15 working days.'**
  String get dataExportIntro;

  /// Status Preparing; {requested} is a date and time, {due} a date.
  ///
  /// In en, this message translates to:
  /// **'Preparing. Requested {requested}; it will be ready by {due} at the latest.'**
  String dataExportPreparing(String requested, String due);

  /// Status Ready; {expires} is a date and time (7 days, S6 step 3).
  ///
  /// In en, this message translates to:
  /// **'Ready. The link in the app works until {expires}.'**
  String dataExportReady(String expires);

  /// Status Expired (A12).
  ///
  /// In en, this message translates to:
  /// **'The link has expired. You can request a new copy.'**
  String get dataExportExpired;

  /// Shown while a new request is not possible yet (24 h, R8).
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

  /// Switch that shows the Commercial label (BRQ-02 S7).
  ///
  /// In en, this message translates to:
  /// **'I organize commercially'**
  String get commercialTitle;

  /// Explains when the Commercial label is mandatory (R9); it never claims verification (R10).
  ///
  /// In en, this message translates to:
  /// **'Turn this on if you charge participants for your events outside the app: trainers, clubs, venues and guides. It is mandatory then. Your profile and event cards show \"Commercial\"; the label is your own declaration.'**
  String get commercialDescription;

  /// Shown when the label was set by a moderator; also the error COMMERCIAL_SET_BY_MODERATOR.
  ///
  /// In en, this message translates to:
  /// **'A moderator set the Commercial label on your profile, so you cannot turn it off.'**
  String get commercialSetByModerator;

  /// Title of the My requests screen and row (BRQ-02 S8).
  ///
  /// In en, this message translates to:
  /// **'My requests'**
  String get myRequestsTitle;

  /// Chip of the requests list: requests under review.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get requestsChipActive;

  /// Chip of the requests list: every other state.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get requestsChipCompleted;

  /// Empty state of the Active chip (A17).
  ///
  /// In en, this message translates to:
  /// **'No active requests'**
  String get requestsEmptyActiveTitle;

  /// Empty state of the Completed chip.
  ///
  /// In en, this message translates to:
  /// **'No completed requests'**
  String get requestsEmptyCompletedTitle;

  /// Description of the empty state.
  ///
  /// In en, this message translates to:
  /// **'Appeals, join requests, data exports and reports you file will appear here.'**
  String get requestsEmptyDescription;

  /// Note above the last loaded list when a reload fails (A17).
  ///
  /// In en, this message translates to:
  /// **'No connection. Showing the last loaded list.'**
  String get requestsOfflineNote;

  /// Title of the offline state without a loaded list.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get requestsOfflineTitle;

  /// Title of the error state.
  ///
  /// In en, this message translates to:
  /// **'Could not load your requests'**
  String get requestsErrorTitle;

  /// Title while the list loads.
  ///
  /// In en, this message translates to:
  /// **'Loading your requests'**
  String get requestsLoadingTitle;

  /// Subtitle of a request row: the subject and the date.
  ///
  /// In en, this message translates to:
  /// **'{subject} · {date}'**
  String requestRowSubtitle(String subject, String date);

  /// Request type.
  ///
  /// In en, this message translates to:
  /// **'Appeal'**
  String get requestTypeAppeal;

  /// Request type.
  ///
  /// In en, this message translates to:
  /// **'Join request'**
  String get requestTypeJoinRequest;

  /// Request type.
  ///
  /// In en, this message translates to:
  /// **'Data export'**
  String get requestTypeExport;

  /// Request type.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get requestTypeReport;

  /// Request type.
  ///
  /// In en, this message translates to:
  /// **'Moderation decision'**
  String get requestTypeModerationDecision;

  /// Request type this version does not know (S8 step 5).
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get requestTypeOther;

  /// Request status.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the organizer'**
  String get requestStatusPending;

  /// Request status.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get requestStatusApproved;

  /// Request status.
  ///
  /// In en, this message translates to:
  /// **'Approved, on the waitlist'**
  String get requestStatusApprovedWaitlisted;

  /// Request status.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get requestStatusDeclined;

  /// Request status.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get requestStatusExpired;

  /// Request status.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get requestStatusCancelled;

  /// Request status.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get requestStatusUnderReview;

  /// Request status.
  ///
  /// In en, this message translates to:
  /// **'Upheld'**
  String get requestStatusUpheld;

  /// Request status.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get requestStatusRejected;

  /// Request status.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get requestStatusResolved;

  /// Request status.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get requestStatusReceived;

  /// Request status.
  ///
  /// In en, this message translates to:
  /// **'In review'**
  String get requestStatusInReview;

  /// Request status.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get requestStatusAnswered;

  /// Request status.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get requestStatusClosed;

  /// Request status.
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get requestStatusPreparing;

  /// Request status.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get requestStatusReady;

  /// Request status.
  ///
  /// In en, this message translates to:
  /// **'Applied'**
  String get requestStatusApplied;

  /// Request status.
  ///
  /// In en, this message translates to:
  /// **'Appealed'**
  String get requestStatusAppealed;

  /// Request status.
  ///
  /// In en, this message translates to:
  /// **'Lifted'**
  String get requestStatusLifted;

  /// Request status this version does not know.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get requestStatusOther;

  /// Title of the request screen.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get requestDetailTitle;

  /// Heading of the status timeline.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get requestDetailTimeline;

  /// Heading of the reason of a decision or rejection.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get requestDetailReason;

  /// The only outcome a reporter sees about another user's sanction (BRQ-11 A8).
  ///
  /// In en, this message translates to:
  /// **'Action was taken.'**
  String get requestDetailReplyActionTaken;

  /// Outcome of a report.
  ///
  /// In en, this message translates to:
  /// **'No violation was found.'**
  String get requestDetailReplyNoViolation;

  /// Deadline of a request; {date} is a date.
  ///
  /// In en, this message translates to:
  /// **'Reply by {date}'**
  String requestDetailDeadline(String date);

  /// Hint under an action; {date} is a date.
  ///
  /// In en, this message translates to:
  /// **'Available until {date}'**
  String requestDetailActionUntil(String date);

  /// Shown when a request is gone and the list opens.
  ///
  /// In en, this message translates to:
  /// **'This request no longer exists.'**
  String get requestDetailNotFound;

  /// Shown when a request action fails.
  ///
  /// In en, this message translates to:
  /// **'The action did not work. Try again.'**
  String get requestDetailActionFailed;

  /// No description provided for @publicProfileReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get publicProfileReport;

  /// No description provided for @publicProfileBlock.
  ///
  /// In en, this message translates to:
  /// **'Block {name}'**
  String publicProfileBlock(String name);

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

  /// Chip that opens the interests and languages pickers.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get profileEditorAdd;

  /// Intro under the title of My requests (BRQ-02 S8).
  ///
  /// In en, this message translates to:
  /// **'Everything waiting for an answer: appeals, join requests, data exports and complaints.'**
  String get myRequestsIntro;

  /// Header of the list of the export contents (BRQ-02 S6 step 1).
  ///
  /// In en, this message translates to:
  /// **'What will be in the file'**
  String get dataExportContentsHeader;

  /// Export contents row.
  ///
  /// In en, this message translates to:
  /// **'Profile and consents'**
  String get dataExportContentProfile;

  /// Export contents row: organized and joined events and attendance.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get dataExportContentEvents;

  /// Export contents row.
  ///
  /// In en, this message translates to:
  /// **'Your messages'**
  String get dataExportContentMessages;

  /// Export contents row.
  ///
  /// In en, this message translates to:
  /// **'Your reports'**
  String get dataExportContentReports;

  /// Footer of the export contents list (BRQ-02 R8, AC10).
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
  /// **'With a profile you can join meetups and host your own.'**
  String get profileWallDescription;

  /// What an account unlocks: a benefit row of the guest wall of the profile tab.
  ///
  /// In en, this message translates to:
  /// **'A profile with a cover and interests'**
  String get profileWallBenefitProfile;

  /// What an account unlocks: a benefit row of the guest wall of the profile tab.
  ///
  /// In en, this message translates to:
  /// **'Creating your own meetups'**
  String get profileWallBenefitEvents;

  /// What an account unlocks: a benefit row of the guest wall of the profile tab.
  ///
  /// In en, this message translates to:
  /// **'Settings, consents and data'**
  String get profileWallBenefitSettings;

  /// Title of the registration wall a guest sees when opening someone else's profile (BRQ-01 S11, AC20).
  ///
  /// In en, this message translates to:
  /// **'Register to open the profile'**
  String get otherProfileWallTitle;

  /// No description provided for @otherProfileWallDescription.
  ///
  /// In en, this message translates to:
  /// **'Profiles are visible only to registered users. Registration takes a couple of minutes.'**
  String get otherProfileWallDescription;

  /// No description provided for @otherProfileWallBenefitProfiles.
  ///
  /// In en, this message translates to:
  /// **'Organizer profiles and stats'**
  String get otherProfileWallBenefitProfiles;

  /// No description provided for @otherProfileWallBenefitJoin.
  ///
  /// In en, this message translates to:
  /// **'Joining meetups and the waitlist'**
  String get otherProfileWallBenefitJoin;

  /// No description provided for @otherProfileWallBenefitChats.
  ///
  /// In en, this message translates to:
  /// **'Meetup chats and reminders'**
  String get otherProfileWallBenefitChats;

  /// Title of the registration wall a guest meets when a link opens a request (BRQ-02 S8, A18).
  ///
  /// In en, this message translates to:
  /// **'Register to open your request'**
  String get requestWallTitle;

  /// Description of the registration wall for a request.
  ///
  /// In en, this message translates to:
  /// **'Your requests are visible only to you after you sign in. Registration takes a couple of minutes.'**
  String get requestWallDescription;

  /// Button of a ready data export in My requests (BRQ-02 S8 step 4).
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get requestActionDownload;

  /// Button of a pending join request in My requests (BRQ-05 S2 step 3, AC15).
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get requestActionCancelRequest;

  /// Button of an answered report in My requests: opens the reasoned reply (BRQ-11).
  ///
  /// In en, this message translates to:
  /// **'Open reply'**
  String get requestActionOpenReply;

  /// Button of a report reply or a moderation decision in My requests: opens the appeal form (BRQ-11).
  ///
  /// In en, this message translates to:
  /// **'Appeal'**
  String get requestActionAppeal;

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

  /// No description provided for @commercialScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Commercial activity'**
  String get commercialScreenTitle;

  /// What a report is about.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get requestTargetEvent;

  /// What a report is about.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get requestTargetUser;

  /// What a report is about.
  ///
  /// In en, this message translates to:
  /// **'Profile photo'**
  String get requestTargetAvatar;

  /// What a report is about.
  ///
  /// In en, this message translates to:
  /// **'Event cover'**
  String get requestTargetCoverPhoto;

  /// What a report is about.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get requestTargetMessage;

  /// What a report is about.
  ///
  /// In en, this message translates to:
  /// **'Invitation'**
  String get requestTargetInvitation;

  /// What a report is about.
  ///
  /// In en, this message translates to:
  /// **'The app'**
  String get requestTargetPlatform;

  /// What a report is about.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get requestTargetPhoto;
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
