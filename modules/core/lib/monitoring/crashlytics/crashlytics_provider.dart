abstract class CrashlyticsProvider {
  Future<void> recordError(
    dynamic exception,
    StackTrace? stackTrace, {
    String? reason,
    Map<String, dynamic>? data,
  });
  Future<void> log(String message);
}
