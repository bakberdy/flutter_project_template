import 'dart:convert';

import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/src/features/current_user/data/models/account_model/account_model.dart';

/// The user saved on the device, as one JSON value of the [SecureStorage]: it
/// is personal data. Every method throws when the storage fails; the
/// repository maps that.
abstract interface class UserLocalDataSource {
  /// The saved user; null when none is saved or the value is unreadable (it
  /// is then removed).
  Future<AccountModel?> read();

  Future<void> write(AccountModel user);

  Future<void> delete();
}

@LazySingleton(as: UserLocalDataSource)
class UserLocalDataSourceImpl implements UserLocalDataSource {
  const UserLocalDataSourceImpl(this._storage);

  static const key = 'current_user';

  final SecureStorage _storage;

  @override
  Future<AccountModel?> read() async {
    final value = await _storage.read(key: key);
    if (value == null) return null;
    try {
      return AccountModel.fromJson(jsonDecode(value) as Map<String, dynamic>);
    } on Object {
      await _storage.delete(key: key);
      return null;
    }
  }

  @override
  Future<void> write(AccountModel user) =>
      _storage.write(key: key, value: jsonEncode(user.toJson()));

  @override
  Future<void> delete() => _storage.delete(key: key);
}
