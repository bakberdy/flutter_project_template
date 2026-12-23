// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_notifications_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class ClientNotificationsLocalizationsRu
    extends ClientNotificationsLocalizations {
  ClientNotificationsLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get notificationsTitle => 'Уведомления';

  @override
  String get notificationsMarkAllRead => 'Прочитать все';

  @override
  String get notificationsToday => 'Сегодня';

  @override
  String get notificationsEarlier => 'Ранее';

  @override
  String get notificationsEmptyTitle => 'Пока ничего нового';

  @override
  String get notificationsEmptyDescription =>
      'Сообщения о приложении и вашем аккаунте появятся здесь.';

  @override
  String get notificationsOfflineBanner =>
      'Нет соединения. Показан последний сохранённый список.';

  @override
  String get notificationsLoadFailedTitle => 'Не удалось загрузить уведомления';

  @override
  String get notificationsRetry => 'Повторить';

  @override
  String get notificationsLoadMore => 'Показать ещё';

  @override
  String get notificationsMarkAllFailed =>
      'Не удалось отметить уведомления прочитанными. Повторите попытку.';

  @override
  String get pushExplainTitle => 'Включите уведомления';

  @override
  String pushExplainMessage(String appName) {
    return '$appName сообщит о важных изменениях, даже когда приложение закрыто.';
  }

  @override
  String get pushExplainEnable => 'Включить';

  @override
  String get pushExplainLater => 'Не сейчас';

  @override
  String get pushDeniedTitle => 'Уведомления выключены';

  @override
  String get pushDeniedMessage =>
      'Всё останется здесь. Чтобы получать уведомления на телефон, включите их в настройках системы.';

  @override
  String get pushSettingsNotOpened =>
      'Не удалось открыть настройки. Откройте их на устройстве самостоятельно.';

  @override
  String get pushDeniedOpenSettings => 'Открыть настройки';

  @override
  String get notificationSettingsTitle => 'Настройки уведомлений';

  @override
  String get notificationSettingsOpen => 'Настройки уведомлений';

  @override
  String get notificationSettingsSaveFailed =>
      'Не удалось сохранить изменение. Повторите попытку.';

  @override
  String get notificationSettingsOptionalHeader => 'Вы выбираете';

  @override
  String get notificationSettingsOptionalFooter =>
      'Если вид выключен, пуш не приходит и в «Уведомлениях» ничего не появляется.';

  @override
  String get notificationSettingsLockedHeader => 'Всегда включены';

  @override
  String get notificationSettingsLockedFooter =>
      'Они о приложении и доступе к аккаунту, поэтому остаются включёнными.';

  @override
  String get notificationSettingsAlwaysOn => 'Включено';

  @override
  String get notificationKindSystem => 'Сообщения приложения';

  @override
  String get notificationKindSecurity => 'Доступ к аккаунту';

  @override
  String get notificationKindAccount => 'Аккаунт';

  @override
  String get notificationKindGeneral => 'Прочее';

  @override
  String get notificationsWallTitle => 'Здесь будут ваши уведомления';

  @override
  String get notificationsWallDescription =>
      'После входа здесь появятся сообщения о приложении и вашем аккаунте.';

  @override
  String get notificationsWallBenefitSystem => 'Новости приложения';

  @override
  String get notificationsWallBenefitSecurity => 'Оповещения о входах';

  @override
  String get notificationsWallBenefitAccount => 'Изменения в аккаунте';
}
