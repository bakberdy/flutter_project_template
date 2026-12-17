import 'dart:async';

import 'package:client_auth/src/features/auth/domain/analytics/authorization_events.dart';
import 'package:client_auth/src/features/auth/domain/entities/phone_number.dart';
import 'package:client_auth/src/features/auth/domain/entities/sms_code_request.dart';
import 'package:client_auth/src/features/auth/domain/failures/invalid_phone_number_failure.dart';
import 'package:client_auth/src/features/auth/domain/repositories/auth_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Checks the number and sends a sign-in code to it (BRQ-01 S3.1–S3.2):
/// an incomplete or malformed number fails with
/// [InvalidPhoneNumberFailure] and sends nothing (A7).
@lazySingleton
class RequestSmsCodeUseCase extends UseCase<SmsCodeRequest, PhoneNumber> {
  RequestSmsCodeUseCase(this._repository);

  /// Contract `AuthSmsCodeRequest.phone`.
  static final RegExp _e164 = RegExp(r'^\+[1-9]\d{7,14}$');

  final AuthRepository _repository;

  @override
  FutureEither<SmsCodeRequest> call(PhoneNumber params) async {
    if (!isValid(params)) {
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

  /// A full national number of its country, forming a valid E.164 value.
  static bool isValid(PhoneNumber phone) =>
      phone.nationalNumber.length == phone.nationalLength &&
      _e164.hasMatch(phone.e164);
}
