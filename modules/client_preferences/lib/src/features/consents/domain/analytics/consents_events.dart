import 'package:core/core.dart';

/// Failures only, with type and source: never a setting or a consent value
/// (analytics stay anonymous).
final class ConsentsUseCaseEvent extends AnalyticsEvent {
  const ConsentsUseCaseEvent({required super.name, super.properties});

  factory ConsentsUseCaseEvent.failure(String operation, Failure failure) =>
      ConsentsUseCaseEvent(
        name: 'settings_${operation}_failure',
        properties: {
          AnalyticsPropertyKeys.failureType: failure.details?.type.name,
          AnalyticsPropertyKeys.errorCode: failure.details?.errorCode,
          AnalyticsPropertyKeys.failureSource: failure.source,
        },
      );
}
