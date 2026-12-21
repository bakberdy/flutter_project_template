import 'dart:async';

import 'package:client_auth/src/common/domain/analytics/authorization_events.dart';
import 'package:client_auth/src/common/domain/entities/phone_number.dart';
import 'package:client_auth/src/common/domain/entities/sms_code_request.dart';
import 'package:client_auth/src/common/domain/failures/invalid_phone_number_failure.dart';
import 'package:client_auth/src/common/domain/repositories/auth_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Checks the number and sends a sign-in code to it:
/// an incomplete or malformed number fails with
/// [InvalidPhoneNumberFailure] and sends nothing.
@lazySingleton
class RequestSmsCodeUseCase extends UseCase<SmsCodeRequest, PhoneNumber> {
  RequestSmsCodeUseCase(this._repository);

  /// Contract `AuthSmsCodeRequest.phone`.

  final AuthRepository _repository;

  @override
  FutureEither<SmsCodeRequest> call(PhoneNumber params) async {
    if (!params.isComplete) {
      return Left(InvalidPhoneNumberFailure(source: '$runtimeType'));
    }
    final result = await _repository.requestSmsCode(params);
    result.fold(
      (failure) => unawaited(
        Analytics.track(RequestSmsCodeUseCaseEvent.failure(failure)),
      ),
      (_) => unawaited(Analytics.track(RequestSmsCodeUseCaseEvent.success())),
    );
    return result;
  }
}
