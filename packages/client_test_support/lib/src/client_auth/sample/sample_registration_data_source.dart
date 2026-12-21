// The contracts this sample implements live in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_auth/src/common/data/models/device_description_model/device_description_model.dart';
import 'package:client_auth/src/common/data/models/session_tokens_model/session_tokens_model.dart';
import 'package:client_auth/src/features/registration/data/datasources/registration_remote_data_source.dart';
import 'package:client_auth/src/features/registration/data/models/consent_grant_model/consent_grant_model.dart';
import 'package:client_auth/src/features/registration/data/models/registration_result_model/registration_result_model.dart';
import 'package:client_test_support/src/client_auth/sample/sample_accounts.dart';
import 'package:client_test_support/src/client_auth/sample/sample_consent_catalog.dart';
import 'package:client_test_support/src/core/sample/sample_calls.dart';

/// [RegistrationRemoteDataSource] on memory. A registration is refused when
///
/// - its token was not issued by a sign-in, or was used
///   (`REGISTRATION_TOKEN_INVALID`);
/// - a consent has not the current version (`DOCUMENT_VERSION_NOT_CURRENT`)
///   or a required consent is missing (`CONSENT_REQUIRED`);
/// - the name has fewer than 2 or more than 40 characters after trimming
///   (`INVALID_DISPLAY_NAME`), or is one of [refusedNames]
///   (`DISPLAY_NAME_NOT_ALLOWED`).
///
/// A success creates the account of the identity the token proved and signs
/// it in; the requests that created one stay in [registrations].
class SampleRegistrationDataSource implements RegistrationRemoteDataSource {
  SampleRegistrationDataSource(this.accounts, this._catalog);

  static const registerOp = 'registration.register';

  final SampleAccounts accounts;
  final SampleConsentCatalog _catalog;
  final SampleCalls behavior = SampleCalls();

  /// Names (lower case) the sample refuses.
  final Set<String> refusedNames = {'admin'};

  /// The name and the grants of the registrations that created an account,
  /// oldest first.
  final List<({String displayName, List<ConsentGrantModel> consents})>
  registrations = [];

  @override
  Future<RegistrationResultModel> register({
    required String registrationToken,
    required String displayName,
    required List<ConsentGrantModel> consents,
    required DeviceDescriptionModel device,
  }) async {
    await behavior.enter(registerOp);
    Never refuse(String errorCode, int statusCode) =>
        throw SampleCalls.backendError(
          statusCode: statusCode,
          errorCode: errorCode,
        );

    if (!accounts.isUsable(registrationToken)) {
      refuse('REGISTRATION_TOKEN_INVALID', 401);
    }
    final version = _catalog.currentVersion;
    if (consents.any((grant) => grant.version != version)) {
      refuse('DOCUMENT_VERSION_NOT_CURRENT', 409);
    }
    final granted = {for (final grant in consents) grant.id};
    final missing = _catalog.consents.any(
      (consent) => consent.isRequired && !granted.contains(consent.id),
    );
    if (missing) refuse('CONSENT_REQUIRED', 422);
    final name = displayName.trim();
    if (name.runes.length < 2 || name.runes.length > 40) {
      refuse('INVALID_DISPLAY_NAME', 422);
    }
    if (refusedNames.contains(name.toLowerCase())) {
      refuse('DISPLAY_NAME_NOT_ALLOWED', 422);
    }
    final account = accounts.register(registrationToken, name);
    account.identity.grantedConsents
      ..clear()
      ..addAll(granted);
    accounts.signIn(account);
    registrations.add((displayName: name, consents: consents));
    return RegistrationResultModel(
      userId: account.userId,
      tokens: const SessionTokensModel(
        accessToken: 'sample-access-token',
        refreshToken: 'sample-refresh-token',
      ),
    );
  }
}
