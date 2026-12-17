import 'package:client_auth/src/features/registration/domain/failures/catalog_item_invalid_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/consent_required_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/display_name_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/document_version_not_current_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/identity_already_registered_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_age_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_rate_limited_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_token_invalid_failure.dart';
import 'package:client_auth/src/features/registration/domain/rules/registration_age.dart';
import 'package:core/core.dart';

/// Maps backend failures of `users_register_user` to their typed failures
/// by `details.error_code` (never by message text). Any other code, and
/// every transport failure, stays as it is.
extension RegistrationFailureMapper on Failure {
  Failure toRegistrationFailure() {
    final failure = this;
    final details = failure.details;
    if (failure is! BackendFailure || details == null) return failure;
    return switch (details.errorCode) {
      'REGISTRATION_TOKEN_INVALID' => RegistrationTokenInvalidFailure(
        source: source,
        details: details,
      ),
      'CONSENT_REQUIRED' => ConsentRequiredFailure(
        source: source,
        details: details,
      ),
      'UNDER_MINIMUM_AGE' => UnderMinimumAgeFailure(
        minimumAge: RegistrationAge.minimum,
        source: source,
        details: details,
      ),
      'REGISTRATION_BLOCKED' => RegistrationBlockedFailure(
        retryAt: details.retryAt,
        source: source,
        details: details,
      ),
      'INVALID_DISPLAY_NAME' => DisplayNameInvalidFailure(
        source: source,
        details: details,
      ),
      'DISPLAY_NAME_NOT_ALLOWED' => DisplayNameNotAllowedFailure(
        source: source,
        details: details,
      ),
      'DOCUMENT_VERSION_NOT_CURRENT' => DocumentVersionNotCurrentFailure(
        source: source,
        details: details,
      ),
      'IDENTITY_ALREADY_REGISTERED' => IdentityAlreadyRegisteredFailure(
        source: source,
        details: details,
      ),
      'CATALOG_ITEM_INVALID' => CatalogItemInvalidFailure(
        source: source,
        details: details,
      ),
      'RATE_LIMITED' => RegistrationRateLimitedFailure(
        retryAt: details.retryAt,
        source: source,
        details: details,
      ),
      _ => failure,
    };
  }
}
