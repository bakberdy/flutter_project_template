import 'package:core/core.dart';

/// A change of the password: the outcome only, never a token.
final class ChangePasswordUseCaseEvent extends AnalyticsEvent {
  const ChangePasswordUseCaseEvent({required super.name, super.properties});

  factory ChangePasswordUseCaseEvent.success() =>
      const ChangePasswordUseCaseEvent(
        name: 'auth_change_password_usecase_success',
      );

  factory ChangePasswordUseCaseEvent.failure(Failure failure) =>
      ChangePasswordUseCaseEvent(
        name: 'auth_change_password_usecase_failure',
        properties: {
          AnalyticsPropertyKeys.failureType: failure.details?.type.name,
          AnalyticsPropertyKeys.errorCode: failure.details?.errorCode,
          AnalyticsPropertyKeys.failureSource: failure.source,
        },
      );

  /// The person closed the browser or pressed Cancel.
  factory ChangePasswordUseCaseEvent.closed() =>
      const ChangePasswordUseCaseEvent(
        name: 'auth_change_password_usecase_closed',
      );
}
