import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// The data export operations (`users_request_data_export`,
/// `users_get_data_export`, `users_get_data_export_download`).
abstract interface class DataExportRepository {
  /// The last export of this device, read again from the server; null when
  /// none was requested here or the server no longer knows it.
  FutureEither<DataExport?> current();

  /// Requests a copy. Within 24 h of the last request the server returns
  /// that export instead of a new one (BRQ-02 A10, R8).
  FutureEither<DataExport> request();

  /// A fresh signed download link of a ready export (valid 5 minutes).
  FutureEither<Uri> downloadLink(String exportId);
}

/// Opens a download link outside the app (the system browser).
abstract interface class DataExportLauncher {
  /// Opens [uri]; fails with `ExportLinkNotOpenedFailure` when it could not
  /// be opened.
  FutureEither<Unit> open(Uri uri);
}

/// Remembers the export of this device between app runs. A storage error is
/// a failure.
abstract interface class DataExportIdStore {
  FutureEither<String?> read();

  FutureEither<Unit> write(String exportId);

  FutureEither<Unit> clear();
}
