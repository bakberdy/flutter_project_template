import 'package:client_auth/src/features/registration/data/mappers/registration_failure_mapper.dart';
import 'package:client_auth/src/features/registration/domain/failures/catalog_item_invalid_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/consent_required_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/display_name_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/document_version_not_current_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/identity_already_registered_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_age_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_rate_limited_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_token_invalid_failure.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/registration_harness.dart';

void main() {
  final retryAt = DateTime.utc(2026, 12, 27, 5);

  final cases = <String, Matcher>{
    'REGISTRATION_TOKEN_INVALID': isA<RegistrationTokenInvalidFailure>(),
    'CONSENT_REQUIRED': isA<ConsentRequiredFailure>(),
    'UNDER_MINIMUM_AGE': isA<UnderMinimumAgeFailure>().having(
      (f) => f.minimumAge,
      'minimumAge',
      18,
    ),
    'REGISTRATION_BLOCKED': isA<RegistrationBlockedFailure>().having(
      (f) => f.retryAt,
      'retryAt',
      retryAt,
    ),
    'INVALID_DISPLAY_NAME': isA<DisplayNameInvalidFailure>(),
    'DISPLAY_NAME_NOT_ALLOWED': isA<DisplayNameNotAllowedFailure>(),
    'DOCUMENT_VERSION_NOT_CURRENT': isA<DocumentVersionNotCurrentFailure>(),
    'IDENTITY_ALREADY_REGISTERED': isA<IdentityAlreadyRegisteredFailure>(),
    'CATALOG_ITEM_INVALID': isA<CatalogItemInvalidFailure>(),
    'RATE_LIMITED': isA<RegistrationRateLimitedFailure>().having(
      (f) => f.retryAt,
      'retryAt',
      retryAt,
    ),
  };

  for (final MapEntry(key: code, value: matcher) in cases.entries) {
    test('maps $code by its error code', () {
      final failure = registrationBackendFailure(code, retryAt: retryAt);

      final mapped = failure.toRegistrationFailure();

      expect(mapped, matcher);
      expect(mapped.details, failure.details);
    });
  }

  test('keeps an unknown code and transport failures as they are', () {
    final unknown = registrationBackendFailure('SOMETHING_NEW');
    const offline = NoConnectionFailure(source: 'test');

    expect(unknown.toRegistrationFailure(), same(unknown));
    expect(offline.toRegistrationFailure(), same(offline));
  });

  test('a blocked registration without retry_at keeps a null time', () {
    expect(
      registrationBackendFailure(
        'REGISTRATION_BLOCKED',
        statusCode: 403,
      ).toRegistrationFailure(),
      isA<RegistrationBlockedFailure>().having(
        (f) => f.retryAt,
        'retryAt',
        isNull,
      ),
    );
  });
}
