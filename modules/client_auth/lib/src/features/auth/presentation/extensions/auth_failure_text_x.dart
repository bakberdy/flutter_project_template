import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/features/auth/domain/failures/account_link_not_allowed_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/invalid_credentials_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/invalid_phone_number_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/link_token_invalid_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/otp_code_invalid_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/otp_code_unusable_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/otp_delivery_failed_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/otp_limit_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/phone_already_verified_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/provider_sign_in_failure.dart';
import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The localized text of a failure of the sign-in (SMS, password, Apple,
/// Google)
/// and of the phone verification.
extension AuthFailureTextX on Failure {
  /// The message of this failure; a backend error code this flow does not
  /// know shows the generic error, transport failures their shared
  /// message.
  String authMessage(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      InvalidPhoneNumberFailure() => l10n.authPhoneInvalid,
      InvalidCredentialsFailure() => l10n.authPasswordInvalid,
      OtpDeliveryFailedFailure() => l10n.authDeliveryFailed,
      OtpCodeInvalidFailure(:final attemptsLeft) =>
        attemptsLeft == null
            ? l10n.authCodeWrongNoCount
            : l10n.authCodeWrong(attemptsLeft),
      OtpCodeInvalidatedFailure() => l10n.authCodeInvalidated,
      OtpCodeExpiredFailure() ||
      OtpRequestNotFoundFailure() => l10n.authCodeExpired,
      OtpLimitFailure(:final retryAt) => l10n.authLimitTooEarlyMessage(
        authClockTime(context, retryAt),
      ),
      ProviderSignInCancelledFailure(:final provider) =>
        l10n.authProviderCancelled(provider.name),
      ProviderSdkFailure(:final provider) => l10n.authProviderFailed(
        provider.name,
      ),
      ProviderUnavailableFailure(:final provider) =>
        l10n.authProviderUnavailable(provider.name),
      ProviderTokenInvalidFailure(:final provider) =>
        l10n.authProviderTokenInvalid(provider.name),
      PhoneAlreadyVerifiedFailure() => l10n.phoneVerificationAlreadyVerified,
      LinkTokenInvalidFailure() => l10n.phoneVerificationLinkExpired,
      AccountLinkNotAllowedFailure() => l10n.phoneVerificationLinkNotAllowed,
      BackendFailure() => SharedLocalizations.of(context).errorUnknown,
      _ => messageTextOrDefault(context),
    };
  }

  /// The inline error under the code field, or null when the failure is
  /// shown elsewhere.
  String? codeFieldMessage(BuildContext context) => switch (this) {
    OtpCodeInvalidFailure() || OtpCodeUnusableFailure() => authMessage(context),
    _ => null,
  };
}

/// [time] as the local clock time of the current locale, for example
/// `14:05`.
String authClockTime(BuildContext context, DateTime time) =>
    MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(time.toLocal()),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

/// [remaining] as `mm:ss`, rounded up to the next second; never negative.
String authCountdown(Duration remaining) {
  final seconds = remaining.isNegative
      ? 0
      : (remaining.inMilliseconds / Duration.millisecondsPerSecond).ceil();
  final minutes = (seconds ~/ Duration.secondsPerMinute).toString();
  final rest = (seconds % Duration.secondsPerMinute).toString();
  return '${minutes.padLeft(2, '0')}:${rest.padLeft(2, '0')}';
}
