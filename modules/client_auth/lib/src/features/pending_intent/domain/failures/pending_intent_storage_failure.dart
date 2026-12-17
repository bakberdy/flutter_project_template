import 'package:core/core.dart';

/// The pending intent could not be written to or removed from the device.
final class PendingIntentStorageFailure extends Failure {
  const PendingIntentStorageFailure({required super.source});
}
