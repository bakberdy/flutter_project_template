import 'package:core/api/api.dart';
import 'package:core/api/client/api_request_headers_provider.dart';
import 'package:core/api/errors/api_error_interpreter.dart';
import 'package:core/api/session/session_refresher.dart';
import 'package:core/config/env.dart';
import 'package:core/di/injection.dart';
import 'package:core/monitoring/analytics/analytics.dart';
import 'package:core/monitoring/analytics/providers/talker_analytics_provider.dart';
import 'package:core/monitoring/crashlytics/crashlytics.dart';
import 'package:core/monitoring/crashlytics/providers/talker_crash_provider.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:synchronized/synchronized.dart';
import 'package:talker_flutter/talker_flutter.dart';

@module
abstract class CoreModule {
  @preResolve
  @singleton
  Future<SharedPreferences> get sharedPreferences =>
      SharedPreferences.getInstance();

  @singleton
  FlutterSecureStorage get secureStorage => const FlutterSecureStorage();

  /// The log of the app; `ENABLE_LOGGING` turns it on ([LoggingEnv]).
  @singleton
  Talker get talker => TalkerFlutter.init(
    settings: TalkerSettings(enabled: Env.logging.enabled),
  );

  @lazySingleton
  DeviceInfoPlugin get deviceInfoPlugin => DeviceInfoPlugin();

  /// Lets one operation at a time replace or clear the tokens of the session.
  ///
  /// A renewal spends the stored refresh token and saves the pair it gets for
  /// it. A page in the browser (a changed password) also ends with a new pair,
  /// and the server may refuse the stored one from that moment on: a renewal
  /// in between would be refused and end a session that is fine. And a renewal
  /// that ends after a log-out would save the tokens of the person who left.
  /// So each of them runs in [Lock.synchronized], from the read of the stored
  /// token to the save of the new ones.
  ///
  /// Keep it short, requests wait for it: nothing that waits for a person
  /// belongs in it. An operation that asks for the lock again waits for itself
  /// for ever.
  @lazySingleton
  Lock get sessionLock => Lock();

  /// Without `ENABLE_ANALYTICS` nothing is tracked. An app adds its own
  /// providers as a `List<AnalyticsProvider>` in one of its modules.
  @lazySingleton
  Analytics analytics(Talker talker) => Analytics([
    if (Env.analytics.enabled) ...[
      TalkerAnalyticsProvider(talker),
      ..._registered<AnalyticsProvider>(),
    ],
  ]);

  /// Without `ENABLE_CRASHLYTICS` no error is reported.
  @lazySingleton
  Crashlytics crashlytics(Talker talker) =>
      Crashlytics([if (Env.crashlytics.enabled) TalkerCrashProvider(talker)]);

  @lazySingleton
  ApiClientFactory apiClientFactory(
    TokenStorage tokenStorage,
    Talker talker,
    SessionRefresher refresher,
    Lock sessionLock,
    ApiErrorInterpreter errors,
  ) => ApiClientFactory(
    tokenStorage: tokenStorage,
    talker: talker,
    refresher: refresher,
    sessionLock: sessionLock,
    errors: errors,
    headersProviders: _registered<ApiRequestHeadersProvider>,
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

  /// The list of [T] the app registered, empty when it registered none.
  static List<T> _registered<T extends Object>() =>
      sl.isRegistered<List<T>>() ? sl<List<T>>() : const [];
}
