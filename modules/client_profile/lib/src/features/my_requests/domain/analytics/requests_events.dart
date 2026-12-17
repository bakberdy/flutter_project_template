import 'package:core/core.dart';

/// Failures only, with type and source: never a request or a subject
/// (BRQ-14 anonymous analytics).
final class RequestsUseCaseEvent extends AnalyticsEvent {
  const RequestsUseCaseEvent({required super.name, super.properties});

  factory RequestsUseCaseEvent.failure(String operation, Failure failure) =>
      RequestsUseCaseEvent(
        name: 'requests_${operation}_failure',
        properties: {
          AnalyticsPropertyKeys.failureType: failure.details?.type.name,
          AnalyticsPropertyKeys.errorCode: failure.details?.errorCode,
          AnalyticsPropertyKeys.failureSource: failure.source,
        },
      );
}
