import 'package:client_preferences/src/features/legal_documents/data/datasources/legal_documents_data_source.dart';
import 'package:client_preferences/src/features/legal_documents/data/datasources/legal_documents_local_data_source.dart';
import 'package:client_preferences/src/features/legal_documents/data/models/legal_document_model.dart';
import 'package:client_preferences/src/features/legal_documents/data/models/legal_document_summary_model.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_details.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_summary.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_documents_list.dart';
import 'package:client_preferences/src/features/legal_documents/domain/repositories/legal_documents_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: LegalDocumentsRepository)
class LegalDocumentsRepositoryImpl implements LegalDocumentsRepository {
  LegalDocumentsRepositoryImpl(this._remote, this._local);

  final LegalDocumentsDataSource _remote;
  final LegalDocumentsLocalDataSource _local;

  @override
  FutureEither<LegalDocumentsList> list({required String languageCode}) =>
      _load(
        'list',
        fetch: () async {
          final models = await _remote.list(languageCode: languageCode);
          return {
            'items': [for (final model in models) model.toJson()],
          };
        },
        decode: (json, {required isSaved}) => LegalDocumentsList(
          documents: [
            for (final item in json['items'] as List<dynamic>)
              _summary(
                LegalDocumentSummaryModel.fromJson(
                  item as Map<String, dynamic>,
                ),
              ),
          ],
          isSaved: isSaved,
        ),
        save: (json) => _local.writeList(json, languageCode: languageCode),
        readSaved: () => _local.readList(languageCode: languageCode),
      );

  @override
  FutureEither<LegalDocumentDetails> document({
    required String code,
    required String languageCode,
  }) => _load(
    'document',
    fetch: () async =>
        (await _remote.get(code: code, languageCode: languageCode)).toJson(),
    decode: (json, {required isSaved}) => LegalDocumentDetails(
      document: _document(LegalDocumentModel.fromJson(json), languageCode),
      isSaved: isSaved,
    ),
    save: (json) =>
        _local.writeDocument(json, code: code, languageCode: languageCode),
    readSaved: () =>
        _local.readDocument(code: code, languageCode: languageCode),
  );

  static LegalDocumentSummary _summary(LegalDocumentSummaryModel model) =>
      LegalDocumentSummary(
        code: model.code,
        version: model.version,
        title: model.title,
        effectiveAt: model.effectiveAt,
      );

  static LegalDocument _document(LegalDocumentModel model, String language) =>
      LegalDocument(
        code: model.code,
        language: language,
        version: model.version,
        title: model.title,
        summary: model.summary,
        body: model.body,
        effectiveAt: model.effectiveAt,
      );

  /// Downloads and saves; without a connection answers with what was saved.
  FutureEither<T> _load<T>(
    String operation, {
    required Future<DataMap> Function() fetch,
    required T Function(DataMap json, {required bool isSaved}) decode,
    required Future<void> Function(DataMap json) save,
    required Future<DataMap?> Function() readSaved,
  }) async {
    final source = '$runtimeType.$operation';
    try {
      final json = await fetch();
      final value = decode(json, isSaved: false);
      await _ignoringErrors(() async {
        await save(json);
        return null;
      });
      return Right(value);
    } on Object catch (error) {
      // A data source that returns a malformed model throws errors, not
      // exceptions.
      final failure = error is Exception
          ? await error.toFailure(source: source)
          : InvalidResponseFailure(source: source);
      if (failure is! NoConnectionFailure && failure is! TimeoutFailure) {
        return Left(failure);
      }
      final saved = await _ignoringErrors(() async {
        final json = await readSaved();
        return json == null ? null : decode(json, isSaved: true);
      });
      return saved == null ? Left(failure) : Right(saved);
    }
  }

  /// The saved copy is a fallback: when it cannot be written or read, the
  /// answer is the same as without one.
  static Future<R?> _ignoringErrors<R>(Future<R?> Function() body) async {
    try {
      return await body();
    } on Object catch (_) {
      return null;
    }
  }
}
