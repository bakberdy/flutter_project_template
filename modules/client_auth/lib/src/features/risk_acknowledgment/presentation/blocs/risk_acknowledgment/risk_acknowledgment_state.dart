part of 'risk_acknowledgment_bloc.dart';

@freezed
sealed class RiskAcknowledgmentState with _$RiskAcknowledgmentState {
  const factory RiskAcknowledgmentState({
    @Default(StateStatus.initial()) StateStatus loadStatus,

    /// Retry after a failed load is running: the error stays on screen
    /// with its Retry button loading.
    @Default(false) bool retrying,
    @Default(StateStatus.initial()) StateStatus submitStatus,
    @Default(<AcknowledgmentDocument>[]) List<AcknowledgmentDocument> documents,
    @Default(false) bool checked,

    /// True once the acknowledgment is stored (or was already current).
    @Default(false) bool accepted,
  }) = _RiskAcknowledgmentState;
}
