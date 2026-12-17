import 'package:equatable/equatable.dart';

/// What Sign in with Apple returned: the identity token and the raw nonce
/// whose SHA-256 went into the Apple request (contract
/// `AuthAppleSignInRequest`).
class AppleCredential extends Equatable {
  const AppleCredential({required this.identityToken, required this.nonce});

  /// The Apple identity token (JWT); never logged.
  final String identityToken;

  /// The raw nonce; the backend compares its SHA-256 with the token's.
  final String nonce;

  @override
  List<Object?> get props => [identityToken, nonce];
}
