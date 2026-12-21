import 'package:client_auth/src/common/data/datasources/auth_remote_data_source.dart';
import 'package:client_auth/src/common/data/models/sign_in_result_model/sign_in_result_model.dart';
import 'package:client_auth/src/common/data/repositories/auth_session_support.dart';
import 'package:client_auth/src/common/domain/entities/apple_credential.dart';
import 'package:client_auth/src/common/domain/entities/identity_provider.dart';
import 'package:client_auth/src/common/domain/entities/phone_number.dart';
import 'package:client_auth/src/common/domain/entities/registration_token.dart';
import 'package:client_auth/src/common/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/common/domain/entities/sms_code_request.dart';
import 'package:client_auth/src/common/domain/entities/verify_sms_code_params.dart';
import 'package:client_auth/src/common/domain/repositories/auth_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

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
      return Right(await _remoteDataSource.requestSmsCode(phone.e164));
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
        otpRequestId: params.otpRequestId,
        code: params.code,
        device: await _session.device(),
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
        identityToken: credential.identityToken,
        nonce: credential.nonce,
        device: await _session.device(),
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
        idToken: idToken,
        device: await _session.device(),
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
    SignInResultModel response,
  ) async {
    switch (response) {
      case SignedInResultModel(
        :final userId,
        :final tokens,
        :final consentRequired,
        :final restriction,
      ):
        if (!await _session.saveTokens(tokens)) {
          return Left(UnknownFailure(source: '$runtimeType.saveTokens'));
        }
        return Right(
          SignedIn(
            userId: userId,
            consentRequired: consentRequired,
            restriction: restriction,
          ),
        );
      case RegistrationRequiredResultModel(
        :final registrationToken,
        :final expiresAt,
      ):
        return Right(
          RegistrationRequired(
            token: RegistrationToken(
              value: registrationToken,
              expiresAt: expiresAt,
            ),
          ),
        );
    }
  }
}
