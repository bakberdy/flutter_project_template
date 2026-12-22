import 'package:core/api/api.dart';
import 'package:core/api/errors/api_error_interpreter.dart';
import 'package:core/api/session/session_lock.dart';
import 'package:core/api/session/session_refresher.dart';
import 'package:core/config/env.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker_flutter/talker_flutter.dart';

@module
abstract class CoreModule {
  @preResolve
  @singleton
  Future<SharedPreferences> get sharedPreferences =>
      SharedPreferences.getInstance();

  @singleton
  FlutterSecureStorage get secureStorage => const FlutterSecureStorage();

  @singleton
  Talker get talker => TalkerFlutter.init();

  @lazySingleton
  ApiClientFactory apiClientFactory(
    TokenStorage tokenStorage,
    Talker talker,
    SessionRefresher refresher,
    SessionLock sessionLock,
    ApiErrorInterpreter errors,
  ) => ApiClientFactory(
    tokenStorage: tokenStorage,
    talker: talker,
    refresher: refresher,
    sessionLock: sessionLock,
    errors: errors,
  );

  @Named('protectedApiClient')
  @lazySingleton
  ApiClient protectedApiClient(ApiClientFactory apiClientFactory) {
    return apiClientFactory.createProtected(
      config: ApiConfig(baseUrl: Env.api.url),
    );
  }

  @Named('publicApiClient')
  @lazySingleton
  ApiClient publicApiClient(ApiClientFactory apiClientFactory) {
    return apiClientFactory.createPublic(
      config: ApiConfig(baseUrl: Env.api.url),
    );
  }
}
