import 'package:core/core.dart';

/// `PROFILE_NOT_AVAILABLE` (404): the owner blocked the viewer, or there is
/// no such profile. Never retried automatically (BRQ-02 A1, AC2).
final class ProfileNotAvailableFailure extends Failure {
  const ProfileNotAvailableFailure({required super.source, super.details});
}
