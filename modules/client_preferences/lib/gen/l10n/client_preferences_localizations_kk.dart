// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_preferences_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class ClientPreferencesLocalizationsKk extends ClientPreferencesLocalizations {
  ClientPreferencesLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get notificationsTitle => 'Хабарландырулар';

  @override
  String get appearanceTitle => 'Көрініс';

  @override
  String get themeSystem => 'Жүйелік';

  @override
  String get themeLight => 'Ашық';

  @override
  String get themeDark => 'Қараңғы';

  @override
  String get languageTitle => 'Тіл';

  @override
  String get languageKazakh => 'Қазақ тілі';

  @override
  String get languageRussian => 'Орыс тілі';

  @override
  String get languageEnglish => 'Ағылшын тілі';

  @override
  String get languageEnglishNative => 'English';

  @override
  String get languageRussianNative => 'Русский';

  @override
  String get languageKazakhNative => 'Қазақша';

  @override
  String get languageSystemDefault => 'Жүйедегідей';

  @override
  String get settingsTitle => 'Баптаулар';

  @override
  String get settingsConsentsTitle => 'Сіздің келісімдеріңіз';

  @override
  String get settingsConsentReset =>
      'Бұл келісімнің мәтіні өзгерді, сондықтан ол өшірілді. Жаңа мәтінмен келіссеңіз, қайта белгілеңіз.';

  @override
  String get settingsLoadingTitle => 'Баптаулар жүктелуде';

  @override
  String get settingsLoadingDescription => 'Бір минут.';

  @override
  String get settingsOfflineTitle => 'Байланыс жоқ';

  @override
  String get settingsErrorTitle => 'Баптауларды жүктеу мүмкін болмады';

  @override
  String get settingsRetry => 'Қайталау';

  @override
  String get settingsDocuments => 'Құжаттар мен ережелер';

  @override
  String get legalDocumentsTitle => 'Құжаттар';

  @override
  String get legalDocumentTitle => 'Құжат';

  @override
  String legalRowVersion(String version, String date) {
    return '$version нұсқасы · $date бастап';
  }

  @override
  String legalDocumentVersion(String version, String date) {
    return '$version нұсқасы · $date бастап қолданылады';
  }

  @override
  String get legalSummaryOverline => 'Қысқаша';

  @override
  String get legalSummaryTitle => 'Не білу маңызды';

  @override
  String get legalOfflineTitle => 'Желі жоқ';

  @override
  String get legalListSaved => 'Сақталған тізім көрсетілді.';

  @override
  String legalDocumentSaved(String version) {
    return 'Сақталған $version нұсқасы көрсетілді.';
  }

  @override
  String get legalLoadingTitle => 'Құжаттар жүктелуде';

  @override
  String get legalErrorTitle => 'Құжаттарды жүктеу мүмкін болмады';

  @override
  String get legalEmptyTitle => 'Құжаттар әзірге жоқ';

  @override
  String get legalEmptyDescription => 'Кейінірек қайта кіріңіз.';
}
