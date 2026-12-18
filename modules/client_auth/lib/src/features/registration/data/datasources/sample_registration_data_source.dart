import 'package:client_auth/src/common/data/models/device_description.dart';
import 'package:client_auth/src/common/data/models/session_tokens.dart';
import 'package:client_auth/src/common/data/sample/sample_accounts.dart';
import 'package:client_auth/src/common/data/sample/sample_api_error.dart';
import 'package:client_auth/src/common/data/sample/sample_behavior.dart';
import 'package:client_auth/src/common/data/sample/sample_consent_catalog.dart';
import 'package:client_auth/src/features/registration/data/datasources/registration_remote_data_source.dart';
import 'package:client_auth/src/features/registration/data/models/consent_grant_model.dart';
import 'package:client_auth/src/features/registration/data/models/registration_result_model.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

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
@Singleton(as: RegistrationRemoteDataSource)
class SampleRegistrationDataSource
    implements RegistrationRemoteDataSource, SampleDataSource {
  SampleRegistrationDataSource(this.accounts, this._catalog);

  static const registerOp = 'registration.register';

  final SampleAccounts accounts;
  final SampleConsentCatalog _catalog;
  final SampleBehavior behavior = SampleBehavior();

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
    required DeviceDescription device,
  }) async {
    await behavior.enter(registerOp);
    const path = '/sample/users';
    Never refuse(String errorCode, int statusCode) => throw sampleApiError(
      path: path,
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
    accounts.signIn(account);
    registrations.add((displayName: name, consents: consents));
    return RegistrationResultModel(
      userId: account.userId,
      tokens: const SessionTokens(
        accessToken: 'sample-access-token',
        refreshToken: 'sample-refresh-token',
      ),
    );
  }
}
