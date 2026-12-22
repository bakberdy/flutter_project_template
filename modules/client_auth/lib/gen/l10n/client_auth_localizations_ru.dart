// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_auth_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class ClientAuthLocalizationsRu extends ClientAuthLocalizations {
  ClientAuthLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get authTitle => 'Вход';

  @override
  String get appUpdateBannerTitle => 'Доступна новая версия';

  @override
  String get appUpdateAction => 'Обновить';

  @override
  String get appUpdateRequiredTitle => 'Обновите приложение';

  @override
  String get appUpdateRequiredDescription =>
      'Эта версия приложения больше не поддерживается. Обновите приложение, чтобы продолжить.';

  @override
  String get appUpdateStoreFailedDescription =>
      'Не удалось открыть магазин приложений. Повторите попытку или найдите приложение в магазине вручную.';

  @override
  String maintenanceBannerTitle(String date, String start, String end) {
    return 'Плановые работы $date $start–$end';
  }

  @override
  String maintenanceBannerTitleMultiDay(String start, String end) {
    return 'Плановые работы $start – $end';
  }

  @override
  String maintenanceBlockingTitle(String end) {
    return 'Приложение на техническом обслуживании до $end';
  }

  @override
  String get maintenanceBlockingDescription =>
      'Несохранённые изменения не потеряются. Повторите попытку чуть позже.';

  @override
  String get updateAndMaintenanceRetry => 'Повторить';

  @override
  String get authDocuments => 'Правовые документы';

  @override
  String get authBrowserHeadline => 'Войдите или создайте аккаунт';

  @override
  String get authBrowserDescription =>
      'Страница входа откроется в браузере. После этого вы вернётесь в приложение.';

  @override
  String get authBrowserSignIn => 'Войти';

  @override
  String get authBrowserRegister => 'Создать аккаунт';

  @override
  String get authBrowserNoBrowser =>
      'На устройстве нет браузера. Установите или включите его и попробуйте ещё раз.';

  @override
  String get authBrowserRefused =>
      'Сервис входа отклонил запрос. Попробуйте ещё раз.';

  @override
  String get authChangePasswordTitle => 'Изменить пароль';

  @override
  String get authChangePasswordDescription =>
      'Страница для нового пароля откроется в браузере. Сначала войдите там в этот аккаунт, затем введите новый пароль.';

  @override
  String get authChangePasswordAccount => 'Ваш аккаунт';

  @override
  String get authChangePasswordDone => 'Пароль изменён';

  @override
  String get authChangeEmailTitle => 'Изменить эл. почту';

  @override
  String get authChangeEmailDescription =>
      'Страница для нового адреса откроется в браузере. Сначала войдите там в этот аккаунт, затем введите новый адрес.';

  @override
  String get authChangeEmailConfirmation =>
      'Мы отправим ссылку на новый адрес. Пока вы её не откроете, действует старый адрес. Когда на странице появится сообщение, что письмо отправлено, браузер можно закрыть.';

  @override
  String get authChangeEmailCurrent => 'Текущий адрес';

  @override
  String get authChangeContinue => 'Продолжить в браузере';

  @override
  String get authChangeAnotherAccount =>
      'В браузере вы вошли в другой аккаунт, и изменение сделано в нём. Этот аккаунт остался прежним.';

  @override
  String get authChangeUnavailable => 'Изменение не сделано. Попробуйте позже.';
}
