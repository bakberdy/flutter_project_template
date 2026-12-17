import 'package:core/core.dart';

/// Failures only, with type and source: never a setting or a consent value
/// (BRQ-14 anonymous analytics).
final class SettingsUseCaseEvent extends AnalyticsEvent {
  const SettingsUseCaseEvent({required super.name, super.properties});

  factory SettingsUseCaseEvent.failure(String operation, Failure failure) =>
      SettingsUseCaseEvent(
        name: 'settings_${operation}_failure',
        properties: {
          AnalyticsPropertyKeys.failureType: failure.details?.type.name,
          AnalyticsPropertyKeys.errorCode: failure.details?.errorCode,
          AnalyticsPropertyKeys.failureSource: failure.source,
        },
      );
}
