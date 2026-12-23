import 'package:core/api/storage/token_storage.dart';
import 'package:core/storage/local/local_storage.dart';
import 'package:core/storage/secure/secure_storage.dart';
import 'package:core/storage/secure/secure_value.dart';
import 'package:injectable/injectable.dart';

/// Keeps each token as a [SecureValue], so one that could not be deleted
/// counts as absent. Every start tries again to delete it, before anything
/// reads the tokens.
@Singleton(as: TokenStorage)
class TokenStorageImpl implements TokenStorage {
  TokenStorageImpl(SecureStorage storage, LocalStorage notes)
    : _access = SecureValue('auth_token', storage, notes),
      _refresh = SecureValue('refresh_token', storage, notes),
      _expiry = SecureValue('token_expiry', storage, notes);

  @FactoryMethod(preResolve: true)
  static Future<TokenStorageImpl> create(
    SecureStorage storage,
    LocalStorage notes,
  ) async {
    final tokens = TokenStorageImpl(storage, notes);
    await Future.wait(tokens._all.map((token) => token.deleteNoted()));
    return tokens;
  }

  final SecureValue _access;
  final SecureValue _refresh;
  final SecureValue _expiry;

  List<SecureValue> get _all => [_access, _refresh, _expiry];

  @override
  Future<void> saveAccessToken(String token) => _access.write(token);

  @override
  Future<void> saveRefreshToken(String token) => _refresh.write(token);

  @override
  Future<String?> getAccessToken() => _access.read();

  @override
  Future<String?> getRefreshToken() => _refresh.read();

  @override
  Future<bool> containsRefreshToken() => _refresh.exists();

  @override
  Future<void> clearTokens() =>
      Future.wait(_all.map((token) => token.delete()));
}
