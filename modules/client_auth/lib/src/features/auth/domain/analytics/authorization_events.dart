import 'package:core/core.dart';

/// Properties of a failed sign-in step: never the phone number, the code
/// or a token (BRQ-14 anonymous analytics).
Map<String, dynamic> authFailureProperties(Failure failure) => {
  AnalyticsPropertyKeys.failureType: failure.details?.type.name,
  AnalyticsPropertyKeys.errorCode: failure.details?.errorCode,
  AnalyticsPropertyKeys.failureSource: failure.source,
};

final class RequestSmsCodeUseCaseEvent extends AnalyticsEvent {
  const RequestSmsCodeUseCaseEvent({required super.name, super.properties});

  factory RequestSmsCodeUseCaseEvent.success() =>
      const RequestSmsCodeUseCaseEvent(
        name: 'auth_request_sms_code_usecase_success',
      );

  factory RequestSmsCodeUseCaseEvent.failure(Failure failure) =>
      RequestSmsCodeUseCaseEvent(
        name: 'auth_request_sms_code_usecase_failure',
        properties: authFailureProperties(failure),
      );
}

final class VerifySmsCodeUseCaseEvent extends AnalyticsEvent {
  const VerifySmsCodeUseCaseEvent({required super.name, super.properties});

  /// [outcome] is `signed_in` or `registration_required`.
  factory VerifySmsCodeUseCaseEvent.success({required String outcome}) =>
      VerifySmsCodeUseCaseEvent(
        name: 'auth_verify_sms_code_usecase_success',
        properties: {'outcome': outcome},
      );

  factory VerifySmsCodeUseCaseEvent.failure(Failure failure) =>
      VerifySmsCodeUseCaseEvent(
        name: 'auth_verify_sms_code_usecase_failure',
        properties: authFailureProperties(failure),
      );
}
