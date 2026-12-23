/// The tokens of the session, kept on the device. Every method throws when
/// the storage of the device fails.
abstract class TokenStorage {
  Future<void> saveAccessToken(String token);
  Future<void> saveRefreshToken(String token);
  Future<String?> getAccessToken();
  Future<String?> getRefreshToken();
  Future<bool> containsRefreshToken();

  /// Deletes every token. Throws when one could not be deleted; it counts as
  /// absent all the same, also after a restart.
  Future<void> clearTokens();
}
