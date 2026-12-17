import 'dart:convert';

import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The last downloaded answers of the legal documents API, per language
/// (BRQ-14 A4). They are public texts: nothing personal is stored.
abstract interface class LegalDocumentsLocalDataSource {
  Future<DataMap?> readList({required String languageCode});

  Future<void> writeList(DataMap json, {required String languageCode});

  Future<DataMap?> readDocument({
    required String documentType,
    required String languageCode,
  });

  /// Replaces the saved version of [documentType].
  Future<void> writeDocument(
    DataMap json, {
    required String documentType,
    required String languageCode,
  });
}

@Singleton(as: LegalDocumentsLocalDataSource)
class LegalDocumentsLocalDataSourceImpl
    implements LegalDocumentsLocalDataSource {
  LegalDocumentsLocalDataSourceImpl(this._storage);

  final LocalStorage _storage;

  static String _listKey(String languageCode) =>
      'legal_documents.list.$languageCode';

  static String _documentKey(String documentType, String languageCode) =>
      'legal_documents.document.$documentType.$languageCode';

  @override
  Future<DataMap?> readList({required String languageCode}) =>
      _read(_listKey(languageCode));

  @override
  Future<void> writeList(DataMap json, {required String languageCode}) =>
      _storage.write(key: _listKey(languageCode), value: jsonEncode(json));

  @override
  Future<DataMap?> readDocument({
    required String documentType,
    required String languageCode,
  }) => _read(_documentKey(documentType, languageCode));

  @override
  Future<void> writeDocument(
    DataMap json, {
    required String documentType,
    required String languageCode,
  }) => _storage.write(
    key: _documentKey(documentType, languageCode),
    value: jsonEncode(json),
  );

  Future<DataMap?> _read(String key) async {
    final value = await _storage.read(key: key);
    if (value == null) return null;
    final json = jsonDecode(value);
    return json is DataMap ? json : null;
  }
}
