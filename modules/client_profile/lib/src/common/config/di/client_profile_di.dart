import 'package:client_profile/src/common/config/di/client_profile_data_sources.dart';
import 'package:client_profile/src/common/config/di/client_profile_di.module.dart';
import 'package:core/core.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

@InjectableInit.microPackage(
  ignoreUnregisteredTypes: [
    ...clientProfileRemoteDataSources,
    DeviceInfoRepository,
    LocalStorage,
    Lock,
    TokenStorage,
  ],
)
Future<void> configureClientProfileDependencies() async =>
    ClientProfilePackageModule().init(GetItHelper(GetIt.instance));
