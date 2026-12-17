// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_profile_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class ClientProfileLocalizationsKk extends ClientProfileLocalizations {
  ClientProfileLocalizationsKk([String locale = 'kk']) : super(locale);

  @override
  String get logout => 'Шығу';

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
  String get profileEditLogout => 'Шығу';

  @override
  String get profileEditTitle => 'Профильді өңдеу';

  @override
  String get revokeSession => 'Алып тастау';

  @override
  String get revokeSessionDialogMessage =>
      'Бұл құрылғыға қайта кіру қажет болады.';

  @override
  String get revokeSessionDialogTitle => 'Бұл сеанс алып тасталсын ба?';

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
  String get accountRestrictedGenericReason =>
      'Модератор аккаунтыңызды шектеді.';

  @override
  String accountRestrictedUntil(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString дейін тоқтатылды';
  }

  @override
  String get accountRestrictedCheckAgain => 'Қайта тексеру';

  @override
  String get accountRestrictedAppeal => 'Шағымдану';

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
  String get ownProfileEventsCreated => 'Құрылған кездесулер';

  @override
  String get ownProfileEventsAttended => 'Қатысқан кездесулер';

  @override
  String get ownProfileRateLabel => 'Кездесулеріңізге келу';

  @override
  String get ownProfileRateNote =>
      'Қатысу белгіленген 3 кездесуден кейін көрсетіледі';

  @override
  String get ownProfileCancellationsLabel => '90 күндегі бас тартулар';

  @override
  String ownProfileForceMajeureNote(int count) {
    return 'Форс-мажор: $count';
  }

  @override
  String ownProfilePercent(int value) {
    return '$value %';
  }

  @override
  String ownProfileMeta(String city, String months) {
    return '$city · $months';
  }

  @override
  String ownProfileMonthsOnPlatform(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Қолданбада $count ай',
      zero: 'Қолданбада бір айдан аз',
    );
    return '$_temp0';
  }

  @override
  String get ownProfileCommercial => 'Коммерциялық';

  @override
  String get ownProfileInterestsTitle => 'Қызығушылықтар';

  @override
  String get ownProfileLanguagesTitle => 'Тілдер';

  @override
  String get ownProfileLanguageRu => 'Орысша';

  @override
  String get ownProfileLanguageKk => 'Қазақша';

  @override
  String get ownProfileLanguageEn => 'Ағылшынша';

  @override
  String get ownProfileLanguageOther => 'Басқа';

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
  String get ownReliabilityTitle => 'Сенімділігіңіз';

  @override
  String get ownReliabilityPending =>
      '5 растаудан кейін көрсетіледі. Тек сізге көрінеді.';

  @override
  String ownReliabilityBasedOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count расталған кездесу негізінде',
    );
    return '$_temp0. Тек сізге көрінеді.';
  }

  @override
  String ownReliabilityRestrictedSince(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Шектеу $dateString бастап күшінде';
  }

  @override
  String get ownReliabilityAppeal => 'Шағымдану';

  @override
  String get ownReliabilityAppealUnderReview => 'Шағымыңыз қаралуда';

  @override
  String get ownReliabilityAppealUpheld => 'Шағым қанағаттандырылды';

  @override
  String get ownReliabilityAppealRejected => 'Шағым қабылданбады';

  @override
  String get ownProfileValueUnavailable => '—';

  @override
  String get ownProfileEdit => 'Өзгерту';

  @override
  String get publicProfileRateLabel => 'Өткізілген кездесулерге келу';

  @override
  String get publicProfileLoadingTitle => 'Профиль жүктелуде';

  @override
  String get publicProfileLoadingDescription => 'Бір сәт күте тұрыңыз.';

  @override
  String get publicProfileErrorTitle => 'Профиль жүктелмеді';

  @override
  String get publicProfileUnavailableTitle => 'Профиль қолжетімсіз';

  @override
  String get publicProfileUnavailableDescription =>
      'Бұл профильді көре алмайсыз.';

  @override
  String get publicProfileDeletedTitle => 'Жойылған пайдаланушы';

  @override
  String get publicProfileDeletedDescription => 'Бұл аккаунт жойылған.';

  @override
  String get publicProfileBack => 'Артқа';

  @override
  String get profileEditorSave => 'Сақтау';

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
      'Бұл атқа Қауымдастық ережелері рұқсат етпейді. Басқасын таңдаңыз.';

  @override
  String get profileEditorInterestsTitle => 'Қызығушылықтар';

  @override
  String get profileEditorLanguagesTitle => 'Сіз сөйлейтін тілдер';

  @override
  String get profileEditorCityLabel => 'Қала';

  @override
  String get profileEditorCatalogInvalid =>
      'Кейбір нұсқалар өзгерді. Таңдауыңызды тексеріп, қайта сақтаңыз.';

  @override
  String get photoSheetAvatarTitle => 'Профиль суреті';

  @override
  String get photoSheetCoverTitle => 'Мұқаба';

  @override
  String get photoChange => 'Суретті өзгерту';

  @override
  String get photoDescribe => 'Сурет сипаттамасы';

  @override
  String get photoRemove => 'Суретті жою';

  @override
  String get coverAdd => 'Мұқаба қосу';

  @override
  String get coverChange => 'Мұқабаны өзгерту';

  @override
  String get coverDescribe => 'Мұқаба сипаттамасы';

  @override
  String get coverRemove => 'Мұқабаны жою';

  @override
  String get photoEditorTitle => 'Суретті қию';

  @override
  String get photoUpdated => 'Сурет жаңартылды';

  @override
  String get photoRemoved => 'Сурет жойылды';

  @override
  String get photoUndo => 'Болдырмау';

  @override
  String get photoDescriptionLabel => 'Сипаттама';

  @override
  String photoDescriptionHelper(int max) {
    return '$max таңбаға дейін. Оны экранды оқу бағдарламалары дауыстап оқиды.';
  }

  @override
  String get photoDescriptionSave => 'Сақтау';

  @override
  String get photoDescriptionSaved => 'Сипаттама сақталды';

  @override
  String get photoErrorTooLarge =>
      'Сурет 10 МБ-тан үлкен. Кішірек файл таңдаңыз.';

  @override
  String get photoErrorFormat =>
      'JPEG, PNG немесе HEIC форматындағы суретті пайдаланыңыз.';

  @override
  String get photoAccessTitle => 'Суреттерге рұқсат беріңіз';

  @override
  String get photoAccessDescription =>
      'Сурет қою үшін қолданбаға құрылғыдағы суреттерге қол жеткізу керек. Профиль өзгерген жоқ.';

  @override
  String get photoAccessOpenSettings => 'Параметрлерді ашу';

  @override
  String get sessionsThisDevice => 'Осы құрылғы';

  @override
  String get sessionsPlatformIos => 'iOS';

  @override
  String get sessionsPlatformAndroid => 'Android';

  @override
  String get sessionsPlatformWeb => 'Веб';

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
  String deleteAccountEvents(int events, int participants) {
    String _temp0 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other:
          'Алдағы $events іс-шараңыз бас тартылады, қатысушылар ($participants) хабардар етіледі.',
      zero: 'Бас тартатын алдағы іс-шараларыңыз жоқ.',
    );
    return '$_temp0';
  }

  @override
  String deleteAccountJoins(int joins, int waitlist) {
    String _temp0 = intl.Intl.pluralLogic(
      joins,
      locale: localeName,
      other: 'Сіз қатысатын $joins іс-шара жоспарларыңыздан алынады.',
      zero: 'Сіз ешбір іс-шараға қатыспайсыз.',
    );
    String _temp1 = intl.Intl.pluralLogic(
      waitlist,
      locale: localeName,
      other: 'Сіз сондай-ақ $waitlist күту тізімінен шығасыз.',
      zero: '',
    );
    return '$_temp0 $_temp1';
  }

  @override
  String deleteAccountErasure(int days) {
    return 'Жеке деректеріңіз ең кеш дегенде $days жұмыс күні ішінде жойылады. Сіз бірден шығасыз және қайта кіре алмайсыз.';
  }

  @override
  String get deleteAccountDeletedUser =>
      'Басқа адамдар профиліңізді «Жойылған пайдаланушы» ретінде көреді.';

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
      'Деректеріңіздің көшірмесін алуға болады: профиль, келісімдер, ұйымдастырған және қатысқан іс-шаралар, қатысу, хабарламаларыңыз және берген шағымдар. Көшірме файл болып дайындалады, әдетте бір тәулік ішінде, ең кеш дегенде 15 жұмыс күнінде.';

  @override
  String dataExportPreparing(String requested, String due) {
    return 'Дайындалуда. Сұратылды: $requested; ең кеш $due дейін дайын болады.';
  }

  @override
  String dataExportReady(String expires) {
    return 'Дайын. Қолданбадағы сілтеме $expires дейін жарамды.';
  }

  @override
  String get dataExportExpired =>
      'Сілтеменің мерзімі аяқталды. Жаңа көшірме сұратуға болады.';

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
  String get commercialTitle => 'Мен коммерциялық негізде ұйымдастырамын';

  @override
  String get commercialDescription =>
      'Іс-шараларыңыз үшін қатысушылардан қолданбадан тыс ақы алсаңыз қосыңыз: жаттықтырушылар, клубтар, алаңдар және гидтер. Онда бұл міндетті. Профильде және іс-шара карточкаларында «Коммерциялық» көрінеді; белгі — өзіңіздің мәлімдемеңіз.';

  @override
  String get commercialSetByModerator =>
      'Профиліңіздегі «Коммерциялық» белгісін модератор қойды, сондықтан оны өшіру мүмкін емес.';

  @override
  String get myRequestsTitle => 'Менің сұраныстарым';

  @override
  String get requestsChipActive => 'Белсенді';

  @override
  String get requestsChipCompleted => 'Аяқталған';

  @override
  String get requestsEmptyActiveTitle => 'Белсенді сұраныстар жоқ';

  @override
  String get requestsEmptyCompletedTitle => 'Аяқталған сұраныстар жоқ';

  @override
  String get requestsEmptyDescription =>
      'Мұнда шағымданулар, қатысуға өтінімдер, деректерді жүктеу және сіз берген шағымдар көрінеді.';

  @override
  String get requestsOfflineNote =>
      'Байланыс жоқ. Соңғы жүктелген тізім көрсетілді.';

  @override
  String get requestsOfflineTitle => 'Байланыс жоқ';

  @override
  String get requestsErrorTitle => 'Сұраныстарды жүктеу мүмкін болмады';

  @override
  String get requestsLoadingTitle => 'Сұраныстар жүктелуде';

  @override
  String requestRowSubtitle(String subject, String date) {
    return '$subject · $date';
  }

  @override
  String get requestTypeAppeal => 'Шағымдану';

  @override
  String get requestTypeJoinRequest => 'Қатысуға өтінім';

  @override
  String get requestTypeExport => 'Деректерді жүктеу';

  @override
  String get requestTypeReport => 'Шағым';

  @override
  String get requestTypeModerationDecision => 'Модерация шешімі';

  @override
  String get requestTypeOther => 'Сұраныс';

  @override
  String get requestStatusPending => 'Ұйымдастырушыны күтуде';

  @override
  String get requestStatusApproved => 'Мақұлданды';

  @override
  String get requestStatusApprovedWaitlisted => 'Мақұлданды, күту тізімінде';

  @override
  String get requestStatusDeclined => 'Қабылданбады';

  @override
  String get requestStatusExpired => 'Мерзімі өтті';

  @override
  String get requestStatusCancelled => 'Бас тартылды';

  @override
  String get requestStatusUnderReview => 'Қарастырылуда';

  @override
  String get requestStatusUpheld => 'Шағым қанағаттандырылды';

  @override
  String get requestStatusRejected => 'Қабылданбады';

  @override
  String get requestStatusResolved => 'Шешілді';

  @override
  String get requestStatusReceived => 'Алынды';

  @override
  String get requestStatusInReview => 'Қарастырылуда';

  @override
  String get requestStatusAnswered => 'Жауап алынды';

  @override
  String get requestStatusClosed => 'Жабылды';

  @override
  String get requestStatusPreparing => 'Дайындалуда';

  @override
  String get requestStatusReady => 'Дайын';

  @override
  String get requestStatusApplied => 'Қолданылды';

  @override
  String get requestStatusAppealed => 'Шағымданылды';

  @override
  String get requestStatusLifted => 'Алынып тасталды';

  @override
  String get requestStatusOther => 'Жаңартылды';

  @override
  String get requestDetailTitle => 'Сұраныс';

  @override
  String get requestDetailTimeline => 'Күйі';

  @override
  String get requestDetailReason => 'Себебі';

  @override
  String get requestDetailReplyActionTaken => 'Шаралар қабылданды.';

  @override
  String get requestDetailReplyNoViolation => 'Бұзушылық табылмады.';

  @override
  String requestDetailDeadline(String date) {
    return 'Жауап беру мерзімі: $date';
  }

  @override
  String requestDetailActionUntil(String date) {
    return '$date дейін қолжетімді';
  }

  @override
  String get requestDetailNotFound => 'Бұл сұраныс енді жоқ.';

  @override
  String get requestDetailActionFailed => 'Болмады. Қайталап көріңіз.';

  @override
  String get publicProfileReport => 'Шағымдану';

  @override
  String publicProfileBlock(String name) {
    return 'Бұғаттау: $name';
  }

  @override
  String get profileEditorCancel => 'Бас тарту';

  @override
  String get profileEditorDone => 'Дайын';

  @override
  String get profileEditorAdd => 'Қосу';

  @override
  String get myRequestsIntro =>
      'Жауап күтіп тұрғанның бәрі: апелляциялар, кездесуге өтінімдер, деректерді жүктеп алу және шағымдар.';

  @override
  String get dataExportContentsHeader => 'Файлда не болады';

  @override
  String get dataExportContentProfile => 'Профиль және келісімдер';

  @override
  String get dataExportContentEvents => 'Кездесулер';

  @override
  String get dataExportContentMessages => 'Сіздің хабарламаларыңыз';

  @override
  String get dataExportContentReports => 'Сіздің шағымдарыңыз';

  @override
  String get dataExportContentsFooter =>
      'Файлда басқа адамдардың деректері болмайды.';

  @override
  String get profileWallTitle => 'Профиліңізді жасаңыз';

  @override
  String get profileWallDescription =>
      'Профильмен кездесулерге жазылып, өз кездесулеріңізді өткізе аласыз.';

  @override
  String get profileWallBenefitProfile =>
      'Мұқабасы мен қызығушылықтары бар профиль';

  @override
  String get profileWallBenefitEvents => 'Өз кездесулеріңізді құру';

  @override
  String get profileWallBenefitSettings =>
      'Баптаулар, келісімдер және деректер';

  @override
  String get otherProfileWallTitle => 'Профильді ашу үшін тіркеліңіз';

  @override
  String get otherProfileWallDescription =>
      'Адамдардың профильдерін тек тіркелген пайдаланушылар көреді. Тіркелу бірнеше минутты алады.';

  @override
  String get otherProfileWallBenefitProfiles =>
      'Ұйымдастырушылардың профильдері мен статистикасы';

  @override
  String get otherProfileWallBenefitJoin =>
      'Кездесулерге жазылу және күту тізімі';

  @override
  String get otherProfileWallBenefitChats => 'Кездесу чаттары мен еске салулар';

  @override
  String get requestWallTitle => 'Сұранысты ашу үшін тіркеліңіз';

  @override
  String get requestWallDescription =>
      'Сұраныстарыңыз кіргеннен кейін тек өзіңізге көрінеді. Тіркелу бірнеше минутты алады.';

  @override
  String get requestActionDownload => 'Жүктеу';

  @override
  String get requestActionCancelRequest => 'Сұранысты болдырмау';

  @override
  String get requestActionOpenReply => 'Жауапты ашу';

  @override
  String get requestActionAppeal => 'Шағымдану';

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
  String get commercialScreenTitle => 'Коммерциялық қызмет';

  @override
  String get requestTargetEvent => 'Іс-шара';

  @override
  String get requestTargetUser => 'Пайдаланушы';

  @override
  String get requestTargetAvatar => 'Профиль суреті';

  @override
  String get requestTargetCoverPhoto => 'Іс-шара мұқабасы';

  @override
  String get requestTargetMessage => 'Хабарлама';

  @override
  String get requestTargetInvitation => 'Шақыру';

  @override
  String get requestTargetPlatform => 'Қолданба';

  @override
  String get requestTargetPhoto => 'Сурет';
}
