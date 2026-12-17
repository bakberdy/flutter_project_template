part of 'request_detail_bloc.dart';

@freezed
sealed class RequestDetailEvent with _$RequestDetailEvent {
  /// The screen opened, Retry, or an action changed the request.
  const factory RequestDetailEvent.started() = _Started;
}
