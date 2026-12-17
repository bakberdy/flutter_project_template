// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'shared_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class SharedLocalizationsKk extends SharedLocalizations {
  SharedLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get commonOk => 'ОК';

  @override
  String get commonDismiss => 'Жабу';

  @override
  String get errorNoConnection => 'Интернет байланысы жоқ';

  @override
  String get errorTimeout => 'Сервер жауап бермеді. Қайталап көріңіз.';

  @override
  String get errorServiceUnavailable =>
      'Қызмет уақытша қолжетімсіз. Кейінірек қайталап көріңіз.';

  @override
  String get errorSecureConnection =>
      'Сервермен байланыс орнату мүмкін болмады.';

  @override
  String get errorInvalidResponse => 'Сервер жауабын өңдеу мүмкін болмады.';

  @override
  String get errorRequestFailed =>
      'Сұрауды орындау мүмкін болмады. Қайталап көріңіз.';

  @override
  String get errorUnauthorized => 'Сессия аяқталды. Қайта кіріңіз.';

  @override
  String get errorGetAppInfo =>
      'Қолданба туралы ақпаратты жүктеу мүмкін болмады.';

  @override
  String get errorGetDeviceInfo =>
      'Құрылғы туралы ақпаратты жүктеу мүмкін болмады.';

  @override
  String get errorUnknown => 'Бірдеңе дұрыс болмады. Қайталап көріңіз.';

  @override
  String get failureTitle => 'Бірдеңе дұрыс болмады';

  @override
  String get shellMainNavigation => 'Негізгі навигация';

  @override
  String get adminPageBack => 'Артқа';

  @override
  String get shellSidebarCollapse => 'Мәзірді жию';

  @override
  String get shellSidebarExpand => 'Мәзірді жаю';

  @override
  String get shellCityHint => 'Қаланы таңдау';

  @override
  String get shellLanguage => 'Тіл';

  @override
  String get shellLanguageHint => 'Тілді таңдау';

  @override
  String attendanceMeterValue(int value, int total) {
    return '$total-ден $value';
  }

  @override
  String participantPosition(int position) {
    return 'Кезектегі орны: $position';
  }

  @override
  String participantMore(String name) {
    return 'Әрекеттер: $name';
  }

  @override
  String participantAttended(String name) {
    return 'Қатысуды белгілеу: $name';
  }

  @override
  String get profileRateUnavailable => '—';

  @override
  String get profileChangeAvatar => 'Профиль фотосын өзгерту';

  @override
  String get profileBack => 'Артқа';

  @override
  String get profileMore => 'Басқа әрекеттер';

  @override
  String get profileSettings => 'Баптаулар';

  @override
  String participantApprove(String name) {
    return 'Өтінімді мақұлдау: $name';
  }

  @override
  String participantDecline(String name) {
    return 'Өтінімді қабылдамау: $name';
  }

  @override
  String reliabilityRestrictedValue(String value) {
    return '$value, шектеу қолданылады';
  }

  @override
  String get eventSave => 'Кездесуді сақтау';

  @override
  String get qrCodeLabel => 'Қатысуды белгілеуге арналған кездесу QR-коды';

  @override
  String get qrCodeInactive => 'QR-код белсенді емес';

  @override
  String get qrCodeLoading => 'QR-код жүктелуде';

  @override
  String get locationSelected => 'Таңдалды';

  @override
  String get eventCancelled => 'Кездесу тоқтатылды';

  @override
  String get mapRouteHint => 'Карта қолданбасын ашады';

  @override
  String get notificationUnread => 'Оқылмаған';

  @override
  String get messageSending => 'Жіберілуде';

  @override
  String get messageSent => 'Жіберілді';

  @override
  String get messageFailed => 'Жіберілмеді';

  @override
  String get messageSend => 'Хабарлама жіберу';

  @override
  String get messageActions => 'Хабарлама әрекеттері';

  @override
  String get adminNotAvailableTitle => 'Рөліңіз үшін қолжетімсіз';

  @override
  String get adminNotAvailableDescription =>
      'Рөліңіз бұл экранды ашуға немесе бұл әрекетті орындауға мүмкіндік бермейді. Қолжетімділік қажет болса, суперәкімшіге хабарласыңыз.';

  @override
  String get profileViewAvatar => 'Профиль фотосын ашу';

  @override
  String get debugTalkerOpen => 'Talker ашу';

  @override
  String get registrationWallRegister => 'Тіркелу';

  @override
  String get registrationWallSignIn => 'Аккаунтыңыз бар ма? Кіру';

  @override
  String get registrationWallDocuments => 'Құжаттар мен ережелер';
}
