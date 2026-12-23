// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:client_auth/src/common/config/di/browser_authorization_module.dart'
    as _i763;
import 'package:client_auth/src/common/data/datasources/app_auth_browser_authorization_data_source.dart'
    as _i478;
import 'package:client_auth/src/common/data/datasources/app_config_remote_data_source.dart'
    as _i838;
import 'package:client_auth/src/common/data/datasources/browser_authorization_data_source.dart'
    as _i521;
import 'package:client_auth/src/common/data/support/browser_failure_support.dart'
    as _i477;
import 'package:client_auth/src/features/app_update/data/datasources/app_update_local_data_source.dart'
    as _i590;
import 'package:client_auth/src/features/app_update/data/datasources/store_launcher_data_source.dart'
    as _i199;
import 'package:client_auth/src/features/app_update/data/repositories/app_config_repository_impl.dart'
    as _i755;
import 'package:client_auth/src/features/app_update/data/repositories/app_store_repository_impl.dart'
    as _i656;
import 'package:client_auth/src/features/app_update/data/repositories/app_update_dismissal_repository_impl.dart'
    as _i355;
import 'package:client_auth/src/features/app_update/domain/repositories/app_config_repository.dart'
    as _i75;
import 'package:client_auth/src/features/app_update/domain/repositories/app_store_repository.dart'
    as _i618;
import 'package:client_auth/src/features/app_update/domain/repositories/app_update_dismissal_repository.dart'
    as _i933;
import 'package:client_auth/src/features/app_update/domain/usecases/dismiss_app_update_use_case.dart'
    as _i1071;
import 'package:client_auth/src/features/app_update/domain/usecases/load_app_update_use_case.dart'
    as _i1044;
import 'package:client_auth/src/features/app_update/domain/usecases/open_store_use_case.dart'
    as _i664;
import 'package:client_auth/src/features/app_update/presentation/blocs/app_update/app_update_bloc.dart'
    as _i986;
import 'package:client_auth/src/features/change_sign_in_detail/data/repositories/sign_in_detail_repository_impl.dart'
    as _i203;
import 'package:client_auth/src/features/change_sign_in_detail/domain/repositories/sign_in_detail_repository.dart'
    as _i253;
import 'package:client_auth/src/features/change_sign_in_detail/domain/usecases/change_sign_in_detail_use_case.dart'
    as _i212;
import 'package:client_auth/src/features/change_sign_in_detail/presentation/blocs/change_sign_in_detail/change_sign_in_detail_bloc.dart'
    as _i206;
import 'package:client_auth/src/features/maintenance/data/datasources/maintenance_local_data_source.dart'
    as _i1000;
import 'package:client_auth/src/features/maintenance/data/repositories/maintenance_dismissal_repository_impl.dart'
    as _i693;
import 'package:client_auth/src/features/maintenance/data/repositories/maintenance_repository_impl.dart'
    as _i619;
import 'package:client_auth/src/features/maintenance/domain/repositories/maintenance_repository.dart'
    as _i313;
import 'package:client_auth/src/features/maintenance/domain/usecases/dismiss_maintenance_banner_use_case.dart'
    as _i352;
import 'package:client_auth/src/features/maintenance/domain/usecases/load_maintenance_use_case.dart'
    as _i582;
import 'package:client_auth/src/features/maintenance/domain/usecases/resolve_outage_use_case.dart'
    as _i463;
import 'package:client_auth/src/features/maintenance/presentation/blocs/maintenance/maintenance_bloc.dart'
    as _i432;
import 'package:client_auth/src/features/sign_in_with_browser/data/repositories/browser_sign_in_repository_impl.dart'
    as _i678;
import 'package:client_auth/src/features/sign_in_with_browser/domain/repositories/browser_sign_in_repository.dart'
    as _i49;
import 'package:client_auth/src/features/sign_in_with_browser/domain/usecases/sign_in_with_browser_use_case.dart'
    as _i105;
import 'package:client_auth/src/features/sign_in_with_browser/presentation/blocs/browser_sign_in/browser_sign_in_bloc.dart'
    as _i499;
import 'package:core/core.dart' as _i494;
import 'package:flutter_appauth/flutter_appauth.dart' as _i337;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/shared.dart' as _i811;

class ClientAuthPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final browserAuthorizationModule = _$BrowserAuthorizationModule();
    gh.lazySingleton<_i337.FlutterAppAuth>(
      () => browserAuthorizationModule.appAuth,
    );
    gh.lazySingleton<_i463.ResolveOutageUseCase>(
      () => _i463.ResolveOutageUseCase(),
    );
    gh.singleton<_i590.AppUpdateLocalDataSource>(
      () => _i590.AppUpdateLocalDataSourceImpl(gh<_i494.LocalStorage>()),
    );
    gh.singleton<_i1000.MaintenanceLocalDataSource>(
      () => _i1000.MaintenanceLocalDataSourceImpl(gh<_i494.LocalStorage>()),
    );
    gh.lazySingleton<_i477.BrowserFailureSupport>(
      () => _i477.BrowserFailureSupport(gh<_i494.Talker>()),
    );
    gh.singleton<_i933.AppUpdateDismissalRepository>(
      () => _i355.AppUpdateDismissalRepositoryImpl(
        gh<_i590.AppUpdateLocalDataSource>(),
      ),
    );
    gh.singleton<_i199.StoreLauncherDataSource>(
      () => const _i199.StoreLauncherDataSourceImpl(),
    );
    gh.singleton<_i618.AppStoreRepository>(
      () => _i656.AppStoreRepositoryImpl(gh<_i199.StoreLauncherDataSource>()),
    );
    gh.lazySingleton<_i521.BrowserAuthorizationDataSource>(
      () => _i478.AppAuthBrowserAuthorizationDataSource(
        gh<_i337.FlutterAppAuth>(),
        gh<_i494.ApiClient>(instanceName: 'publicApiClient'),
        gh<_i811.KeycloakDiscoverySupport>(),
        gh<_i811.KeycloakConfig>(),
      ),
    );
    gh.lazySingleton<_i1071.DismissAppUpdateUseCase>(
      () => _i1071.DismissAppUpdateUseCase(
        gh<_i933.AppUpdateDismissalRepository>(),
      ),
    );
    gh.singleton<_i313.MaintenanceRepository>(
      () => _i619.MaintenanceRepositoryImpl(
        gh<_i838.AppConfigRemoteDataSource>(),
      ),
    );
    gh.singleton<_i75.AppConfigRepository>(
      () =>
          _i755.AppConfigRepositoryImpl(gh<_i838.AppConfigRemoteDataSource>()),
    );
    gh.singleton<_i313.MaintenanceDismissalRepository>(
      () => _i693.MaintenanceDismissalRepositoryImpl(
        gh<_i1000.MaintenanceLocalDataSource>(),
      ),
    );
    gh.lazySingleton<_i49.BrowserSignInRepository>(
      () => _i678.BrowserSignInRepositoryImpl(
        gh<_i521.BrowserAuthorizationDataSource>(),
        gh<_i477.BrowserFailureSupport>(),
        gh<_i494.TokenStorage>(),
        gh<_i494.Lock>(),
      ),
    );
    gh.lazySingleton<_i105.SignInWithBrowserUseCase>(
      () => _i105.SignInWithBrowserUseCase(gh<_i49.BrowserSignInRepository>()),
    );
    gh.lazySingleton<_i253.SignInDetailRepository>(
      () => _i203.SignInDetailRepositoryImpl(
        gh<_i521.BrowserAuthorizationDataSource>(),
        gh<_i477.BrowserFailureSupport>(),
        gh<_i494.TokenStorage>(),
        gh<_i494.Lock>(),
      ),
    );
    gh.lazySingleton<_i664.OpenStoreUseCase>(
      () => _i664.OpenStoreUseCase(gh<_i618.AppStoreRepository>()),
    );
    gh.lazySingleton<_i212.ChangeSignInDetailUseCase>(
      () => _i212.ChangeSignInDetailUseCase(gh<_i253.SignInDetailRepository>()),
    );
    gh.lazySingleton<_i1044.LoadAppUpdateUseCase>(
      () => _i1044.LoadAppUpdateUseCase(
        gh<_i75.AppConfigRepository>(),
        gh<_i933.AppUpdateDismissalRepository>(),
      ),
    );
    gh.factory<_i206.ChangeSignInDetailBloc>(
      () => _i206.ChangeSignInDetailBloc(gh<_i212.ChangeSignInDetailUseCase>()),
    );
    gh.lazySingleton<_i352.DismissMaintenanceBannerUseCase>(
      () => _i352.DismissMaintenanceBannerUseCase(
        gh<_i313.MaintenanceDismissalRepository>(),
      ),
    );
    gh.lazySingleton<_i582.LoadMaintenanceUseCase>(
      () => _i582.LoadMaintenanceUseCase(
        gh<_i313.MaintenanceRepository>(),
        gh<_i313.MaintenanceDismissalRepository>(),
      ),
    );
    gh.factory<_i499.BrowserSignInBloc>(
      () => _i499.BrowserSignInBloc(gh<_i105.SignInWithBrowserUseCase>()),
    );
    gh.factory<_i986.AppUpdateBloc>(
      () => _i986.AppUpdateBloc(
        gh<_i1044.LoadAppUpdateUseCase>(),
        gh<_i1071.DismissAppUpdateUseCase>(),
        gh<_i664.OpenStoreUseCase>(),
      ),
    );
    gh.factory<_i432.MaintenanceBloc>(
      () => _i432.MaintenanceBloc(
        gh<_i582.LoadMaintenanceUseCase>(),
        gh<_i352.DismissMaintenanceBannerUseCase>(),
        gh<_i463.ResolveOutageUseCase>(),
      ),
    );
  }
}

class _$BrowserAuthorizationModule extends _i763.BrowserAuthorizationModule {}
