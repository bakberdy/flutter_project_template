// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:core/core.dart' as _i494;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared/src/features/app_info/data/repositories/device_info_repository_impl.dart'
    as _i401;
import 'package:shared/src/features/app_info/domain/repositories/device_info_repository.dart'
    as _i127;
import 'package:shared/src/features/app_info/domain/usecases/get_app_info_use_case.dart'
    as _i567;

class SharedPackageModule extends _i526.MicroPackageModule {
  // initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.lazySingleton<_i127.DeviceInfoRepository>(
      () => _i401.DeviceInfoRepositoryImpl(gh<_i494.DeviceInfoService>()),
    );
    gh.lazySingleton<_i567.GetAppInfoUseCase>(
      () => _i567.GetAppInfoUseCase(gh<_i127.DeviceInfoRepository>()),
    );
  }
}
