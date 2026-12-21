// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:client_notifications/src/common/data/datasources/firebase_push_setup.dart'
    as _i452;
import 'package:client_notifications/src/common/data/repositories/firebase_push_repository.dart'
    as _i1064;
import 'package:client_notifications/src/common/data/repositories/in_memory_notification_unread_repository.dart'
    as _i902;
import 'package:client_notifications/src/common/data/repositories/unavailable_push_repository.dart'
    as _i450;
import 'package:client_notifications/src/common/domain/push_received_signal.dart'
    as _i151;
import 'package:client_notifications/src/common/domain/repositories/notification_read_state.dart'
    as _i643;
import 'package:client_notifications/src/common/domain/repositories/notification_unread_repository.dart'
    as _i895;
import 'package:client_notifications/src/common/domain/repositories/push_repository.dart'
    as _i881;
import 'package:client_notifications/src/features/notification_badge/domain/usecases/refresh_notification_badge_use_case.dart'
    as _i220;
import 'package:client_notifications/src/features/notification_center/data/datasources/notification_data_source.dart'
    as _i896;
import 'package:client_notifications/src/features/notification_center/data/di/notification_read_state_module.dart'
    as _i170;
import 'package:client_notifications/src/features/notification_center/data/repositories/local_notification_cache.dart'
    as _i402;
import 'package:client_notifications/src/features/notification_center/data/repositories/notification_repository_impl.dart'
    as _i1015;
import 'package:client_notifications/src/features/notification_center/domain/repositories/notification_cache.dart'
    as _i745;
import 'package:client_notifications/src/features/notification_center/domain/repositories/notification_repository.dart'
    as _i143;
import 'package:client_notifications/src/features/notification_center/domain/usecases/load_next_notifications_use_case.dart'
    as _i518;
import 'package:client_notifications/src/features/notification_center/domain/usecases/load_notifications_use_case.dart'
    as _i841;
import 'package:client_notifications/src/features/notification_center/domain/usecases/mark_all_notifications_read_use_case.dart'
    as _i24;
import 'package:client_notifications/src/features/notification_center/domain/usecases/open_notification_use_case.dart'
    as _i1069;
import 'package:client_notifications/src/features/notification_center/presentation/blocs/notification_center_bloc.dart'
    as _i677;
import 'package:client_notifications/src/features/notification_settings/data/datasources/notification_settings_data_source.dart'
    as _i394;
import 'package:client_notifications/src/features/notification_settings/data/repositories/notification_settings_repository_impl.dart'
    as _i490;
import 'package:client_notifications/src/features/notification_settings/domain/repositories/notification_settings_repository.dart'
    as _i58;
import 'package:client_notifications/src/features/notification_settings/domain/usecases/load_notification_settings_use_case.dart'
    as _i882;
import 'package:client_notifications/src/features/notification_settings/domain/usecases/set_notification_kind_use_case.dart'
    as _i40;
import 'package:client_notifications/src/features/notification_settings/presentation/blocs/notification_settings_bloc.dart'
    as _i1014;
import 'package:client_notifications/src/features/push_messages/domain/usecases/watch_foreground_push_use_case.dart'
    as _i708;
import 'package:client_notifications/src/features/push_messages/domain/usecases/watch_push_opens_use_case.dart'
    as _i263;
import 'package:client_notifications/src/features/push_permission/data/repositories/local_push_prompt_repository.dart'
    as _i808;
import 'package:client_notifications/src/features/push_permission/domain/repositories/push_prompt_repository.dart'
    as _i719;
import 'package:client_notifications/src/features/push_permission/domain/usecases/dismiss_push_prompt_use_case.dart'
    as _i114;
import 'package:client_notifications/src/features/push_permission/domain/usecases/enable_push_use_case.dart'
    as _i991;
import 'package:client_notifications/src/features/push_permission/domain/usecases/get_push_prompt_use_case.dart'
    as _i969;
import 'package:client_notifications/src/features/push_permission/domain/usecases/open_push_settings_use_case.dart'
    as _i163;
import 'package:client_notifications/src/features/push_permission/presentation/blocs/push_prompt_bloc.dart'
    as _i300;
import 'package:client_notifications/src/features/push_token/data/datasources/device_locale_data_source.dart'
    as _i564;
