// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_preferences_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class ClientPreferencesLocalizationsRu extends ClientPreferencesLocalizations {
  ClientPreferencesLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get notificationsTitle => 'Уведомления и звуки';

  @override
  String get appearanceTitle => 'Оформление';

  @override
  String get themeSystem => 'Системная';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get languageTitle => 'Язык';

  @override
  String get languageKazakh => 'Казахский';

  @override
  String get languageRussian => 'Русский';

  @override
  String get languageEnglish => 'Английский';

  @override
  String get languageEnglishNative => 'English';

  @override
  String get languageRussianNative => 'Русский';

  @override
  String get languageKazakhNative => 'Қазақша';

  @override
  String get languageSystemDefault => 'Как в системе';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsFeedTitle => 'Лента без персонализации';

  @override
  String get settingsFeedDescription =>
      'Показывать встречи, не учитывая ваши интересы при сортировке.';

  @override
  String get settingsConsentsTitle => 'Ваши согласия';

  @override
  String get settingsConsentLocationLabel => 'Точная геолокация';

  @override
  String get settingsConsentLocationDescription =>
      'Использовать мою точную геолокацию, чтобы показывать встречи рядом.';

  @override
  String get settingsConsentMarketingLabel => 'Рекламные сообщения';

  @override
  String settingsConsentMarketingDescription(int count) {
    return 'Предложения и новости приложения, не чаще $count в неделю.';
  }

  @override
  String get settingsLoadingTitle => 'Загружаем настройки';

  @override
  String get settingsOfflineTitle => 'Нет подключения';

  @override
  String get settingsErrorTitle => 'Не удалось загрузить настройки';

  @override
  String get settingsRetry => 'Повторить';

  @override
  String get settingsLoadingDescription => 'Минуту.';

  @override
  String get settingsConsentPersonalDataLabel =>
      'Обработка персональных данных';

  @override
  String get settingsConsentPersonalDataDescription =>
      'Нужна, чтобы иметь аккаунт. Если отозвать, аккаунт будет удалён.';

  @override
  String get settingsWithdrawTitle => 'Отозвать это согласие?';

  @override
  String get settingsWithdrawMessage =>
      'Без него приложение не может хранить ваш аккаунт. Если продолжить, начнётся удаление аккаунта: вы увидите, что произойдёт, и подтвердите до удаления.';

  @override
  String get settingsWithdrawContinue => 'Продолжить';

  @override
  String get settingsDeleteAccount => 'Удалить аккаунт';

  @override
  String get dismiss => 'Отмена';

  @override
  String get settingsDownloadData => 'Скачать мои данные';

  @override
  String get settingsReportProblem => 'Сообщить о проблеме';

  @override
  String get settingsBlockedUsers => 'Заблокированные';

  @override
  String get settingsGuestTitle => 'Войдите, чтобы открыть настройки';

  @override
  String get settingsGuestDescription =>
      'Настройки относятся к вашему аккаунту.';

  @override
  String get settingsGuestAction => 'Войти';

  @override
  String get settingsConsentMarketingReset =>
      'Текст этого согласия изменился, поэтому оно выключено. Отметьте его снова, если согласны с новым текстом.';

  @override
  String get settingsSignOut => 'Выйти';

  @override
  String get settingsSignOutDialogTitle => 'Выйти?';

  @override
  String get settingsSignOutDialogMessage =>
      'Чтобы снова получить доступ к аккаунту, потребуется войти.';

  @override
  String get settingsCommercial => 'Коммерческая деятельность';

  @override
  String get settingsCommercialDescription => 'Если проводите встречи за плату';

  @override
  String get settingsDevices => 'Устройства';

  @override
  String get legalDocumentsTitle => 'Документы';

  @override
  String get legalDocumentTitle => 'Документ';

  @override
  String get settingsDocuments => 'Документы и правила';

  @override
  String legalRowVersion(String version, String date) {
    return 'Версия $version · с $date';
  }

  @override
  String legalDocumentVersion(String version, String date) {
    return 'Версия $version · действует с $date';
  }

  @override
  String get legalSummaryOverline => 'Коротко';

  @override
  String get legalSummaryTitle => 'Что важно знать';

  @override
  String get legalKazakhPrevails =>
      'При расхождении казахского и русского текста действует казахский.';

  @override
  String get legalOfflineTitle => 'Нет сети';

  @override
  String get legalListSaved => 'Показан сохранённый список.';

  @override
  String legalDocumentSaved(String version) {
    return 'Показана сохранённая версия $version.';
  }

  @override
  String legalUpcomingTitle(String title) {
    return 'Новая версия: $title';
  }

  @override
  String legalUpcomingMessage(int days, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Действует с $date, через $days дня.',
      many: 'Действует с $date, через $days дней.',
      few: 'Действует с $date, через $days дня.',
      one: 'Действует с $date, через $days день.',
      zero: 'Действует с $date, уже сегодня.',
    );
    return '$_temp0 Посмотрите, что меняется.';
  }

  @override
  String get legalUpcomingOpen => 'Посмотреть';

  @override
  String get legalLoadingTitle => 'Загружаем документы';

  @override
  String get legalErrorTitle => 'Не удалось загрузить документы';

  @override
  String get legalEmptyTitle => 'Документов пока нет';

  @override
  String get legalEmptyDescription => 'Загляните позже.';
}
