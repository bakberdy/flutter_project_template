class ApiConstants {
  ApiConstants._();
  // Headers
  static const String authorizationHeader = 'Authorization';
  static const String bearerPrefix = 'Bearer';

  // Request extras
  /// A request with this extra set to true (sign-out) clears the tokens when
  /// its session turns out to be over, but does not report the end of the
  /// session to the app: the user already chose to leave.
  static const String silentSessionEndExtra = 'silentSessionEnd';

  /// A request with this extra set to true carries secrets (a token request):
  /// neither the request nor its answer is written to the log. A failed one
  /// is still logged, with the server's error answer.
  static const String sensitiveRequestExtra = 'sensitiveRequest';
}
