import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';
import 'package:core/core.dart';

/// The data export operations.
abstract interface class DataExportRepository {
  /// The last export of this device, read again from the data source; null when
  /// none was requested here or the server does not know it.
  FutureEither<DataExport?> current();

  /// Requests a copy. While the last one is preparing, or too recent for a
  /// new one, that export comes back instead.
  FutureEither<DataExport> request();

  /// A fresh download link of a ready export, as the data source gave it: the
  /// use case checks it before it is opened.
  FutureEither<Uri> downloadLink(String exportId);
}
