import 'package:client_profile/src/features/data_export/data/models/data_export_model/data_export_model.dart';

/// The export of the personal data of the account.
///
/// Every operation needs a signed-in session and throws an exception the
/// repository maps with `toFailure` when the request fails: an `ApiException`
/// for a refused or lost request. Where the description names an error code,
/// the exception is a bad response whose body carries that `error_code`.
abstract interface class DataExportRemoteDataSource {
  /// Asks for a copy of the data. While an earlier request is still
  /// preparing, or was made recently enough that a new one is not accepted,
  /// returns that export instead of a new one.
  Future<DataExportModel> request();

  /// The export [exportId]. Throws `DATA_EXPORT_NOT_FOUND` when the server does
  /// not know it.
  Future<DataExportModel> get(String exportId);

  /// A fresh, short-lived link to the file of the ready export [exportId]:
  /// `https` with a host, the app opens no other.
  /// Throws `DATA_EXPORT_NOT_READY` while the file is being prepared,
  /// `DATA_EXPORT_EXPIRED` once the file was removed and
  /// `DATA_EXPORT_NOT_FOUND` for an unknown id.
  Future<Uri> downloadLink(String exportId);
}
