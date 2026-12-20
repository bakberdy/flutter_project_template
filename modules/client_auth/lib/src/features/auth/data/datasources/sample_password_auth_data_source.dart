import 'package:client_auth/src/common/data/models/session_tokens.dart';
import 'package:client_auth/src/common/data/sample/sample_accounts.dart';
import 'package:client_auth/src/features/auth/data/datasources/password_auth_remote_data_source.dart';
import 'package:client_auth/src/features/auth/data/models/sign_in_result.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// [PasswordAuthRemoteDataSource] on memory: the username [username] with the
/// password [password] signs in to the active sample account; anything else
/// is refused with `INVALID_CREDENTIALS`.
///
/// [behavior] delays, holds and fails the call named by [signInOp].
@Singleton(as: PasswordAuthRemoteDataSource)
class SamplePasswordAuthDataSource
    implements PasswordAuthRemoteDataSource, SampleDataSource {
  SamplePasswordAuthDataSource(this.accounts);

  static const signInOp = 'auth.sign_in_with_password';

  /// The one username of the sample data.
  static const username = 'sample';

  /// The password of [username].
  static const password = 'sample';

  final SampleAccounts accounts;
  final SampleCalls behavior = SampleCalls();

  @override
  Future<SignedInResult> signIn({
    required String username,
    required String password,
  }) async {
    await behavior.enter(signInOp);
    if (username != SamplePasswordAuthDataSource.username ||
        password != SamplePasswordAuthDataSource.password) {
      throw SampleCalls.backendError(
        statusCode: 400,
        errorCode: 'INVALID_CREDENTIALS',
      );
    }
    final account = accounts.accountOfPhone(SampleAccounts.activePhone);
    if (account == null) {
      throw SampleCalls.backendError(
        statusCode: 400,
        errorCode: 'INVALID_CREDENTIALS',
      );
    }
    accounts.signIn(account);
    return SignedInResult(
      userId: account.userId,
      tokens: const SessionTokens(
        accessToken: 'sample-access-token',
        refreshToken: 'sample-refresh-token',
      ),
      consentRequired: account.consentRequired,
    );
  }
}
