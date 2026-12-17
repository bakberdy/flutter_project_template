import 'package:client_profile/src/features/profile_editor/domain/failures/catalog_item_invalid_failure.dart';
import 'package:client_profile/src/features/profile_editor/domain/failures/display_name_failure.dart';
import 'package:core/core.dart';

/// Maps the backend failures of the profile editor to typed failures by
/// `details.error_code` (never by message text). Any other code, and every
/// transport failure, stays as it is.
extension ProfileEditorFailureMapper on Failure {
  Failure toProfileEditorFailure() {
    final failure = this;
    final details = failure.details;
    if (failure is! BackendFailure || details == null) return failure;
    return switch (details.errorCode) {
      'INVALID_DISPLAY_NAME' => DisplayNameInvalidFailure(
        source: source,
        details: details,
      ),
      'DISPLAY_NAME_NOT_ALLOWED' => DisplayNameNotAllowedFailure(
        source: source,
        details: details,
      ),
      'CATALOG_ITEM_INVALID' => CatalogItemInvalidFailure(
        source: source,
        details: details,
      ),
      _ => failure,
    };
  }
}
