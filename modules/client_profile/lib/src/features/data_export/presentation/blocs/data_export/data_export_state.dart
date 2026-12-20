part of 'data_export_bloc.dart';

@freezed
sealed class DataExportState with _$DataExportState {
  const factory DataExportState({
    @Default(StateStatus.initial()) StateStatus loadStatus,

    /// Retry after a failed load. While it loads the error stays on screen.
    @Default(ButtonStatus.enabled) ButtonStatus retryButton,

    /// The last export; null when none was requested.
    DataExport? export,

    /// "Request a copy" (or "Request a new copy"): disabled while the
    /// cooldown of an expired copy runs.
    @Default(ButtonStatus.enabled) ButtonStatus requestButton,

    /// "Refresh status" of a preparing export.
    @Default(ButtonStatus.enabled) ButtonStatus refreshButton,

    /// "Download" of a ready export.
    @Default(ButtonStatus.enabled) ButtonStatus downloadButton,

    /// The last failed request or download, shown once.
    Failure? actionFailure,
    @Default(0) int failureSerial,
  }) = _DataExportState;
}
