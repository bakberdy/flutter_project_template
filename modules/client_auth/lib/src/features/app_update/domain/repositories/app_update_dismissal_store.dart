import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// The `latest_version` whose update banner the user dismissed (BRQ-01
/// A23), kept on the device.
/// Fails with `AppUpdateStorageFailure` when the device storage fails.
abstract interface class AppUpdateDismissalStore {
  FutureEither<String?> read();

  FutureEither<Unit> write(String latestVersion);
}
