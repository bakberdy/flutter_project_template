import 'package:client_auth/src/common/config/di/client_auth_data_sources.dart';
import 'package:client_auth/src/common/config/di/client_auth_di.module.dart';
import 'package:core/core.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

@InjectableInit.microPackage(
  ignoreUnregisteredTypes: [
    ...clientAuthRemoteDataSources,

    ApiClient,
    Talker,
    TokenStorage,
    KeycloakConfig,
    KeycloakDiscoverySupport,
    DeviceInfoService,
    AccountRestrictionRepository,
    LocalStorage,
  ],
)
Future<void> configureClientAuthDependencies() async =>
    ClientAuthPackageModule().init(GetItHelper(GetIt.instance));
