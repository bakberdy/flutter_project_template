import 'package:client_auth/src/features/auth/data/api/auth_api.dart';
import 'package:injectable/injectable.dart';

/// The guest-callable `auth` operations of the generated `/v1` client
/// used by sign-in.
abstract interface class AuthRemoteDataSource {
  Future<AuthSmsCodeResponse> requestSmsCode(AuthSmsCodeRequest body);

  Future<AuthSignInResponse> verifySmsCode(AuthSmsCodeVerifyRequest body);

  /// `auth_sign_in_with_apple` (iOS only).
  Future<AuthSignInResponse> signInWithApple(AuthAppleSignInRequest body);

  /// `auth_sign_in_with_google`.
  Future<AuthSignInResponse> signInWithGoogle(AuthGoogleSignInRequest body);
}

@Singleton(as: AuthRemoteDataSource)
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._api);

  final AuthApi _api;

  @override
  Future<AuthSmsCodeResponse> requestSmsCode(AuthSmsCodeRequest body) =>
      _api.auth.authRequestSmsCode(body: body);

  @override
  Future<AuthSignInResponse> verifySmsCode(AuthSmsCodeVerifyRequest body) =>
      _api.auth.authVerifySmsCode(body: body);

  @override
  Future<AuthSignInResponse> signInWithApple(AuthAppleSignInRequest body) =>
      _api.auth.authSignInWithApple(body: body);

  @override
  Future<AuthSignInResponse> signInWithGoogle(AuthGoogleSignInRequest body) =>
      _api.auth.authSignInWithGoogle(body: body);
}
