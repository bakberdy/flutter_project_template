import 'package:client_auth/src/common/domain/failures/provider_sign_in_failure.dart';
import 'package:client_auth/src/features/sign_in_with_provider/data/providers/unavailable_google_identity_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const provider = UnavailableGoogleIdentityProvider();

  test('Google sign-in is never offered', () {
    expect(provider.isAvailable.getOrElse(() => true), isFalse);
  });

  test('asking for a token fails without calling Google', () async {
    final result = await provider.requestIdToken();

    expect(
      result.fold((failure) => failure, (_) => null),
      isA<ProviderUnavailableFailure>(),
    );
  });
}
