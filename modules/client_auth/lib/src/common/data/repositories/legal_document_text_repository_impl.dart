import 'package:client_auth/src/common/data/datasources/legal_document_text_remote_data_source.dart';
import 'package:client_auth/src/common/domain/entities/legal_document_text.dart';
import 'package:client_auth/src/common/domain/repositories/legal_document_text_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

@Singleton(as: LegalDocumentTextRepository)
class LegalDocumentTextRepositoryImpl implements LegalDocumentTextRepository {
  LegalDocumentTextRepositoryImpl(this._remote);

  final LegalDocumentTextRemoteDataSource _remote;

  @override
  FutureEither<LegalDocumentText> document({
    required String documentId,
    required String languageCode,
  }) async {
    try {
      final text = await _remote.getCurrent(
        documentId: documentId,
        languageCode: languageCode,
      );
      return Right(
        LegalDocumentText(
          title: text.title,
          summary: text.summary,
          body: text.body,
        ),
      );
    } on Exception catch (error) {
      return Left(await error.toFailure(source: '$runtimeType.document'));
    }
  }
}
