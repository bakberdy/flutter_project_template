// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class ClientAppLocalizationsKk extends ClientAppLocalizations {
  ClientAppLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get mainNavigationHome => 'Басты бет';

  @override
  String get homeTitle => 'Қолданбаңыз осы жерден басталады';

  @override
  String get homeDescription =>
      'Модуль генераторымен алғашқы функцияңызды қосып, оны осы экранда көрсетіңіз. Қайдан бастау керегі README файлында жазылған.';

  @override
  String get mainNavigationNotifications => 'Хабарлар';

  @override
  String get mainNavigationProfile => 'Профиль';

  @override
  String get sessionLoadFailureTitle => 'Сессияны жүктеу мүмкін болмады';

  @override
  String get retry => 'Қайталау';

  @override
  String get sessionExpiredTitle => 'Сессия мерзімі аяқталды';

  @override
  String get sessionExpiredDescription =>
      'Тоқтаған жерден жалғастыру үшін қайта кіріңіз.';

  @override
  String get sessionExpiredSignIn => 'Кіру';

  @override
  String get sessionExpiredNotNow => 'Қазір емес';

  @override
  String get sessionRevokedTitle => 'Сіз аккаунттан шықтыңыз';

  @override
  String get sessionRevokedDescription => 'Жалғастыру үшін қайта кіріңіз.';

  @override
  String get sessionRevokedOk => 'Түсінікті';
}
