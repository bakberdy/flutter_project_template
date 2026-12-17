import 'package:core/core.dart';

/// Failures only, with type and source: never a session, device or time
/// (BRQ-14 anonymous analytics).
final class SessionsUseCaseEvent extends AnalyticsEvent {
  const SessionsUseCaseEvent({required super.name, super.properties});

  factory SessionsUseCaseEvent.failure(String operation, Failure failure) =>
      SessionsUseCaseEvent(
        name: 'sessions_${operation}_failure',
        properties: {
          AnalyticsPropertyKeys.failureType: failure.details?.type.name,
          AnalyticsPropertyKeys.errorCode: failure.details?.errorCode,
          AnalyticsPropertyKeys.failureSource: failure.source,
        },
      );
}
