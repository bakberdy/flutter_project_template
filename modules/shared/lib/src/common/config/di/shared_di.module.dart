// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:core/core.dart' as _i494;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/src/common/data/repositories/local_pending_intent_repository.dart'
    as _i724;
import 'package:shared/src/common/domain/repositories/account_restriction_repository.dart'
    as _i843;
import 'package:shared/src/common/domain/repositories/pending_intent_repository.dart'
    as _i612;
import 'package:shared/src/common/domain/usecases/clear_pending_intent_use_case.dart'
    as _i377;
import 'package:shared/src/common/domain/usecases/resolve_pending_intent_use_case.dart'
    as _i321;
import 'package:shared/src/common/domain/usecases/save_pending_intent_use_case.dart'
    as _i509;
import 'package:shared/src/features/app_info/data/repositories/device_info_repository_impl.dart'
    as _i401;
import 'package:shared/src/features/app_info/domain/repositories/device_info_repository.dart'
    as _i127;
import 'package:shared/src/features/app_info/domain/usecases/get_app_info_use_case.dart'
    as _i567;
import 'package:shared/src/features/current_user/data/datasources/user_local_data_source.dart'
    as _i660;
import 'package:shared/src/features/current_user/data/datasources/user_remote_data_source.dart'
    as _i964;
import 'package:shared/src/features/current_user/data/repositories/user_repository_impl.dart'
    as _i12;
import 'package:shared/src/features/current_user/domain/repositories/user_repository.dart'
    as _i96;
import 'package:shared/src/features/current_user/domain/usecases/clear_current_user_use_case.dart'
    as _i951;
import 'package:shared/src/features/current_user/domain/usecases/get_current_user_use_case.dart'
    as _i959;
import 'package:shared/src/features/current_user/domain/usecases/refresh_current_user_use_case.dart'
    as _i122;
import 'package:shared/src/features/current_user/domain/usecases/watch_current_user_use_case.dart'
    as _i196;
import 'package:shared/src/features/current_user/presentation/blocs/user/user_bloc.dart'
    as _i422;
import 'package:shared/src/features/guest_access/presentation/blocs/guest_wall/guest_wall_bloc.dart'
    as _i428;
import 'package:shared/src/features/navigation/presentation/blocs/navigation/navigation_bloc.dart'
    as _i125;
import 'package:shared/src/features/pending_intent/presentation/blocs/pending_intent/pending_intent_bloc.dart'
    as _i588;

class SharedPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) async {
    gh.factory<_i125.NavigationBloc>(() => _i125.NavigationBloc());
    gh.singleton<_i612.PendingIntentRepository>(
      () => _i724.LocalPendingIntentRepository(
        gh<_i494.LocalStorage>(),
        gh<_i494.Talker>(),
      ),
    );
    gh.lazySingleton<_i660.UserLocalDataSource>(
      () => _i660.UserLocalDataSource(gh<_i494.SecureStorage>()),
    );
    gh.lazySingleton<_i127.DeviceInfoRepository>(
      () => _i401.DeviceInfoRepositoryImpl(gh<_i494.DeviceInfoService>()),
    );
    await gh.singletonAsync<_i96.UserRepository>(
      () => _i12.UserRepositoryImpl.create(
        gh<_i964.UserRemoteDataSource>(),
        gh<_i660.UserLocalDataSource>(),
        gh<_i494.TokenStorage>(),
      ),
      preResolve: true,
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i959.GetCurrentUserUseCase>(
      () => _i959.GetCurrentUserUseCase(
        gh<_i96.UserRepository>(),
        gh<_i843.AccountRestrictionRepository>(),
      ),
    );
    gh.lazySingleton<_i122.RefreshCurrentUserUseCase>(
      () => _i122.RefreshCurrentUserUseCase(
        gh<_i959.GetCurrentUserUseCase>(),
        gh<_i96.UserRepository>(),
      ),
    );
    gh.lazySingleton<_i377.ClearPendingIntentUseCase>(
      () =>
          _i377.ClearPendingIntentUseCase(gh<_i612.PendingIntentRepository>()),
    );
    gh.lazySingleton<_i321.ResolvePendingIntentUseCase>(
      () => _i321.ResolvePendingIntentUseCase(
        gh<_i612.PendingIntentRepository>(),
      ),
    );
    gh.lazySingleton<_i509.SavePendingIntentUseCase>(
      () => _i509.SavePendingIntentUseCase(gh<_i612.PendingIntentRepository>()),
    );
    gh.lazySingleton<_i567.GetAppInfoUseCase>(
      () => _i567.GetAppInfoUseCase(gh<_i127.DeviceInfoRepository>()),
    );
    gh.factory<_i588.PendingIntentBloc>(
      () => _i588.PendingIntentBloc(gh<_i321.ResolvePendingIntentUseCase>()),
    );
    gh.lazySingleton<_i951.ClearCurrentUserUseCase>(
      () => _i951.ClearCurrentUserUseCase(
        gh<_i122.RefreshCurrentUserUseCase>(),
        gh<_i96.UserRepository>(),
      ),
    );
    gh.lazySingleton<_i196.WatchCurrentUserUseCase>(
      () => _i196.WatchCurrentUserUseCase(gh<_i96.UserRepository>()),
    );
    gh.factory<_i422.UserBloc>(
      () => _i422.UserBloc(
        gh<_i196.WatchCurrentUserUseCase>(),
        gh<_i122.RefreshCurrentUserUseCase>(),
      ),
    );
    gh.factory<_i428.GuestWallBloc>(
      () => _i428.GuestWallBloc(gh<_i509.SavePendingIntentUseCase>()),
    );
  }
}
