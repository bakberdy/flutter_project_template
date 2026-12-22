import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/src/common/config/constants/keycloak_config.dart';
import 'package:shared/src/common/config/di/keycloak_environment.dart';
import 'package:shared/src/common/data/support/keycloak_discovery_support.dart';

@module
abstract class KeycloakModule {
  @keycloakSignIn
  @lazySingleton
  KeycloakDiscoverySupport discovery(KeycloakConfig config) =>
      KeycloakDiscoverySupport(
        config,
        Dio(
          BaseOptions(
            connectTimeout: const Duration(seconds: 30),
            receiveTimeout: const Duration(seconds: 30),
          ),
        ),
      );
}
