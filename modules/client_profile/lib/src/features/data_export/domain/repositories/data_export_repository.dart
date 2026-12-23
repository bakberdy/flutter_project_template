import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// The data export operations.
abstract interface class DataExportRepository {
  /// The export remembered on this device, read again from the data source;
  /// null when none is remembered or the server does not know it.
  FutureEither<DataExport?> current();

  /// Requests a copy. While the last one is preparing, or too recent for a
  /// new one, that export comes back instead.
  FutureEither<DataExport> request();

  /// Remembers the export of the signed-in person on this device.
  FutureEither<Unit> remember(String exportId);

  /// Forgets the remembered export.
  FutureEither<Unit> forget();

  /// A fresh download link of a ready export, as the data source gave it: the
  /// use case checks it before it is opened.
  FutureEither<Uri> downloadLink(String exportId);
}
