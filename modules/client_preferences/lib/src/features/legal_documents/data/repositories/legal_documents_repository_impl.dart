import 'package:client_preferences/src/features/legal_documents/data/datasources/legal_documents_local_data_source.dart';
import 'package:client_preferences/src/features/legal_documents/data/datasources/published_legal_documents_remote_data_source.dart';
import 'package:client_preferences/src/features/legal_documents/data/models/legal_document_model/legal_document_model.dart';
import 'package:client_preferences/src/features/legal_documents/data/models/legal_document_summary_model/legal_document_summary_model.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_details.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_documents_list.dart';
import 'package:client_preferences/src/features/legal_documents/domain/repositories/legal_documents_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: LegalDocumentsRepository)
class LegalDocumentsRepositoryImpl implements LegalDocumentsRepository {
  LegalDocumentsRepositoryImpl(this._remote, this._local);

  final PublishedLegalDocumentsRemoteDataSource _remote;
  final LegalDocumentsLocalDataSource _local;

  @override
  FutureEither<LegalDocumentsList> list({required String languageCode}) =>
      _load(
        'list',
        fetch: () => _remote.listCurrent(languageCode: languageCode),
        decode: _decodeList,
        save: (json, _) => _local.writeList(json, languageCode: languageCode),
        readSaved: () => _local.readList(languageCode: languageCode),
      );

  @override
  FutureEither<LegalDocumentDetails> document({
    required String documentType,
    required String documentId,
    required String languageCode,
  }) => _load(
    'document',
    fetch: () =>
        _remote.get(documentId: documentId, languageCode: languageCode),
    decode: _decodeDocument,
    save: (json, details) async {
      // An announced version is read ahead of its date: it must not replace
      // the saved version in force.
      if (!details.document.isEffective) return;
      await _local.writeDocument(
        json,
        documentType: documentType,
        languageCode: languageCode,
      );
    },
    readSaved: () => _local.readDocument(
      documentType: documentType,
      languageCode: languageCode,
    ),
  );

  static LegalDocumentsList _decodeList(
    DataMap json, {
    required bool isSaved,
  }) => LegalDocumentsList(
    documents: [
      for (final item in json['items'] as List<dynamic>)
        LegalDocumentSummaryModel.fromJson(item as DataMap),
    ],
    isSaved: isSaved,
  );

  static LegalDocumentDetails _decodeDocument(
    DataMap json, {
    required bool isSaved,
  }) => LegalDocumentDetails(
    document: LegalDocumentModel.fromJson(json),
    isSaved: isSaved,
  );

  /// Downloads and saves; without a connection answers with what was saved.
  FutureEither<T> _load<T>(
    String operation, {
    required Future<DataMap> Function() fetch,
    required T Function(DataMap json, {required bool isSaved}) decode,
    required Future<void> Function(DataMap json, T value) save,
    required Future<DataMap?> Function() readSaved,
  }) async {
    final source = '$runtimeType.$operation';
    try {
      final json = await fetch();
      final value = decode(json, isSaved: false);
      await _ignoringErrors(() => save(json, value));
      return Right(value);
    } on Object catch (error) {
      // A response that does not match the contract makes the decoders throw
      // errors, not exceptions.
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
