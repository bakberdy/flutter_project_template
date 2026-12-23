import 'package:core/di/injection.dart';
import 'package:core/monitoring/crashlytics/crashlytics_provider.dart';

/// Passes errors to every provider it was built with. The static methods use
/// the object registered in DI and do nothing without one.
class Crashlytics {
  const Crashlytics(this._providers);

  final List<CrashlyticsProvider> _providers;

  static Future<void> recordError(
    dynamic exception,
    StackTrace? stackTrace, {
    String? reason,
    Map<String, dynamic>? data,
  }) => _tell(
    (provider) => provider.recordError(
      exception,
      stackTrace,
      reason: reason,
      data: data,
    ),
  );

  static Future<void> log(String message) =>
      _tell((provider) => provider.log(message));

  static Future<void> _tell(
    Future<void> Function(CrashlyticsProvider provider) report,
  ) async {
    if (!sl.isRegistered<Crashlytics>()) return;
    await Future.wait(sl<Crashlytics>()._providers.map(report));
  }
}
