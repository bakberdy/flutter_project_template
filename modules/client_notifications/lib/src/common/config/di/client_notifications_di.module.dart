// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:client_notifications/src/common/config/di/notification_unread_module.dart'
    as _i305;
import 'package:client_notifications/src/common/domain/push_received_signal.dart'
    as _i151;
import 'package:client_notifications/src/common/domain/repositories/notification_read_state.dart'
    as _i643;
import 'package:client_notifications/src/features/notification_center/data/datasources/notification_remote_data_source.dart'
    as _i212;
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
import 'package:client_notifications/src/features/notification_center/domain/usecases/load_notifications_use_case.dart'
    as _i841;
import 'package:client_notifications/src/features/notification_center/domain/usecases/mark_all_notifications_read_use_case.dart'
    as _i24;
import 'package:client_notifications/src/features/notification_center/domain/usecases/open_notification_use_case.dart'
    as _i1069;
import 'package:client_notifications/src/features/notification_center/domain/usecases/refresh_notification_badge_use_case.dart'
    as _i845;
import 'package:client_notifications/src/features/notification_center/presentation/blocs/notification_center_bloc.dart'
    as _i677;
import 'package:client_notifications/src/features/notification_settings/data/datasources/notification_settings_remote_data_source.dart'
    as _i549;
import 'package:client_notifications/src/features/notification_settings/data/repositories/notification_settings_repository_impl.dart'
    as _i490;
import 'package:client_notifications/src/features/notification_settings/domain/repositories/notification_settings_repository.dart'
    as _i58;
import 'package:client_notifications/src/features/notification_settings/domain/usecases/load_notification_settings_use_case.dart'
    as _i882;
import 'package:client_notifications/src/features/notification_settings/domain/usecases/set_marketing_consent_use_case.dart'
    as _i236;
import 'package:client_notifications/src/features/notification_settings/domain/usecases/set_notification_type_use_case.dart'
    as _i308;
import 'package:client_notifications/src/features/notification_settings/presentation/blocs/notification_settings_bloc.dart'
    as _i1014;
import 'package:client_notifications/src/features/push/data/datasources/push_token_remote_data_source.dart'
    as _i688;
import 'package:client_notifications/src/features/push/data/gateways/platform_device_locale_reader.dart'
    as _i583;
import 'package:client_notifications/src/features/push/data/gateways/unavailable_push_gateway.dart'
    as _i74;
import 'package:client_notifications/src/features/push/data/repositories/local_push_prompt_store.dart'
    as _i53;
import 'package:client_notifications/src/features/push/data/repositories/push_token_repository_impl.dart'
    as _i25;
import 'package:client_notifications/src/features/push/domain/contracts/device_locale_reader.dart'
    as _i211;
import 'package:client_notifications/src/features/push/domain/gateways/push_gateway.dart'
    as _i335;
import 'package:client_notifications/src/features/push/domain/repositories/push_prompt_store.dart'
    as _i682;
import 'package:client_notifications/src/features/push/domain/repositories/push_token_repository.dart'
    as _i184;
import 'package:client_notifications/src/features/push/domain/usecases/dismiss_push_prompt_use_case.dart'
    as _i27;
import 'package:client_notifications/src/features/push/domain/usecases/enable_push_use_case.dart'
    as _i726;
import 'package:client_notifications/src/features/push/domain/usecases/get_push_prompt_use_case.dart'
    as _i734;
import 'package:client_notifications/src/features/push/domain/usecases/open_push_settings_use_case.dart'
    as _i710;
import 'package:client_notifications/src/features/push/domain/usecases/sync_push_token_use_case.dart'
    as _i382;
import 'package:client_notifications/src/features/push/domain/usecases/unregister_push_token_use_case.dart'
    as _i112;
import 'package:client_notifications/src/features/push/domain/usecases/watch_foreground_push_use_case.dart'
    as _i427;
import 'package:client_notifications/src/features/push/domain/usecases/watch_push_actions_use_case.dart'
    as _i941;
import 'package:client_notifications/src/features/push/domain/usecases/watch_push_opens_use_case.dart'
    as _i65;
