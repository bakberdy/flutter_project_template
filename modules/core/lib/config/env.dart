/// Compile-time values passed with `--dart-define` or
/// `--dart-define-from-file=config/config.<flavor>.json`.
abstract final class Env {
  static const flavor = String.fromEnvironment('FLAVOR');
  static const isDevelopment = flavor == 'development';
  static const isProduction = flavor == 'production';

  /// Lets a production build run on sample data (`ALLOW_SAMPLE_DATA`). Off by
  /// default: the app refuses to start a production build while a sample data
  /// source is registered.
  static const allowSampleData = bool.fromEnvironment('ALLOW_SAMPLE_DATA');

  static const api = ApiEnv._();
  static const logging = LoggingEnv._();
  static const analytics = AnalyticsEnv._();
  static const crashlytics = CrashlyticsEnv._();
  static const googleSignIn = GoogleSignInEnv._();
}

final class ApiEnv {
  const ApiEnv._();

  String get url => const String.fromEnvironment('API_URL');
}

final class LoggingEnv {
  const LoggingEnv._();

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

/// The OAuth client ids of "Continue with Google". Both are optional: without
/// the id a platform needs, the Google button is hidden and the other
/// sign-in methods stay.
final class GoogleSignInEnv {
  const GoogleSignInEnv._();

  /// The iOS client id; its reversed form is `GOOGLE_REVERSED_CLIENT_ID`
  /// of the app-identity xcconfig.
  String get iosClientId =>
      const String.fromEnvironment('GOOGLE_IOS_CLIENT_ID');

  /// The web (server) client id the Android ID token is issued for.
  String get serverClientId =>
      const String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');
}
