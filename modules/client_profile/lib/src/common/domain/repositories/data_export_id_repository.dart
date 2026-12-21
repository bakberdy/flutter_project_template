import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// Remembers the export of this device between app runs. A storage error is
/// a failure.
abstract interface class DataExportIdRepository {
  FutureEither<String?> read();

  FutureEither<Unit> write(String exportId);

  FutureEither<Unit> clear();
}
