part of 'requests_summary_bloc.dart';

@freezed
sealed class RequestsSummaryEvent with _$RequestsSummaryEvent {
  /// The Profile tab opened, or came back after a change.
  const factory RequestsSummaryEvent.started() = _Started;
}