import 'package:client_notifications/src/features/push/domain/usecases/watch_push_token_rotation_use_case.dart'
    as _i97;
import 'package:client_notifications/src/features/push/presentation/blocs/push_prompt_bloc.dart'
    as _i241;
import 'package:core/core.dart' as _i494;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/shared.dart' as _i811;

class ClientNotificationsPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final notificationUnreadModule = _$NotificationUnreadModule();
    final notificationReadStateModule = _$NotificationReadStateModule();
    gh.lazySingleton<_i811.NotificationUnreadTracker>(
      () => notificationUnreadModule.notificationUnreadTracker(),
    );
    gh.lazySingleton<_i151.PushReceivedSignal>(
      () => _i151.PushReceivedSignal(),
    );
    gh.singleton<_i549.NotificationSettingsRemoteDataSource>(
      () => _i549.NotificationSettingsRemoteDataSourceImpl(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.singleton<_i212.NotificationRemoteDataSource>(
      () => _i212.NotificationRemoteDataSourceImpl(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.lazySingleton<_i335.PushGateway>(() => _i74.UnavailablePushGateway());
    gh.lazySingleton<_i211.DeviceLocaleReader>(
      () => _i583.PlatformDeviceLocaleReader(),
    );
    gh.singleton<_i682.PushPromptStore>(
      () => _i53.LocalPushPromptStore(gh<_i494.LocalStorage>()),
    );
    gh.singleton<_i745.NotificationCache>(
      () => _i402.LocalNotificationCache(gh<_i494.LocalStorage>()),
    );
    gh.lazySingleton<_i710.OpenPushSettingsUseCase>(
      () => _i710.OpenPushSettingsUseCase(gh<_i335.PushGateway>()),
    );
    gh.singleton<_i688.PushTokenRemoteDataSource>(
      () => _i688.PushTokenRemoteDataSourceImpl(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
      ),
    );
    gh.lazySingleton<_i236.SetMarketingConsentUseCase>(
      () => _i236.SetMarketingConsentUseCase(gh<_i811.MarketingConsentStore>()),
    );
    gh.lazySingleton<_i27.DismissPushPromptUseCase>(
      () => _i27.DismissPushPromptUseCase(gh<_i682.PushPromptStore>()),
    );
    gh.singleton<_i143.NotificationRepository>(
      () => _i1015.NotificationRepositoryImpl(
        gh<_i212.NotificationRemoteDataSource>(),
      ),
    );
    gh.singleton<_i184.PushTokenRepository>(
      () => _i25.PushTokenRepositoryImpl(
        gh<_i688.PushTokenRemoteDataSource>(),
        gh<_i211.DeviceLocaleReader>(),
      ),
    );
    gh.singleton<_i58.NotificationSettingsRepository>(
      () => _i490.NotificationSettingsRepositoryImpl(
        gh<_i549.NotificationSettingsRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i643.NotificationReadState>(
      () => notificationReadStateModule.notificationReadState(
        gh<_i143.NotificationRepository>(),
      ),
    );
    gh.lazySingleton<_i734.GetPushPromptUseCase>(
      () => _i734.GetPushPromptUseCase(
        gh<_i335.PushGateway>(),
        gh<_i682.PushPromptStore>(),
      ),
    );
    gh.lazySingleton<_i841.LoadNotificationsUseCase>(
      () => _i841.LoadNotificationsUseCase(
        gh<_i143.NotificationRepository>(),
        gh<_i745.NotificationCache>(),
        gh<_i811.NotificationUnreadTracker>(),
      ),
    );
    gh.lazySingleton<_i24.MarkAllNotificationsReadUseCase>(
      () => _i24.MarkAllNotificationsReadUseCase(
        gh<_i143.NotificationRepository>(),
        gh<_i811.NotificationUnreadTracker>(),
      ),
    );
    gh.lazySingleton<_i1069.OpenNotificationUseCase>(
      () => _i1069.OpenNotificationUseCase(
        gh<_i143.NotificationRepository>(),
        gh<_i811.NotificationUnreadTracker>(),
      ),
    );
    gh.lazySingleton<_i845.RefreshNotificationBadgeUseCase>(
      () => _i845.RefreshNotificationBadgeUseCase(
        gh<_i143.NotificationRepository>(),
        gh<_i811.NotificationUnreadTracker>(),
      ),
    );
    gh.lazySingleton<_i308.SetNotificationTypeUseCase>(
      () => _i308.SetNotificationTypeUseCase(
        gh<_i58.NotificationSettingsRepository>(),
      ),
    );
    gh.lazySingleton<_i65.WatchPushOpensUseCase>(
      () => _i65.WatchPushOpensUseCase(
        gh<_i335.PushGateway>(),
        gh<_i643.NotificationReadState>(),
        gh<_i811.NotificationUnreadTracker>(),
      ),
    );
    gh.lazySingleton<_i382.SyncPushTokenUseCase>(
      () => _i382.SyncPushTokenUseCase(
        gh<_i335.PushGateway>(),
        gh<_i184.PushTokenRepository>(),
      ),
    );
    gh.lazySingleton<_i112.UnregisterPushTokenUseCase>(
      () => _i112.UnregisterPushTokenUseCase(
        gh<_i335.PushGateway>(),
        gh<_i184.PushTokenRepository>(),
      ),
    );
    gh.lazySingleton<_i882.LoadNotificationSettingsUseCase>(
      () => _i882.LoadNotificationSettingsUseCase(
        gh<_i58.NotificationSettingsRepository>(),
        gh<_i811.MarketingConsentStore>(),
      ),
    );
    gh.factory<_i1014.NotificationSettingsBloc>(
      () => _i1014.NotificationSettingsBloc(
        gh<_i882.LoadNotificationSettingsUseCase>(),
        gh<_i308.SetNotificationTypeUseCase>(),
        gh<_i236.SetMarketingConsentUseCase>(),
      ),
    );
    gh.lazySingleton<_i427.WatchForegroundPushUseCase>(
      () => _i427.WatchForegroundPushUseCase(
        gh<_i335.PushGateway>(),
        gh<_i643.NotificationReadState>(),
        gh<_i811.NotificationUnreadTracker>(),
        gh<_i151.PushReceivedSignal>(),
      ),
    );
    gh.lazySingleton<_i941.WatchPushActionsUseCase>(
      () => _i941.WatchPushActionsUseCase(
        gh<_i335.PushGateway>(),
        gh<_i811.AttendanceConfirmer>(),
        gh<_i643.NotificationReadState>(),
      ),
    );
    gh.lazySingleton<_i726.EnablePushUseCase>(
      () => _i726.EnablePushUseCase(
        gh<_i335.PushGateway>(),
        gh<_i682.PushPromptStore>(),
        gh<_i382.SyncPushTokenUseCase>(),
      ),
    );
    gh.factoryParam<_i677.NotificationCenterBloc, String, dynamic>(
      (
        userId,
        _,
      ) => _i677.NotificationCenterBloc(
        userId,
        gh<_i841.LoadNotificationsUseCase>(),
        gh<_i1069.OpenNotificationUseCase>(),
        gh<_i24.MarkAllNotificationsReadUseCase>(),
      ),
    );
    gh.factory<_i241.PushPromptBloc>(
      () => _i241.PushPromptBloc(
        gh<_i734.GetPushPromptUseCase>(),
        gh<_i726.EnablePushUseCase>(),
        gh<_i27.DismissPushPromptUseCase>(),
        gh<_i710.OpenPushSettingsUseCase>(),
      ),
    );
    gh.lazySingleton<_i97.WatchPushTokenRotationUseCase>(
      () => _i97.WatchPushTokenRotationUseCase(
        gh<_i335.PushGateway>(),
        gh<_i382.SyncPushTokenUseCase>(),
      ),
    );
  }
}

class _$NotificationUnreadModule extends _i305.NotificationUnreadModule {}

class _$NotificationReadStateModule extends _i170.NotificationReadStateModule {}
