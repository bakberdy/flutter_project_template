import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// Opens the file of a ready data export (BRQ-02 S6 step 3, A12), for the
/// features of this module that offer it (the request detail of My requests).
/// The data export feature implements it, so none of them imports another.
abstract interface class DataExportDownloader {
  /// Asks for a fresh link of the export [exportId] and opens it. An export
  /// that is not ready or expired comes back as the server's error code.
  FutureEither<Unit> download(String exportId);
}
