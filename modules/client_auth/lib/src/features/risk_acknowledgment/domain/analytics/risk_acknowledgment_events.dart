import 'package:core/core.dart';

/// Failures only, with type and source: never a document or a user value
/// (BRQ-14 anonymous analytics).
final class RiskAcknowledgmentUseCaseEvent extends AnalyticsEvent {
  const RiskAcknowledgmentUseCaseEvent({
    required super.name,
    super.properties,
  });

  factory RiskAcknowledgmentUseCaseEvent.failure(
    String operation,
    Failure failure,
  ) => RiskAcknowledgmentUseCaseEvent(
    name: 'risk_acknowledgment_${operation}_usecase_failure',
    properties: {
      AnalyticsPropertyKeys.failureType: failure.details?.type.name,
      AnalyticsPropertyKeys.errorCode: failure.details?.errorCode,
      AnalyticsPropertyKeys.failureSource: failure.source,
    },
  );
}
