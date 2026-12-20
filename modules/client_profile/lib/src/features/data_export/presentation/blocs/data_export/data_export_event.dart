part of 'data_export_bloc.dart';

@freezed
sealed class DataExportEvent with _$DataExportEvent {
  /// The screen opened.
  const factory DataExportEvent.started() = _Started;

  /// Retry after the export failed to load.
  const factory DataExportEvent.retried() = _Retried;

  /// "Refresh status" of a preparing export: the shown export stays and its
  /// button shows the loading state.
  const factory DataExportEvent.refreshed() = _Refreshed;

  /// "Request a copy" (or "Request a new copy").
  const factory DataExportEvent.requested() = _Requested;

  /// "Download".
  const factory DataExportEvent.downloadRequested() = _DownloadRequested;
}
