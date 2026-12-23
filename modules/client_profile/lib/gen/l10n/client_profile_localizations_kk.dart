// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_profile_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class ClientProfileLocalizationsKk extends ClientProfileLocalizations {
  ClientProfileLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get dismiss => 'Жабу';

  @override
  String get profileEditDiscardChanges => 'Сақтамай шығу';

  @override
  String get profileEditDiscardChangesMessage =>
      'Профильдегі өзгерістер әлі сақталған жоқ.';

  @override
  String get profileEditDiscardChangesTitle => 'Сақтамай шығасыз ба?';

  @override
  String get profileEditTitle => 'Профильді өңдеу';

  @override
  String get revokeSession => 'Сеансты аяқтау';

  @override
  String get revokeSessionDialogMessage =>
      'Ол құрылғыда қайта кіру керек болады.';

  @override
  String get revokeSessionDialogTitle => 'Бұл сеанс аяқталсын ба?';

  @override
  String get sessionsRetry => 'Қайталау';

  @override
  String sessionsSessionLastActive(String formatted) {
    return 'Соңғы белсенділік: $formatted';
  }

  @override
  String get sessionsTitle => 'Құрылғылар';

  @override
  String get accountRestrictedSuspendedTitle => 'Аккаунтыңыз тоқтатылды';

  @override
  String get accountRestrictedBannedTitle => 'Аккаунтыңыз бұғатталды';

  @override
  String accountRestrictedUntil(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString дейін тоқтатылды';
  }

  @override
  String get accountRestrictedCheckAgain => 'Қайта тексеру';

  @override
  String get accountRestrictedSignOut => 'Шығу';

  @override
  String get userDeletionRequestedTitle => 'Аккаунт жоюды күтіп тұр';

  @override
  String get userDeletionRequestedMessage =>
      'Бұл аккаунт жоюға жоспарланған, сондықтан оған кіру мүмкін емес.';

  @override
  String userDeletionRequestedDueOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Ол $dateString жойылады.';
  }

  @override
  String get userDeletionBackToApp => 'Қолданбаға оралу';

  @override
  String get userDeletionSignOut => 'Шығу';

  @override
  String get userDeletedTitle => 'Аккаунтыңыз жойылды';

  @override
  String get userDeletedMessage =>
      'Бұл аккаунт біржола жойылды. Жалғастыру үшін басқа аккаунтпен кіріңіз.';

  @override
  String get ownProfileLoadingTitle => 'Профиліңіз жүктелуде';

  @override
  String get ownProfileLoadingDescription => 'Бір сәт күте тұрыңыз.';

  @override
  String get ownProfileErrorTitle => 'Профиль жүктелмеді';

  @override
  String get ownProfileOfflineTitle => 'Байланыс жоқ';

  @override
  String get ownProfileOfflineDescription =>
      'Интернетке қосылып, қайталап көріңіз.';

  @override
  String get ownProfileRetry => 'Қайталау';

  @override
  String get profileEditorSaved => 'Сақталды';

  @override
  String get profileEditorNameLabel => 'Аты';

  @override
  String profileEditorNameHelper(int min, int max) {
    return '$min–$max таңба';
  }

  @override
  String profileEditorNameTooShort(int min) {
    return 'Аты кемінде $min таңбадан тұруы керек';
  }

  @override
  String profileEditorNameTooLong(int max) {
    return 'Аты көбі $max таңбадан тұруы керек';
  }

  @override
  String profileEditorNameInvalid(int min, int max) {
    return 'Аты $min–$max таңбадан тұруы керек';
  }

  @override
  String get profileEditorNameNotAllowed =>
      'Бұл атты пайдалануға болмайды. Басқасын таңдаңыз.';

  @override
  String get photoSheetAvatarTitle => 'Профиль суреті';

  @override
  String get photoChange => 'Суретті өзгерту';

  @override
  String get photoRemove => 'Суретті жою';

  @override
  String get photoEditorTitle => 'Суретті қию';

  @override
  String get photoUpdated => 'Сурет жаңартылды';

  @override
  String get photoRemoved => 'Сурет жойылды';

  @override
  String get photoErrorTooLarge =>
      'Сурет 10 МБ-тан үлкен. Кішірек файл таңдаңыз.';

  @override
  String get photoErrorFormat =>
      'JPEG, PNG немесе HEIC форматындағы суретті пайдаланыңыз.';

  @override
  String get photoAccessTitle => 'Рұқсат беріңіз';

  @override
  String get photoAccessDescription =>
      'Профиль суретін қою үшін қолданбаға суреттерге немесе камераға қол жеткізу керек. Профиль өзгерген жоқ.';

  @override
  String get photoAccessSettingsNotOpened =>
      'Параметрлерді ашу мүмкін болмады. Оларды құрылғыда өзіңіз ашыңыз.';

  @override
  String get photoAccessOpenSettings => 'Параметрлерді ашу';

  @override
  String get sessionsThisDevice => 'Осы құрылғы';

  @override
  String get sessionsPlatformIos => 'iOS';

  @override
  String get sessionsPlatformAndroid => 'Android';

  @override
  String get sessionsOthersEmptyTitle => 'Басқа құрылғылар жоқ';

  @override
  String get sessionsOthersEmptyDescription =>
      'Сіз тек осы құрылғыда кірдіңіз.';

  @override
  String get revokeOthers => 'Барлық басқа құрылғылардан шығу';

  @override
  String get revokeOthersDialogTitle =>
      'Барлық басқа құрылғылардан шығасыз ба?';

  @override
  String get revokeOthersDialogMessage =>
      'Басқа құрылғыларда қайта кіру керек болады. Мұнда аккаунтта қаласыз.';

  @override
  String get revokeCurrentDialogTitle => 'Осы құрылғыдан шығасыз ба?';

  @override
  String get revokeCurrentDialogMessage =>
      'Осы құрылғыда қайта кіру керек болады.';

  @override
  String get sessionsOfflineTitle => 'Байланыс жоқ';

  @override
  String get sessionsErrorTitle => 'Құрылғыларды жүктеу мүмкін болмады';

  @override
  String get deleteAccountTitle => 'Аккаунтты жою';

  @override
  String get deleteAccountHeadline => 'Аккаунтты жою керек пе?';

  @override
  String get deleteAccountIntro =>
      'Жалғастырмас бұрын не болатынын біліп алыңыз:';

  @override
  String deleteAccountErasure(int days) {
    return 'Жеке деректеріңіз ең кеш дегенде $days күн ішінде жойылады. Сіз бірден шығасыз және қайта кіре алмайсыз.';
  }

  @override
  String get deleteAccountDeletedUser =>
      'Профиль, сурет және құрылғылар тізімі жойылады.';

  @override
  String get deleteAccountAction => 'Аккаунтты жою';

  @override
  String get deleteAccountDialogTitle => 'Аккаунтты жою керек пе?';

  @override
  String get deleteAccountDialogMessage => 'Мұны болдырмау мүмкін емес.';

  @override
  String get deleteAccountConfirm => 'Аккаунтты жою';

  @override
  String get deleteAccountLoadingTitle => 'Аккаунт тексерілуде';

  @override
  String get deleteAccountErrorTitle => 'Мәліметтерді жүктеу мүмкін болмады';

  @override
  String get dataExportTitle => 'Деректерімді жүктеу';

  @override
  String get dataExportIntro =>
      'Деректеріңіздің көшірмесін алуға болады. Көшірме файл болып дайындалады, бұл біраз уақыт алуы мүмкін.';

  @override
  String dataExportPreparing(String requested, String due) {
    return 'Дайындалуда. Сұратылды: $requested; ең кеш $due дейін дайын болады.';
  }

  @override
  String dataExportReady(String expires) {
    return 'Дайын. $expires дейін жүктеп алуға болады.';
  }

  @override
  String get dataExportExpired =>
      'Сілтеменің мерзімі аяқталды. Жаңа көшірме сұратуға болады.';

  @override
  String get dataExportLinkNotOpened =>
      'Жүктеу сілтемесін ашу мүмкін болмады. Қайталап көріңіз.';

  @override
  String dataExportNextRequest(String when) {
    return '$when кейін қайта сұратуға болады.';
  }

  @override
  String get dataExportRequest => 'Көшірме сұрату';

  @override
  String get dataExportRequestNew => 'Жаңа көшірме сұрату';

  @override
  String get dataExportRefresh => 'Күйді жаңарту';

  @override
  String get dataExportDownload => 'Жүктеу';

  @override
  String get dataExportLoadingTitle => 'Деректер көшірмесі тексерілуде';

  @override
  String get dataExportErrorTitle => 'Күйді жүктеу мүмкін болмады';

  @override
  String get profileEditorCancel => 'Бас тарту';

  @override
  String get profileEditorDone => 'Дайын';

  @override
  String get dataExportContentsHeader => 'Файлда не болады';

  @override
  String get dataExportContentProfile => 'Профиль және аккаунт деректері';

  @override
  String get dataExportContentsFooter =>
      'Файлда басқа адамдардың деректері болмайды.';

  @override
  String get profileWallTitle => 'Профиліңізді жасаңыз';

  @override
  String get profileWallDescription =>
      'Профильмен қолданбаны өзіңізге бейімдеп, деректеріңізді басқара аласыз.';

  @override
  String get profileWallBenefitProfile => 'Аты мен фотосы бар профиль';

  @override
  String get profileWallBenefitSettings =>
      'Баптаулар, келісімдер және деректер';

  @override
  String appVersionWithBuild(String version, String buildNumber) {
    return 'Нұсқа $version ($buildNumber)';
  }

  @override
  String appNameValue(String appName) {
    return 'Қолданба: $appName';
  }

  @override
  String appPackageNameValue(String packageName) {
    return 'Пакет: $packageName';
  }

  @override
  String appBuildNumberValue(String buildNumber) {
    return 'Жинақ нөмірі: $buildNumber';
  }

  @override
  String get profileSettings => 'Баптаулар';

  @override
  String get accountEditProfile => 'Профильді өзгерту';

  @override
  String get accountChangePassword => 'Құпиясөзді өзгерту';

  @override
  String get accountSignOut => 'Шығу';

  @override
  String get accountSignOutDialogTitle => 'Шығасыз ба?';

  @override
  String get accountSignOutDialogMessage =>
      'Аккаунтты пайдалану үшін қайта кіру керек болады.';

  @override
  String get photoFromLibrary => 'Галереядан таңдау';

  @override
  String get photoFromCamera => 'Суретке түсіру';

  @override
  String photoUploading(int percent) {
    return 'Сурет жүктелуде, $percent%';
  }

  @override
  String get accountRestrictedMessage =>
      'Аккаунтқа қол жеткізу қазір шектелген.';

  @override
  String get accountRestrictedContactSupport => 'Қолдау қызметіне хабарласу';

  @override
  String get accountRestrictedContactFailed =>
      'Байланысты ашу мүмкін болмады. Кейінірек қайталап көріңіз.';

  @override
  String get sessionsPlatformOther => 'Басқа құрылғы';

  @override
  String sessionsDeviceTitle(String label, String platform) {
    return '$label · $platform';
  }

  @override
  String get sessionsDetailsSeparator => ' · ';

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
