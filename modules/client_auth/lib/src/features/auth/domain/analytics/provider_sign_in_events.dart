import 'package:client_auth/src/features/auth/domain/analytics/authorization_events.dart';
import 'package:client_auth/src/features/auth/domain/entities/identity_provider.dart';
import 'package:core/core.dart';

/// A sign-in with Apple or Google: the provider and the outcome only,
/// never a token or a name (BRQ-14 anonymous analytics).
final class ProviderSignInUseCaseEvent extends AnalyticsEvent {
  const ProviderSignInUseCaseEvent({required super.name, super.properties});

  /// [outcome] is `signed_in` or `registration_required`.
  factory ProviderSignInUseCaseEvent.success(
    IdentityProvider provider, {
    required String outcome,
  }) => ProviderSignInUseCaseEvent(
    name: 'auth_provider_sign_in_usecase_success',
    properties: {'provider': provider.name, 'outcome': outcome},
  );

  factory ProviderSignInUseCaseEvent.failure(
    IdentityProvider provider,
    Failure failure,
  ) => ProviderSignInUseCaseEvent(
    name: 'auth_provider_sign_in_usecase_failure',
    properties: {'provider': provider.name, ...authFailureProperties(failure)},
  );

  /// The person closed the provider's sheet: not a failure.
  factory ProviderSignInUseCaseEvent.cancelled(IdentityProvider provider) =>
      ProviderSignInUseCaseEvent(
        name: 'auth_provider_sign_in_usecase_cancelled',
        properties: {'provider': provider.name},
      );
}
