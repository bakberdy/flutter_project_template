/// Where the push token of this device is registered, so the backend can send
/// pushes to it.
///
/// An app connects its backend by implementing this interface and registering
/// the implementation in place of `SamplePushTokenDataSource`. Every method
/// throws an `ApiException` of `core` for an expected failure (no connection,
/// timeout, an error answer); the repository maps it to a `Failure`.
abstract interface class PushTokenDataSource {
  /// Stores [token] for the signed-in user's device, replacing the token the
  /// device registered before. [platform] is `ios` or `android`; [language]
  /// (`ru`, `kk` or `en`) is the language the pushes are written in;
  /// [permission] is `granted`, `provisional` or `denied`, so the backend
  /// knows which devices can show a push.
  Future<void> register({
    required String token,
    required String platform,
    required String language,
    required String permission,
  });

  /// Forgets the token of this device. It is not an error when there is none.
  Future<void> delete();
}
