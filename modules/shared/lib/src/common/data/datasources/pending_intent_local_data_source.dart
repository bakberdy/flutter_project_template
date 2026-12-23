import 'dart:convert';

import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/src/common/data/models/pending_intent_model/pending_intent_model.dart';

/// The pending intent saved on the device, as one JSON value of the
/// [LocalStorage]. Every method throws when the storage fails; the repository
/// maps that.
abstract interface class PendingIntentLocalDataSource {
  /// The saved intent; null when none is saved or the value is unreadable (it
  /// is then removed).
  Future<PendingIntentModel?> read();

  Future<void> write(PendingIntentModel intent);

  Future<void> delete();
}

@LazySingleton(as: PendingIntentLocalDataSource)
class PendingIntentLocalDataSourceImpl implements PendingIntentLocalDataSource {
  const PendingIntentLocalDataSourceImpl(this._storage);

  static const key = 'pending_intent';

  final LocalStorage _storage;

  @override
  Future<PendingIntentModel?> read() async {
    final value = await _storage.read(key: key);
    if (value == null) return null;
    try {
      return PendingIntentModel.fromJson(
        jsonDecode(value) as Map<String, dynamic>,
      );
    } on Object {
      await _storage.delete(key: key);
      return null;
    }
  }

  @override
  Future<void> write(PendingIntentModel intent) =>
      _storage.write(key: key, value: jsonEncode(intent.toJson()));

  @override
  Future<void> delete() => _storage.delete(key: key);
}
