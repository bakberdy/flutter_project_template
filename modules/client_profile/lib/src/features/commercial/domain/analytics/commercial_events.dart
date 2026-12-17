import 'package:core/core.dart';

/// Failures only, with type and source: never the value (BRQ-14 anonymous
/// analytics).
final class SetCommercialUseCaseEvent extends AnalyticsEvent {
  const SetCommercialUseCaseEvent({required super.name, super.properties});

  factory SetCommercialUseCaseEvent.failure(Failure failure) =>
      SetCommercialUseCaseEvent(
        name: 'commercial_set_failure',
        properties: {
          AnalyticsPropertyKeys.failureType: failure.details?.type.name,
          AnalyticsPropertyKeys.errorCode: failure.details?.errorCode,
          AnalyticsPropertyKeys.failureSource: failure.source,
        },
      );
}
