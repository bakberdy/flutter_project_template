// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_profile_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class ClientProfileLocalizationsRu extends ClientProfileLocalizations {
  ClientProfileLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get logout => 'Выйти';

  @override
  String get dismiss => 'Закрыть';

  @override
  String get profileEditDiscardChanges => 'Выйти без сохранения';

  @override
  String get profileEditDiscardChangesMessage =>
      'Изменения профиля ещё не сохранены.';

  @override
  String get profileEditDiscardChangesTitle => 'Выйти без сохранения?';

  @override
  String get profileEditLogout => 'Выйти';

  @override
  String get profileEditTitle => 'Редактировать профиль';

  @override
  String get revokeSession => 'Отозвать';

  @override
  String get revokeSessionDialogMessage =>
      'На этом устройстве потребуется войти снова.';

  @override
  String get revokeSessionDialogTitle => 'Отозвать этот сеанс?';

  @override
  String get sessionsRetry => 'Повторить';

  @override
  String sessionsSessionLastActive(String formatted) {
    return 'Последняя активность: $formatted';
  }

  @override
  String get sessionsTitle => 'Устройства';

  @override
  String get accountRestrictedSuspendedTitle => 'Ваш аккаунт приостановлен';

  @override
  String get accountRestrictedBannedTitle => 'Ваш аккаунт заблокирован';

  @override
  String get accountRestrictedGenericReason =>
      'Модератор ограничил ваш аккаунт.';

  @override
  String accountRestrictedUntil(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Приостановлен до $dateString';
  }

  @override
  String get accountRestrictedCheckAgain => 'Проверить снова';

  @override
  String get accountRestrictedAppeal => 'Обжаловать';

  @override
  String get accountRestrictedSignOut => 'Выйти';

  @override
  String get userDeletionRequestedTitle => 'Аккаунт ожидает удаления';

  @override
  String get userDeletionRequestedMessage =>
      'Этот аккаунт поставлен на удаление, поэтому войти в него нельзя.';

  @override
  String userDeletionRequestedDueOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Он будет удалён $dateString.';
  }

  @override
  String get userDeletionBackToApp => 'Вернуться в приложение';

  @override
  String get userDeletionSignOut => 'Выйти';

  @override
  String get userDeletedTitle => 'Ваш аккаунт удалён';

  @override
  String get userDeletedMessage =>
      'Этот аккаунт был окончательно удалён. Чтобы продолжить, войдите в другой аккаунт.';

  @override
  String get ownProfileEventsCreated => 'Создано встреч';

  @override
  String get ownProfileEventsAttended => 'Посещено встреч';

  @override
  String get ownProfileRateLabel => 'Явка на ваших встречах';

  @override
  String get ownProfileRateNote =>
      'Появится после 3 встреч с отметкой о посещении';

  @override
  String get ownProfileCancellationsLabel => 'Отмен за 90 дней';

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
      other: '$count месяца в приложении',
      many: '$count месяцев в приложении',
      few: '$count месяца в приложении',
      one: '$count месяц в приложении',
      zero: 'Меньше месяца в приложении',
    );
    return '$_temp0';
  }

  @override
  String get ownProfileCommercial => 'Коммерческий';

  @override
  String get ownProfileInterestsTitle => 'Интересы';

  @override
  String get ownProfileLanguagesTitle => 'Языки';

  @override
  String get ownProfileLanguageRu => 'Русский';

  @override
  String get ownProfileLanguageKk => 'Казахский';

  @override
  String get ownProfileLanguageEn => 'Английский';

  @override
  String get ownProfileLanguageOther => 'Другой';

  @override
  String get ownProfileLoadingTitle => 'Загружаем ваш профиль';

  @override
  String get ownProfileLoadingDescription => 'Это займёт немного времени.';

  @override
  String get ownProfileErrorTitle => 'Не удалось загрузить профиль';

  @override
  String get ownProfileOfflineTitle => 'Нет подключения';

  @override
  String get ownProfileOfflineDescription =>
      'Подключитесь к интернету и повторите попытку.';

  @override
  String get ownProfileRetry => 'Повторить';

  @override
  String get ownReliabilityTitle => 'Ваша надёжность';

  @override
  String get ownReliabilityPending =>
      'Появится после 5 подтверждений. Видно только вам.';

  @override
  String ownReliabilityBasedOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'На основе $count подтверждённой встречи',
      many: 'На основе $count подтверждённых встреч',
      few: 'На основе $count подтверждённых встреч',
      one: 'На основе $count подтверждённой встречи',
    );
    return '$_temp0. Видно только вам.';
  }

  @override
  String ownReliabilityRestrictedSince(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Ограничение действует с $dateString';
  }

  @override
  String get ownReliabilityAppeal => 'Оспорить';

  @override
  String get ownReliabilityAppealUnderReview =>
      'Ваша апелляция на рассмотрении';

  @override
  String get ownReliabilityAppealUpheld => 'Апелляция удовлетворена';

  @override
  String get ownReliabilityAppealRejected => 'Апелляция отклонена';

  @override
  String get ownProfileValueUnavailable => '—';

  @override
  String get ownProfileEdit => 'Изменить';

  @override
  String get publicProfileRateLabel => 'Явка на проведённых встречах';

  @override
  String get publicProfileLoadingTitle => 'Загружаем профиль';

  @override
  String get publicProfileLoadingDescription => 'Это займёт немного времени.';

  @override
  String get publicProfileErrorTitle => 'Не удалось загрузить профиль';

  @override
  String get publicProfileUnavailableTitle => 'Профиль недоступен';

  @override
  String get publicProfileUnavailableDescription =>
      'Вы не можете посмотреть этот профиль.';

  @override
  String get publicProfileDeletedTitle => 'Удалённый пользователь';

  @override
  String get publicProfileDeletedDescription => 'Этот аккаунт удалён.';

  @override
  String get publicProfileBack => 'Назад';

  @override
  String get profileEditorSave => 'Сохранить';

  @override
  String get profileEditorSaved => 'Сохранено';

  @override
  String get profileEditorNameLabel => 'Имя';

  @override
  String profileEditorNameHelper(int min, int max) {
    return '$min–$max символов';
  }

  @override
  String profileEditorNameTooShort(int min) {
    return 'Имя должно содержать не менее $min символов';
  }

  @override
  String profileEditorNameTooLong(int max) {
    return 'Имя должно содержать не более $max символов';
  }

  @override
  String profileEditorNameInvalid(int min, int max) {
    return 'Имя должно содержать $min–$max символов';
  }

  @override
  String get profileEditorNameNotAllowed =>
      'Это имя не разрешено Правилами сообщества. Выберите другое.';

  @override
  String get profileEditorInterestsTitle => 'Интересы';

  @override
  String get profileEditorLanguagesTitle => 'Языки, на которых вы говорите';

  @override
  String get profileEditorCityLabel => 'Город';

  @override
  String get profileEditorCatalogInvalid =>
      'Некоторые варианты изменились. Проверьте выбор и сохраните снова.';

  @override
  String get photoSheetAvatarTitle => 'Фото профиля';

  @override
  String get photoSheetCoverTitle => 'Обложка';

  @override
  String get photoChange => 'Изменить фото';

  @override
  String get photoDescribe => 'Описание фото';

  @override
  String get photoRemove => 'Удалить фото';

  @override
  String get coverAdd => 'Добавить обложку';

  @override
  String get coverChange => 'Изменить обложку';

  @override
  String get coverDescribe => 'Описание обложки';

  @override
  String get coverRemove => 'Удалить обложку';

  @override
  String get photoEditorTitle => 'Обрезка фото';

  @override
  String get photoUpdated => 'Фото обновлено';

  @override
  String get photoRemoved => 'Фото удалено';

  @override
  String get photoUndo => 'Отменить';

  @override
  String get photoDescriptionLabel => 'Описание';

  @override
  String photoDescriptionHelper(int max) {
    return 'До $max символов. Его зачитывают программы чтения с экрана.';
  }

  @override
  String get photoDescriptionSave => 'Сохранить';

  @override
  String get photoDescriptionSaved => 'Описание сохранено';

  @override
  String get photoErrorTooLarge =>
      'Фото больше 10 МБ. Выберите файл меньшего размера.';

  @override
  String get photoErrorFormat =>
      'Используйте фото в формате JPEG, PNG или HEIC.';

  @override
  String get photoAccessTitle => 'Разрешите доступ к фото';

  @override
  String get photoAccessDescription =>
      'Приложению нужен доступ к фотографиям на устройстве, чтобы поставить фото. Профиль не изменился.';

  @override
  String get photoAccessOpenSettings => 'Открыть настройки';

  @override
  String get sessionsThisDevice => 'Это устройство';

  @override
  String get sessionsPlatformIos => 'iOS';

  @override
  String get sessionsPlatformAndroid => 'Android';

  @override
  String get sessionsPlatformWeb => 'Веб';

  @override
  String get sessionsOthersEmptyTitle => 'Других устройств нет';

  @override
  String get sessionsOthersEmptyDescription =>
      'Вы вошли только на этом устройстве.';

  @override
  String get revokeOthers => 'Выйти на всех остальных устройствах';

  @override
  String get revokeOthersDialogTitle => 'Выйти на всех остальных устройствах?';

  @override
  String get revokeOthersDialogMessage =>
      'На остальных устройствах нужно будет войти снова. Здесь вы останетесь в аккаунте.';

  @override
  String get revokeCurrentDialogTitle => 'Выйти на этом устройстве?';

  @override
  String get revokeCurrentDialogMessage =>
      'На этом устройстве нужно будет войти снова.';

  @override
  String get sessionsOfflineTitle => 'Нет подключения';

  @override
  String get sessionsErrorTitle => 'Не удалось загрузить устройства';

  @override
  String get deleteAccountTitle => 'Удаление аккаунта';

  @override
  String get deleteAccountHeadline => 'Удалить аккаунт?';

  @override
  String get deleteAccountIntro => 'Прежде чем продолжить, вот что произойдёт:';

  @override
  String deleteAccountEvents(int events, int participants) {
    String _temp0 = intl.Intl.pluralLogic(
      events,
      locale: localeName,
      other:
          'Ваши $events предстоящих встреч будут отменены, участников ($participants) уведомят.',
      many:
          'Ваши $events предстоящих встреч будут отменены, участников ($participants) уведомят.',
      few:
          'Ваши $events предстоящие встречи будут отменены, участников ($participants) уведомят.',
      one:
          'Ваша предстоящая встреча будет отменена, участников ($participants) уведомят.',
      zero: 'У вас нет предстоящих встреч для отмены.',
    );
    return '$_temp0';
  }

  @override
  String deleteAccountJoins(int joins, int waitlist) {
    String _temp0 = intl.Intl.pluralLogic(
      joins,
      locale: localeName,
      other: '$joins встреч, в которых вы участвуете, уберут из ваших планов.',
      many: '$joins встреч, в которых вы участвуете, уберут из ваших планов.',
      few: '$joins встречи, в которых вы участвуете, уберут из ваших планов.',
      one: '$joins встречу, в которой вы участвуете, уберут из ваших планов.',
      zero: 'Вы ни в одной встрече не участвуете.',
    );
    String _temp1 = intl.Intl.pluralLogic(
      waitlist,
      locale: localeName,
      other: 'Вы также покинете $waitlist листов ожидания.',
      many: 'Вы также покинете $waitlist листов ожидания.',
      few: 'Вы также покинете $waitlist листа ожидания.',
      one: 'Вы также покинете $waitlist лист ожидания.',
      zero: '',
    );
    return '$_temp0 $_temp1';
  }

  @override
  String deleteAccountErasure(int days) {
    return 'Ваши персональные данные будут удалены не позднее чем через $days рабочих дней. Вы выйдете сразу и больше не сможете войти.';
  }

  @override
  String get deleteAccountDeletedUser =>
      'Другие люди увидят ваш профиль как «Удалённый пользователь».';

  @override
  String get deleteAccountAction => 'Удалить аккаунт';

  @override
  String get deleteAccountDialogTitle => 'Удалить аккаунт?';

  @override
  String get deleteAccountDialogMessage => 'Это нельзя отменить.';

  @override
  String get deleteAccountConfirm => 'Удалить аккаунт';

  @override
  String get deleteAccountLoadingTitle => 'Проверяем аккаунт';

  @override
  String get deleteAccountErrorTitle => 'Не удалось загрузить сведения';

  @override
  String get dataExportTitle => 'Скачать мои данные';

  @override
  String get dataExportIntro =>
      'Вы можете получить копию своих данных: профиль, согласия, встречи, которые вы организовали и в которых участвовали, посещаемость, ваши сообщения и поданные жалобы. Копия готовится файлом, обычно в течение суток и не позднее чем через 15 рабочих дней.';

  @override
  String dataExportPreparing(String requested, String due) {
    return 'Готовится. Запрошено $requested; будет готово не позднее $due.';
  }

  @override
  String dataExportReady(String expires) {
    return 'Готово. Ссылка в приложении действует до $expires.';
  }

  @override
  String get dataExportExpired =>
      'Срок ссылки истёк. Можно запросить новую копию.';

  @override
  String dataExportNextRequest(String when) {
    return 'Запросить снова можно после $when.';
  }

  @override
  String get dataExportRequest => 'Запросить копию';

  @override
  String get dataExportRequestNew => 'Запросить новую копию';

  @override
  String get dataExportRefresh => 'Обновить статус';

  @override
  String get dataExportDownload => 'Скачать';

  @override
  String get dataExportLoadingTitle => 'Проверяем копию данных';

  @override
  String get dataExportErrorTitle => 'Не удалось загрузить статус';

  @override
  String get commercialTitle => 'Я организую на коммерческой основе';

  @override
  String get commercialDescription =>
      'Включите, если берёте с участников плату за свои встречи вне приложения: тренеры, клубы, площадки и гиды. Тогда это обязательно. В профиле и на карточках встреч появится «Коммерческий»; метка — ваше собственное заявление.';

  @override
  String get commercialSetByModerator =>
      'Метку «Коммерческий» в вашем профиле поставил модератор, поэтому снять её нельзя.';

  @override
  String get myRequestsTitle => 'Мои заявки';

  @override
  String get requestsChipActive => 'Активные';

  @override
  String get requestsChipCompleted => 'Завершённые';

  @override
  String get requestsEmptyActiveTitle => 'Активных заявок нет';

  @override
  String get requestsEmptyCompletedTitle => 'Завершённых заявок нет';

  @override
  String get requestsEmptyDescription =>
      'Здесь появятся обжалования, заявки на участие, выгрузки данных и поданные вами жалобы.';

  @override
  String get requestsOfflineNote =>
      'Нет подключения. Показан последний загруженный список.';

  @override
  String get requestsOfflineTitle => 'Нет подключения';

  @override
  String get requestsErrorTitle => 'Не удалось загрузить заявки';

  @override
  String get requestsLoadingTitle => 'Загружаем заявки';

  @override
  String requestRowSubtitle(String subject, String date) {
    return '$subject · $date';
  }

  @override
  String get requestTypeAppeal => 'Обжалование';

  @override
  String get requestTypeJoinRequest => 'Заявка на участие';

  @override
  String get requestTypeExport => 'Выгрузка данных';

  @override
  String get requestTypeReport => 'Жалоба';

  @override
  String get requestTypeModerationDecision => 'Решение модерации';

  @override
  String get requestTypeOther => 'Заявка';

  @override
  String get requestStatusPending => 'Ждёт организатора';

  @override
  String get requestStatusApproved => 'Одобрено';

  @override
  String get requestStatusApprovedWaitlisted => 'Одобрено, в листе ожидания';

  @override
  String get requestStatusDeclined => 'Отклонено';

  @override
  String get requestStatusExpired => 'Истекло';

  @override
  String get requestStatusCancelled => 'Отменено';

  @override
  String get requestStatusUnderReview => 'На рассмотрении';

  @override
  String get requestStatusUpheld => 'Обжалование удовлетворено';

  @override
  String get requestStatusRejected => 'Отклонено';

  @override
  String get requestStatusResolved => 'Решено';

  @override
  String get requestStatusReceived => 'Получено';

  @override
  String get requestStatusInReview => 'На рассмотрении';

  @override
  String get requestStatusAnswered => 'Получен ответ';

  @override
  String get requestStatusClosed => 'Закрыто';

  @override
  String get requestStatusPreparing => 'Готовится';

  @override
  String get requestStatusReady => 'Готово';

  @override
  String get requestStatusApplied => 'Применено';

  @override
  String get requestStatusAppealed => 'Обжаловано';

  @override
  String get requestStatusLifted => 'Снято';

  @override
  String get requestStatusOther => 'Обновлено';

  @override
  String get requestDetailTitle => 'Заявка';

  @override
  String get requestDetailTimeline => 'Статус';

  @override
  String get requestDetailReason => 'Причина';

  @override
  String get requestDetailReplyActionTaken => 'Меры приняты.';

  @override
  String get requestDetailReplyNoViolation => 'Нарушений не найдено.';

  @override
  String requestDetailDeadline(String date) {
    return 'Ответ до $date';
  }

  @override
  String requestDetailActionUntil(String date) {
    return 'Доступно до $date';
  }

  @override
  String get requestDetailNotFound => 'Этой заявки больше нет.';

  @override
  String get requestDetailActionFailed => 'Не получилось. Повторите попытку.';

  @override
  String get publicProfileReport => 'Пожаловаться';

  @override
  String publicProfileBlock(String name) {
    return 'Заблокировать: $name';
  }

  @override
  String get profileEditorCancel => 'Отмена';

  @override
  String get profileEditorDone => 'Готово';

  @override
  String get profileEditorAdd => 'Добавить';

  @override
  String get myRequestsIntro =>
      'Всё, что ждёт ответа: апелляции, заявки на встречи, выгрузка данных и жалобы.';

  @override
  String get dataExportContentsHeader => 'Что будет в файле';

  @override
  String get dataExportContentProfile => 'Профиль и согласия';

  @override
  String get dataExportContentEvents => 'Встречи';

  @override
  String get dataExportContentMessages => 'Ваши сообщения';

  @override
  String get dataExportContentReports => 'Ваши жалобы';

  @override
  String get dataExportContentsFooter =>
      'Данных других людей в файле не будет.';

  @override
  String get profileWallTitle => 'Создайте свой профиль';

  @override
  String get profileWallDescription =>
      'С профилем можно записываться на встречи и проводить свои.';

  @override
  String get profileWallBenefitProfile => 'Профиль с обложкой и интересами';

  @override
  String get profileWallBenefitEvents => 'Создание своих встреч';

  @override
  String get profileWallBenefitSettings => 'Настройки, согласия и данные';

  @override
  String get otherProfileWallTitle =>
      'Зарегистрируйтесь, чтобы открыть профиль';

  @override
  String get otherProfileWallDescription =>
      'Профили людей видны только зарегистрированным пользователям. Регистрация займёт пару минут.';

  @override
  String get otherProfileWallBenefitProfiles =>
      'Профили и статистика организаторов';

  @override
  String get otherProfileWallBenefitJoin => 'Запись на встречи и лист ожидания';

  @override
  String get otherProfileWallBenefitChats => 'Чаты встреч и напоминания';

  @override
  String get requestWallTitle => 'Зарегистрируйтесь, чтобы открыть заявку';

  @override
  String get requestWallDescription =>
      'Ваши заявки видны только вам после входа. Регистрация занимает пару минут.';

  @override
  String get requestActionDownload => 'Скачать';

  @override
  String get requestActionCancelRequest => 'Отменить заявку';

  @override
  String get requestActionOpenReply => 'Открыть ответ';

  @override
  String get requestActionAppeal => 'Обжаловать';

  @override
  String appVersionWithBuild(String version, String buildNumber) {
    return 'Версия $version ($buildNumber)';
  }

  @override
  String appNameValue(String appName) {
    return 'Приложение: $appName';
  }

  @override
  String appPackageNameValue(String packageName) {
    return 'Пакет: $packageName';
  }

  @override
  String appBuildNumberValue(String buildNumber) {
    return 'Номер сборки: $buildNumber';
  }

  @override
  String get profileSettings => 'Настройки';

  @override
  String get commercialScreenTitle => 'Коммерческая деятельность';

  @override
  String get requestTargetEvent => 'Мероприятие';

  @override
  String get requestTargetUser => 'Пользователь';

  @override
  String get requestTargetAvatar => 'Фото профиля';

  @override
  String get requestTargetCoverPhoto => 'Обложка мероприятия';

  @override
  String get requestTargetMessage => 'Сообщение';

  @override
  String get requestTargetInvitation => 'Приглашение';

  @override
  String get requestTargetPlatform => 'Приложение';

  @override
  String get requestTargetPhoto => 'Фото';
}
