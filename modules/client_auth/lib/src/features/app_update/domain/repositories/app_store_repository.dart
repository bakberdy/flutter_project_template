import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// The app's store page.
abstract interface class AppStoreRepository {
  /// Opens [url]; fails with `AppStoreUnavailableFailure` when nothing could
  /// open it.
  FutureEither<Unit> open(Uri url);
}
