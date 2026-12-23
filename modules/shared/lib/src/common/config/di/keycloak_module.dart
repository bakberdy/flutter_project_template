import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/src/common/config/constants/keycloak_config.dart';
import 'package:shared/src/common/data/support/keycloak_discovery_support.dart';

@module
abstract class KeycloakModule {
  @lazySingleton
  KeycloakDiscoverySupport discovery(KeycloakConfig config) =>
      KeycloakDiscoverySupport(
        config,
        // Short: it is one more request of every operation that needs the
        // addresses, and a token renewal keeps other requests waiting.
        Dio(
          BaseOptions(
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 10),
          ),
        ),
      );
}
