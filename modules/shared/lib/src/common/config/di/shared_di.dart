import 'package:core/core.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/src/common/config/di/shared_data_sources.dart';
import 'package:shared/src/common/config/di/shared_di.module.dart';

@InjectableInit.microPackage(
  ignoreUnregisteredTypes: [
    ...sharedRemoteDataSources,
    ApiClient,
    DeviceInfoService,
    LocalStorage,
    Lock,
    SecureStorage,
    Talker,
    TokenStorage,
  ],
)
Future<void> configureSharedDependencies() async =>
    SharedPackageModule().init(GetItHelper(GetIt.instance));
