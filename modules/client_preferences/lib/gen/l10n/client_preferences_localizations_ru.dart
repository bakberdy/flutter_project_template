// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_preferences_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class ClientPreferencesLocalizationsRu extends ClientPreferencesLocalizations {
  ClientPreferencesLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get notificationsTitle => 'Уведомления';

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
  String get settingsConsentsTitle => 'Ваши согласия';

  @override
  String get settingsConsentReset =>
      'Текст этого согласия изменился, поэтому оно выключено. Отметьте его снова, если согласны с новым текстом.';

  @override
  String get settingsLoadingTitle => 'Загружаем настройки';

  @override
  String get settingsLoadingDescription => 'Минуту.';

  @override
  String get settingsOfflineTitle => 'Нет подключения';

  @override
  String get settingsErrorTitle => 'Не удалось загрузить настройки';

  @override
  String get settingsRetry => 'Повторить';

  @override
  String get settingsDocuments => 'Документы и правила';

  @override
  String get legalDocumentsTitle => 'Документы';

  @override
  String get legalDocumentTitle => 'Документ';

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
  String get legalOfflineTitle => 'Нет сети';

  @override
  String get legalListSaved => 'Показан сохранённый список.';

  @override
  String legalDocumentSaved(String version) {
    return 'Показана сохранённая версия $version.';
  }

  @override
  String get legalLoadingTitle => 'Загружаем документы';

  @override
  String get legalErrorTitle => 'Не удалось загрузить документы';

  @override
  String get legalEmptyTitle => 'Документов пока нет';

  @override
  String get legalEmptyDescription => 'Загляните позже.';
}
