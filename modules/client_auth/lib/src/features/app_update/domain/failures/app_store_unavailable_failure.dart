import 'package:core/core.dart';

/// The store page could not be opened: the server gave no usable store
/// URL, or nothing on the device could open it (BRQ-01 A24).
final class AppStoreUnavailableFailure extends Failure {
  const AppStoreUnavailableFailure({required super.source});
}
