// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_auth/src/features/registration/data/api/registration_api.dart';
import 'package:client_auth/src/features/registration/data/datasources/registration_remote_data_source.dart';
import 'package:client_test_support/src/client_auth/fake_legal_documents_remote_data_source.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// `POST /v1/users` (register): the rules of the server:
///
/// - the consent documents must be the current versions
///   (`DOCUMENT_VERSION_NOT_CURRENT`);
/// - a display name of 2-40 characters after trimming (`INVALID_DISPLAY_NAME`)
///   that is not in [refusedNames] (`DISPLAY_NAME_NOT_ALLOWED`);
/// - a token that is not one the sign-in handed out, or was used
///   (`REGISTRATION_TOKEN_INVALID`).
///
/// A success makes a new active account the viewer and keeps the request in
/// [registrations].
class FakeRegistrationRemoteDataSource implements RegistrationRemoteDataSource {
  FakeRegistrationRemoteDataSource(this._session, this._documents);

  final ClientViewerSession _session;
  final FakeLegalDocumentsRemoteDataSource _documents;

  /// The operation a test holds, counts or fails with `FakeCallControl`.
  static const registerOp = 'registration.register';

  /// Names the server refuses.
  final Set<String> refusedNames = {'admin'};

  /// When set, only these tokens are accepted; null accepts any token that
  /// was not used. A test passes the tokens of `FakeAuthRemoteDataSource`.
  Set<String>? knownTokens;

  final Set<String> _usedTokens = {};

  /// The requests that created an account, oldest first.
  final List<UserRegistrationRequest> registrations = [];

  /// Every request that reached the server, oldest first.
  final List<UserRegistrationRequest> attempts = [];

  @override
  Future<UserRegistrationResponse> register(
    UserRegistrationRequest body,
  ) async {
    await FakeCallControl.instance.enter(registerOp);
    attempts.add(body);
    const path = '/v1/users';
    Never refuse(String errorCode, {int statusCode = 422}) =>
        throw fakeClientApiError(
          path: path,
          method: 'POST',
          statusCode: statusCode,
          errorCode: errorCode,
        );

    final token = body.registrationToken;
    final known = knownTokens;
    if (_usedTokens.contains(token) ||
        (known != null && !known.contains(token))) {
      refuse('REGISTRATION_TOKEN_INVALID', statusCode: 401);
    }
    final now = _session.now();
    if (body.consents.documents.any(
      (document) => document.version != _documents.currentVersion,
    )) {
      refuse('DOCUMENT_VERSION_NOT_CURRENT', statusCode: 409);
    }
    final name = body.displayName.trim();
    if (name.runes.length < 2 || name.runes.length > 40) {
      refuse('INVALID_DISPLAY_NAME');
    }
    if (refusedNames.contains(name.toLowerCase())) {
      refuse('DISPLAY_NAME_NOT_ALLOWED');
    }
    _usedTokens.add(token);
    registrations.add(body);
    _session.viewer = const ClientViewer.signedIn();
    return UserRegistrationResponse(
      userId: 'user-1',
      tokens: UserSessionTokens(
        accessToken: 'fake-access-token',
        refreshToken: 'fake-refresh-token',
        tokenType: UserSessionTokensTokenType.bearer,
        accessExpiresAt: now.add(const Duration(minutes: 15)),
        refreshExpiresAt: now.add(const Duration(days: 30)),
      ),
    );
  }
}
