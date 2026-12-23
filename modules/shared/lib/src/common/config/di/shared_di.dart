import 'package:core/core.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/src/common/config/di/shared_di.module.dart';
import 'package:shared/src/features/current_user/data/datasources/user_remote_data_source.dart';

@InjectableInit.microPackage(
  ignoreUnregisteredTypes: [
    UserRemoteDataSource,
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
