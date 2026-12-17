import 'package:client_auth/src/features/auth/domain/entities/identity_provider.dart';
import 'package:core/core.dart';

/// Sign-in with [provider] did not complete; SMS sign-in stays available
/// (BRQ-01 S4, Story 101.4 D3, D4).
sealed class ProviderSignInFailure extends Failure {
  const ProviderSignInFailure({
    required this.provider,
    required super.source,
    super.details,
  });

  final IdentityProvider provider;

  @override
  List<Object?> get props => [...super.props, provider];
}

/// The person closed the provider's sheet.
final class ProviderSignInCancelledFailure extends ProviderSignInFailure {
  const ProviderSignInCancelledFailure({
    required super.provider,
    required super.source,
  });
}

/// The provider SDK failed or returned no identity token.
final class ProviderSdkFailure extends ProviderSignInFailure {
  const ProviderSdkFailure({required super.provider, required super.source});
}

/// `PROVIDER_UNAVAILABLE` (the backend cannot verify this provider now)
/// or `PROVIDER_NOT_AVAILABLE_ON_PLATFORM`.
final class ProviderUnavailableFailure extends ProviderSignInFailure {
  const ProviderUnavailableFailure({
    required super.provider,
    required super.source,
    super.details,
  });
}

/// `PROVIDER_TOKEN_INVALID`: the identity token failed verification.
final class ProviderTokenInvalidFailure extends ProviderSignInFailure {
  const ProviderTokenInvalidFailure({
    required super.provider,
    required super.source,
    super.details,
  });
}
