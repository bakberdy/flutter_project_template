import 'dart:convert';

import 'package:client_preferences/src/features/legal_documents/data/models/legal_document_model/legal_document_model.dart';
import 'package:client_preferences/src/features/legal_documents/data/models/legal_document_summary_model/legal_document_summary_model.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The last downloaded answers of the legal documents data source, per
/// language, for reading without a connection. They are public texts: nothing
/// personal is stored.
abstract interface class LegalDocumentsLocalDataSource {
  Future<List<LegalDocumentSummaryModel>?> readList({
    required String languageCode,
  });

  Future<void> writeList(
    List<LegalDocumentSummaryModel> documents, {
    required String languageCode,
  });

  Future<LegalDocumentModel?> readDocument({
    required String code,
    required String languageCode,
  });

  /// Replaces the saved version of [code].
  Future<void> writeDocument(
    LegalDocumentModel document, {
    required String code,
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

  static String _documentKey(String code, String languageCode) =>
      'legal_documents.document.$code.$languageCode';

  @override
  Future<List<LegalDocumentSummaryModel>?> readList({
    required String languageCode,
  }) async {
    final value = await _storage.read(key: _listKey(languageCode));
    if (value == null) return null;
    final json = jsonDecode(value);
    if (json is! List) return null;
    return [
      for (final item in json)
        if (item is DataMap) LegalDocumentSummaryModel.fromJson(item),
    ];
  }

  @override
  Future<void> writeList(
    List<LegalDocumentSummaryModel> documents, {
    required String languageCode,
  }) => _storage.write(
    key: _listKey(languageCode),
    value: jsonEncode([for (final document in documents) document.toJson()]),
  );

  @override
  Future<LegalDocumentModel?> readDocument({
    required String code,
    required String languageCode,
  }) async {
    final value = await _storage.read(key: _documentKey(code, languageCode));
    if (value == null) return null;
    final json = jsonDecode(value);
    return json is DataMap ? LegalDocumentModel.fromJson(json) : null;
  }

  @override
  Future<void> writeDocument(
    LegalDocumentModel document, {
    required String code,
    required String languageCode,
  }) => _storage.write(
    key: _documentKey(code, languageCode),
    value: jsonEncode(document.toJson()),
  );
}
