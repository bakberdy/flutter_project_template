import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// Opens the app's store page.
abstract interface class StoreOpener {
  /// Opens [url]; fails with `AppStoreUnavailableFailure` when nothing could
  /// open it.
  FutureEither<Unit> open(Uri url);
}
