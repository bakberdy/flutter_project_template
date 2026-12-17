// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_preferences_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class ClientPreferencesLocalizationsKk extends ClientPreferencesLocalizations {
  ClientPreferencesLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get notificationsTitle => 'Хабарландырулар мен дыбыстар';

  @override
  String get appearanceTitle => 'Безендіру';

  @override
  String get themeSystem => 'Жүйелік';

  @override
  String get themeLight => 'Ашық';

  @override
  String get themeDark => 'Қараңғы';

  @override
  String get languageTitle => 'Тіл';

  @override
  String get languageKazakh => 'Қазақша';

  @override
  String get languageRussian => 'Орысша';

  @override
  String get languageEnglish => 'Ағылшынша';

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
  String get settingsFeedTitle => 'Жекелендірілмеген лента';

  @override
  String get settingsFeedDescription =>
      'Іс-шараларды қызығушылықтарыңызды ескермей көрсету.';

  @override
  String get settingsConsentsTitle => 'Келісімдеріңіз';

  @override
  String get settingsConsentLocationLabel => 'Нақты геолокация';

  @override
  String get settingsConsentLocationDescription =>
      'Жақын маңдағы іс-шараларды көрсету үшін нақты геолокациямды пайдалану.';

  @override
  String get settingsConsentMarketingLabel => 'Жарнамалық хабарламалар';

  @override
  String settingsConsentMarketingDescription(int count) {
    return 'Қолданба ұсыныстары мен жаңалықтары, аптасына $count реттен жиі емес.';
  }

  @override
  String get settingsLoadingTitle => 'Баптаулар жүктелуде';

  @override
  String get settingsOfflineTitle => 'Байланыс жоқ';

  @override
  String get settingsErrorTitle => 'Баптауларды жүктеу мүмкін болмады';

  @override
  String get settingsRetry => 'Қайталау';

  @override
  String get settingsLoadingDescription => 'Бір сәт.';

  @override
  String get settingsConsentPersonalDataLabel => 'Жеке деректерді өңдеу';

  @override
  String get settingsConsentPersonalDataDescription =>
      'Аккаунт болу үшін қажет. Қайтарып алсаңыз, аккаунт жойылады.';

  @override
  String get settingsWithdrawTitle => 'Бұл келісімді қайтарып аласыз ба?';

  @override
  String get settingsWithdrawMessage =>
      'Онсыз қолданба аккаунтыңызды сақтай алмайды. Жалғастырсаңыз, аккаунтты жою басталады: не болатынын көресіз және жоюдан бұрын растайсыз.';

  @override
  String get settingsWithdrawContinue => 'Жалғастыру';

  @override
  String get settingsDeleteAccount => 'Аккаунтты жою';

  @override
  String get dismiss => 'Бас тарту';

  @override
  String get settingsDownloadData => 'Деректерімді жүктеу';

  @override
  String get settingsReportProblem => 'Мәселе туралы хабарлау';

  @override
  String get settingsBlockedUsers => 'Бұғатталғандар';

  @override
  String get settingsGuestTitle => 'Баптауларды ашу үшін кіріңіз';

  @override
  String get settingsGuestDescription => 'Баптаулар аккаунтыңызға қатысты.';

  @override
  String get settingsGuestAction => 'Кіру';

  @override
  String get settingsConsentMarketingReset =>
      'Бұл келісімнің мәтіні өзгерді, сондықтан ол өшірілді. Жаңа мәтінмен келіссеңіз, оны қайта белгілеңіз.';

  @override
  String get settingsSignOut => 'Шығу';

  @override
  String get settingsSignOutDialogTitle => 'Шығу керек пе?';

  @override
  String get settingsSignOutDialogMessage =>
      'Аккаунтқа қайта кіру үшін қайта авторизациядан өту қажет болады.';

  @override
  String get settingsCommercial => 'Коммерциялық қызмет';

  @override
  String get settingsCommercialDescription => 'Кездесулерді ақылы өткізсеңіз';

  @override
  String get settingsDevices => 'Құрылғылар';

  @override
  String get legalDocumentsTitle => 'Құжаттар';

  @override
  String get legalDocumentTitle => 'Құжат';

  @override
  String get settingsDocuments => 'Құжаттар мен ережелер';

  @override
  String legalRowVersion(String version, String date) {
    return '$version нұсқасы · күшіне енуі: $date';
  }

  @override
  String legalDocumentVersion(String version, String date) {
    return '$version нұсқасы · күшіне енуі: $date';
  }

  @override
  String get legalSummaryOverline => 'Қысқаша';

  @override
  String get legalSummaryTitle => 'Нені білу маңызды';

  @override
  String get legalKazakhPrevails =>
      'Қазақ және орыс мәтіндерінде айырмашылық болса, қазақ мәтіні қолданылады.';

  @override
  String get legalOfflineTitle => 'Желі жоқ';

  @override
  String get legalListSaved => 'Сақталған тізім көрсетілді.';

  @override
  String legalDocumentSaved(String version) {
    return 'Сақталған $version нұсқасы көрсетілді.';
  }

  @override
  String legalUpcomingTitle(String title) {
    return 'Жаңа нұсқа: $title';
  }

  @override
  String legalUpcomingMessage(int days, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Күшіне енуі: $date, $days күннен кейін.',
      zero: 'Күшіне енуі: $date, бүгін.',
    );
    return '$_temp0 Не өзгеретінін қараңыз.';
  }

  @override
  String get legalUpcomingOpen => 'Қарау';

  @override
  String get legalLoadingTitle => 'Құжаттар жүктелуде';

  @override
  String get legalErrorTitle => 'Құжаттарды жүктеу мүмкін болмады';

  @override
  String get legalEmptyTitle => 'Әзірге құжаттар жоқ';

  @override
  String get legalEmptyDescription => 'Кейінірек қарап көріңіз.';
}
