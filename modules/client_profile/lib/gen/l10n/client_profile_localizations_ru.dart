// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'client_profile_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class ClientProfileLocalizationsRu extends ClientProfileLocalizations {
  ClientProfileLocalizationsRu([String locale = 'ru']) : super(locale);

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
  String get profileEditTitle => 'Редактировать профиль';

  @override
  String get revokeSession => 'Завершить сеанс';

  @override
  String get revokeSessionDialogMessage =>
      'На том устройстве нужно будет войти снова.';

  @override
  String get revokeSessionDialogTitle => 'Завершить этот сеанс?';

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
  String accountRestrictedUntil(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Приостановлен до $dateString';
  }

  @override
  String get accountRestrictedCheckAgain => 'Проверить снова';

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
      'Это имя нельзя использовать. Выберите другое.';

  @override
  String get photoSheetAvatarTitle => 'Фото профиля';

  @override
  String get photoChange => 'Изменить фото';

  @override
  String get photoRemove => 'Удалить фото';

  @override
  String get photoEditorTitle => 'Обрезка фото';

  @override
  String get photoUpdated => 'Фото обновлено';

  @override
  String get photoRemoved => 'Фото удалено';

  @override
  String get photoErrorTooLarge =>
      'Фото больше 10 МБ. Выберите файл меньшего размера.';

  @override
  String get photoErrorFormat =>
      'Используйте фото в формате JPEG, PNG или HEIC.';

  @override
  String get photoAccessTitle => 'Разрешите доступ';

  @override
  String get photoAccessDescription =>
      'Чтобы поставить фото профиля, приложению нужен доступ к фотографиям или камере. Профиль не изменился.';

  @override
  String get photoAccessSettingsNotOpened =>
      'Не удалось открыть настройки. Откройте их на устройстве самостоятельно.';

  @override
  String get photoAccessOpenSettings => 'Открыть настройки';

  @override
  String get sessionsThisDevice => 'Это устройство';

  @override
  String get sessionsPlatformIos => 'iOS';

  @override
  String get sessionsPlatformAndroid => 'Android';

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
  String deleteAccountErasure(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дня',
      many: '$days дней',
      few: '$days дня',
      one: '$days день',
    );
    return 'Ваши персональные данные будут удалены не позднее чем через $_temp0. Вы выйдете сразу и больше не сможете войти.';
  }

  @override
  String get deleteAccountDeletedUser =>
      'Профиль, фото и список устройств будут удалены.';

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
      'Вы можете получить копию своих данных. Копия готовится файлом, это может занять время.';

  @override
  String dataExportPreparing(String requested, String due) {
    return 'Готовится. Запрошено $requested; будет готово не позднее $due.';
  }

  @override
  String dataExportReady(String expires) {
    return 'Готово. Скачать можно до $expires.';
  }

  @override
  String get dataExportExpired =>
      'Срок ссылки истёк. Можно запросить новую копию.';

  @override
  String get dataExportLinkNotOpened =>
      'Не удалось открыть ссылку для скачивания. Попробуйте ещё раз.';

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
  String get profileEditorCancel => 'Отмена';

  @override
  String get profileEditorDone => 'Готово';

  @override
  String get dataExportContentsHeader => 'Что будет в файле';

  @override
  String get dataExportContentProfile => 'Профиль и данные аккаунта';

  @override
  String get dataExportContentsFooter =>
      'Данных других людей в файле не будет.';

  @override
  String get profileWallTitle => 'Создайте свой профиль';

  @override
  String get profileWallDescription =>
      'С профилем можно настроить приложение под себя и управлять своими данными.';

  @override
  String get profileWallBenefitProfile => 'Профиль с именем и фото';

  @override
  String get profileWallBenefitSettings => 'Настройки, согласия и данные';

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
  String get accountEditProfile => 'Изменить профиль';

  @override
  String get accountChangePassword => 'Изменить пароль';

  @override
  String get accountSignOut => 'Выйти';

  @override
  String get accountSignOutDialogTitle => 'Выйти из аккаунта?';

  @override
  String get accountSignOutDialogMessage =>
      'Чтобы пользоваться аккаунтом, придётся войти снова.';

  @override
  String get photoFromLibrary => 'Выбрать из галереи';

  @override
  String get photoFromCamera => 'Сделать снимок';

  @override
  String photoUploading(int percent) {
    return 'Загрузка фото, $percent%';
  }

  @override
  String get accountRestrictedMessage => 'Доступ к аккаунту сейчас ограничен.';

  @override
  String get accountRestrictedContactSupport => 'Связаться с поддержкой';

  @override
  String get accountRestrictedContactFailed =>
      'Не удалось открыть контакт. Попробуйте позже.';

  @override
  String get sessionsPlatformOther => 'Другое устройство';

  @override
  String sessionsDeviceTitle(String label, String platform) {
    return '$label · $platform';
  }

  @override
  String get sessionsDetailsSeparator => ' · ';

  @override
  String get sessionExpiredTitle => 'Сессия истекла';

  @override
  String get sessionExpiredDescription =>
      'Войдите снова, чтобы продолжить с того же места.';

  @override
  String get sessionExpiredSignIn => 'Войти';

  @override
  String get sessionExpiredNotNow => 'Не сейчас';

  @override
  String get sessionRevokedTitle => 'Вы вышли из аккаунта';

  @override
  String get sessionRevokedDescription => 'Войдите снова, чтобы продолжить.';

  @override
  String get sessionRevokedOk => 'Понятно';
}
