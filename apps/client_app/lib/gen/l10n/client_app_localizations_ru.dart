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
}
