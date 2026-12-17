import 'package:client_auth/src/features/auth/data/providers/apple_nonce.dart';
import 'package:client_auth/src/features/auth/data/providers/google_client_ids.dart';
import 'package:client_auth/src/features/auth/data/providers/google_sign_in_identity_provider.dart';
import 'package:client_auth/src/features/auth/data/providers/sign_in_with_apple_identity_provider.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  group('AppleNonce', () {
    test('is random, 32 characters of the nonce alphabet', () {
      final first = AppleNonce.generate();
      final second = AppleNonce.generate();

      expect(first, hasLength(32));
      expect(first, matches(RegExp(r'^[0-9A-Za-z\-._]+$')));
      expect(first, isNot(second));
    });

    test('hashes with SHA-256 as lowercase hex', () {
      expect(
        AppleNonce.sha256Of('abc'),
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
      );
    });
  });

  test('Apple is offered on iOS only (BRQ-01 1.5)', () {
    final provider = SignInWithAppleIdentityProvider();

    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect(provider.isAvailable, const Right<Failure, bool>(true));
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect(provider.isAvailable, const Right<Failure, bool>(false));
  });

  test('Google is hidden without its client id (D3)', () {
    final provider = GoogleSignInIdentityProvider(
      const GoogleClientIds(ios: '', server: ''),
    );

    for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
      debugDefaultTargetPlatformOverride = platform;
      expect(provider.isAvailable, const Right<Failure, bool>(false));
    }
  });

  test('Google is offered with the client id of the platform (D3)', () {
    const ids = GoogleClientIds(ios: 'ios-id', server: '');
    final provider = GoogleSignInIdentityProvider(ids);

    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect(provider.isAvailable, const Right<Failure, bool>(true));
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect(provider.isAvailable, const Right<Failure, bool>(false));
    expect(
      GoogleSignInIdentityProvider(
        const GoogleClientIds(ios: '', server: 'srv'),
      ).isAvailable,
      const Right<Failure, bool>(true),
    );
  });
}
