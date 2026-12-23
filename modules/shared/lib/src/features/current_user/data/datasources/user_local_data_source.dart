import 'dart:convert';

import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/src/features/current_user/data/models/account_model/account_model.dart';

/// The user saved on the device, as one JSON value of the [SecureStorage]: it
/// is personal data. Every method throws when the storage fails; the
/// repository maps that. A user that could not be deleted counts as not saved.
abstract interface class UserLocalDataSource {
  /// The saved user; null when none is saved or the value is unreadable (it
  /// is then removed).
  Future<AccountModel?> read();

  Future<void> write(AccountModel user);

  Future<void> delete();
}

@LazySingleton(as: UserLocalDataSource)
class UserLocalDataSourceImpl implements UserLocalDataSource {
  UserLocalDataSourceImpl(SecureStorage storage, LocalStorage notes)
    : _user = SecureValue(key, storage, notes);

  static const key = 'current_user';

  final SecureValue _user;

  @override
  Future<AccountModel?> read() async {
    final value = await _user.read();
    if (value == null) return null;
    try {
      return AccountModel.fromJson(jsonDecode(value) as Map<String, dynamic>);
    } on Object {
      await _user.delete();
      return null;
    }
  }

  @override
  Future<void> write(AccountModel user) =>
      _user.write(jsonEncode(user.toJson()));

  @override
  Future<void> delete() => _user.delete();
}
