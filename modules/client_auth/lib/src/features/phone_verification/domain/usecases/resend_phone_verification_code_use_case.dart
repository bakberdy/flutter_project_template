import 'dart:async';

import 'package:client_auth/src/common/domain/analytics/phone_verification_events.dart';
import 'package:client_auth/src/common/domain/entities/phone_number.dart';
import 'package:client_auth/src/common/domain/entities/phone_verification_outcome.dart';
import 'package:client_auth/src/common/domain/entities/sms_code_request.dart';
import 'package:client_auth/src/common/domain/failures/invalid_phone_number_failure.dart';
import 'package:client_auth/src/common/domain/failures/phone_already_verified_failure.dart';
import 'package:client_auth/src/common/domain/repositories/phone_verification_repository.dart';
import 'package:client_auth/src/features/phone_verification/domain/entities/phone_code_step.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class ResendPhoneVerificationCodeParams extends Equatable {
  const ResendPhoneVerificationCodeParams({
    required this.phone,
    required this.shown,
  });

  final PhoneNumber phone;

  /// The code the step shows.
  final SmsCodeRequest shown;

  @override
  List<Object?> get props => [phone, shown];
}

/// "Send a new code" on the code step: the new code to enter, or the end of
/// the flow as verified when the phone was verified meanwhile.
@lazySingleton
class ResendPhoneVerificationCodeUseCase
    extends UseCase<PhoneCodeStep, ResendPhoneVerificationCodeParams> {
  ResendPhoneVerificationCodeUseCase(this._repository);

  static const _step = 'request_code';

  final PhoneVerificationRepository _repository;

  @override
  FutureEither<PhoneCodeStep> call(
    ResendPhoneVerificationCodeParams params,
  ) async {
    if (!params.phone.isComplete) {
      return Left(InvalidPhoneNumberFailure(source: '$runtimeType'));
    }
    final raw = await _repository.requestCode(params.phone);
    final result = raw.fold<Either<Failure, PhoneCodeStep>>(
      // The phone was verified meanwhile: the flow ends as verified.
      (failure) => failure is PhoneAlreadyVerifiedFailure
          ? Right(
              PhoneCodeStep(
                request: params.shown,
                outcome: const PhoneAlreadyVerified(),
              ),
            )
          : Left(failure),
      (request) => Right(PhoneCodeStep(request: request)),
    );
    return result..fold(
      (failure) => unawaited(
        Analytics.track(PhoneVerificationUseCaseEvent.failure(_step, failure)),
      ),
      (_) => unawaited(
        Analytics.track(PhoneVerificationUseCaseEvent.success(_step)),
      ),
    );
  }
}
