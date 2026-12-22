import 'package:client_preferences/src/features/legal_documents/data/datasources/legal_documents_data_source.dart';
import 'package:client_preferences/src/features/legal_documents/data/datasources/legal_documents_local_data_source.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_details.dart';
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
        fetch: () => _remote.list(languageCode: languageCode),
        toEntity: (models, {required isSaved}) =>
            LegalDocumentsList(documents: models, isSaved: isSaved),
        save: (models) => _local.writeList(models, languageCode: languageCode),
        readSaved: () => _local.readList(languageCode: languageCode),
      );

  @override
  FutureEither<LegalDocumentDetails> document({
    required String code,
    required String languageCode,
  }) => _load(
    'document',
    fetch: () => _remote.get(code: code, languageCode: languageCode),
    toEntity: (model, {required isSaved}) => LegalDocumentDetails(
      document: model,
      language: languageCode,
      isSaved: isSaved,
    ),
    save: (model) =>
        _local.writeDocument(model, code: code, languageCode: languageCode),
    readSaved: () =>
        _local.readDocument(code: code, languageCode: languageCode),
  );

  /// Downloads and saves; without a connection answers with what was saved.
  FutureEither<T> _load<M, T>(
    String operation, {
    required Future<M> Function() fetch,
    required T Function(M model, {required bool isSaved}) toEntity,
    required Future<void> Function(M model) save,
    required Future<M?> Function() readSaved,
  }) async {
    final source = '$runtimeType.$operation';
    try {
      final model = await fetch();
      final value = toEntity(model, isSaved: false);
      await _ignoringErrors(() async {
        await save(model);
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
        final model = await readSaved();
        return model == null ? null : toEntity(model, isSaved: true);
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
