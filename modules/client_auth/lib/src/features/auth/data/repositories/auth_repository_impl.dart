import 'package:client_auth/src/features/auth/data/api/auth_api.dart';
import 'package:client_auth/src/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:client_auth/src/features/auth/data/repositories/auth_session_support.dart';
import 'package:client_auth/src/features/auth/domain/entities/apple_credential.dart';
import 'package:client_auth/src/features/auth/domain/entities/identity_provider.dart';
import 'package:client_auth/src/features/auth/domain/entities/phone_number.dart';
import 'package:client_auth/src/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/features/auth/domain/entities/sms_code_request.dart';
import 'package:client_auth/src/features/auth/domain/entities/verify_sms_code_params.dart';
import 'package:client_auth/src/features/auth/domain/repositories/auth_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

@Singleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(
    this._remoteDataSource,
    TokenStorage tokenStorage,
    DeviceInfoService deviceInfoService,
  ) : _session = AuthSessionSupport(tokenStorage, deviceInfoService);

  final AuthRemoteDataSource _remoteDataSource;
  final AuthSessionSupport _session;

  @override
  FutureEither<SmsCodeRequest> requestSmsCode(PhoneNumber phone) async {
    try {
      final response = await _remoteDataSource.requestSmsCode(
        AuthSmsCodeRequest(phone: phone.e164),
      );
      return Right(
        SmsCodeRequest(
          otpRequestId: response.otpRequestId,
          codeLength: response.codeLength.value,
          expiresAt: response.expiresAt,
          resendAvailableAt: response.resendAvailableAt,
        ),
      );
    } on Object catch (error) {
      return Left(
        await AuthSessionSupport.failure(error, '$runtimeType.requestSmsCode'),
      );
    }
  }

  @override
  FutureEither<SignInOutcome> verifySmsCode(VerifySmsCodeParams params) async {
    try {
      final response = await _remoteDataSource.verifySmsCode(
        AuthSmsCodeVerifyRequest(
          otpRequestId: params.otpRequestId,
          code: params.code,
          device: await _session.device(),
        ),
      );
      return await _outcome(response);
    } on Object catch (error) {
      return Left(
        await AuthSessionSupport.failure(error, '$runtimeType.verifySmsCode'),
      );
    }
  }

  @override
  FutureEither<SignInOutcome> signInWithApple(
    AppleCredential credential,
  ) async {
    try {
      final response = await _remoteDataSource.signInWithApple(
        AuthAppleSignInRequest(
          identityToken: credential.identityToken,
          nonce: credential.nonce,
          device: await _session.device(),
        ),
      );
      return await _outcome(response);
    } on Object catch (error) {
      return Left(
        await AuthSessionSupport.failure(
          error,
          '$runtimeType.signInWithApple',
          provider: IdentityProvider.apple,
        ),
      );
    }
  }

  @override
  FutureEither<SignInOutcome> signInWithGoogle(String idToken) async {
    try {
      final response = await _remoteDataSource.signInWithGoogle(
        AuthGoogleSignInRequest(
          idToken: idToken,
          device: await _session.device(),
        ),
      );
      return await _outcome(response);
    } on Object catch (error) {
      return Left(
        await AuthSessionSupport.failure(
          error,
          '$runtimeType.signInWithGoogle',
          provider: IdentityProvider.google,
        ),
      );
    }
  }

  /// A sign-in stores the tokens before it returns; a new identity keeps
  /// its registration token.
  Future<Either<Failure, SignInOutcome>> _outcome(
    AuthSignInResponse response,
  ) async {
    switch (response) {
      case AuthSignedIn(
        :final userId,
        :final tokens,
        :final consentRequired,
        :final accountRestriction,
      ):
        if (!await _session.saveTokens(tokens)) {
          return Left(UnknownFailure(source: '$runtimeType.saveTokens'));
        }
        return Right(
          SignedIn(
            userId: userId,
            consentRequired: consentRequired,
            restriction: accountRestriction == null
                ? null
                : AccountRestriction(
                    status: switch (accountRestriction.status) {
                      AuthAccountRestrictionStatus.suspended =>
                        UserStatus.suspended,
                      AuthAccountRestrictionStatus.banned => UserStatus.banned,
                    },
                    reason: accountRestriction.statusReason,
                    blockedUntil: accountRestriction.blockedUntil,
                    appealCaseId: accountRestriction.appealCaseId,
                  ),
          ),
        );
      case AuthRegistrationRequired(
        :final registrationToken,
        :final registrationExpiresAt,
      ):
        return Right(
          RegistrationRequired(
            token: RegistrationToken(
              value: registrationToken,
              expiresAt: registrationExpiresAt,
            ),
          ),
        );
    }
  }
}
