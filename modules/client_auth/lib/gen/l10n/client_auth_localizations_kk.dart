// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_auth_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class ClientAuthLocalizationsKk extends ClientAuthLocalizations {
  ClientAuthLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get authTitle => 'Кіру';

  @override
  String get appUpdateBannerTitle => 'Жаңа нұсқа қолжетімді';

  @override
  String get appUpdateAction => 'Жаңарту';

  @override
  String get appUpdateRequiredTitle => 'Қолданбаны жаңартыңыз';

  @override
  String get appUpdateRequiredDescription =>
      'Қолданбаның бұл нұсқасына қолдау көрсетілмейді. Жалғастыру үшін қолданбаны жаңартыңыз.';

  @override
  String get appUpdateStoreFailedDescription =>
      'Қолданбалар дүкенін ашу мүмкін болмады. Қайталап көріңіз немесе қолданбаны дүкеннен өзіңіз табыңыз.';

  @override
  String maintenanceBannerTitle(String date, String start, String end) {
    return 'Жоспарлы жұмыстар $date $start–$end';
  }

  @override
  String maintenanceBannerTitleMultiDay(String start, String end) {
    return 'Жоспарлы жұмыстар $start – $end';
  }

  @override
  String maintenanceBlockingTitle(String end) {
    return 'Қолданба $end дейін техникалық қызмет көрсетуде';
  }

  @override
  String get maintenanceBlockingDescription =>
      'Сақталмаған өзгерістер жоғалмайды. Сәлден кейін қайталап көріңіз.';

  @override
  String get updateAndMaintenanceRetry => 'Қайталау';

  @override
  String get authDocuments => 'Құқықтық құжаттар';

  @override
  String get authBrowserHeadline => 'Кіріңіз немесе тіркеліңіз';

  @override
  String get authBrowserDescription =>
      'Кіру беті браузерде ашылады. Одан кейін қолданбаға ораласыз.';

  @override
  String get authBrowserSignIn => 'Кіру';

  @override
  String get authBrowserRegister => 'Тіркелу';

  @override
  String get authBrowserNoBrowser =>
      'Құрылғыда браузер жоқ. Оны орнатыңыз немесе қосыңыз да, қайталап көріңіз.';

  @override
  String get authBrowserRefused =>
      'Кіру қызметі сұранысты қабылдамады. Қайталап көріңіз.';

  @override
  String get authChangePasswordTitle => 'Құпиясөзді өзгерту';

  @override
  String get authChangePasswordDescription =>
      'Жаңа құпиясөз беті браузерде ашылады. Алдымен сол жерде осы аккаунтқа кіріңіз, содан кейін жаңа құпиясөзді енгізіңіз.';

  @override
  String get authChangePasswordAccount => 'Сіздің аккаунтыңыз';

  @override
  String get authChangePasswordDone => 'Құпиясөз өзгертілді';

  @override
  String get authChangeEmailTitle => 'Эл. поштаны өзгерту';

  @override
  String get authChangeEmailDescription =>
      'Жаңа мекенжай беті браузерде ашылады. Алдымен сол жерде осы аккаунтқа кіріңіз, содан кейін жаңа мекенжайды енгізіңіз.';

  @override
  String get authChangeEmailConfirmation =>
      'Жаңа мекенжайға сілтеме жібереміз. Оны ашқанша ескі мекенжай қолданыста қалады. Бетте хат жіберілді деген хабар шыққанда, браузерді жабуға болады.';

  @override
  String get authChangeEmailCurrent => 'Қазіргі мекенжай';

  @override
  String get authChangeContinue => 'Браузерде жалғастыру';

  @override
  String get authChangeAnotherAccount =>
      'Браузерде басқа аккаунтқа кірдіңіз, өзгеріс сол аккаунтта жасалды. Бұл аккаунт өзгерген жоқ.';

  @override
  String get authChangeUnavailable =>
      'Өзгеріс жасалмады. Кейінірек қайталап көріңіз.';
}
