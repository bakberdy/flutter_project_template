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
  String get adminPageBack => 'Назад';

  @override
  String get shellSidebarCollapse => 'Свернуть меню';

  @override
  String get shellSidebarExpand => 'Развернуть меню';

  @override
  String get shellCityHint => 'Выбрать город';

  @override
  String get shellLanguage => 'Язык';

  @override
  String get shellLanguageHint => 'Выбрать язык';

  @override
  String attendanceMeterValue(int value, int total) {
    return '$value из $total';
  }

  @override
  String participantPosition(int position) {
    return 'Место в очереди: $position';
  }

  @override
  String participantMore(String name) {
    return 'Действия: $name';
  }

  @override
  String participantAttended(String name) {
    return 'Отметить присутствие: $name';
  }

  @override
  String get profileRateUnavailable => '—';

  @override
  String get profileChangeAvatar => 'Изменить фото профиля';

  @override
  String get profileBack => 'Назад';

  @override
  String get profileMore => 'Другие действия';

  @override
  String get profileSettings => 'Настройки';

  @override
  String participantApprove(String name) {
    return 'Одобрить заявку: $name';
  }

  @override
  String participantDecline(String name) {
    return 'Отклонить заявку: $name';
  }

  @override
  String reliabilityRestrictedValue(String value) {
    return '$value, действует ограничение';
  }

  @override
  String get eventSave => 'Сохранить встречу';

  @override
  String get qrCodeLabel => 'QR-код встречи для отметки присутствия';

  @override
  String get qrCodeInactive => 'QR-код неактивен';

  @override
  String get qrCodeLoading => 'QR-код загружается';

  @override
  String get locationSelected => 'Выбрано';

  @override
  String get eventCancelled => 'Встреча отменена';

  @override
  String get mapRouteHint => 'Откроет приложение карт';

  @override
  String get notificationUnread => 'Не прочитано';

  @override
  String get messageSending => 'Отправляется';

  @override
  String get messageSent => 'Отправлено';

  @override
  String get messageFailed => 'Не отправлено';

  @override
  String get messageSend => 'Отправить сообщение';

  @override
  String get messageActions => 'Действия с сообщением';

  @override
  String get adminNotAvailableTitle => 'Недоступно для вашей роли';

  @override
  String get adminNotAvailableDescription =>
      'Ваша роль не позволяет открыть этот экран или выполнить это действие. Если нужен доступ, обратитесь к суперадминистратору.';

  @override
  String get profileViewAvatar => 'Открыть фото профиля';

  @override
  String get debugTalkerOpen => 'Открыть Talker';

  @override
  String get registrationWallRegister => 'Зарегистрироваться';

  @override
  String get registrationWallSignIn => 'Уже есть аккаунт? Войти';

  @override
  String get registrationWallDocuments => 'Документы и правила';
}
