part of 'requests_summary_bloc.dart';

@freezed
sealed class RequestsSummaryState with _$RequestsSummaryState {
  const factory RequestsSummaryState({
    /// The number of active requests; null until known. A failed read keeps
    /// the last number, or none: the row simply has no counter.
    int? activeCount,
  }) = _RequestsSummaryState;
}
