import 'package:core/storage/local/local_storage.dart';
import 'package:core/storage/secure/secure_storage.dart';

/// One value of the [SecureStorage] that counts as deleted even when the
/// device refuses to delete it.
///
/// Such a value is noted in the [LocalStorage] by its key, never by its
/// content. While the note is there the value reads as absent, also after a
/// restart; it goes once the value is deleted or replaced. The key leaves the
/// secure storage this way, so it holds no personal data (no user id).
class SecureValue {
  const SecureValue(this._key, this._storage, this._notes);

  final String _key;
  final SecureStorage _storage;
  final LocalStorage _notes;

  String get _noteKey => 'undeleted_$_key';

  Future<String?> read() async =>
      await _isNoted() ? null : await _storage.read(key: _key);

  Future<bool> exists() async =>
      !await _isNoted() && await _storage.containsKey(key: _key);

  Future<void> write(String value) async {
    await _storage.write(key: _key, value: value);
    await _removeNote();
  }

  /// Throws when the device refuses. The value then reads as absent, after a
  /// restart too unless the note could not be saved either.
  Future<void> delete() async {
    try {
      await _storage.delete(key: _key);
    } on Object {
      await _notes.write(key: _noteKey, value: 'true');
      rethrow;
    }
    await _removeNote();
  }

  /// Tries again to delete a value the device refused to delete. Never throws:
  /// one that is refused again stays noted.
  Future<void> deleteNoted() async {
    try {
      if (await _isNoted()) await delete();
    } on Object {
      return;
    }
  }

  Future<bool> _isNoted() => _notes.containsKey(key: _noteKey);

  Future<void> _removeNote() async {
    if (await _isNoted()) await _notes.delete(key: _noteKey);
  }
}
