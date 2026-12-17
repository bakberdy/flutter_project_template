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
      'Кездесулеріңіз бен сұрауларыңыздағы өзгерістер осында көрсетіледі.';

  @override
  String get notificationsOfflineBanner =>
      'Байланыс жоқ. Соңғы сақталған тізім көрсетілді.';

  @override
  String get notificationsLoadFailedTitle =>
      'Хабарландыруларды жүктеу мүмкін болмады';

  @override
  String get notificationsLoadFailedDescription =>
      'Байланысты тексеріп, қайталап көріңіз.';

  @override
  String get notificationsRetry => 'Қайталау';

  @override
  String get notificationsMarkAllFailed =>
      'Хабарландыруларды оқылды деп белгілеу мүмкін болмады. Қайталап көріңіз.';

  @override
  String get pushExplainTitle => 'Хабарландыруларды қосыңыз';

  @override
  String get pushExplainMessage =>
      'Өтінімдеріңіз бен кездесулердегі өзгерістер туралы хабарлаймыз және басталар алдында еске саламыз.';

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
      'Өшірілген түр бойынша пуш келмейді және «Хабарландыруларда» жазба болмайды.';

  @override
  String get notificationSettingsLockedHeader => 'Әрқашан қосулы';

  @override
  String get notificationSettingsLockedFooter =>
      'Олар аккаунтыңызға, өтінімдеріңізге және кездесулердегі өзгерістерге қатысты, сондықтан өшірілмейді.';

  @override
  String get notificationSettingsAlwaysOn => 'Қосулы';

  @override
  String get notificationSettingsMarketingLabel => 'Ұсыныстар мен жаңалықтар';

  @override
  String notificationSettingsMarketingDescription(int count) {
    return 'Кездесулер іріктемесі мен қолданба жаңалықтары, 7 күнде $count реттен артық емес.';
  }

  @override
  String get notificationSettingsMarketingResetTitle =>
      'Бұл келісімді жаңарттық';

  @override
  String get notificationSettingsMarketingResetMessage =>
      'Мәтіні өзгергендіктен, ол өшірілді. Ұсыныстар мен жаңалықтарды алғыңыз келсе, қайта белгілеңіз.';

  @override
  String get notificationTypeJoinRequests => 'Менің кездесулеріме өтінімдер';

  @override
  String get notificationTypeRequestAnswers => 'Өтінімдеріме жауаптар';

  @override
  String get notificationTypeWaitlist => 'Күту тізімінен орын';

  @override
  String get notificationTypeEventChanged => 'Кездесулердегі өзгерістер';

  @override
  String get notificationTypeEventCancelled => 'Кездесулердің тоқтатылуы';

  @override
  String get notificationTypeReminder24h => 'Бір күн бұрын еске салу';

  @override
  String get notificationTypeReminder2h => '2 сағат бұрын еске салу';

  @override
  String get notificationTypeEventReview => 'Менің кездесулерімнің жариялануы';

  @override
  String get notificationTypeChat => 'Чаттағы хабарлар';

  @override
  String get notificationTypeCases => 'Менің шағымдарым';

  @override
  String get notificationTypeDecisions => 'Модерация шешімдері';

  @override
  String get notificationTypeInvitations => 'Кездесулерге шақырулар';

  @override
  String get notificationTypeAccount => 'Кірулер және аккаунт';

  @override
  String get notificationTypeDataExport => 'Деректерімді жүктеу';

  @override
  String get notificationTypeCheckOff =>
      'Кім келгенін белгілеу туралы еске салу';

  @override
  String get notificationTypeOther => 'Басқа';

  @override
  String get notificationsWallTitle => 'Мұнда хабарландырулар болады';

  @override
  String get notificationsWallDescription =>
      'Тіркелгеннен кейін мұнда кездесулеріңіздегі өзгерістер, өтінімдер мен өтініштерге жауаптар келеді.';

  @override
  String get notificationsWallBenefitChanges =>
      'Кездесулеріңізді ауыстыру және болдырмау';

  @override
  String get notificationsWallBenefitReplies =>
      'Өтінімдер мен өтініштерге жауаптар';

  @override
  String get notificationsWallBenefitInvitations => 'Кездесуге шақырулар';
}
