import 'package:core/core.dart';

/// Properties of a failed registration step: never the name or a token.
Map<String, dynamic> registrationFailureProperties(Failure failure) => {
  AnalyticsPropertyKeys.failureType: failure.details?.type.name,
  AnalyticsPropertyKeys.errorCode: failure.details?.errorCode,
  AnalyticsPropertyKeys.failureSource: failure.source,
};

final class LoadRegistrationDataUseCaseEvent extends AnalyticsEvent {
  const LoadRegistrationDataUseCaseEvent({
    required super.name,
    super.properties,
  });

  factory LoadRegistrationDataUseCaseEvent.failure(Failure failure) =>
      LoadRegistrationDataUseCaseEvent(
        name: 'registration_load_data_usecase_failure',
        properties: registrationFailureProperties(failure),
      );
}

final class RegisterUserUseCaseEvent extends AnalyticsEvent {
  const RegisterUserUseCaseEvent({required super.name, super.properties});

  /// The number of consents granted only: no identifier of the user.
  factory RegisterUserUseCaseEvent.success({required int grantedCount}) =>
      RegisterUserUseCaseEvent(
        name: 'registration_register_user_usecase_success',
        properties: {'granted_count': grantedCount},
      );

  factory RegisterUserUseCaseEvent.failure(Failure failure) =>
      RegisterUserUseCaseEvent(
        name: 'registration_register_user_usecase_failure',
        properties: registrationFailureProperties(failure),
      );
}
