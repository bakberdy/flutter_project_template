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
  String get authPhoneHeadline => 'Телефон нөміріңізді енгізіңіз';

  @override
  String get authPhoneDescription => '6 таңбалы кодты SMS арқылы жібереміз.';

  @override
  String get authPhoneLabel => 'Телефон нөмірі';

  @override
  String get authPhonePlaceholder => '777 000 00 00';

  @override
  String get authPhoneInvalid => 'Нөмірді толық енгізіңіз';

  @override
  String get authCountryTitle => 'Ел';

  @override
  String get authGetCode => 'Код алу';

  @override
  String get authCodeTitle => 'Кодты енгізіңіз';

  @override
  String authCodeSentTo(String phone) {
    return '$phone нөміріне 6 таңбалы код жібердік';
  }

  @override
  String get authCodeLabel => 'SMS-тегі код';

  @override
  String get authCodeSubmit => 'Жалғастыру';

  @override
  String authCodeWrong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Код қате. $count әрекет қалды.',
      zero: 'Код қате. Әрекет қалмады.',
    );
    return '$_temp0';
  }

  @override
  String get authCodeWrongNoCount => 'Код қате.';

  @override
  String get authCodeExpired => 'Кодтың мерзімі өтті. Жаңасын сұраңыз.';

  @override
  String get authCodeInvalidated => 'Қате әрекет тым көп. Жаңа код сұраңыз.';

  @override
  String get authResend => 'Кодты қайта жіберу';

  @override
  String authResendIn(String time) {
    return '$time кейін қайта жіберу';
  }

  @override
  String get authDeliveryFailed =>
      'Кодты жіберу мүмкін болмады. Кейінірек қайталап көріңіз.';

  @override
  String get authLimitTitle => 'Әрекет тым көп';

  @override
  String authLimitNumberMessage(String time) {
    return 'Бұл нөмір үшін кодтар шегіне жетті. Жаңа кодты $time уақытында сұрауға болады.';
  }

  @override
  String authLimitDeviceMessage(String time) {
    return 'Бұл құрылғыдан тым көп код сұралды. Жаңа кодты $time уақытында сұрауға болады.';
  }

  @override
  String authLimitTooEarlyMessage(String time) {
    return 'Жаңа кодты $time уақытында сұрауға болады.';
  }

  @override
  String authLimitTimer(String time) {
    return '$time кейін қайталау';
  }

  @override
  String get authLimitReady => 'Жаңа кодты сұрауға болады';

  @override
  String get authLimitRetry => 'Қайталау';

  @override
  String get authLimitBack => 'Нөмір енгізуге оралу';

  @override
  String get registrationTitle => 'Тіркелу';

  @override
  String registrationStep(int current, int total) {
    return '$total қадамның $current-қадамы';
  }

  @override
  String get registrationLoadingTitle => 'Тіркелуді дайындап жатырмыз';

  @override
  String get registrationLoadingDescription => 'Бұл біраз уақыт алады.';

  @override
  String get registrationLoadErrorTitle => 'Тіркелуді ашу мүмкін болмады';

  @override
  String get registrationRetry => 'Қайталау';

  @override
  String registrationConsentsHeadline(String appName) {
    return '$appName қолданбасына қош келдіңіз';
  }

  @override
  String get registrationConsentsSummary =>
      'Бұл — Алматыдағы офлайн кездесулерге арналған тегін қолданба. Аккаунт ашу үшін Пайдаланушы келісімі мен Құпиялылық саясатын оқып, төменде қабылдаңыз.';

  @override
  String get registrationTermsLink => 'Пайдаланушы келісімі';

  @override
  String get registrationPrivacyLink => 'Құпиялылық саясаты';

  @override
  String registrationTermsSummary(String appName) {
    return 'Пайдаланушы келісімі қолданбаның қалай жұмыс істейтінін сипаттайды: оны кім пайдалана алады (18 жастан асқандар), іс-шаралар қалай жарияланады және оларға қалай қосылуға болады, қандай контентке тыйым салынған және ережелер бұзылса не болады. $appName іс-шараларды ұйымдастырмайды: әр іс-шара үшін оның ұйымдастырушысы жауап береді.';
  }

  @override
  String registrationPrivacySummary(String appName) {
    return 'Құпиялылық саясаты $appName қандай дербес деректерді өңдейтінін (телефон нөмірі, аты, туған күні, қаласы және қызығушылықтары), олар не үшін қажет екенін, қанша уақыт сақталатынын және оларды қалай жүктеп алуға немесе жоюға болатынын түсіндіреді. Туған күн мен телефон нөмірі басқа адамдарға ешқашан көрсетілмейді. Өнім аналитикасы анонимді.';
  }

  @override
  String get registrationC1Label =>
      'Пайдаланушы келісімі мен Құпиялылық саясатын қабылдаймын және дербес деректерімді өңдеуге келісім беремін';

  @override
  String get registrationC1Description => 'Аккаунт ашу үшін міндетті';

  @override
  String registrationC5Label(String appName) {
    return '$appName қолданбасынан жаңалықтар мен ұсыныстар алуға келісемін';
  }

  @override
  String get registrationC5Description => 'Міндетті емес';

  @override
  String get registrationContinue => 'Жалғастыру';

  @override
  String get registrationBirthDateHeadline => 'Туған күніңіз';

  @override
  String registrationBirthDateDescription(int age) {
    return 'Қолданба $age жастан асқан адамдарға арналған. Туған күніңіз басқа адамдарға ешқашан көрсетілмейді.';
  }

  @override
  String get registrationBirthDateLabel => 'Туған күні';

  @override
  String get registrationBirthDateConfirm => 'Таңдау';

  @override
  String get registrationUnderAgeTitle => 'Қолданба тек ересектерге арналған';

  @override
  String registrationUnderAgeDescription(int age) {
    return 'Аккаунтты $age жастан бастап ашуға болады. Аккаунт ашылған жоқ.';
  }

  @override
  String get registrationUnderAgeBack => 'Қолданбаға оралу';

  @override
  String get registrationProfileHeadline => 'Өзіңіз туралы';

  @override
  String get registrationProfileDescription => 'Бұл атты басқа адамдар көреді.';

  @override
  String get registrationNameLabel => 'Аты';

  @override
  String registrationNameHelper(int min, int max) {
    return '$min–$max таңба';
  }

  @override
  String registrationNameTooShort(int count) {
    return 'Кемінде $count таңба енгізіңіз';
  }

  @override
  String registrationNameTooLong(int count) {
    return '$count таңбадан аспауы керек';
  }

  @override
  String registrationNameInvalid(int min, int max) {
    return 'Бұл атты пайдалануға болмайды. $min–$max таңбадан тұратын ат енгізіңіз.';
  }

  @override
  String get registrationNameNotAllowed =>
      'Бұл ат Қауымдастық ережелеріне сай емес. Басқасын таңдаңыз.';

  @override
  String get registrationInterestsTitle => 'Қызығушылықтар';

  @override
  String get registrationInterestsDescription =>
      'Міндетті емес. Лентада не көргіңіз келетінін таңдаңыз.';

  @override
  String get registrationCityLabel => 'Қала';

  @override
  String get registrationSubmit => 'Аккаунт ашу';

  @override
  String get registrationErrorConsentRequired =>
      'Жалғастыру үшін Пайдаланушы келісімі мен Құпиялылық саясатын қабылдаңыз.';

  @override
  String registrationErrorUnderAge(int age) {
    return 'Аккаунтты $age жастан бастап ашуға болады.';
  }

  @override
  String registrationErrorBlocked(String date) {
    return 'Бұл нөмірмен тіркелу $date дейін қолжетімсіз.';
  }

  @override
  String get registrationErrorBlockedNoDate =>
      'Бұл нөмірмен тіркелу уақытша қолжетімсіз.';

  @override
  String get registrationErrorTokenInvalid =>
      'Кіру уақыты аяқталды. Телефон нөмірін қайта енгізіңіз.';

  @override
  String get registrationErrorDocumentsChanged =>
      'Құжаттар жаңартылды. Тіркелуді жауып, қайта бастаңыз.';

  @override
  String get registrationErrorCatalogInvalid =>
      'Таңдалған қала немесе қызығушылықтар енді қолжетімсіз. Қайта таңдаңыз.';

  @override
  String get registrationErrorAlreadyRegistered =>
      'Бұл нөмірдің аккаунты бар. Соған кіріңіз.';

  @override
  String registrationErrorRateLimited(String time) {
    return 'Тым көп әрекет. Сағат $time-де қайталаңыз.';
  }

  @override
  String get registrationErrorRateLimitedNoTime =>
      'Тым көп әрекет. Кейінірек қайталаңыз.';

  @override
  String get registrationPersonalDataLink =>
      'Дербес деректерді өңдеуге келісім';

  @override
  String registrationPersonalDataSummary(String appName) {
    return 'Осы келісімді бере отырып, сіз аккаунтыңызды ашу және жүргізу үшін $appName қолданбасына телефон нөміріңізді, атыңызды, туған күніңізді, қалаңызды және қызығушылықтарыңызды өңдеуге рұқсат бересіз. Аккаунтты жою арқылы келісімді қайтарып алуға болады.';
  }

  @override
  String get registrationMarketingLink =>
      'Жаңалықтар мен ұсыныстар алуға келісім';

  @override
  String registrationMarketingSummary(String appName) {
    return 'Осы келісіммен $appName сізге қолданба жаңалықтары мен ұсыныстарын жібере алады. Ол міндетті емес, аккаунтқа әсер етпейді және кез келген уақытта қайтарып алынады.';
  }

  @override
  String get registrationBlockedTitle => 'Тіркелу қолжетімсіз';

  @override
  String registrationErrorRateLimitedOn(String date, String time) {
    return 'Тым көп әрекет. $date, сағат $time-де қайталаңыз.';
  }

  @override
  String get registrationErrorSessionNotSaved =>
      'Аккаунт ашылды. Жалғастыру үшін кіріңіз.';

  @override
  String get authOr => 'немесе';

  @override
  String authProviderCancelled(String provider) {
    String _temp0 = intl.Intl.selectLogic(
      provider,
      {
        'apple': 'Apple',
        'google': 'Google',
        'other': 'бұл қызмет',
      },
    );
    return '$_temp0 арқылы кіру тоқтатылды. Телефон нөмірі арқылы кіруге болады.';
  }

  @override
  String authProviderFailed(String provider) {
    String _temp0 = intl.Intl.selectLogic(
      provider,
      {
        'apple': 'Apple',
        'google': 'Google',
        'other': 'бұл қызмет',
      },
    );
    return '$_temp0 арқылы кіру мүмкін болмады. Қайталап көріңіз немесе телефон нөмірі арқылы кіріңіз.';
  }

  @override
  String authProviderUnavailable(String provider) {
    String _temp0 = intl.Intl.selectLogic(
      provider,
      {
        'apple': 'Apple',
        'google': 'Google',
        'other': 'бұл қызмет',
      },
    );
    return '$_temp0 арқылы кіру қазір қолжетімсіз. Телефон нөмірі арқылы кіріңіз.';
  }

  @override
  String authProviderTokenInvalid(String provider) {
    String _temp0 = intl.Intl.selectLogic(
      provider,
      {
        'apple': 'Apple аккаунтын',
        'google': 'Google аккаунтын',
        'other': 'Аккаунтты',
      },
    );
    return '$_temp0 растау мүмкін болмады. Қайталап көріңіз немесе телефон нөмірі арқылы кіріңіз.';
  }

  @override
  String get phoneVerificationTitle => 'Телефон нөмірі';

  @override
  String get phoneVerificationHeadline => 'Телефон нөміріңізді қосыңыз';

  @override
  String get phoneVerificationDescription =>
      'Іс-шараларға қатысу және оларды жариялау үшін телефон нөміріңізді растаңыз. Біз SMS арқылы код жібереміз.';

  @override
  String get phoneVerificationDone => 'Телефон нөмірі расталды';

  @override
  String get phoneVerificationAlreadyVerified =>
      'Бұл нөмір әлдеқашан расталған';

  @override
  String get phoneVerificationLinkTitle => 'Аккаунттарды байланыстыру';

  @override
  String get phoneVerificationLinkHeadline => 'Бұл нөмірдің аккаунты бар';

  @override
  String phoneVerificationLinkDescription(String name) {
    return 'Бұл нөмір $name пайдаланушысының аккаунтына тиесілі. Растасаңыз, сіз сол аккаунтқа кіресіз, ал бұл кіру тәсілі оған қосылады.';
  }

  @override
  String get phoneVerificationLinkConfirm => 'Байланыстырып, жалғастыру';

  @override
  String get phoneVerificationLinkCancel => 'Бас тарту';

  @override
  String get phoneVerificationLinkDeletedAccount => 'Жойылған пайдаланушы';

  @override
  String get phoneVerificationLinkExpired =>
      'Растау мерзімі өтті. Телефон нөмірін қайта енгізіңіз.';

  @override
  String get phoneVerificationLinkNotAllowed =>
      'Бұл аккаунттарды байланыстыру мүмкін емес.';

  @override
  String get riskAckTitle => 'Қатысу алдында';

  @override
  String get riskAckOrganizerTitle => 'Жариялау алдында';

  @override
  String get riskAckHeadline => 'Сіз өз тәуекеліңізбен қатысасыз';

  @override
  String riskAckBody(String appName) {
    return '$appName іс-шараларды ұйымдастырмайды, бағаламайды және онда болатын жағдайларға кепілдік бермейді. Сіз өз тәуекеліңізбен қатысасыз. Іс-шара үшін Ұйымдастырушы жауап береді.';
  }

  @override
  String riskAckOrganizerBody(String appName) {
    return '$appName іс-шараларды ұйымдастырмайды. $appName жария іс-шараны лентада көрінбес бұрын қарай алады, ал екі адамға арналған немесе жынысы бойынша шектелген іс-шараны әрдайым қарайды; сондай-ақ ережелерді бұзатын іс-шараны жасыруы немесе жоюы мүмкін. Қарау іс-шараға, орынға және келетін адамдарға ешқандай кепілдік бермейді. Ұйымдастырушы ретінде сіз өз іс-шараңыз үшін жауап бересіз және Ұйымдастырушы шарттарын қабылдайсыз.';
  }

  @override
  String get riskAckCommunityRulesLink => 'Қауымдастық ережелері';

  @override
  String get riskAckOrganizerTermsLink => 'Ұйымдастырушы шарттары';

  @override
  String get riskAckCommunityRulesSummary =>
      'Қауымдастық ережелері адамдардың іс-шараларда және олардың айналасында өзін қалай ұстайтынын сипаттайды: құрмет, қудалаусыз, өшпенділіксіз, заңсыз мазмұнсыз және шағымнан кейін не болатыны. Бұзған адам қолданбаға қолжетімділігін жоғалтуы мүмкін.';

  @override
  String riskAckOrganizerTermsSummary(String appName) {
    return 'Ұйымдастырушы шарттары Ұйымдастырушының нені жауап беретінін сипаттайды: іс-шара сипаттамасының дұрыстығы, орын және келетін адамдар, Қауымдастық ережелерін сақтау. $appName іс-шараларды ұйымдастырмайды және кепілдік бермейді.';
  }

  @override
  String get riskAckCheckboxLabel => 'Мен мұны оқыдым және қабылдаймын';

  @override
  String get riskAckCheckboxDescription => 'Міндетті';

  @override
  String get riskAckContinue => 'Жалғастыру';

  @override
  String get riskAckDecline => 'Қазір емес';

  @override
  String get riskAckLoadErrorTitle => 'Бұл қадамды ашу мүмкін болмады';

  @override
  String get riskAckLoadingTitle => 'Жүктелуде';

  @override
  String get riskAckSaveFailed =>
      'Жауабыңызды сақтау мүмкін болмады. Қайта көріңіз.';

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
  String pendingActionTitle(String action) {
    return 'Жалғастыру: $action?';
  }

  @override
  String get pendingActionConfirm => 'Жалғастыру';

  @override
  String get pendingActionCancel => 'Бас тарту';

  @override
  String get pendingActionFailed =>
      'Әрекетті орындау мүмкін болмады. Қайталап көріңіз.';

  @override
  String get authDocuments => 'Құжаттар мен ережелер';
}
