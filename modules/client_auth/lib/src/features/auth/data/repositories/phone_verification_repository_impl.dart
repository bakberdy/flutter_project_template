import 'package:client_auth/src/features/auth/data/datasources/phone_verification_remote_data_source.dart';
import 'package:client_auth/src/features/auth/data/models/phone_verification_result.dart';
import 'package:client_auth/src/features/auth/data/repositories/auth_session_support.dart';
import 'package:client_auth/src/features/auth/domain/entities/linked_account.dart';
import 'package:client_auth/src/features/auth/domain/entities/phone_number.dart';
import 'package:client_auth/src/features/auth/domain/entities/phone_verification_outcome.dart';
import 'package:client_auth/src/features/auth/domain/entities/sms_code_request.dart';
import 'package:client_auth/src/features/auth/domain/entities/verify_sms_code_params.dart';
import 'package:client_auth/src/features/auth/domain/repositories/phone_verification_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: PhoneVerificationRepository)
class PhoneVerificationRepositoryImpl implements PhoneVerificationRepository {
  PhoneVerificationRepositoryImpl(
    this._remoteDataSource,
    TokenStorage tokenStorage,
    DeviceInfoService deviceInfoService,
  ) : _session = AuthSessionSupport(tokenStorage, deviceInfoService);

  final PhoneVerificationRemoteDataSource _remoteDataSource;
  final AuthSessionSupport _session;

  @override
  FutureEither<SmsCodeRequest> requestCode(PhoneNumber phone) async {
    try {
      final response = await _remoteDataSource.requestCode(phone.e164);
      return Right(
        SmsCodeRequest(
          otpRequestId: response.otpRequestId,
          codeLength: response.codeLength,
          expiresAt: response.expiresAt,
          resendAvailableAt: response.resendAvailableAt,
        ),
      );
    } on Object catch (error) {
      return Left(
        await AuthSessionSupport.failure(error, '$runtimeType.requestCode'),
      );
    }
  }

  @override
  FutureEither<PhoneVerificationOutcome> verify(
    VerifySmsCodeParams params,
  ) async {
    try {
      final response = await _remoteDataSource.verify(
        otpRequestId: params.otpRequestId,
        code: params.code,
      );
      return Right(switch (response) {
        PhoneVerifiedResult() => const PhoneVerified(),
        PhoneLinkRequiredResult(
          :final linkToken,
          :final linkExpiresAt,
          :final existingAccount,
        ) =>
          PhoneLinkRequired(
            linkToken: linkToken,
            linkExpiresAt: linkExpiresAt,
            existingAccount: LinkedAccount(
              userId: existingAccount.userId,
              displayName: existingAccount.displayName,
              avatarUrl: existingAccount.avatarUrl,
              isDeleted: existingAccount.isDeleted,
            ),
          ),
      });
    } on Object catch (error) {
      return Left(
        await AuthSessionSupport.failure(error, '$runtimeType.verify'),
      );
    }
  }

  @override
  FutureEither<Unit> confirmLink(String linkToken) async {
    try {
      final tokens = await _remoteDataSource.confirmLink(
        linkToken: linkToken,
        device: await _session.device(),
      );
      if (!await _session.saveTokens(tokens)) {
        return Left(UnknownFailure(source: '$runtimeType.saveTokens'));
      }
      return const Right(unit);
    } on Object catch (error) {
      return Left(
        await AuthSessionSupport.failure(error, '$runtimeType.confirmLink'),
      );
    }
  }
}
