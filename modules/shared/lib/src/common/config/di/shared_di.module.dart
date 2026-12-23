// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:core/core.dart' as _i494;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/src/common/config/constants/keycloak_config.dart'
    as _i906;
import 'package:shared/src/common/config/di/keycloak_module.dart' as _i373;
import 'package:shared/src/common/data/datasources/keycloak_session_refresher.dart'
    as _i782;
import 'package:shared/src/common/data/datasources/pending_intent_local_data_source.dart'
    as _i659;
import 'package:shared/src/common/data/repositories/pending_intent_repository_impl.dart'
    as _i589;
import 'package:shared/src/common/data/support/keycloak_discovery_support.dart'
    as _i548;
import 'package:shared/src/common/domain/entities/user.dart' as _i955;
import 'package:shared/src/common/domain/repositories/pending_intent_repository.dart'
    as _i612;
import 'package:shared/src/common/domain/usecases/save_pending_intent_use_case.dart'
    as _i509;
import 'package:shared/src/features/app_info/data/repositories/device_info_repository_impl.dart'
    as _i401;
import 'package:shared/src/features/app_info/domain/repositories/device_info_repository.dart'
    as _i127;
import 'package:shared/src/features/app_info/domain/usecases/get_app_info_use_case.dart'
    as _i567;
import 'package:shared/src/features/current_user/data/datasources/keycloak_user_remote_data_source.dart'
    as _i75;
import 'package:shared/src/features/current_user/data/datasources/user_local_data_source.dart'
    as _i660;
import 'package:shared/src/features/current_user/data/datasources/user_remote_data_source.dart'
    as _i964;
import 'package:shared/src/features/current_user/data/repositories/user_repository_impl.dart'
    as _i12;
import 'package:shared/src/features/current_user/domain/repositories/user_repository.dart'
    as _i96;
import 'package:shared/src/features/current_user/domain/usecases/load_current_user_use_case.dart'
    as _i483;
import 'package:shared/src/features/current_user/domain/usecases/load_saved_user_use_case.dart'
    as _i888;
import 'package:shared/src/features/current_user/domain/usecases/read_account_restriction_use_case.dart'
    as _i5;
import 'package:shared/src/features/current_user/presentation/blocs/user/user_bloc.dart'
    as _i422;
import 'package:shared/src/features/guest_access/presentation/blocs/guest_wall/guest_wall_bloc.dart'
    as _i428;
import 'package:shared/src/features/navigation/presentation/blocs/navigation/navigation_bloc.dart'
    as _i125;
import 'package:shared/src/features/pending_intent/domain/usecases/clear_pending_intent_use_case.dart'
    as _i95;
import 'package:shared/src/features/pending_intent/domain/usecases/resolve_pending_intent_use_case.dart'
    as _i121;
import 'package:shared/src/features/pending_intent/presentation/blocs/pending_intent/pending_intent_bloc.dart'
    as _i588;

class SharedPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    final keycloakModule = _$KeycloakModule();
    gh.factory<_i125.NavigationBloc>(() => _i125.NavigationBloc());
    gh.singleton<_i906.KeycloakConfig>(() => _i906.KeycloakConfig.fromEnv());
    gh.lazySingleton<_i5.ReadAccountRestrictionUseCase>(
      () => _i5.ReadAccountRestrictionUseCase(),
    );
    gh.lazySingleton<_i660.UserLocalDataSource>(
      () => _i660.UserLocalDataSourceImpl(
        gh<_i494.SecureStorage>(),
        gh<_i494.LocalStorage>(),
      ),
    );
    gh.lazySingleton<_i659.PendingIntentLocalDataSource>(
      () => _i659.PendingIntentLocalDataSourceImpl(gh<_i494.LocalStorage>()),
    );
    gh.singleton<_i612.PendingIntentRepository>(
      () => _i589.PendingIntentRepositoryImpl(
        gh<_i659.PendingIntentLocalDataSource>(),
        gh<_i494.Talker>(),
      ),
    );
    gh.lazySingleton<_i127.DeviceInfoRepository>(
      () => _i401.DeviceInfoRepositoryImpl(gh<_i494.DeviceInfoService>()),
    );
    gh.lazySingleton<_i548.KeycloakDiscoverySupport>(
      () => keycloakModule.discovery(gh<_i906.KeycloakConfig>()),
    );
    gh.lazySingleton<_i494.SessionRefresher>(
      () => _i782.KeycloakSessionRefresher(
        gh<_i906.KeycloakConfig>(),
        gh<_i548.KeycloakDiscoverySupport>(),
      ),
    );
    gh.lazySingleton<_i509.SavePendingIntentUseCase>(
      () => _i509.SavePendingIntentUseCase(gh<_i612.PendingIntentRepository>()),
    );
    gh.lazySingleton<_i95.ClearPendingIntentUseCase>(
      () => _i95.ClearPendingIntentUseCase(gh<_i612.PendingIntentRepository>()),
    );
    gh.lazySingleton<_i121.ResolvePendingIntentUseCase>(
      () => _i121.ResolvePendingIntentUseCase(
        gh<_i612.PendingIntentRepository>(),
      ),
    );
    gh.lazySingleton<_i567.GetAppInfoUseCase>(
      () => _i567.GetAppInfoUseCase(gh<_i127.DeviceInfoRepository>()),
    );
    gh.lazySingleton<_i964.UserRemoteDataSource>(
      () => _i75.KeycloakUserRemoteDataSource(
        gh<_i494.ApiClient>(instanceName: 'protectedApiClient'),
        gh<_i494.ApiClient>(instanceName: 'publicApiClient'),
        gh<_i906.KeycloakConfig>(),
        gh<_i548.KeycloakDiscoverySupport>(),
      ),
    );
    gh.factory<_i588.PendingIntentBloc>(
      () => _i588.PendingIntentBloc(gh<_i121.ResolvePendingIntentUseCase>()),
    );
    gh.factory<_i428.GuestWallBloc>(
      () => _i428.GuestWallBloc(gh<_i509.SavePendingIntentUseCase>()),
    );
    gh.lazySingleton<_i96.UserRepository>(
      () => _i12.UserRepositoryImpl(
        gh<_i964.UserRemoteDataSource>(),
        gh<_i660.UserLocalDataSource>(),
        gh<_i494.TokenStorage>(),
        gh<_i494.Lock>(),
      ),
    );
    gh.lazySingleton<_i483.LoadCurrentUserUseCase>(
      () => _i483.LoadCurrentUserUseCase(gh<_i96.UserRepository>()),
    );
    gh.lazySingleton<_i888.LoadSavedUserUseCase>(
      () => _i888.LoadSavedUserUseCase(gh<_i96.UserRepository>()),
    );
    gh.factoryParam<_i422.UserBloc, _i955.User?, dynamic>(
      (
        savedUser,
        _,
      ) => _i422.UserBloc(
        gh<_i483.LoadCurrentUserUseCase>(),
        gh<_i5.ReadAccountRestrictionUseCase>(),
        savedUser,
      ),
    );
  }
}

class _$KeycloakModule extends _i373.KeycloakModule {}
