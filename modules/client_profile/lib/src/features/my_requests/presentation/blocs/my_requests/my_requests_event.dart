part of 'my_requests_bloc.dart';

@freezed
sealed class MyRequestsEvent with _$MyRequestsEvent {
  /// The screen opened, Retry or pull to refresh.
  const factory MyRequestsEvent.started() = _Started;

  /// A chip was tapped.
  const factory MyRequestsEvent.groupChanged(RequestGroupFilter group) =
      _GroupChanged;
}
