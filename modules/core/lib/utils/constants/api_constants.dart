class ApiConstants {
  ApiConstants._();
  // Headers
  static const String authorizationHeader = 'Authorization';
  static const String bearerPrefix = 'Bearer';
  static const String contentTypeHeader = 'Content-Type';
  static const String acceptHeader = 'Accept';
  static const String contentTypeJson = 'application/json';
  static const String userAgentHeader = 'User-Agent';

  // Request extras
  /// A request with this extra set to true (sign-out) clears the tokens when
  /// its session turns out to be over, but does not report the end of the
  /// session to the app: the user already chose to leave.
  static const String silentSessionEndExtra = 'silentSessionEnd';
}
