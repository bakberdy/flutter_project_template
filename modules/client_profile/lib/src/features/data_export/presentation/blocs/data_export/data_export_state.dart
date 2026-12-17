part of 'data_export_bloc.dart';

@freezed
sealed class DataExportState with _$DataExportState {
  const factory DataExportState({
    @Default(StateStatus.initial()) StateStatus loadStatus,

    /// The last failed load. Kept while a retry runs, so the error view stays
    /// on screen with Retry loading; cleared by a successful load.
    Failure? loadFailure,

    /// The last export; null when none was requested.
    DataExport? export,

    /// Request or download is running: both buttons are inert.
    @Default(false) bool working,

    /// The last failed request or download, shown once.
    Failure? actionFailure,
    @Default(0) int failureSerial,
  }) = _DataExportState;
}
