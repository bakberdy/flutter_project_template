import 'package:client_auth/src/features/auth/data/mappers/auth_failure_mapper.dart';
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
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/auth_harness.dart';

void main() {
  final retryAt = DateTime.utc(2026, 11, 27, 11);

  final cases = <String, Matcher>{
    'INVALID_PHONE_NUMBER': isA<InvalidPhoneNumberFailure>(),
    'OTP_NUMBER_LIMIT_REACHED': isA<OtpNumberLimitReachedFailure>().having(
      (f) => f.retryAt,
      'retryAt',
      retryAt,
    ),
    'OTP_DEVICE_LIMIT_REACHED': isA<OtpDeviceLimitReachedFailure>(),
    'OTP_RESEND_TOO_EARLY': isA<OtpResendTooEarlyFailure>(),
    'OTP_DELIVERY_FAILED': isA<OtpDeliveryFailedFailure>(),
    'OTP_CODE_INVALID': isA<OtpCodeInvalidFailure>().having(
      (f) => f.attemptsLeft,
      'attemptsLeft',
      2,
    ),
    'OTP_CODE_INVALIDATED': isA<OtpCodeInvalidatedFailure>(),
    'OTP_CODE_EXPIRED': isA<OtpCodeExpiredFailure>(),
    'OTP_REQUEST_NOT_FOUND': isA<OtpRequestNotFoundFailure>(),
    'PHONE_ALREADY_VERIFIED': isA<PhoneAlreadyVerifiedFailure>(),
    'LINK_TOKEN_INVALID': isA<LinkTokenInvalidFailure>(),
    'ACCOUNT_LINK_NOT_ALLOWED': isA<AccountLinkNotAllowedFailure>(),
  };

  for (final MapEntry(key: code, value: matcher) in cases.entries) {
    test('maps $code by its error code', () {
      final failure = backendFailure(
        code,
        retryAt: retryAt,
        attemptsLeft: 2,
      ).toAuthFailure();

      expect(failure, matcher);
      expect(failure.source, 'test');
      expect(failure.details?.errorCode, code);
    });
  }

  final providerCases = <String, Matcher>{
    'PROVIDER_UNAVAILABLE': isA<ProviderUnavailableFailure>(),
    'PROVIDER_NOT_AVAILABLE_ON_PLATFORM': isA<ProviderUnavailableFailure>(),
    'PROVIDER_TOKEN_INVALID': isA<ProviderTokenInvalidFailure>(),
  };

  for (final MapEntry(key: code, value: matcher) in providerCases.entries) {
    test('maps $code for a provider sign-in', () {
      final failure = backendFailure(
        code,
        statusCode: 503,
      ).toAuthFailure(provider: IdentityProvider.google);

      expect(
        failure,
        allOf(
          matcher,
          isA<ProviderSignInFailure>().having(
            (f) => f.provider,
            'provider',
            IdentityProvider.google,
          ),
        ),
      );
      expect(failure.details?.errorCode, code);
    });

    test('keeps $code without a provider', () {
      final source = backendFailure(code);

      expect(source.toAuthFailure(), same(source));
    });
  }

  test('maps a pending deletion with its date', () {
    final source = BackendFailure(
      source: 'test',
      message: 'Deletion pending',
      details: FailureDetails(
        statusCode: 403,
        errorCode: 'ACCOUNT_DELETION_PENDING',
        deletionDueOn: DateTime(2026, 12, 27),
      ),
    );

    final failure = source.toAuthFailure();

    expect(failure, isA<AccountDeletionPendingFailure>());
    expect(
      (failure as AccountDeletionPendingFailure).dueOn,
      DateTime(2026, 12, 27),
    );
  });

  test('keeps an unknown error code as a backend failure', () {
    final source = backendFailure('SOMETHING_NEW');

    expect(source.toAuthFailure(), same(source));
  });

  test('keeps a limit without retry time as a backend failure', () {
    final source = backendFailure('OTP_NUMBER_LIMIT_REACHED');

    expect(source.toAuthFailure(), same(source));
  });

  test('keeps transport failures', () {
    const source = NoConnectionFailure(source: 'test');

    expect(source.toAuthFailure(), same(source));
  });
}
