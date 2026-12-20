import 'package:client_auth/src/common/domain/entities/phone_code_request_outcome.dart';
import 'package:client_auth/src/common/domain/entities/phone_number.dart';
import 'package:client_auth/src/common/domain/entities/phone_verification_outcome.dart';
import 'package:client_auth/src/common/domain/entities/sms_code_request.dart';
import 'package:client_auth/src/features/phone_verification/domain/entities/phone_code_step.dart';
import 'package:client_auth/src/features/phone_verification/domain/usecases/request_phone_verification_code_use_case.dart';
import 'package:core/core.dart';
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
  ResendPhoneVerificationCodeUseCase(this._requestCode);

  final RequestPhoneVerificationCodeUseCase _requestCode;

  @override
  FutureEither<PhoneCodeStep> call(
    ResendPhoneVerificationCodeParams params,
  ) async {
    final result = await _requestCode(params.phone);
    return result.map(
      (outcome) => switch (outcome) {
        PhoneCodeSent(:final request) => PhoneCodeStep(request: request),
        PhoneCodeAlreadyVerified() => PhoneCodeStep(
          request: params.shown,
          outcome: const PhoneAlreadyVerified(),
        ),
      },
    );
  }
}
