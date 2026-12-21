// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_home_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class ClientHomeLocalizationsRu extends ClientHomeLocalizations {
  ClientHomeLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get homeTitle => 'Ваше приложение начинается здесь';

  @override
  String get homeDescription =>
      'Добавьте первую функцию генератором модулей и покажите её на этом экране. С чего начать, описано в README.';
}
