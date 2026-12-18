import 'package:core/core.dart';

/// The store page could not be opened: the server gave no usable store
/// URL, or nothing on the device could open it.
final class AppStoreUnavailableFailure extends Failure {
  const AppStoreUnavailableFailure({required super.source});
}
