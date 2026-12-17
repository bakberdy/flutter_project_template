part of 'risk_acknowledgment_bloc.dart';

@freezed
sealed class RiskAcknowledgmentEvent with _$RiskAcknowledgmentEvent {
  /// The screen opened.
  const factory RiskAcknowledgmentEvent.started() = RiskAcknowledgmentStarted;

  /// Retry after a failed load.
  const factory RiskAcknowledgmentEvent.retried() = RiskAcknowledgmentRetried;

  /// The required checkbox changed (BRQ-01 S6.2).
  const factory RiskAcknowledgmentEvent.checkChanged({required bool checked}) =
      RiskAcknowledgmentCheckChanged;

  /// "Continue" was tapped with the box ticked.
  const factory RiskAcknowledgmentEvent.submitted() =
      RiskAcknowledgmentSubmitted;
}
