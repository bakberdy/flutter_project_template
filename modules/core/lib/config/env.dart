import 'package:core/config/mobile_services.dart';

/// Compile-time values passed with `--dart-define` or
/// `--dart-define-from-file=config/config.<flavor>.json`.
abstract final class Env {
  static const flavor = String.fromEnvironment('FLAVOR');
  static const isDevelopment = flavor == 'development';
  static const isProduction = flavor == 'production';

  static const api = ApiEnv._();
  static const oidc = OidcEnv._();
  static const logging = LoggingEnv._();
  static const analytics = AnalyticsEnv._();
  static const crashlytics = CrashlyticsEnv._();
  static const firebase = FirebaseEnv._();

  /// Whether this build has Google services (`SERVICES`: `gms` or
  /// `no-gms`). Required: the app reads it before it builds its dependency
  /// injection and stops with a [StateError] that says what to pass when it
  /// is missing. iOS builds always pass `gms`; an Android build passes the
  /// value of its `SERVICES` flavor, which the Gradle build checks.
  static MobileServices get services =>
      MobileServices.parse(const String.fromEnvironment('SERVICES'));
}

final class ApiEnv {
  const ApiEnv._();

  String get url => const String.fromEnvironment('API_URL');
}

/// The OpenID Connect provider that signs people in (Keycloak). Both values
/// are optional: while the issuer is empty the app signs people in itself,
/// with data sources of your own.
final class OidcEnv {
  const OidcEnv._();

  /// The issuer of the realm, for example `https://id.example.com/realms/app`.
  String get issuer => const String.fromEnvironment('OIDC_ISSUER');

  /// The public client of the app in that realm.
  String get clientId => const String.fromEnvironment('OIDC_CLIENT_ID');

  /// Whether the app signs people in through the provider.
  bool get isConfigured => issuer.isNotEmpty;
}

/// The log of the app (Talker): requests, Bloc events, the pages that open
/// and close, analytics and handled errors. It goes to the device console and
/// to the screen behind the "Open Talker" button of a development build.
final class LoggingEnv {
  const LoggingEnv._();

  /// Whether the app writes its log. Off in a build without the define, the
  /// tests included. An error nobody caught reaches the console either way
  /// (`AppErrorHandler`).
  bool get enabled => const bool.fromEnvironment('ENABLE_LOGGING');
}

final class AnalyticsEnv {
  const AnalyticsEnv._();

  bool get enabled => const bool.fromEnvironment('ENABLE_ANALYTICS');
  String get apiKey => const String.fromEnvironment('ANALYTICS_API_KEY');
}

final class CrashlyticsEnv {
  const CrashlyticsEnv._();

  bool get enabled => const bool.fromEnvironment('ENABLE_CRASHLYTICS');
}

/// The Firebase project of push (Firebase Cloud Messaging), read only by
/// `gms` builds. All are optional: while one the platform needs is empty,
/// Firebase is not started and push stays unavailable, as in a `no-gms`
/// build. The values come from the Firebase console (Project settings,
/// Your apps); no `google-services.json` or `GoogleService-Info.plist` is
/// needed.
final class FirebaseEnv {
  const FirebaseEnv._();

  String get apiKey => const String.fromEnvironment('FIREBASE_API_KEY');
  String get projectId => const String.fromEnvironment('FIREBASE_PROJECT_ID');

  /// The sender id, the project number.
  String get messagingSenderId =>
      const String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');

  /// The app id of the Android app (`1:<number>:android:<hash>`).
  String get androidAppId =>
      const String.fromEnvironment('FIREBASE_ANDROID_APP_ID');

  /// The app id of the iOS app (`1:<number>:ios:<hash>`).
  String get iosAppId => const String.fromEnvironment('FIREBASE_IOS_APP_ID');
}
