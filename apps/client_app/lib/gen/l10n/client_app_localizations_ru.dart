// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class ClientAppLocalizationsRu extends ClientAppLocalizations {
  ClientAppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get mainNavigationHome => 'Главная';

  @override
  String get homeTitle => 'Ваше приложение начинается здесь';

  @override
  String get homeDescription =>
      'Добавьте первую функцию генератором модулей и покажите её на этом экране. С чего начать, описано в README.';

  @override
  String get mainNavigationNotifications => 'Уведомления';

  @override
  String get mainNavigationProfile => 'Профиль';

  @override
  String get sessionLoadFailureTitle => 'Не удалось загрузить сессию';

  @override
  String get retry => 'Повторить';

  @override
  String get sessionExpiredTitle => 'Сессия истекла';

  @override
  String get sessionExpiredDescription =>
      'Войдите снова, чтобы продолжить с того же места.';

  @override
  String get sessionExpiredSignIn => 'Войти';

  @override
  String get sessionExpiredNotNow => 'Не сейчас';

  @override
  String get sessionRevokedTitle => 'Вы вышли из аккаунта';

  @override
  String get sessionRevokedDescription => 'Войдите снова, чтобы продолжить.';

  @override
  String get sessionRevokedOk => 'Понятно';
}
