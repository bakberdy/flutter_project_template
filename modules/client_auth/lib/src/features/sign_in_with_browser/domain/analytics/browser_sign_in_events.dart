import 'package:client_auth/src/common/domain/analytics/authorization_events.dart';
import 'package:core/core.dart';
import 'package:shared/shared.dart';

/// A sign-in in the browser: the mode and the outcome only, never a token.
final class SignInWithBrowserUseCaseEvent extends AnalyticsEvent {
  const SignInWithBrowserUseCaseEvent({required super.name, super.properties});

  factory SignInWithBrowserUseCaseEvent.success(SignInMode mode) =>
      SignInWithBrowserUseCaseEvent(
        name: 'auth_browser_sign_in_usecase_success',
        properties: {'mode': mode.name},
      );

  factory SignInWithBrowserUseCaseEvent.failure(
    SignInMode mode,
    Failure failure,
  ) => SignInWithBrowserUseCaseEvent(
    name: 'auth_browser_sign_in_usecase_failure',
    properties: {'mode': mode.name, ...authFailureProperties(failure)},
  );

  /// The person closed the browser: not a failure.
  factory SignInWithBrowserUseCaseEvent.cancelled(SignInMode mode) =>
      SignInWithBrowserUseCaseEvent(
        name: 'auth_browser_sign_in_usecase_cancelled',
        properties: {'mode': mode.name},
      );
}
