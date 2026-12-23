import 'package:client_auth/src/common/config/di/client_auth_di.module.dart';
import 'package:client_auth/src/common/data/datasources/app_config_remote_data_source.dart';
import 'package:core/core.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

@InjectableInit.microPackage(
  ignoreUnregisteredTypes: [
    AppConfigRemoteDataSource,
    ApiClient,
    KeycloakConfig,
    KeycloakDiscoverySupport,
    LocalStorage,
    Lock,
    Talker,
    TokenStorage,
  ],
)
Future<void> configureClientAuthDependencies() async =>
    ClientAuthPackageModule().init(GetItHelper(GetIt.instance));
