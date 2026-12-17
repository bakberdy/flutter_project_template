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
      'Здесь появятся изменения по вашим встречам и запросам.';

  @override
  String get notificationsOfflineBanner =>
      'Нет соединения. Показан последний сохранённый список.';

  @override
  String get notificationsLoadFailedTitle => 'Не удалось загрузить уведомления';

  @override
  String get notificationsLoadFailedDescription =>
      'Проверьте соединение и повторите попытку.';

  @override
  String get notificationsRetry => 'Повторить';

  @override
  String get notificationsMarkAllFailed =>
      'Не удалось отметить уведомления прочитанными. Повторите попытку.';

  @override
  String get pushExplainTitle => 'Включите уведомления';

  @override
  String get pushExplainMessage =>
      'Сообщим о ваших заявках, изменениях во встречах и напомним перед началом.';

  @override
  String get pushExplainEnable => 'Включить';

  @override
  String get pushExplainLater => 'Не сейчас';

  @override
  String get pushDeniedTitle => 'Уведомления выключены';

  @override
  String get pushDeniedMessage =>
      'Всё по-прежнему будет здесь. Чтобы получать уведомления на телефон, включите их в настройках системы.';

  @override
  String get pushDeniedOpenSettings => 'Открыть настройки';

  @override
  String get notificationSettingsTitle => 'Настройки уведомлений';

  @override
  String get notificationSettingsOpen => 'Настройки уведомлений';

  @override
  String get notificationSettingsSaveFailed =>
      'Не удалось сохранить. Повторите попытку.';

  @override
  String get notificationSettingsOptionalHeader => 'На ваш выбор';

  @override
  String get notificationSettingsOptionalFooter =>
      'По выключенному типу не будет пуша и записи в «Уведомлениях».';

  @override
  String get notificationSettingsLockedHeader => 'Всегда включены';

  @override
  String get notificationSettingsLockedFooter =>
      'Они касаются вашего аккаунта, заявок и изменений встреч, поэтому не выключаются.';

  @override
  String get notificationSettingsAlwaysOn => 'Вкл.';

  @override
  String get notificationSettingsMarketingLabel => 'Рекомендации и новости';

  @override
  String notificationSettingsMarketingDescription(int count) {
    return 'Подборки встреч и новости приложения, не чаще $count раз за 7 дней.';
  }

  @override
  String get notificationSettingsMarketingResetTitle =>
      'Мы обновили это согласие';

  @override
  String get notificationSettingsMarketingResetMessage =>
      'Его текст изменился, поэтому оно выключено. Отметьте снова, если хотите получать рекомендации и новости.';

  @override
  String get notificationTypeJoinRequests => 'Заявки на мои встречи';

  @override
  String get notificationTypeRequestAnswers => 'Ответы на мои заявки';

  @override
  String get notificationTypeWaitlist => 'Место из листа ожидания';

  @override
  String get notificationTypeEventChanged => 'Изменения встреч';

  @override
  String get notificationTypeEventCancelled => 'Отмена встреч';

  @override
  String get notificationTypeReminder24h => 'Напоминание за сутки';

  @override
  String get notificationTypeReminder2h => 'Напоминание за 2 часа';

  @override
  String get notificationTypeEventReview => 'Публикация моих встреч';

  @override
  String get notificationTypeChat => 'Сообщения в чатах';

  @override
  String get notificationTypeCases => 'Мои жалобы';

  @override
  String get notificationTypeDecisions => 'Решения модерации';

  @override
  String get notificationTypeInvitations => 'Приглашения на встречи';

  @override
  String get notificationTypeAccount => 'Входы и аккаунт';

  @override
  String get notificationTypeDataExport => 'Выгрузка моих данных';

  @override
  String get notificationTypeCheckOff => 'Напоминание отметить, кто был';

  @override
  String get notificationTypeOther => 'Другое';

  @override
  String get notificationsWallTitle => 'Здесь будут уведомления';

  @override
  String get notificationsWallDescription =>
      'После регистрации сюда придут изменения ваших встреч, ответы на заявки и обращения.';

  @override
  String get notificationsWallBenefitChanges => 'Перенос и отмена ваших встреч';

  @override
  String get notificationsWallBenefitReplies => 'Ответы на заявки и обращения';

  @override
  String get notificationsWallBenefitInvitations => 'Приглашения на встречи';
}
