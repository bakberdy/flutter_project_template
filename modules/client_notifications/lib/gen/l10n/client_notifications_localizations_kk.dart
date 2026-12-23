// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_notifications_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class ClientNotificationsLocalizationsKk
    extends ClientNotificationsLocalizations {
  ClientNotificationsLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get notificationsTitle => 'Хабарландырулар';

  @override
  String get notificationsMarkAllRead => 'Барлығын оқу';

  @override
  String get notificationsToday => 'Бүгін';

  @override
  String get notificationsEarlier => 'Бұрын';

  @override
  String get notificationsEmptyTitle => 'Әзірге жаңалық жоқ';

  @override
  String get notificationsEmptyDescription =>
      'Қолданба мен аккаунтыңыз туралы хабарлар осында көрсетіледі.';

  @override
  String get notificationsOfflineBanner =>
      'Байланыс жоқ. Соңғы сақталған тізім көрсетілді.';

  @override
  String get notificationsLoadFailedTitle =>
      'Хабарландыруларды жүктеу мүмкін болмады';

  @override
  String get notificationsRetry => 'Қайталау';

  @override
  String get notificationsLoadMore => 'Тағы көрсету';

  @override
  String get notificationsMarkAllFailed =>
      'Хабарландыруларды оқылды деп белгілеу мүмкін болмады. Қайталап көріңіз.';

  @override
  String get pushExplainTitle => 'Хабарландыруларды қосыңыз';

  @override
  String pushExplainMessage(String appName) {
    return '$appName қолданба жабық кезде де маңызды өзгерістер туралы хабарлайды.';
  }

  @override
  String get pushExplainEnable => 'Қосу';

  @override
  String get pushExplainLater => 'Қазір емес';

  @override
  String get pushDeniedTitle => 'Хабарландырулар өшірулі';

  @override
  String get pushDeniedMessage =>
      'Барлығы бұрынғыша осында болады. Телефонға хабарландыру алу үшін оларды жүйе параметрлерінен қосыңыз.';

  @override
  String get pushSettingsNotOpened =>
      'Параметрлерді ашу мүмкін болмады. Оларды құрылғыда өзіңіз ашыңыз.';

  @override
  String get pushDeniedOpenSettings => 'Параметрлерді ашу';

  @override
  String get notificationSettingsTitle => 'Хабарландыру параметрлері';

  @override
  String get notificationSettingsOpen => 'Хабарландыру параметрлері';

  @override
  String get notificationSettingsSaveFailed =>
      'Сақтау мүмкін болмады. Қайталап көріңіз.';

  @override
  String get notificationSettingsOptionalHeader => 'Өзіңіз таңдайсыз';

  @override
  String get notificationSettingsOptionalFooter =>
      'Өшірілген түр бойынша пуш келмейді және «Хабарландырулар» ішінде жазба болмайды.';

  @override
  String get notificationSettingsLockedHeader => 'Әрқашан қосулы';

  @override
  String get notificationSettingsLockedFooter =>
      'Олар қолданба мен аккаунтқа кіруге қатысты, сондықтан өшірілмейді.';

  @override
  String get notificationSettingsAlwaysOn => 'Қосулы';

  @override
  String get notificationKindSystem => 'Қолданба хабарлары';

  @override
  String get notificationKindSecurity => 'Аккаунтқа кіру';

  @override
  String get notificationKindAccount => 'Аккаунт';

  @override
  String get notificationKindGeneral => 'Басқа';

  @override
  String get notificationsWallTitle => 'Хабарландыруларыңыз осында болады';

  @override
  String get notificationsWallDescription =>
      'Кіргеннен кейін осында қолданба мен аккаунтыңыз туралы хабарлар келеді.';

  @override
  String get notificationsWallBenefitSystem => 'Қолданба жаңалықтары';

  @override
  String get notificationsWallBenefitSecurity => 'Кіру туралы ескертулер';

  @override
  String get notificationsWallBenefitAccount => 'Аккаунттағы өзгерістер';
}
