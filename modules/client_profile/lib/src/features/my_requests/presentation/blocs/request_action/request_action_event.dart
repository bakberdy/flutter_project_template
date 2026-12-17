part of 'request_action_bloc.dart';

@freezed
sealed class RequestActionEvent with _$RequestActionEvent {
  /// Cancel request was tapped; [eventId] is the event of the join request.
  const factory RequestActionEvent.cancelRequested(String eventId) =
      _CancelRequested;

  /// Download was tapped; [exportId] is the export of the request.
  const factory RequestActionEvent.downloadRequested(String exportId) =
      _DownloadRequested;
}
