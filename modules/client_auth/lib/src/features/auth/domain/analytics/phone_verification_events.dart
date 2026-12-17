import 'package:client_auth/src/features/auth/domain/analytics/authorization_events.dart';
import 'package:core/core.dart';

/// A step of the phone verification (BRQ-01 R6, A12); never the number,
/// the code or a token.
final class PhoneVerificationUseCaseEvent extends AnalyticsEvent {
  const PhoneVerificationUseCaseEvent({required super.name, super.properties});

  /// [step] is `request_code`, `verify` or `confirm_link`; [outcome] of
  /// `verify` is `verified` or `link_confirmation_required`.
  factory PhoneVerificationUseCaseEvent.success(
    String step, {
    String? outcome,
  }) => PhoneVerificationUseCaseEvent(
    name: 'auth_phone_verification_${step}_usecase_success',
    properties: {'outcome': ?outcome},
  );

  factory PhoneVerificationUseCaseEvent.failure(String step, Failure failure) =>
      PhoneVerificationUseCaseEvent(
        name: 'auth_phone_verification_${step}_usecase_failure',
        properties: authFailureProperties(failure),
      );
}
