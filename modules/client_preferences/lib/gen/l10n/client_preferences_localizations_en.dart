// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_preferences_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class ClientPreferencesLocalizationsEn extends ClientPreferencesLocalizations {
  ClientPreferencesLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get notificationsTitle => 'Notifications';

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
  String get settingsConsentsTitle => 'Your consents';

  @override
  String get settingsConsentReset =>
      'The text of this consent changed, so it was switched off. Tick it again if you agree with the new text.';

  @override
  String get settingsLoadingTitle => 'Loading settings';

  @override
  String get settingsLoadingDescription => 'Just a moment.';

  @override
  String get settingsOfflineTitle => 'No connection';

  @override
  String get settingsErrorTitle => 'Could not load settings';

  @override
  String get settingsRetry => 'Try again';

  @override
  String get settingsDocuments => 'Documents and rules';

  @override
  String get legalDocumentsTitle => 'Documents';

  @override
  String get legalDocumentTitle => 'Document';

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
  String get legalOfflineTitle => 'No network';

  @override
  String get legalListSaved => 'The saved list is shown.';

  @override
  String legalDocumentSaved(String version) {
    return 'Saved version $version is shown.';
  }

  @override
  String get legalLoadingTitle => 'Loading documents';

  @override
  String get legalErrorTitle => 'Could not load the documents';

  @override
  String get legalEmptyTitle => 'No documents yet';

  @override
  String get legalEmptyDescription => 'Check back later.';
}
