// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_preferences_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class ClientPreferencesLocalizationsEn extends ClientPreferencesLocalizations {
  ClientPreferencesLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get notificationsTitle => 'Notifications and sounds';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageKazakh => 'Kazakh';

  @override
  String get languageRussian => 'Russian';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageEnglishNative => 'English';

  @override
  String get languageRussianNative => 'Русский';

  @override
  String get languageKazakhNative => 'Қазақша';

  @override
  String get languageSystemDefault => 'System default';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsFeedTitle => 'Non-personalized feed';

  @override
  String get settingsFeedDescription =>
      'Show events without using your interests to order them.';

  @override
  String get settingsConsentsTitle => 'Your consents';

  @override
  String get settingsConsentLocationLabel => 'Precise location';

  @override
  String get settingsConsentLocationDescription =>
      'Use my precise location to show events near me.';

  @override
  String get settingsConsentMarketingLabel => 'Marketing messages';

  @override
  String settingsConsentMarketingDescription(int count) {
    return 'Offers and news from the app, at most $count a week.';
  }

  @override
  String get settingsLoadingTitle => 'Loading settings';

  @override
  String get settingsOfflineTitle => 'No connection';

  @override
  String get settingsErrorTitle => 'Could not load settings';

  @override
  String get settingsRetry => 'Try again';

  @override
  String get settingsLoadingDescription => 'Just a moment.';

  @override
  String get settingsConsentPersonalDataLabel => 'Personal data processing';

  @override
  String get settingsConsentPersonalDataDescription =>
      'Needed to have an account. Withdrawing it deletes your account.';

  @override
  String get settingsWithdrawTitle => 'Withdraw this consent?';

  @override
  String get settingsWithdrawMessage =>
      'Without it the app cannot keep your account. Continuing starts the deletion of your account; you will see what happens and confirm before anything is deleted.';

  @override
  String get settingsWithdrawContinue => 'Continue';

  @override
  String get settingsDeleteAccount => 'Delete account';

  @override
  String get dismiss => 'Cancel';

  @override
  String get settingsDownloadData => 'Download my data';

  @override
  String get settingsReportProblem => 'Report a problem';

  @override
  String get settingsBlockedUsers => 'Blocked users';

  @override
  String get settingsGuestTitle => 'Sign in to open settings';

  @override
  String get settingsGuestDescription => 'Settings belong to your account.';

  @override
  String get settingsGuestAction => 'Sign in';

  @override
  String get settingsConsentMarketingReset =>
      'The text of this consent changed, so it was switched off. Tick it again if you agree with the new text.';

  @override
  String get settingsSignOut => 'Log out';

  @override
  String get settingsSignOutDialogTitle => 'Log out?';

  @override
  String get settingsSignOutDialogMessage =>
      'You will need to sign in again to access your account.';

  @override
  String get settingsCommercial => 'Commercial activity';

  @override
  String get settingsCommercialDescription => 'If you charge for your events';

  @override
  String get settingsDevices => 'Devices';

  @override
  String get legalDocumentsTitle => 'Documents';

  @override
  String get legalDocumentTitle => 'Document';

  @override
  String get settingsDocuments => 'Documents and rules';

  @override
  String legalRowVersion(String version, String date) {
    return 'Version $version · from $date';
  }

  @override
  String legalDocumentVersion(String version, String date) {
    return 'Version $version · effective from $date';
  }

  @override
  String get legalSummaryOverline => 'In short';

  @override
  String get legalSummaryTitle => 'What you need to know';

  @override
  String get legalKazakhPrevails =>
      'If the texts in different languages differ, the Kazakh text prevails.';

  @override
  String get legalOfflineTitle => 'No network';

  @override
  String get legalListSaved => 'The saved list is shown.';

  @override
  String legalDocumentSaved(String version) {
    return 'Saved version $version is shown.';
  }

  @override
  String legalUpcomingTitle(String title) {
    return 'New version: $title';
  }

  @override
  String legalUpcomingMessage(int days, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Effective from $date, in $days days.',
      one: 'Effective from $date, in 1 day.',
      zero: 'Effective from $date, today.',
    );
    return '$_temp0 See what changes.';
  }

  @override
  String get legalUpcomingOpen => 'View';

  @override
  String get legalLoadingTitle => 'Loading documents';

  @override
  String get legalErrorTitle => 'Could not load the documents';

  @override
  String get legalEmptyTitle => 'No documents yet';

  @override
  String get legalEmptyDescription => 'Check back later.';
}
