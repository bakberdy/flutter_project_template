import 'package:client_auth/src/features/auth/domain/entities/identity_provider.dart';
import 'package:client_auth/src/features/auth/domain/failures/account_deletion_pending_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/account_link_not_allowed_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/invalid_phone_number_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/link_token_invalid_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/otp_code_invalid_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/otp_code_unusable_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/otp_delivery_failed_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/otp_limit_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/phone_already_verified_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/provider_sign_in_failure.dart';
import 'package:core/core.dart';

/// Maps backend failures of the sign-in and the phone verification to
/// their typed failures by `details.error_code` (never by message text).
/// The provider codes are mapped only for a sign-in with `provider`. Any
/// other code, and every transport failure, stays as it is.
extension AuthFailureMapper on Failure {
  Failure toAuthFailure({IdentityProvider? provider}) {
    final failure = this;
    final details = failure.details;
    if (failure is! BackendFailure || details == null) return failure;
    final retryAt = details.retryAt;
    return switch (details.errorCode) {
      'INVALID_PHONE_NUMBER' => InvalidPhoneNumberFailure(
        source: source,
        details: details,
      ),
      'OTP_NUMBER_LIMIT_REACHED' when retryAt != null =>
        OtpNumberLimitReachedFailure(
          retryAt: retryAt,
          source: source,
          details: details,
        ),
      'OTP_DEVICE_LIMIT_REACHED' when retryAt != null =>
        OtpDeviceLimitReachedFailure(
          retryAt: retryAt,
          source: source,
          details: details,
        ),
      'OTP_RESEND_TOO_EARLY' when retryAt != null => OtpResendTooEarlyFailure(
        retryAt: retryAt,
        source: source,
        details: details,
      ),
      'OTP_DELIVERY_FAILED' => OtpDeliveryFailedFailure(
        source: source,
        details: details,
      ),
      'OTP_CODE_INVALID' => OtpCodeInvalidFailure(
        attemptsLeft: details.attemptsLeft,
        source: source,
        details: details,
      ),
      'OTP_CODE_INVALIDATED' => OtpCodeInvalidatedFailure(
        source: source,
        details: details,
      ),
      'OTP_CODE_EXPIRED' => OtpCodeExpiredFailure(
        source: source,
        details: details,
      ),
      'OTP_REQUEST_NOT_FOUND' => OtpRequestNotFoundFailure(
        source: source,
        details: details,
      ),
      'PROVIDER_UNAVAILABLE' || 'PROVIDER_NOT_AVAILABLE_ON_PLATFORM'
          when provider != null =>
        ProviderUnavailableFailure(
          provider: provider,
          source: source,
          details: details,
        ),
      'PROVIDER_TOKEN_INVALID' when provider != null =>
        ProviderTokenInvalidFailure(
          provider: provider,
          source: source,
          details: details,
        ),
      'PHONE_ALREADY_VERIFIED' => PhoneAlreadyVerifiedFailure(
        source: source,
        details: details,
      ),
      'LINK_TOKEN_INVALID' => LinkTokenInvalidFailure(
        source: source,
        details: details,
      ),
      'ACCOUNT_LINK_NOT_ALLOWED' => AccountLinkNotAllowedFailure(
        source: source,
        details: details,
      ),
      'ACCOUNT_DELETION_PENDING' => AccountDeletionPendingFailure(
        dueOn: details.deletionDueOn,
        source: source,
        details: details,
      ),
      _ => failure,
    };
  }
}