import 'package:client_notifications/src/features/push_token/data/datasources/platform_device_locale_data_source.dart'
    as _i329;
import 'package:client_notifications/src/features/push_token/data/datasources/push_token_data_source.dart'
    as _i957;
import 'package:client_notifications/src/features/push_token/data/repositories/push_token_repository_impl.dart'
    as _i758;
import 'package:client_notifications/src/features/push_token/domain/push_token_domain.dart'
    as _i1019;
import 'package:client_notifications/src/features/push_token/domain/repositories/push_token_repository.dart'
    as _i196;
import 'package:client_notifications/src/features/push_token/domain/usecases/sync_push_token_use_case.dart'
    as _i240;
import 'package:client_notifications/src/features/push_token/domain/usecases/unregister_push_token_use_case.dart'
    as _i156;
import 'package:client_notifications/src/features/push_token/domain/usecases/watch_push_token_rotation_use_case.dart'
    as _i622;
import 'package:core/core.dart' as _i494;
import 'package:injectable/injectable.dart' as _i526;

const String _noGms = 'noGms';
const String _gms = 'gms';

class ClientNotificationsPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final notificationReadStateModule = _$NotificationReadStateModule();
    gh.lazySingleton<_i151.PushReceivedSignal>(
      () => _i151.PushReceivedSignal(),
      dispose: (i) => i.dispose(),
    );
    gh.singleton<_i719.PushPromptRepository>(
      () => _i808.LocalPushPromptRepository(gh<_i494.LocalStorage>()),
    );
    gh.lazySingleton<_i881.PushRepository>(
      () => _i450.UnavailablePushRepository(),
      registerFor: {_noGms},
    );
    gh.lazySingleton<_i452.FirebasePushSetup>(
      () => _i452.FirebasePushSetup.fromEnv(),
      registerFor: {_gms},
    );
    gh.lazySingleton<_i895.NotificationUnreadRepository>(
      () => _i902.InMemoryNotificationUnreadRepository(),
    );
    gh.lazySingleton<_i564.DeviceLocaleDataSource>(
      () => _i329.PlatformDeviceLocaleDataSource(),
    );
    gh.singleton<_i745.NotificationCache>(
      () => _i402.LocalNotificationCache(gh<_i494.LocalStorage>()),
    );
    gh.lazySingleton<_i114.DismissPushPromptUseCase>(
      () => _i114.DismissPushPromptUseCase(gh<_i719.PushPromptRepository>()),
    );
    gh.singleton<_i143.NotificationRepository>(
      () =>
          _i1015.NotificationRepositoryImpl(gh<_i896.NotificationDataSource>()),
    );
    gh.lazySingleton<_i841.LoadNotificationsUseCase>(
      () => _i841.LoadNotificationsUseCase(
        gh<_i143.NotificationRepository>(),
        gh<_i745.NotificationCache>(),
        gh<_i895.NotificationUnreadRepository>(),
      ),
    );
    gh.singleton<_i58.NotificationSettingsRepository>(
      () => _i490.NotificationSettingsRepositoryImpl(
        gh<_i394.NotificationSettingsDataSource>(),
      ),
    );
    gh.singleton<_i196.PushTokenRepository>(
      () => _i758.PushTokenRepositoryImpl(
        gh<_i957.PushTokenDataSource>(),
        gh<_i564.DeviceLocaleDataSource>(),
      ),
    );
    gh.lazySingleton<_i24.MarkAllNotificationsReadUseCase>(
      () => _i24.MarkAllNotificationsReadUseCase(
        gh<_i143.NotificationRepository>(),
        gh<_i895.NotificationUnreadRepository>(),
      ),
    );
    gh.lazySingleton<_i1069.OpenNotificationUseCase>(
      () => _i1069.OpenNotificationUseCase(
        gh<_i143.NotificationRepository>(),
        gh<_i895.NotificationUnreadRepository>(),
      ),
    );
    gh.lazySingleton<_i643.NotificationReadState>(
      () => notificationReadStateModule.notificationReadState(
        gh<_i143.NotificationRepository>(),
      ),
    );
    gh.lazySingleton<_i881.PushRepository>(
      () =>
          _i1064.FirebasePushRepository.firebase(gh<_i452.FirebasePushSetup>()),
      registerFor: {_gms},
    );
    gh.lazySingleton<_i969.GetPushPromptUseCase>(
      () => _i969.GetPushPromptUseCase(
        gh<_i881.PushRepository>(),
        gh<_i719.PushPromptRepository>(),
      ),
    );
    gh.lazySingleton<_i220.RefreshNotificationBadgeUseCase>(
      () => _i220.RefreshNotificationBadgeUseCase(
        gh<_i643.NotificationReadState>(),
        gh<_i895.NotificationUnreadRepository>(),
      ),
    );
    gh.lazySingleton<_i163.OpenPushSettingsUseCase>(
      () => _i163.OpenPushSettingsUseCase(gh<_i881.PushRepository>()),
    );
    gh.lazySingleton<_i240.SyncPushTokenUseCase>(
      () => _i240.SyncPushTokenUseCase(
        gh<_i881.PushRepository>(),
        gh<_i196.PushTokenRepository>(),
      ),
    );
    gh.lazySingleton<_i156.UnregisterPushTokenUseCase>(
      () => _i156.UnregisterPushTokenUseCase(
        gh<_i881.PushRepository>(),
        gh<_i196.PushTokenRepository>(),
      ),
    );
    gh.lazySingleton<_i263.WatchPushOpensUseCase>(
      () => _i263.WatchPushOpensUseCase(
        gh<_i881.PushRepository>(),
        gh<_i643.NotificationReadState>(),
        gh<_i895.NotificationUnreadRepository>(),
      ),
    );
    gh.lazySingleton<_i882.LoadNotificationSettingsUseCase>(
      () => _i882.LoadNotificationSettingsUseCase(
        gh<_i58.NotificationSettingsRepository>(),
      ),
    );
    gh.lazySingleton<_i40.SetNotificationKindUseCase>(
      () => _i40.SetNotificationKindUseCase(
        gh<_i58.NotificationSettingsRepository>(),
      ),
    );
    gh.factory<_i1014.NotificationSettingsBloc>(
      () => _i1014.NotificationSettingsBloc(
        gh<_i882.LoadNotificationSettingsUseCase>(),
        gh<_i40.SetNotificationKindUseCase>(),
      ),
    );
    gh.lazySingleton<_i518.LoadNextNotificationsUseCase>(
      () => _i518.LoadNextNotificationsUseCase(
        gh<_i143.NotificationRepository>(),
      ),
    );
    gh.lazySingleton<_i622.WatchPushTokenRotationUseCase>(
      () => _i622.WatchPushTokenRotationUseCase(
        gh<_i881.PushRepository>(),
        gh<_i240.SyncPushTokenUseCase>(),
      ),
    );
    gh.lazySingleton<_i991.EnablePushUseCase>(
      () => _i991.EnablePushUseCase(
        gh<_i881.PushRepository>(),
        gh<_i719.PushPromptRepository>(),
        gh<_i1019.SyncPushTokenUseCase>(),
      ),
    );
    gh.factory<_i300.PushPromptBloc>(
      () => _i300.PushPromptBloc(
        gh<_i969.GetPushPromptUseCase>(),
        gh<_i991.EnablePushUseCase>(),
        gh<_i114.DismissPushPromptUseCase>(),
        gh<_i163.OpenPushSettingsUseCase>(),
      ),
    );
    gh.lazySingleton<_i708.WatchForegroundPushUseCase>(
      () => _i708.WatchForegroundPushUseCase(
        gh<_i881.PushRepository>(),
        gh<_i643.NotificationReadState>(),
        gh<_i895.NotificationUnreadRepository>(),
        gh<_i151.PushReceivedSignal>(),
      ),
    );
    gh.factoryParam<_i677.NotificationCenterBloc, String, dynamic>(
      (
        userId,
        _,
      ) => _i677.NotificationCenterBloc(
        userId,
        gh<_i841.LoadNotificationsUseCase>(),
        gh<_i518.LoadNextNotificationsUseCase>(),
        gh<_i1069.OpenNotificationUseCase>(),
        gh<_i24.MarkAllNotificationsReadUseCase>(),
      ),
    );
  }
}

class _$NotificationReadStateModule extends _i170.NotificationReadStateModule {}
