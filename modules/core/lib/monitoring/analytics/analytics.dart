import 'package:core/di/injection.dart';
import 'package:core/monitoring/analytics/analytics_events.dart';

abstract class AnalyticsProvider {
  Future<void> track(AnalyticsEvent event);
  Future<void> setUserId(String? userId);
  Future<void> setUserProperty(Map<String, dynamic> properties);
}

/// Passes what the app tracks to every provider it was built with. The static
/// methods use the object registered in DI and do nothing without one.
class Analytics {
  const Analytics(this._providers);

  final List<AnalyticsProvider> _providers;

  static Future<void> track(AnalyticsEvent event) =>
      _tell((provider) => provider.track(event));

  static Future<void> setUserId(String? userId) =>
      _tell((provider) => provider.setUserId(userId));

  static Future<void> setUserProperty(Map<String, dynamic> properties) =>
      _tell((provider) => provider.setUserProperty(properties));

  static Future<void> _tell(
    Future<void> Function(AnalyticsProvider provider) report,
  ) async {
    if (!sl.isRegistered<Analytics>()) return;
    await Future.wait(sl<Analytics>()._providers.map(report));
  }
}
