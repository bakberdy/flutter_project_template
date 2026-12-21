// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'shared_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class SharedLocalizationsRu extends SharedLocalizations {
  SharedLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get commonOk => 'ОК';

  @override
  String get commonDismiss => 'Закрыть';

  @override
  String get errorNoConnection => 'Нет подключения к интернету';

  @override
  String get errorTimeout => 'Сервер не ответил. Попробуйте ещё раз.';

  @override
  String get errorServiceUnavailable =>
      'Сервис временно недоступен. Попробуйте позже.';

  @override
  String get errorSecureConnection =>
      'Не удалось установить соединение с сервером.';

  @override
  String get errorInvalidResponse => 'Не удалось обработать ответ сервера.';

  @override
  String get errorRequestFailed =>
      'Не удалось выполнить запрос. Попробуйте ещё раз.';

  @override
  String get errorUnauthorized => 'Сессия истекла. Войдите снова.';

  @override
  String get errorGetAppInfo => 'Не удалось загрузить информацию о приложении.';

  @override
  String get errorGetDeviceInfo =>
      'Не удалось загрузить информацию об устройстве.';

  @override
  String get errorUnknown => 'Что-то пошло не так. Попробуйте ещё раз.';

  @override
  String get failureTitle => 'Что-то пошло не так';

  @override
  String get shellMainNavigation => 'Основная навигация';

  @override
  String get profileSettings => 'Настройки';

  @override
  String get notificationUnread => 'Не прочитано';

  @override
  String get debugTalkerOpen => 'Открыть Talker';

  @override
  String get registrationWallRegister => 'Зарегистрироваться';

  @override
  String get registrationWallSignIn => 'Уже есть аккаунт? Войти';

  @override
  String get registrationWallDocuments => 'Документы и правила';

  @override
  String pendingActionTitle(String action) {
    return 'Продолжить: $action?';
  }

  @override
  String get pendingActionConfirm => 'Продолжить';

  @override
  String get pendingActionCancel => 'Отмена';

  @override
  String get pendingActionFailed =>
      'Не удалось выполнить действие. Попробуйте ещё раз.';
}
