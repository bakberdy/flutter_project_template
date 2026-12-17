import 'package:client_profile/src/features/public_profile/domain/failures/profile_not_available_failure.dart';
import 'package:client_profile/src/features/public_profile/domain/failures/user_deleted_failure.dart';
import 'package:core/core.dart';

/// Maps the backend failures of the public profile to their typed failures
/// by `details.error_code` (never by message text). Any other code, and
/// every transport failure, stays as it is.
extension PublicProfileFailureMapper on Failure {
  Failure toPublicProfileFailure() {
    final failure = this;
    final details = failure.details;
    if (failure is! BackendFailure || details == null) return failure;
    return switch (details.errorCode) {
      'PROFILE_NOT_AVAILABLE' => ProfileNotAvailableFailure(
        source: source,
        details: details,
      ),
      'USER_DELETED' => UserDeletedFailure(source: source, details: details),
      _ => failure,
    };
  }
}
