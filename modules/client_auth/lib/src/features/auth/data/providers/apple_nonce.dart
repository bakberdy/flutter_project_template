import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// The nonce of a Sign in with Apple request: a random raw value for the
/// backend and its SHA-256 for Apple (contract `AuthAppleSignInRequest`).
abstract final class AppleNonce {
  static const _charset =
      '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-._';

  /// A random nonce of [length] characters from a secure source.
  static String generate({int length = 32, Random? random}) {
    final source = random ?? Random.secure();
    return List.generate(
      length,
      (_) => _charset[source.nextInt(_charset.length)],
    ).join();
  }

  /// The lowercase hex SHA-256 of [raw], as Apple expects it.
  static String sha256Of(String raw) =>
      sha256.convert(utf8.encode(raw)).toString();
}
