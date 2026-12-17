// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_auth_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class ClientAuthLocalizationsRu extends ClientAuthLocalizations {
  ClientAuthLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get authTitle => 'Вход';

  @override
  String get authPhoneHeadline => 'Введите номер телефона';

  @override
  String get authPhoneDescription => 'Мы отправим 6-значный код в SMS.';

  @override
  String get authPhoneLabel => 'Номер телефона';

  @override
  String get authPhonePlaceholder => '777 000 00 00';

  @override
  String get authPhoneInvalid => 'Введите номер полностью';

  @override
  String get authCountryTitle => 'Страна';

  @override
  String get authGetCode => 'Получить код';

  @override
  String get authCodeTitle => 'Введите код';

  @override
  String authCodeSentTo(String phone) {
    return 'Мы отправили 6-значный код на $phone';
  }

  @override
  String get authCodeLabel => 'Код из SMS';

  @override
  String get authCodeSubmit => 'Продолжить';

  @override
  String authCodeWrong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Неверный код. Осталось $count попыток.',
      few: 'Неверный код. Осталось $count попытки.',
      one: 'Неверный код. Осталась $count попытка.',
      zero: 'Неверный код. Попыток не осталось.',
    );
    return '$_temp0';
  }

  @override
  String get authCodeWrongNoCount => 'Неверный код.';

  @override
  String get authCodeExpired => 'Срок действия кода истёк. Запросите новый.';

  @override
  String get authCodeInvalidated =>
      'Слишком много неверных попыток. Запросите новый код.';

  @override
  String get authResend => 'Отправить код повторно';

  @override
  String authResendIn(String time) {
    return 'Отправить повторно через $time';
  }

  @override
  String get authDeliveryFailed =>
      'Не удалось отправить код. Попробуйте позже.';

  @override
  String get authLimitTitle => 'Слишком много попыток';

  @override
  String authLimitNumberMessage(String time) {
    return 'Для этого номера исчерпан лимит кодов. Новый код можно запросить в $time.';
  }

  @override
  String authLimitDeviceMessage(String time) {
    return 'С этого устройства запрошено слишком много кодов. Новый код можно запросить в $time.';
  }

  @override
  String authLimitTooEarlyMessage(String time) {
    return 'Новый код можно запросить в $time.';
  }

  @override
  String authLimitTimer(String time) {
    return 'Повторить через $time';
  }

  @override
  String get authLimitReady => 'Можно запросить новый код';

  @override
  String get authLimitRetry => 'Повторить';

  @override
  String get authLimitBack => 'Назад к вводу номера';

  @override
  String get registrationTitle => 'Регистрация';

  @override
  String get registrationLoadingTitle => 'Готовим регистрацию';

  @override
  String get registrationLoadingDescription => 'Это займёт немного времени.';

  @override
  String get registrationLoadErrorTitle => 'Не удалось открыть регистрацию';

  @override
  String get registrationRetry => 'Повторить';

  @override
  String registrationConsentsHeadline(String appName) {
    return 'Добро пожаловать в приложение $appName';
  }

  @override
  String get registrationConsentsSummary =>
      'Это бесплатное приложение для офлайн-встреч в Алматы. Чтобы создать аккаунт, прочитайте Пользовательское соглашение и Политику конфиденциальности и примите их ниже.';

  @override
  String get registrationTermsLink => 'Пользовательское соглашение';

  @override
  String get registrationPrivacyLink => 'Политика конфиденциальности';

  @override
  String registrationTermsSummary(String appName) {
    return 'Пользовательское соглашение описывает, как работает приложение: кто может им пользоваться, как публикуются события и как к ним присоединиться, какой контент запрещён и что происходит при нарушении правил. $appName не организует события: за каждое событие отвечает его организатор.';
  }

  @override
  String registrationPrivacySummary(String appName) {
    return 'Политика конфиденциальности объясняет, какие персональные данные обрабатывает $appName (номер телефона и имя), зачем они нужны, сколько хранятся и как их выгрузить или удалить. Номер телефона никогда не показывается другим людям. Продуктовая аналитика анонимна.';
  }

  @override
  String get registrationC1Label =>
      'Я принимаю Пользовательское соглашение и Политику конфиденциальности и даю согласие на обработку моих персональных данных';

  @override
  String get registrationC1Description => 'Обязательно для создания аккаунта';

  @override
  String registrationC5Label(String appName) {
    return 'Хочу получать новости и предложения от приложения $appName';
  }

  @override
  String get registrationC5Description => 'Необязательно';

  @override
  String get registrationContinue => 'Продолжить';

  @override
  String get registrationProfileHeadline => 'О вас';

  @override
  String get registrationProfileDescription => 'Это имя увидят другие люди.';

  @override
  String get registrationNameLabel => 'Имя';

  @override
  String registrationNameHelper(int min, int max) {
    return 'От $min до $max символов';
  }

  @override
  String registrationNameTooShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Введите не меньше $count символа',
      many: 'Введите не меньше $count символов',
      few: 'Введите не меньше $count символов',
      one: 'Введите не меньше $count символа',
    );
    return '$_temp0';
  }

  @override
  String registrationNameTooLong(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не больше $count символа',
      many: 'Не больше $count символов',
      few: 'Не больше $count символов',
      one: 'Не больше $count символа',
    );
    return '$_temp0';
  }

  @override
  String registrationNameInvalid(int min, int max) {
    return 'Это имя нельзя использовать. Введите имя от $min до $max символов.';
  }

  @override
  String get registrationNameNotAllowed =>
      'Это имя нарушает Правила сообщества. Выберите другое.';

  @override
  String get registrationSubmit => 'Создать аккаунт';

  @override
  String get registrationErrorConsentRequired =>
      'Чтобы продолжить, примите Пользовательское соглашение и Политику конфиденциальности.';

  @override
  String get registrationErrorTokenInvalid =>
      'Время входа истекло. Введите номер телефона ещё раз.';

  @override
  String get registrationErrorDocumentsChanged =>
      'Документы обновились. Закройте регистрацию и начните её заново.';

  @override
  String get registrationErrorAlreadyRegistered =>
      'У этого номера уже есть аккаунт. Войдите в него.';

  @override
  String registrationErrorRateLimited(String time) {
    return 'Слишком много попыток. Повторите в $time.';
  }

  @override
  String get registrationErrorRateLimitedNoTime =>
      'Слишком много попыток. Повторите позже.';

  @override
  String get registrationPersonalDataLink =>
      'Согласие на обработку персональных данных';

  @override
  String registrationPersonalDataSummary(String appName) {
    return 'Давая это согласие, вы разрешаете приложению $appName обрабатывать номер телефона и имя, чтобы создать и вести ваш аккаунт. Отозвать согласие можно, удалив аккаунт.';
  }

  @override
  String get registrationMarketingLink =>
      'Согласие на получение новостей и предложений';

  @override
  String registrationMarketingSummary(String appName) {
    return 'С этим согласием $appName может присылать вам новости о приложении и предложения. Оно необязательно, не влияет на аккаунт и отзывается в любой момент.';
  }

  @override
  String registrationErrorRateLimitedOn(String date, String time) {
    return 'Слишком много попыток. Повторите $date в $time.';
  }

  @override
  String get registrationErrorSessionNotSaved =>
      'Аккаунт создан. Войдите, чтобы продолжить.';

  @override
  String get authOr => 'или';

  @override
  String authProviderCancelled(String provider) {
    String _temp0 = intl.Intl.selectLogic(
      provider,
      {
        'apple': 'Apple',
        'google': 'Google',
        'other': 'этот сервис',
      },
    );
    return 'Вход через $_temp0 отменён. Можно войти по номеру телефона.';
  }

  @override
  String authProviderFailed(String provider) {
    String _temp0 = intl.Intl.selectLogic(
      provider,
      {
        'apple': 'Apple',
        'google': 'Google',
        'other': 'этот сервис',
      },
    );
    return 'Не удалось войти через $_temp0. Попробуйте ещё раз или войдите по номеру телефона.';
  }

  @override
  String authProviderUnavailable(String provider) {
    String _temp0 = intl.Intl.selectLogic(
      provider,
      {
        'apple': 'Apple',
        'google': 'Google',
        'other': 'этот сервис',
      },
    );
    return 'Вход через $_temp0 сейчас недоступен. Войдите по номеру телефона.';
  }

  @override
  String authProviderTokenInvalid(String provider) {
    String _temp0 = intl.Intl.selectLogic(
      provider,
      {
        'apple': 'аккаунт Apple',
        'google': 'аккаунт Google',
        'other': 'аккаунт',
      },
    );
    return 'Не удалось подтвердить $_temp0. Попробуйте ещё раз или войдите по номеру телефона.';
  }

  @override
  String get phoneVerificationTitle => 'Номер телефона';

  @override
  String get phoneVerificationHeadline => 'Добавьте номер телефона';

  @override
  String get phoneVerificationDescription =>
      'Чтобы участвовать в событиях и публиковать их, подтвердите номер телефона. Мы отправим код в SMS.';

  @override
  String get phoneVerificationDone => 'Номер телефона подтверждён';

  @override
  String get phoneVerificationAlreadyVerified => 'Этот номер уже подтверждён';

  @override
  String get phoneVerificationLinkTitle => 'Связать аккаунты';

  @override
  String get phoneVerificationLinkHeadline => 'У этого номера уже есть аккаунт';

  @override
  String phoneVerificationLinkDescription(String name) {
    return 'Этот номер принадлежит аккаунту пользователя $name. Если подтвердить, вы войдёте в тот аккаунт, а этот способ входа будет к нему присоединён.';
  }

  @override
  String get phoneVerificationLinkConfirm => 'Связать и продолжить';

  @override
  String get phoneVerificationLinkCancel => 'Отмена';

  @override
  String get phoneVerificationLinkDeletedAccount => 'Удалённый пользователь';

  @override
  String get phoneVerificationLinkExpired =>
      'Срок подтверждения истёк. Введите номер телефона ещё раз.';

  @override
  String get phoneVerificationLinkNotAllowed => 'Эти аккаунты нельзя связать.';

  @override
  String get appUpdateBannerTitle => 'Доступна новая версия';

  @override
  String get appUpdateAction => 'Обновить';

  @override
  String get appUpdateRequiredTitle => 'Обновите приложение';

  @override
  String get appUpdateRequiredDescription =>
      'Эта версия приложения больше не поддерживается. Обновите приложение, чтобы продолжить.';

  @override
  String get appUpdateStoreFailedDescription =>
      'Не удалось открыть магазин приложений. Повторите попытку или найдите приложение в магазине вручную.';

  @override
  String maintenanceBannerTitle(String date, String start, String end) {
    return 'Плановые работы $date $start–$end';
  }

  @override
  String maintenanceBannerTitleMultiDay(String start, String end) {
    return 'Плановые работы $start – $end';
  }

  @override
  String maintenanceBlockingTitle(String end) {
    return 'Приложение на техническом обслуживании до $end';
  }

  @override
  String get maintenanceBlockingDescription =>
      'Несохранённые изменения не потеряются. Повторите попытку чуть позже.';

  @override
  String get updateAndMaintenanceRetry => 'Повторить';

  @override
  String pendingActionTitle(String action) {
    return 'Продолжить: $action?';
  }

  @override
  String get pendingActionConfirm => 'Продолжить';

  @override
  String get pendingActionCancel => 'Отмена';

  @override
  String get pendingActionFailed =>
      'Не удалось выполнить действие. Попробуйте ещё раз.';

  @override
  String get authDocuments => 'Документы и правила';
}
