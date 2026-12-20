import 'package:client_auth/src/features/auth/domain/analytics/authorization_events.dart';
import 'package:core/core.dart';

/// A sign-in with a username and a password: the outcome only, never the
/// username or the password.
final class SignInWithPasswordUseCaseEvent extends AnalyticsEvent {
  const SignInWithPasswordUseCaseEvent({required super.name, super.properties});

  factory SignInWithPasswordUseCaseEvent.success({required String outcome}) =>
      SignInWithPasswordUseCaseEvent(
        name: 'auth_password_sign_in_usecase_success',
        properties: {'outcome': outcome},
      );

  factory SignInWithPasswordUseCaseEvent.failure(Failure failure) =>
      SignInWithPasswordUseCaseEvent(
        name: 'auth_password_sign_in_usecase_failure',
        properties: authFailureProperties(failure),
      );
}
